defmodule SexySpex.Context do
  @moduledoc """
  The context threaded through every spex step.

  `SexySpex.Context` is an *open* struct: user data lives directly on it as
  ordinary map keys, so all the usual map operations work unchanged —

      context.user
      context[:user]
      Map.put(context, :user, user)
      Map.fetch!(context, :user)

  The struct itself is a marker. Because every step must return
  `{:ok, context}`, `SexySpex.Runtime.process_step_result/2` can verify that
  the returned value really is the threaded context and not a freshly built
  map — returning `{:ok, %{user: user}}` would silently discard everything
  earlier steps put in the context, so it is rejected at the step boundary.

  Anything that launders the context through `Enum.into/2`, `Map.new/1`,
  `Map.take/2`, etc. strips the struct and therefore fails loudly at the next
  step boundary. That is intentional: build on the context you were given.

  Contexts are created by the `scenario` macro from the ExUnit context; user
  code never needs to construct one directly.
  """

  @behaviour Access

  defstruct []

  @type t :: %__MODULE__{}

  @doc """
  Wraps an ExUnit context (map or keyword list) into a `SexySpex.Context`.

  Idempotent: passing an existing context returns it unchanged.
  """
  def new(%__MODULE__{} = context), do: context
  def new(%{} = map), do: Map.merge(%__MODULE__{}, map)
  def new(list) when is_list(list), do: new(Map.new(list))

  @impl Access
  def fetch(context, key), do: Map.fetch(context, key)

  @impl Access
  def get_and_update(context, key, fun), do: Map.get_and_update(context, key, fun)

  @impl Access
  def pop(context, key), do: Map.pop(context, key)

  defimpl Inspect do
    import Inspect.Algebra

    def inspect(context, opts) do
      data = Map.delete(context, :__struct__)
      concat(["#SexySpex.Context<", to_doc(data, opts), ">"])
    end
  end
end
