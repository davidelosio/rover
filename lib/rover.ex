defmodule Rover do
  use GenServer

  defstruct [:x, :y, :direction, :name]

  def start_link({x, y, d, name}) do
    GenServer.start_link(__MODULE__, {x, y, d, name}, name: RegistryHelper.create_key(name))
  end

  def init({x, y, d, name}) do
    {:ok, %Rover{x: x, y: y, direction: d, name: name}}
  end

  def get_state(name) do
    GenServer.call(RegistryHelper.create_key(name), :get_state)
  end

  def handle_call(:get_state, _from, %Rover{} = state) do
    {:reply, {:ok, {state.x, state.y, state.direction, state.name}}, state}
  end

  @world_width 100
  @world_height 100

  defp mod(a, b) do
    rem(a + b, b)
  end

  def go_forward(name) do
    GenServer.cast(RegistryHelper.create_key(name), :go_forward)
  end

  def handle_cast(:go_forward, %Rover{} = state) do
    new_state =
      case state.direction do
        :N -> %Rover{state | y: mod(state.y + 1, @world_height)}
        :S -> %Rover{state | y: mod(state.y - 1, @world_height)}
        :E -> %Rover{state | x: mod(state.x + 1, @world_width)}
        :W -> %Rover{state | x: mod(state.x - 1, @world_width)}
      end

    WorldMap.update_rover(new_state.name, new_state.x, new_state.y)

    {:noreply, new_state}
  end

  def handle_cast(:go_backward, %Rover{} = state) do
    new_state =
      case state.direction do
        :N -> %Rover{state | y: mod(state.y - 1, @world_height)}
        :S -> %Rover{state | y: mod(state.y + 1, @world_height)}
        :E -> %Rover{state | x: mod(state.x - 1, @world_width)}
        :W -> %Rover{state | x: mod(state.x + 1, @world_width)}
      end

    WorldMap.update_rover(new_state.name, new_state.x, new_state.y)

    {:noreply, new_state}
  end

  def handle_cast(:rotate_left, %Rover{} = state) do
    new_state =
      case state.direction do
        :N -> %Rover{state | direction: :W}
        :S -> %Rover{state | direction: :E}
        :E -> %Rover{state | direction: :N}
        :W -> %Rover{state | direction: :S}
      end

    {:noreply, new_state}
  end

  def handle_cast(:rotate_right, %Rover{} = state) do
    new_state =
      case state.direction do
        :N -> %Rover{state | direction: :E}
        :S -> %Rover{state | direction: :W}
        :E -> %Rover{state | direction: :S}
        :W -> %Rover{state | direction: :N}
      end

    {:noreply, new_state}
  end

  def go_backward(name) do
    GenServer.cast(RegistryHelper.create_key(name), :go_backward)
  end

  def rotate_left(name) do
    GenServer.cast(RegistryHelper.create_key(name), :rotate_left)
  end

  def rotate_right(name) do
    GenServer.cast(RegistryHelper.create_key(name), :rotate_right)
  end

  def send_command(name, :F) do
    Rover.go_forward(name)
  end

  def send_command(name, :go_forward) do
    Rover.go_forward(name)
  end

  def send_command(name, :B) do
    Rover.go_backward(name)
  end

  def send_command(name, :go_backward) do
    Rover.go_backward(name)
  end

  def send_command(name, :L) do
    Rover.rotate_left(name)
  end

  def send_command(name, :rotate_left) do
    Rover.rotate_left(name)
  end

  def send_command(name, :R) do
    Rover.rotate_right(name)
  end

  def send_command(name, :rotate_right) do
    Rover.rotate_right(name)
  end
end
