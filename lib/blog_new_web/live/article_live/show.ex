defmodule BlogNewWeb.ArticleLive.Show do
  use BlogNewWeb, :live_view

  import Ecto.Query

  @impl true
  def resource_module, do: BlogNew.Blog.Article

  # Customize the query to preload associations
  @impl true
  def base_query(resolution_context) do
    super(resolution_context)
    |> preload([:user, comments: :user])
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_params(_params, _, socket) do
    # Article is automatically loaded by Permit into @loaded_resource
    {:noreply,
     socket
     |> assign(:page_title, "Show Article")
     |> assign(:article, socket.assigns.loaded_resource)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Article {@article.id}
        <:subtitle>This is an article record from your database.</:subtitle>
        <:actions>
          <.link navigate={~p"/articles/#{@article}/edit"}>
            <.button>Edit article</.button>
          </.link>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@article.name}</:item>
        <:item title="Content">{@article.content}</:item>
        <:item title="Author">{@article.user.email}</:item>
      </.list>

      <div class="mt-8">
        <.header>
          Comments
          <:actions>
            <.link navigate={~p"/comments/new?article_id=#{@article.id}"}>
              <.button>Add Comment</.button>
            </.link>
          </:actions>
        </.header>

        <div class="mt-4 space-y-4">
          <%= for comment <- @article.comments do %>
            <div class="bg-gray-50 p-4 rounded-lg">
              <div class="flex justify-between items-start">
                <div>
                  <p class="text-sm text-gray-600">
                    By {comment.user.email} on {Calendar.strftime(
                      comment.inserted_at,
                      "%B %d, %Y at %I:%M %p"
                    )}
                  </p>
                  <p class="mt-2">{comment.content}</p>
                </div>
                <.link navigate={~p"/comments/#{comment}"} class="text-blue-600 hover:text-blue-800">
                  View
                </.link>
              </div>
            </div>
          <% end %>
        </div>
      </div>

      <div class="mt-8">
        <.link navigate={~p"/articles"} class="text-sm font-semibold">
          ← Back to articles
        </.link>
      </div>
    </Layouts.app>
    """
  end
end
