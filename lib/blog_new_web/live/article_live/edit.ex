defmodule BlogNewWeb.ArticleLive.Edit do
  use BlogNewWeb, :live_view

  import Ecto.Query

  alias BlogNew.Blog

  @impl true
  def resource_module, do: BlogNew.Blog.Article

  # Override the default event_mapping to map "save" to :update for edit forms
  @impl true
  def event_mapping do
    %{
      "save" => :update
    }
  end

  # Customize the query to preload associations
  @impl true
  def base_query(resolution_context) do
    super(resolution_context)
    |> preload([:user])
  end

  @impl true
  def mount(_params, _session, socket) do
    # Article will be automatically loaded by Permit into @loaded_resource
    # during handle_params
    {:ok, socket}
  end

  @impl true
  def handle_params(_params, _url, socket) do
    # Article is automatically loaded by Permit into @loaded_resource
    article = socket.assigns.loaded_resource
    changeset = Blog.change_article(article)

    {:noreply,
     socket
     |> assign(:article, article)
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("validate", %{"article" => article_params}, socket) do
    changeset =
      socket.assigns.article
      |> Blog.change_article(article_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :form, to_form(changeset))}
  end

  def handle_event("save", %{"article" => article_params}, socket) do
    case Blog.update_article(socket.assigns.article, article_params) do
      {:ok, article} ->
        {:noreply,
         socket
         |> put_flash(:info, "Article updated successfully")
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
          Edit Article
          <:subtitle>Update article information</:subtitle>
        </.header>

        <.form for={@form} id="article-form" phx-change="validate" phx-submit="save">
          <.input field={@form[:name]} type="text" label="Name" required />
          <.input field={@form[:content]} type="textarea" label="Content" required />

          <div class="mt-2 flex items-center justify-between gap-6">
            <.link navigate={~p"/articles/#{@article}"} class="text-sm font-semibold">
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
