defmodule BlogNewWeb.CommentLive.New do
  use BlogNewWeb, :live_view

  alias BlogNew.Blog
  alias BlogNew.Blog.Comment

  @impl true
  def resource_module, do: BlogNew.Blog.Comment

  @impl true
  def mount(params, _session, socket) do
    comment = %Comment{}

    comment =
      if params["article_id"],
        do: %{comment | article_id: String.to_integer(params["article_id"])},
        else: comment

    changeset = Blog.change_comment(comment)
    articles = Blog.list_articles()

    {:ok,
     socket
     |> assign(:form, to_form(changeset))
     |> assign(:articles, articles), temporary_assigns: [form: nil]}
  end

  @impl true
  @permit_action :create
  def handle_event("validate", %{"comment" => comment_params}, socket) do
    changeset =
      %Comment{}
      |> Blog.change_comment(comment_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :form, to_form(changeset))}
  end

  @permit_action :create
  def handle_event("save", %{"comment" => comment_params}, socket) do
    comment_params = Map.put(comment_params, "user_id", socket.assigns.current_scope.user.id)

    case Blog.create_comment(comment_params) do
      {:ok, comment} ->
        {:noreply,
         socket
         |> put_flash(:info, "Comment created successfully")
         |> push_navigate(to: ~p"/comments/#{comment}")}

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
          New Comment
          <:subtitle>Create a new comment</:subtitle>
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
            <.link navigate={~p"/comments"} class="text-sm font-semibold">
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
