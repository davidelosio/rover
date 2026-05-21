defmodule Rover.Web.Router do
  use Plug.Router

  plug(Plug.Parsers, parsers: [:json], json_decoder: Poison)
  plug(:match)
  plug(:dispatch)

  get "/ping" do
    send_resp(conn, 200, encode(%{message: "pong"}))
  end

  post "/rover" do
    rover_name = conn.body_params["name"]
    x = conn.body_params["x"]
    y = conn.body_params["y"]

    case parse_direction(conn.body_params["d"]) do
      {:ok, direction} ->
        case RoverSupervisor.create_rover(rover_name, x, y, direction) do
          {:ok, _} ->
            WorldMap.update_rover(rover_name, x, y)
            send_resp(conn, 201, encode(%{message: "created rover #{rover_name}"}))

          {:error, {:already_started, _}} ->
            send_resp(conn, 400, encode(%{message: "rover already exists"}))

          _ ->
            send_resp(conn, 500, encode(%{message: "generic error"}))
        end

      :error ->
        send_resp(conn, 400, encode(%{message: "invalid direction"}))
    end
  end

  post "/command" do
    rover_name = conn.body_params["name"]

    case parse_command(conn.body_params["command"]) do
      {:ok, command} ->
        Rover.send_command(rover_name, command)
        send_resp(conn, 200, encode(%{message: "command sent"}))

      :error ->
        send_resp(conn, 400, encode(%{message: "invalid command"}))
    end
  end

  match(_) do
    send_resp(conn, 404, "")
  end

  defp encode(data) do
    Poison.encode!(data)
  end

  defp parse_direction("N"), do: {:ok, :N}
  defp parse_direction("S"), do: {:ok, :S}
  defp parse_direction("E"), do: {:ok, :E}
  defp parse_direction("W"), do: {:ok, :W}
  defp parse_direction(_), do: :error

  defp parse_command("F"), do: {:ok, :F}
  defp parse_command("B"), do: {:ok, :B}
  defp parse_command("L"), do: {:ok, :L}
  defp parse_command("R"), do: {:ok, :R}
  defp parse_command("go_forward"), do: {:ok, :go_forward}
  defp parse_command("go_backward"), do: {:ok, :go_backward}
  defp parse_command("rotate_left"), do: {:ok, :rotate_left}
  defp parse_command("rotate_right"), do: {:ok, :rotate_right}
  defp parse_command(_), do: :error
end
