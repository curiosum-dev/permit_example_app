defmodule BlogNewWeb.ArticleController do
  use BlogNewWeb, :controller

  alias BlogNew.Blog
  alias BlogNew.Blog.Article

  # Configure Permit.Phoenix.Controller for this controller
  @impl Permit.Phoenix.Controller
  def resource_module, do: Article

  # Preload associations for all queries
  @impl Permit.Phoenix.Controller
  def finalize_query(query, _context) do
    import Ecto.Query
    query |> preload([:user, comments: [:user]])
  end

  def index(conn, _params) do
    # @loaded_resources is automatically set by Permit.Phoenix.Controller
    render(conn, :index, articles: conn.assigns.loaded_resources)
  end

  def new(conn, _params) do
    changeset = Blog.change_article(%Article{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"article" => article_params}) do
    # Add user_id from current_scope
    article_params = Map.put(article_params, "user_id", conn.assigns.current_scope.user.id)

    case Blog.create_article(article_params) do
      {:ok, article} ->
        conn
        |> put_flash(:info, "Article created successfully.")
        |> redirect(to: ~p"/plug/articles/#{article}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, _params) do
    # @loaded_resource is automatically set by Permit.Phoenix.Controller
    render(conn, :show, article: conn.assigns.loaded_resource)
  end

  def edit(conn, _params) do
    # @loaded_resource is automatically set by Permit.Phoenix.Controller
    article = conn.assigns.loaded_resource
    changeset = Blog.change_article(article)
    render(conn, :edit, article: article, changeset: changeset)
  end

  def update(conn, %{"article" => article_params}) do
    # @loaded_resource is automatically set by Permit.Phoenix.Controller
    article = conn.assigns.loaded_resource

    case Blog.update_article(article, article_params) do
      {:ok, article} ->
        conn
        |> put_flash(:info, "Article updated successfully.")
        |> redirect(to: ~p"/plug/articles/#{article}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, article: article, changeset: changeset)
    end
  end

  def delete(conn, _params) do
    # @loaded_resource is automatically set by Permit.Phoenix.Controller
    article = conn.assigns.loaded_resource
    {:ok, _article} = Blog.delete_article(article)

    conn
    |> put_flash(:info, "Article deleted successfully.")
    |> redirect(to: ~p"/plug/articles")
  end
end
