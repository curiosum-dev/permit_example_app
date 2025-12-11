defmodule BlogNew.Actions do
  @moduledoc """
  Actions module that merges Phoenix router actions with default CRUD actions.
  """
  use Permit.Phoenix.Actions, router: BlogNewWeb.Router

  @impl Permit.Actions
  def grouping_schema() do
    super() |> Map.merge(%{foo: []})
  end

  @impl Permit.Actions
  def singular_actions() do
    super() ++ [:foo]
  end
end
