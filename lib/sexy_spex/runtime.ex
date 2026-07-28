defmodule SexySpex.Runtime do
  @moduledoc false

  alias SexySpex.Context

  @doc false
  def process_step_result({:ok, %Context{} = new_context}, _description), do: new_context

  def process_step_result({:ok, %{} = map}, description) do
    raise ArgumentError, """
    Step #{inspect(description)} must return {:ok, context}, but returned a plain map:

        {:ok, #{inspect(map)}}

    The returned map is not the spex context (%SexySpex.Context{}). Build on the
    context the step received — {:ok, Map.put(context, :key, value)} — instead of
    constructing a new map. A fresh map would silently discard everything earlier
    steps put in the context, so it is rejected. If the struct was stripped by
    Enum.into/Map.new/Map.take, rework the step to modify the context in place.
    """
  end

  def process_step_result(other, description) do
    raise ArgumentError, """
    Step #{inspect(description)} must return {:ok, context}.
    Got: #{inspect(other)}

    Every step block — given_, when_, then_, and_, and given functions —
    must return {:ok, context}. Bare :ok is not allowed; if a step doesn't
    change context, return {:ok, context} explicitly.
    """
  end

  @doc false
  def guard_discarded_context({:ok, %Context{}}, description) do
    raise ArgumentError, """
    Step #{inspect(description)} uses the bare side-effect form, which discards
    the block's return value — but the block returned {:ok, context}.

    If this step changes context, use the explicit form instead:

        given_ #{inspect(description)}, context do
          ...
          {:ok, context}
        end
    """
  end

  def guard_discarded_context(_other, _description), do: :ok
end
