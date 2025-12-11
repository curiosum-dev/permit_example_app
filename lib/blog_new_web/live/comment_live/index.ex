defmodule BlogNewWeb.CommentLive.Index do
  use BlogNewWeb, :live_view

  import Ecto.Query

  alias BlogNew.Blog

  @impl true
  def resource_module, do: BlogNew.Blog.Comment

  # Enable automatic stream usage for index action
  @impl true
  def use_stream?(_socket), do: true

  # Customize the query to preload associations
  @impl true
  def base_query(resolution_context) do
    # Call the default implementation first (handles ID filtering for events)
    query = super(resolution_context)

    # Then add our preloads
    from(q in query, preload: [:user, :article])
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
    |> assign(:page_title, "Listing Comments")
  end

  @impl true
  def handle_event("delete", _params, socket) do
    # Comment is automatically loaded and authorized by Permit into @loaded_resource
    comment = socket.assigns.loaded_resource
    {:ok, _} = Blog.delete_comment(comment)

    {:noreply, stream_delete(socket, :loaded_resources, comment)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Comments
        <:actions>
          <.link navigate={~p"/comments/new"}>
            <.button>New Comment</.button>
          </.link>
        </:actions>
      </.header>

      <.table
        id="comments"
        rows={@streams.loaded_resources}
        row_click={fn {_id, comment} -> JS.navigate(~p"/comments/#{comment}") end}
      >
        <:col :let={{_id, comment}} label="Content">{String.slice(comment.content, 0..100)}</:col>
        <:col :let={{_id, comment}} label="Article">{comment.article.name}</:col>
        <:col :let={{_id, comment}} label="Author">{comment.user.email}</:col>
        <:action :let={{_id, comment}}>
          <div class="sr-only">
            <.link navigate={~p"/comments/#{comment}"}>Show</.link>
          </div>
          <.link navigate={~p"/comments/#{comment}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, comment}}>
          <.link
            phx-click={JS.push("delete", value: %{id: comment.id}) |> hide("##{id}")}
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
