defmodule RoverTest do
  use ExUnit.Case

  test "get state should return current state" do
    {:ok, _} = Rover.start_link({1, 2, :S, "rover-zebra"})
    {:ok, state} = Rover.get_state("rover-zebra")
    assert state == {1, 2, :S, "rover-zebra"}
  end

  test "handle_cast :go_forward should return updated state with rover moving forward" do
    {:noreply, state} = Rover.handle_cast(:go_forward, %Rover{x: 1, y: 3, direction: :N})

    assert state.x == 1
    assert state.y == 4
    assert state.direction == :N
  end

  test "handle_cast :go_backward should return updated state with rover moving backward" do
    {:noreply, state} = Rover.handle_cast(:go_backward, %Rover{x: 1, y: 3, direction: :E})

    assert state.x == 0
    assert state.y == 3
    assert state.direction == :E
  end

  test "handle_cast :rotate_left should return updated state with 90 deg rotation" do
    {:noreply, state} = Rover.handle_cast(:rotate_left, %Rover{x: 1, y: 3, direction: :N})

    assert state.x == 1
    assert state.y == 3
    assert state.direction == :W
  end
end
