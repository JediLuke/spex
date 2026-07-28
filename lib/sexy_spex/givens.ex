defmodule SexySpex.Givens do
  @moduledoc """
  Deprecated: shared givens are plain functions — no `use` required.

  A reusable given is any public function that takes the context (plus
  optional arguments) and returns `{:ok, context}`:

      defmodule MyApp.Givens do
        def logged_in_user(context, opts \\\\ []) do
          {:ok, Map.put(context, :user, create_user(opts))}
        end
      end

  Call it from any spex, passing context explicitly:

      given_ MyApp.Givens.logged_in_user(context, role: :admin)

  Or `import MyApp.Givens` and use the atom form for zero-argument givens:

      given_ :logged_in_user

  `use SexySpex.Givens` only imported the deprecated `register_given/3`
  macro. Both will be removed in a future release.
  """

  @deprecated_notice "use SexySpex.Givens is deprecated. Shared givens are plain functions — " <>
                       "define def my_given(context), do: {:ok, context} in any module, no `use` required."

  defmacro __using__(_opts) do
    IO.warn(@deprecated_notice, Macro.Env.stacktrace(__CALLER__))

    quote do
      import SexySpex.DSL, only: [register_given: 3]
    end
  end
end
