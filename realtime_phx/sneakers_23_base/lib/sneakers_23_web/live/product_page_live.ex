defmodule Sneakers23Web.Live.ProductPageLive do
  use Phoenix.LiveView

  alias Sneakers23Web.ProductView

  @impl true
  def render(assigns) do
    ~H"""
    <main class="product-list">
      <%= for product <- @products do %>
        <div class="product-listing" data-product-id={product.id}>
          <div class="product-listing__image-wrap">
            <img src={product.main_image_url} />
          </div>

          <div class="product-listing__details">
            <h4 class="product-listing__detail-header"><%= product.name %></h4>

            <div>by <%= product.brand %></div>
            <div><%= product.color %></div>
            <div>$<%= product.price_usd %></div>

            <%= if product.released do %>
              <form class="size-container" action="/cart/add" method="POST">
                <%= for size <- ProductView.product_size_options(product) do %>
                  <button
                    type="submit"
                    class={"size-container__entry size-container__entry--level-#{size.level}"}
                    name="item_id"
                    value={size.id}
                    disabled={size.disabled?}
                  >
                    <%= size.text %>
                  </button>
                <% end %>
              </form>
            <% else %>
              <h4 class={"product-soon-#{product.id}"}>
                coming soon...
              </h4>
            <% end %>
          </div>
        </div>
      <% end %>
    </main>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(Sneakers23.PubSub, "inventory")
    end

    {:ok, products} = Sneakers23.Inventory.get_complete_products()

    {:ok, assign(socket, :products, products)}
  end

  @impl true
  def handle_info({:product_released, _product}, socket) do
    {:ok, products} = Sneakers23.Inventory.get_complete_products()
    {:noreply, assign(socket, :products, products)}
  end

  def handle_info({:item_stock_change, _payload}, socket) do
    {:ok, products} = Sneakers23.Inventory.get_complete_products()
    {:noreply, assign(socket, :products, products)}
  end
end
