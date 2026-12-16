# ---
# Excerpted from "Real-Time Phoenix",
# published by The Pragmatic Bookshelf.
# Copyrights apply to this code. It may not be used to create training material,
# courses, books, articles, and the like. Contact us if you are in doubt.
# We make no guarantees that this code is fit for any purpose.
# Visit http://www.pragmaticprogrammer.com/titles/sbsockets for more book information.
# ---
defmodule Sneakers23 do
  @moduledoc """
  Sneakers23 keeps the contexts that define your domain
  and business logic.

  Contexts are also responsible for managing your data, regardless
  if it comes from the database, an external API or others.
  """

  def notify_product_released(product) do
    Phoenix.PubSub.broadcast(Sneakers23.PubSub, "inventory", {:product_released, product})
    Sneakers23Web.ProductChannel.notify_product_released(product)
  end

  def notify_item_stock_change(opts) do
    Phoenix.PubSub.broadcast(Sneakers23.PubSub, "inventory", {:item_stock_change, opts})
    Sneakers23Web.ProductChannel.notify_item_stock_change(opts)
  end

  def notify_local_item_stock_change(%{available_count: 0, id: id}) do
    Phoenix.PubSub.local_broadcast(Sneakers23.PubSub, "item_out:#{id}", {:item_out, id})
  end

  def notify_local_item_stock_change(_), do: false
end
