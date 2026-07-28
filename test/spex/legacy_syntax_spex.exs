defmodule LegacySyntaxSpex do
  @moduledoc """
  Regression cover for the pre-0.2.0 step syntax.

  PR #2 removed the implicit-context macros and broke downstream projects.
  These scenarios pin the old forms so they cannot be dropped again without
  a failing test. Do not "modernise" this file — that is the point of it.

  Old form: `scenario name, context do` + `given_ desc do end` (side-effect
  only, context passes through untouched, no `{:ok, context}` return).
  """
  use SexySpex

  spex "pre-0.2.0 syntax still works" do
    scenario "implicit-context steps run in order", _context do
      given_ "a starting condition" do
        Process.put(:legacy_trace, [:given])
      end

      when_ "an action occurs" do
        Process.put(:legacy_trace, [:when | Process.get(:legacy_trace)])
      end

      and_ "a follow-up action occurs" do
        Process.put(:legacy_trace, [:and | Process.get(:legacy_trace)])
      end

      then_ "every step ran, in order" do
        assert Enum.reverse(Process.get(:legacy_trace)) == [:given, :when, :and]
      end
    end

    scenario "scenario/3 binds the ExUnit context", context do
      then_ "context is a map" do
        assert is_map(context)
      end
    end

    scenario "legacy steps need no {:ok, context} return", _context do
      given_ "a step returning a bare atom" do
        :ok
      end

      given_ "a step returning something arbitrary" do
        :not_a_context_tuple
      end

      then_ "neither raised" do
        assert true
      end
    end
  end

  spex "0.2.0 explicit-context syntax still works" do
    scenario "explicit-context steps thread context" do
      given_ "a user", context do
        {:ok, Map.put(context, :user, %{id: 1})}
      end

      when_ "the user is renamed", context do
        {:ok, put_in(context.user.id, 2)}
      end

      then_ "the change threaded through", context do
        assert context.user.id == 2
        {:ok, context}
      end
    end
  end
end
