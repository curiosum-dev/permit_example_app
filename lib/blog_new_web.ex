defmodule BlogNewWeb do
  @moduledoc """
  The entrypoint for defining your web interface, such
  as controllers, components, channels, and so on.

  This can be used in your application as:

      use BlogNewWeb, :controller
      use BlogNewWeb, :html

  The definitions below will be executed for every controller,
  component, etc, so keep them short and clean, focused
  on imports, uses and aliases.

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  def static_paths, do: ~w(assets fonts images favicon.ico robots.txt)

  def router do
    quote do
      use Phoenix.Router, helpers: false

      # Import common connection and controller functions to use in pipelines
      import Plug.Conn
      import Phoenix.Controller
      import Phoenix.LiveView.Router
    end
  end

  def channel do
    quote do
      use Phoenix.Channel
    end
  end

  def controller do
    quote do
      use Phoenix.Controller, formats: [:html, :json]

      use Gettext, backend: BlogNewWeb.Gettext

      import Plug.Conn

      unquote(verified_routes())
    end
  end

  def live_view do
    quote do
      use Phoenix.LiveView

      # Shared Permit configuration
      use Permit.Phoenix.LiveView,
        authorization_module: BlogNew.Authorization

      # Shared fetch_subject implementation
      @impl true
      def fetch_subject(_socket, session) do
        # The session should contain the user_token from UserAuth
        case session["user_token"] do
          nil ->
            nil

          token ->
            case BlogNew.Accounts.get_user_by_session_token(token) do
              {user, _token_inserted_at} -> user
              nil -> nil
            end
        end
      end

      # Shared event_mapping for common LiveView events
      # Maps event names to the actions they should be authorized against
      @impl true
      def event_mapping do
        %{
          # For "new" forms creating resources
          "save" => :create,
          # For delete buttons/links
          "delete" => :delete
        }
      end

      defoverridable fetch_subject: 2, event_mapping: 0

      unquote(html_helpers())
    end
  end

  def live_component do
    quote do
      use Phoenix.LiveComponent

      unquote(html_helpers())
    end
  end

  def html do
    quote do
      use Phoenix.Component

      # Import convenience functions from controllers
      import Phoenix.Controller,
        only: [get_csrf_token: 0, view_module: 1, view_template: 1]

      # Include general helpers for rendering HTML
      unquote(html_helpers())
    end
  end

  defp html_helpers do
    quote do
      # Translation
      use Gettext, backend: BlogNewWeb.Gettext

      # HTML escaping functionality
      import Phoenix.HTML
      # Core UI components
      import BlogNewWeb.CoreComponents

      # Common modules used in templates
      alias Phoenix.LiveView.JS
      alias BlogNewWeb.Layouts

      # Routes generation with the ~p sigil
      unquote(verified_routes())
    end
  end

  def verified_routes do
    quote do
      use Phoenix.VerifiedRoutes,
        endpoint: BlogNewWeb.Endpoint,
        router: BlogNewWeb.Router,
        statics: BlogNewWeb.static_paths()
    end
  end

  @doc """
  When used, dispatch to the appropriate controller/live_view/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
