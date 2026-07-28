defmodule SexySpex.DeprecatedRegisterGivenSpex do
  @moduledoc """
  register_given/3 is deprecated but must keep working until removal.
  The compile-time deprecation warning this file emits is expected.
  """
  use SexySpex

  register_given :deprecated_given, context do
    {:ok, Map.put(context, :via_deprecated, true)}
  end

  spex "register_given still works while deprecated" do
    scenario "atom given resolves to the generated function" do
      given_ :deprecated_given

      then_ "context was updated", context do
        assert context.via_deprecated
        {:ok, context}
      end
    end
  end
end
