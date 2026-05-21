defmodule Rover.Web.WsServer do
  @behaviour :cowboy_websocket

  @timeout 5 * 60_000
  @registration_key "ws_server"

  def init(req, _opts) do
    {:cowboy_websocket, req, %{}, %{idle_timeout: @timeout}}
  end

  def websocket_init(state) do
    {:ok, _} = Registry.register(Socket.Registry, @registration_key, [])
    {:ok, state}
  end

  def send_message_to_clients(message) do
    Registry.dispatch(Socket.Registry, @registration_key, fn entries ->
      for {pid, _value} <- entries do
        send(pid, {:send_to_client, message})
      end
    end)
  end

  def send_message_to_client(_rover, message) do
    send_message_to_clients(message)
  end

  def websocket_info({:send_to_client, message}, state) do
    {:reply, {:text, Poison.encode!(message)}, state}
  end

  def websocket_handle(_frame, state) do
    {:ok, state}
  end

  def terminate(_reason, _req, _state) do
    :ok
  end
end
