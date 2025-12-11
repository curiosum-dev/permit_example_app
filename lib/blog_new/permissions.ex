defmodule BlogNew.Permissions do
  @moduledoc """
  Permission definitions for the application.
  """
  use Permit.Ecto.Permissions, actions_module: BlogNew.Actions

  alias BlogNew.Blog.{Article, Comment}

  def can(%{id: user_id} = _user) do
    permit()
    # Read every article and comment
    |> read(Article)
    |> read(Comment)
    # All actions on articles owned by user
    |> read(Article, user_id: user_id)
    |> create(Article, user_id: user_id)
    |> update(Article, user_id: user_id)
    |> delete(Article, user_id: user_id)
    # Create any comment
    |> create(Comment)
    # Update comments owned by user
    |> update(Comment, user_id: user_id)
    # Delete comments whose article is owned by user
    |> delete(Comment, article: [user_id: user_id])
  end

  def can(_user), do: permit()
end
