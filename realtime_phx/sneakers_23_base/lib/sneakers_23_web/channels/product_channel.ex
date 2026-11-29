defmodule Sneakers23Web.ProductChannel do
  use Phoenix.Channel

  alias Sneakers23Web.Endpoint
  alias Sneakers23Web.ProductView

  def join("product:" <> _sku, %{}, socket) do
    {:ok, socket}
  end

  def notify_product_released(product) do
    size_html = Phoenix.View.render_to_string(ProductView, "_sizes.html", product: product)

    Endpoint.broadcast!("product:#{product.id}", "released", %{size_html: size_html})
  end
end
