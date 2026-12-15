defmodule Sneakers23Web.ShoppingCartChannel do
  use Phoenix.Channel

  alias Sneakers23.Checkout

  intercept ["cart_updated"]

  @impl true
  def join("cart:" <> id, params, socket) when byte_size(id) == 64 do
    cart = get_cart(params)
    socket = assign(socket, :cart, cart)
    send(self(), :send_cart)
    enqueue_cart_subscriptions(cart)

    socket = socket |> assign(:cart_id, id) |> assign(:page, Map.get(params, "page", nil))

    send(self(), :after_join)

    {:ok, socket}
  end

  @impl true
  def handle_info(:send_cart, %{assigns: %{cart: cart}} = socket) do
    push(socket, "cart", Sneakers23Web.Views.CartView.cart_to_map(cart))
    {:noreply, socket}
  end

  def handle_info({:subscribe, item_id}, socket) do
    Phoenix.PubSub.subscribe(Sneakers23.PubSub, "item_out:#{item_id}")
    {:noreply, socket}
  end

  def handle_info({:unsubscribe, item_id}, socket) do
    Phoenix.PubSub.unsubscribe(Sneakers23.PubSub, "item_out:#{item_id}")
    {:noreply, socket}
  end

  def handle_info({:item_out, _item_id}, %{assigns: %{cart: cart}} = socket) do
    push(socket, "cart", Sneakers23Web.Views.CartView.cart_to_map(cart))
    {:noreply, socket}
  end

  def handle_info(:after_join, %{assigns: %{cart: cart, cart_id: id, page: page}} = socket) do
    {:ok, _} = Sneakers23Web.CartTracker.track_cart(socket, %{cart: cart, id: id, page: page})
    {:noreply, socket}
  end

  def handle_info(:update_tracked_cart, %{assigns: %{cart: cart, cart_id: id}} = socket) do
    {:ok, _} = Sneakers23Web.CartTracker.update_cart(socket, %{cart: cart, id: id})
    {:noreply, socket}
  end

  @impl true
  def handle_in("add_item", %{"item_id" => id}, socket = %{assigns: %{cart: cart}}) do
    case Checkout.add_item_to_cart(cart, String.to_integer(id)) do
      {:ok, new_cart} ->
        send(self(), {:subscribe, id})
        broadcast_cart(new_cart, socket, added: [id])
        socket = assign(socket, :cart, new_cart)
        send(self(), :update_tracked_cart)
        {:reply, {:ok, Sneakers23Web.Views.CartView.cart_to_map(new_cart)}, socket}

      {:error, :duplicate_item} ->
        {:reply, {:error, %{error: "duplicate_item"}}, socket}
    end
  end

  @impl true
  def handle_in("remove_item", %{"item_id" => id}, socket = %{assigns: %{cart: cart}}) do
    case Checkout.remove_item_from_cart(cart, String.to_integer(id)) do
      {:ok, new_cart} ->
        send(self(), {:unsubscribe, id})
        broadcast_cart(new_cart, socket, removed: [id])
        socket = assign(socket, :cart, new_cart)
        send(self(), :update_tracked_cart)
        {:reply, {:ok, Sneakers23Web.Views.CartView.cart_to_map(new_cart)}, socket}

      {:error, :not_found} ->
        {:reply, {:error, %{error: "not_found"}}, socket}
    end
  end

  @impl true
  def handle_out("cart_updated", params, socket) do
    modify_subscriptions(params)
    cart = get_cart(params)
    socket = assign(socket, :cart, cart)

    push(socket, "cart", Sneakers23Web.Views.CartView.cart_to_map(cart))
    send(self(), :update_tracked_cart)

    {:noreply, socket}
  end

  defp modify_subscriptions(%{"added" => added, "removed" => removed}) do
    Enum.each(added, &send(self(), {:subscribe, &1}))
    Enum.each(removed, &send(self(), {:unsubscribe, &1}))
  end

  defp enqueue_cart_subscriptions(cart) do
    cart
    |> Checkout.cart_item_ids()
    |> Enum.map(fn id ->
      send(self(), {:subscribe, id})
    end)
  end

  defp broadcast_cart(cart, socket, opts) do
    {:ok, serialized} = Checkout.export_cart(cart)

    broadcast_from(socket, "cart_updated", %{
      "serialized" => serialized,
      "added" => Keyword.get(opts, :added, []),
      "removed" => Keyword.get(opts, :removed, [])
    })
  end

  defp get_cart(params) do
    params
    |> Map.get("serialized", nil)
    |> Checkout.restore_cart()
  end
end
