defmodule BlogNewWeb.CommentLive.Edit do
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
    # Comment will be automatically loaded by Permit into @loaded_resource
    # during handle_params
    {:ok, socket}
  end

  @impl true
  def handle_params(_params, _url, socket) do
    # Comment is automatically loaded by Permit into @loaded_resource
    comment = socket.assigns.loaded_resource
    changeset = Blog.change_comment(comment)
    articles = Blog.list_articles()

    {:noreply,
     socket
     |> assign(:comment, comment)
     |> assign(:form, to_form(changeset))
     |> assign(:articles, articles)}
  end

  @impl true
  @permit_action :update
  def handle_event("validate", %{"comment" => comment_params}, socket) do
    changeset =
      socket.assigns.comment
      |> Blog.change_comment(comment_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :form, to_form(changeset))}
  end

  @permit_action :update
  def handle_event("save", %{"comment" => comment_params}, socket) do
    # Comment is automatically loaded and authorized by Permit into @loaded_resource
    comment = socket.assigns.loaded_resource

    case Blog.update_comment(comment, comment_params) do
      {:ok, updated_comment} ->
        {:noreply,
         socket
         |> put_flash(:info, "Comment updated successfully")
         |> push_navigate(to: ~p"/comments/#{updated_comment}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="mx-auto max-w-2xl">
        <.header>
          Edit Comment
          <:subtitle>Update comment information</:subtitle>
        </.header>

        <.form for={@form} id="comment-form" phx-change="validate" phx-submit="save">
          <.input
            field={@form[:article_id]}
            type="select"
            label="Article"
            options={Enum.map(@articles, &{&1.name, &1.id})}
            prompt="Select an article"
            required
          />
          <.input
            field={@form[:content]}
            type="textarea"
            label="Content (1-1000 characters)"
            required
          />

          <div class="mt-2 flex items-center justify-between gap-6">
            <.link navigate={~p"/comments/#{@comment}"} class="text-sm font-semibold">
              Cancel
            </.link>
            <.button phx-disable-with="Saving..." class="btn btn-primary">
              Save Comment
            </.button>
          </div>
        </.form>
      </div>
    </Layouts.app>
    """
  end
end
