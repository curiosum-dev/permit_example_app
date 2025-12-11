defmodule BlogNewWeb.CommentController do
  use BlogNewWeb, :controller

  alias BlogNew.Blog
  alias BlogNew.Blog.Comment

  # Configure Permit.Phoenix.Controller for this controller
  @impl Permit.Phoenix.Controller
  def resource_module, do: Comment

  # Preload associations for all queries
  @impl Permit.Phoenix.Controller
  def finalize_query(query, _context) do
    import Ecto.Query
    query |> preload([:user, :article])
  end

  def index(conn, _params) do
    # @loaded_resources is automatically set by Permit.Phoenix.Controller
    render(conn, :index, comments: conn.assigns.loaded_resources)
  end

  def new(conn, _params) do
    changeset = Blog.change_comment(%Comment{})
    article_options = get_article_options()
    render(conn, :new, changeset: changeset, article_options: article_options)
  end

  def create(conn, %{"comment" => comment_params}) do
    # Add user_id from current_scope
    comment_params = Map.put(comment_params, "user_id", conn.assigns.current_scope.user.id)

    case Blog.create_comment(comment_params) do
      {:ok, comment} ->
        conn
        |> put_flash(:info, "Comment created successfully.")
        |> redirect(to: ~p"/plug/comments/#{comment}")

      {:error, %Ecto.Changeset{} = changeset} ->
        article_options = get_article_options()
        render(conn, :new, changeset: changeset, article_options: article_options)
    end
  end

  def show(conn, _params) do
    # @loaded_resource is automatically set by Permit.Phoenix.Controller
    render(conn, :show, comment: conn.assigns.loaded_resource)
  end

  def edit(conn, _params) do
    # @loaded_resource is automatically set by Permit.Phoenix.Controller
    comment = conn.assigns.loaded_resource
    changeset = Blog.change_comment(comment)
    article_options = get_article_options()
    render(conn, :edit, comment: comment, changeset: changeset, article_options: article_options)
  end

  def update(conn, %{"comment" => comment_params}) do
    # @loaded_resource is automatically set by Permit.Phoenix.Controller
    comment = conn.assigns.loaded_resource

    case Blog.update_comment(comment, comment_params) do
      {:ok, comment} ->
        conn
        |> put_flash(:info, "Comment updated successfully.")
        |> redirect(to: ~p"/plug/comments/#{comment}")

      {:error, %Ecto.Changeset{} = changeset} ->
        article_options = get_article_options()
        render(conn, :edit, comment: comment, changeset: changeset, article_options: article_options)
    end
  end

  def delete(conn, _params) do
    # @loaded_resource is automatically set by Permit.Phoenix.Controller
    comment = conn.assigns.loaded_resource
    {:ok, _comment} = Blog.delete_comment(comment)

    conn
    |> put_flash(:info, "Comment deleted successfully.")
    |> redirect(to: ~p"/plug/comments")
  end

  defp get_article_options do
    Blog.list_articles()
    |> Enum.map(&{&1.name, &1.id})
  end
end
