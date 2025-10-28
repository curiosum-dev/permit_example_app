defmodule BlogNewWeb.ArticleLive.Index do
  use BlogNewWeb, :live_view

  alias BlogNew.Blog

  @impl true
  def resource_module, do: BlogNew.Blog.Article

  @impl true
  def mount(_params, _session, socket) do
    {:ok, stream(socket, :articles, Blog.list_articles())}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing Articles")
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    article = Blog.get_article!(id)
    {:ok, _} = Blog.delete_article(article)

    {:noreply, stream_delete(socket, :articles, article)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Articles
        <:actions>
          <.link navigate={~p"/articles/new"}>
            <.button>New Article</.button>
          </.link>
        </:actions>
      </.header>

      <.table
        id="articles"
        rows={@streams.articles}
        row_click={fn {_id, article} -> JS.navigate(~p"/articles/#{article}") end}
      >
        <:col :let={{_id, article}} label="Name"><%= article.name %></:col>
        <:col :let={{_id, article}} label="Content"><%= String.slice(article.content, 0..100) %></:col>
        <:col :let={{_id, article}} label="Author"><%= article.user.email %></:col>
        <:action :let={{_id, article}}>
          <div class="sr-only">
            <.link navigate={~p"/articles/#{article}"}>Show</.link>
          </div>
          <.link navigate={~p"/articles/#{article}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, article}}>
          <.link
            phx-click={JS.push("delete", value: %{id: article.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end
end

