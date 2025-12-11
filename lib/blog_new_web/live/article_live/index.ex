defmodule BlogNewWeb.ArticleLive.Index do
  use BlogNewWeb, :live_view

  import Ecto.Query

  alias BlogNew.Blog

  @impl true
  def resource_module, do: BlogNew.Blog.Article

  # Enable automatic stream usage for index action
  @impl true
  def use_stream?(_socket), do: true

  # Customize the query to preload associations
  @impl true
  def base_query(resolution_context) do
    # Call the default implementation first (handles ID filtering for events)
    query = super(resolution_context)

    # Then add our preloads
    from(q in query, preload: [:user])
  end

  @impl true
  def mount(_params, _session, socket) do
    # Resources will be automatically loaded by Permit into @loaded_resources stream
    {:ok, socket}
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
  @permit_action :delete
  def handle_event("delete", _params, socket) do
    # Article is automatically loaded and authorized by Permit into @loaded_resource
    article = socket.assigns.loaded_resource
    {:ok, _} = Blog.delete_article(article)

    {:noreply, stream_delete(socket, :loaded_resources, article)}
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
        rows={@streams.loaded_resources}
        row_click={fn {_id, article} -> JS.navigate(~p"/articles/#{article}") end}
      >
        <:col :let={{_id, article}} label="Name">{article.name}</:col>
        <:col :let={{_id, article}} label="Content">{String.slice(article.content, 0..100)}</:col>
        <:col :let={{_id, article}} label="Author">{article.user.email}</:col>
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
