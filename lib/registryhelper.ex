defmodule RegistryHelper do
  def create_key(name) do
    {:via, Registry, {Rover.Registry, name}}
  end
end
