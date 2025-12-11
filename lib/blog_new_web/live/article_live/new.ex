defmodule BlogNewWeb.ArticleLive.New do
  use BlogNewWeb, :live_view

  alias BlogNew.Blog
  alias BlogNew.Blog.Article

  @impl true
  def resource_module, do: BlogNew.Blog.Article

  @impl true
  def mount(_params, _session, socket) do
    changeset = Blog.change_article(%Article{})
    {:ok, assign(socket, :form, to_form(changeset)), temporary_assigns: [form: nil]}
  end

  @impl true
  def handle_event("validate", %{"article" => article_params}, socket) do
    changeset =
      %Article{}
      |> Blog.change_article(article_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :form, to_form(changeset))}
  end

  @permit_action :create
  def handle_event("save", %{"article" => article_params}, socket) do
    article_params = Map.put(article_params, "user_id", socket.assigns.current_scope.user.id)

    case Blog.create_article(article_params) do
      {:ok, article} ->
        {:noreply,
         socket
         |> put_flash(:info, "Article created successfully")
         |> push_navigate(to: ~p"/articles/#{article}")}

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
          New Article
          <:subtitle>Create a new article</:subtitle>
        </.header>

        <.form for={@form} id="article-form" phx-change="validate" phx-submit="save">
          <.input field={@form[:name]} type="text" label="Name" required />
          <.input field={@form[:content]} type="textarea" label="Content" required />

          <div class="mt-2 flex items-center justify-between gap-6">
            <.link navigate={~p"/articles"} class="text-sm font-semibold">
              Cancel
            </.link>
            <.button phx-disable-with="Saving..." class="btn btn-primary">
              Save Article
            </.button>
          </div>
        </.form>
      </div>
    </Layouts.app>
    """
  end
end
