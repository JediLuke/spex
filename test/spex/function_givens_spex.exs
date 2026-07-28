# Load the shared givens module first
Code.require_file("shared_givens.ex", __DIR__)

defmodule SexySpex.FunctionGivensSpex do
  use SexySpex

  def local_setup(context) do
    {:ok, Map.put(context, :local, :here)}
  end

  def increment(context) do
    {:ok, Map.update!(context, :n, &(&1 + 1))}
  end

  spex "Function-call givens with explicit context" do
    scenario "qualified call into a shared module, no import needed" do
      given_ SexySpex.TestSharedGivens.shared_user(context)

      then_ "context has shared user", context do
        assert context.shared_user.source == :shared_module
        {:ok, context}
      end
    end

    scenario "givens can take arguments" do
      given_ SexySpex.TestSharedGivens.user_with_role(context, :admin)

      then_ "argument reached the given", context do
        assert context.role_user.role == :admin
        {:ok, context}
      end
    end

    scenario "local calls work too" do
      given_ local_setup(context)

      then_ "context has local data", context do
        assert context.local == :here
        {:ok, context}
      end
    end

    scenario "context is bound fresh at every call site" do
      given_ "a counter", context do
        {:ok, Map.put(context, :n, 1)}
      end

      given_ increment(context)
      given_ increment(context)

      then_ "each call saw the previous call's result", context do
        assert context.n == 3
        {:ok, context}
      end
    end
  end
end
