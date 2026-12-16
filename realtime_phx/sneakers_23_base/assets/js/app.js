/***
 * Excerpted from "Real-Time Phoenix",
 * published by The Pragmatic Bookshelf.
 * Copyrights apply to this code. It may not be used to create training material,
 * courses, books, articles, and the like. Contact us if you are in doubt.
 * We make no guarantees that this code is fit for any purpose.
 * Visit http://www.pragmaticprogrammer.com/titles/sbsockets for more book information.
***/
import "../css/app.css"
import "phoenix_html"
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import { productSocket } from "./socket"
import dom from "./dom"
import cart from "./cart"

const csrfToken = document.querySelector("meta[name='csrf-token']")?.getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  params: {_csrf_token: csrfToken}
})

liveSocket.connect()
window.liveSocket = liveSocket

const productIds = dom.getProductIds()
const isLiveViewPage = !!document.querySelector("[data-phx-main]")

if (!isLiveViewPage && productIds.length > 0) {
 productSocket.connect()
 productIds.forEach((id) => setupProductChanel(productSocket, id))
}

function setupProductChanel(socket, productId) {
 const productChannel = socket.channel(`product:${productId}`)
 productChannel.join()
  .receive("error", () => {
   console.error("Channel join failed") 
  })
  
 productChannel.on('released', ({ size_html }) => {
  dom.replaceProductComingSoon(productId, size_html)
 })
 
 productChannel.on('stock_change', ({ product_id, item_id, level }) => {
  dom.updateItemLevel(item_id, level)
 })
}

// const cartChannel = cart.setupCartChannel(productSocket, window.cartId, {
//   onCartChange: (newCart) => {
//    dom.renderCartHtml(newCart)
//   }
// })
// 
// dom.onItemClick((itemId) => {
//   cart.addCartItem(cartChannel, itemId)
// })
// 
// dom.onItemRemoveClick((itemId) => {
//   cart.removeCartItem(cartChannel, itemId)
// })
