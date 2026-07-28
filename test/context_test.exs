defmodule SexySpex.ContextTest do
  use ExUnit.Case, async: true

  alias SexySpex.Context
  alias SexySpex.Runtime

  describe "Context.new/1" do
    test "wraps a map, keeping its keys" do
      context = Context.new(%{port: 9999})
      assert %Context{} = context
      assert context.port == 9999
    end

    test "accepts a keyword list" do
      context = Context.new(port: 9999)
      assert %Context{} = context
      assert context.port == 9999
    end

    test "is idempotent" do
      context = Context.new(%{a: 1})
      assert Context.new(context) == context
    end
  end

  describe "map ergonomics" do
    setup do
      {:ok, context: Context.new(%{user: %{name: "Test"}})}
    end

    test "dot access and Map functions work", %{context: context} do
      assert context.user.name == "Test"
      assert %Context{} = Map.put(context, :role, :admin)
      assert Map.put(context, :role, :admin).role == :admin
    end

    test "Access syntax works", %{context: context} do
      assert context[:user].name == "Test"
      assert context[:missing] == nil
      assert get_in(context, [:user, :name]) == "Test"
    end

    test "inspect shows the data without struct noise", %{context: context} do
      assert inspect(context) =~ "#SexySpex.Context<"
      assert inspect(context) =~ "Test"
    end
  end

  describe "Runtime.process_step_result/2" do
    test "accepts {:ok, %Context{}} and unwraps it" do
      context = Context.new(%{a: 1})
      assert Runtime.process_step_result({:ok, context}, "step") == context
    end

    test "rejects a fresh plain map with a targeted error" do
      assert_raise ArgumentError, ~r/returned a plain map/, fn ->
        Runtime.process_step_result({:ok, %{user: "fresh map"}}, "step")
      end
    end

    test "rejects a context laundered through Map.new" do
      laundered = Context.new(%{a: 1}) |> Map.delete(:__struct__)

      assert_raise ArgumentError, ~r/returned a plain map/, fn ->
        Runtime.process_step_result({:ok, laundered}, "step")
      end
    end

    test "rejects bare :ok and garbage" do
      assert_raise ArgumentError, ~r/must return \{:ok, context\}/, fn ->
        Runtime.process_step_result(:ok, "step")
      end

      assert_raise ArgumentError, ~r/must return \{:ok, context\}/, fn ->
        Runtime.process_step_result({:error, :boom}, "step")
      end
    end
  end

  describe "Runtime.guard_discarded_context/2" do
    test "raises when a bare-form block returns {:ok, %Context{}}" do
      assert_raise ArgumentError, ~r/bare side-effect form/, fn ->
        Runtime.guard_discarded_context({:ok, Context.new(%{})}, "bare step")
      end
    end

    test "lets side-effect return values through" do
      assert Runtime.guard_discarded_context(:ok, "bare step") == :ok
      assert Runtime.guard_discarded_context(:whatever, "bare step") == :ok
      assert Runtime.guard_discarded_context({:ok, "not a map"}, "bare step") == :ok
    end
  end
end
