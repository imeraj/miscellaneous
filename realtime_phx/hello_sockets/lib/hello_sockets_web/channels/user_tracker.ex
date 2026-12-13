defmodule HelloSocketsWeb.Channels.UserTracker do
  @behaviour Phoenix.Tracker

  require Logger

  def child_spec(opts) do
    %{
      id: __MODULE__,
      start: {__MODULE__, :start_link, [opts]},
      type: :supervisor
    }
  end

  def track(%{channel_pid: pid, topic: topic, assigns: %{user_id: user_id}}) do
    metadata = %{
      online_at: DateTime.utc_now(),
      user_id: user_id
    }

    Phoenix.Tracker.track(__MODULE__, pid, topic, user_id, metadata)
  end

  def list(topic \\ "tracked") do
    Phoenix.Tracker.list(__MODULE__, topic)
  end

  def start_link(opts) do
    opts =
      opts |> Keyword.put(:name, __MODULE__) |> Keyword.put(:pubsub_server, HelloSockets.PubSub)

    Phoenix.Tracker.start_link(__MODULE__, opts, opts)
  end

  @impl Phoenix.Tracker
  def init(opts) do
    pubsub = Keyword.fetch!(opts, :pubsub_server)

    {:ok, %{pubsub_server: pubsub}}
  end

  @impl Phoenix.Tracker
  def handle_diff(changes, state) do
    Logger.info(inspect({"tracked changes", changes}))
    {:ok, state}
  end
end
