defmodule BlogNewWeb.CommentLive.Show do
  use BlogNewWeb, :live_view

  import Ecto.Query

  alias BlogNew.Blog

  @impl true
  def resource_module, do: BlogNew.Blog.Comment

  # Customize the query to preload associations
  @impl true
  def base_query(resolution_context) do
    super(resolution_context)
    |> preload([:user, :article])
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_params(_params, _, socket) do
    # Comment is automatically loaded by Permit into @loaded_resource
    {:noreply,
     socket
     |> assign(:page_title, "Show Comment")
     |> assign(:comment, socket.assigns.loaded_resource)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Comment {@comment.id}
        <:subtitle>This is a comment record from your database.</:subtitle>
        <:actions>
          <.link navigate={~p"/comments/#{@comment}/edit"}>
            <.button>Edit comment</.button>
          </.link>
        </:actions>
      </.header>

      <.list>
        <:item title="Content">{@comment.content}</:item>
        <:item title="Article">
          <.link
            navigate={~p"/articles/#{@comment.article}"}
            class="text-blue-600 hover:text-blue-800"
          >
            {@comment.article.name}
          </.link>
        </:item>
        <:item title="Author">{@comment.user.email}</:item>
      </.list>

      <div class="mt-8">
        <.link navigate={~p"/comments"} class="text-sm font-semibold">
          ← Back to comments
        </.link>
      </div>
    </Layouts.app>
    """
  end
end
