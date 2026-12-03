# ---
# Excerpted from "Real-Time Phoenix",
# published by The Pragmatic Bookshelf.
# Copyrights apply to this code. It may not be used to create training material,
# courses, books, articles, and the like. Contact us if you are in doubt.
# We make no guarantees that this code is fit for any purpose.
# Visit http://www.pragmaticprogrammer.com/titles/sbsockets for more book information.
# ---
defmodule Sneakers23Web.Views.CartView do
  use Sneakers23Web, :view

  def cart_to_map(cart) do
    {:ok, serialized} = Sneakers23.Checkout.export_cart(cart)
    {:ok, products} = Sneakers23.Inventory.get_complete_products()
    item_ids = Sneakers23.Checkout.cart_item_ids(cart)
    items = render_items(products, item_ids)

    %{items: items, serialized: serialized}
  end

  defp render_items(_, []), do: []

  defp render_items(products, item_ids) do
    items =
      for product <- products,
          item <- product.items,
          item.id in item_ids,
          do: render_item(product, item)

    Enum.sort_by(items, & &1.id)
  end

  @product_attrs [:brand, :color, :name, :price_usd, :main_image_url, :released]
  @item_attrs [:id, :size, :sku]

  defp render_item(product, item) do
    product_attrs = Map.take(product, @product_attrs)
    item_attrs = Map.take(item, @item_attrs)

    product_attrs
    |> Map.merge(item_attrs)
    |> Map.put(:out_of_stock, item.available_count == 0)
  end
end
