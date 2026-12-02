defmodule Sneakers23.Checkout do
  alias Sneakers23.Checkout.ShopingCart

  defdelegate generate_cart_id, to: ShopingCart
  defdelegate add_item_to_cart(cart, item), to: ShopingCart, as: :add_item
  defdelegate cart_item_ids(cart), to: ShopingCart, as: :item_ids
  defdelegate export_cart(cart), to: ShopingCart, as: :serialize
  defdelegate remove_item_from_cart(cart, item), to: ShopingCart, as: :remove_item
  defdelegate restore_cart(serialized), to: ShopingCart, as: :restore_cart
end
