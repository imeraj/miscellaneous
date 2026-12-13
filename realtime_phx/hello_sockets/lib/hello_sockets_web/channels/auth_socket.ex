defmodule HelloSocketsWeb.AuthSocket do
  use Phoenix.Socket

  require Logger

  # A Socket handler
  #
  # It's possible to control the websocket connection and
  # assign values that can be accessed by your channel topics.

  ## Channels

  channel("ping:*", HelloSocketsWeb.PingChannel)
  channel("recurring", HelloSocketsWeb.RecurringChannel)
  channel("tracked", HelloSocketsWeb.TrackedChannel)

  # Socket params are passed from the client and can
  # be used to verify and authenticate a user. After
  # verification, you can put default assigns into
  # the socket that will be set for all channels, ie
  #
  #     {:ok, assign(socket, :user_id, verified_user_id)}
  #
  # To deny connection, return `:error` or `{:error, term}`. To control the
  # response the client receives in that case, [define an error handler in the
  # websocket
  # configuration](https://phoenix.hexdocs.pm/Phoenix.Endpoint.html#socket/3-websocket-configuration).
  #
  # See `Phoenix.Token` documentation for examples in
  # performing token verification on connect.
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

  @token_salt "salt identifier"
  @one_day 86400

  defp verify(token, socket) do
    Phoenix.Token.verify(socket, @token_salt, token, max_age: @one_day)
  end
end
