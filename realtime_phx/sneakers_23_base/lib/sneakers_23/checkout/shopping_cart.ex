defmodule Sneakers23.Checkout.ShopingCart do
  defstruct items: []

  @base Sneakers23Web.Endpoint
  @salt "shopping cart serialization"
  @max_age 86400 * 7

  def new, do: %__MODULE__{}

  def item_ids(%{items: items}), do: items

  def add_item(cart = %{items: items}, id) when is_integer(id) do
    if id in items, do: {:error, :duplicate_item}, else: {:ok, %{cart | items: [id | items]}}
  end

  def remove_item(cart = %{items: items}, id) when is_integer(id) do
    if id in items do
      {:ok, %{cart | items: List.delete(items, id)}}
    else
      {:error, :not_found}
    end
  end

  def serialize(cart = %__MODULE__{}) do
    {:ok, Phoenix.Token.sign(@base, @salt, cart, max_age: @max_age)}
  end

  def deserialize(serialized) do
    case Phoenix.Token.verify(@base, @salt, serialized, max_age: @max_age) do
      {:ok, data} ->
        items = Map.get(data, :items, [])
        {:ok, %__MODULE__{items: items}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  def restore_cart(nil), do: new()

  def restore_cart(serialized) do
    case deserialize(serialized) do
      {:ok, cart} ->
        cart

      {:error, _} ->
        restore_cart(nil)
    end
  end

  @cart_id_length 64
  def generate_cart_id do
    :crypto.strong_rand_bytes(@cart_id_length)
    |> Base.encode64()
    |> binary_part(0, @cart_id_length)
  end
end
