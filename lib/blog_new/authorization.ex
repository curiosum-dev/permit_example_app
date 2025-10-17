defmodule BlogNew.Authorization do
  @moduledoc """
  Authorization module for the application using Permit.
  """
  use Permit.Ecto,
    permissions_module: BlogNew.Permissions,
    repo: BlogNew.Repo
end
