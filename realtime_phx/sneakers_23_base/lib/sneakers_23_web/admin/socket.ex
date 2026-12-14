defmodule Sneakers23Web.Admin.Socket do
  use Phoenix.Socket

  require Logger

  ## Channels
  channel "admin:cart_tracker", Sneakers23Web.Admin.DashboardChannel

  @impl true
  def connect(%{"token" => token}, socket) do
    case verify(token, socket) do
      {:ok, user_id} ->
        {:ok, assign(socket, :user_id, user_id)}

      {:error, err} ->
        Logger.error("#{__MODULE__} connect error #{inspect(err)}")
        :error
    end
  end

  @impl true
  def connect(_params, _socket) do
    Logger.error("#{__MODULE__} connect error missing params")
    :error
  end

  # Socket IDs are topics that allow you to identify all sockets for a given user:
  #
  #     def id(socket), do: "user_socket:#{socket.assigns.user_id}"
  #
  # Would allow you to broadcast a "disconnect" event and terminate
  # all active sockets and channels for a given user:
  #
  #     Elixir.HelloSocketsWeb.Endpoint.broadcast("user_socket:#{user.id}", "disconnect", %{})
  #
  # Returning `nil` makes this socket anonymous.
  @impl true
  def id(socket), do: "auth_socket:#{socket.assigns.user_id}"

  @token_salt "admin socket"
  @one_day 86400

  defp verify(token, socket) do
    Phoenix.Token.verify(socket, @token_salt, token, max_age: @one_day)
  end
end
