defmodule SexySpex.TestSharedGivens do
  @moduledoc """
  Shared givens are plain functions: take context (plus optional arguments),
  return {:ok, context}. Nothing to register, nothing to `use`.
  """

  def shared_user(context) do
    {:ok, Map.put(context, :shared_user, %{name: "Shared User", source: :shared_module})}
  end

  def shared_config(context) do
    {:ok, Map.put(context, :config, %{env: :test, debug: true})}
  end

  def user_with_role(context, role) do
    {:ok, Map.put(context, :role_user, %{name: "Role User", role: role})}
  end
end
