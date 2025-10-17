defmodule BlogNew.Actions do
  @moduledoc """
  Actions module that merges Phoenix router actions with default CRUD actions.
  """
  use Permit.Phoenix.Actions, router: BlogNewWeb.Router
end
