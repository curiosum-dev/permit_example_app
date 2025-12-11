defmodule BlogNewWeb.Router do
  use BlogNewWeb, :router

  import BlogNewWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {BlogNewWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", BlogNewWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # Other scopes may use custom stacks.
  # scope "/api", BlogNewWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:blog_new, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: BlogNewWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  ## Authentication routes

  scope "/", BlogNewWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [
        {BlogNewWeb.UserAuth, :require_authenticated},
        Permit.Phoenix.LiveView.AuthorizeHook
      ] do
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email

      # Article routes (LiveView)
      live "/articles", ArticleLive.Index, :index
      live "/articles/new", ArticleLive.New, :new
      live "/articles/:id", ArticleLive.Show, :show
      live "/articles/:id/edit", ArticleLive.Edit, :edit

      # Comment routes (LiveView)
      live "/comments", CommentLive.Index, :index
      live "/comments/new", CommentLive.New, :new
      live "/comments/:id", CommentLive.Show, :show
      live "/comments/:id/edit", CommentLive.Edit, :edit
    end

    post "/users/update-password", UserSessionController, :update_password
  end

  # Plug-based controllers with Permit.Phoenix.Controller integration
  scope "/plug", BlogNewWeb do
    pipe_through [:browser, :require_authenticated_user]

    # Article routes (Plug controllers)
    resources "/articles", ArticleController
    # Comment routes (Plug controllers)
    resources "/comments", CommentController
  end

  scope "/", BlogNewWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{BlogNewWeb.UserAuth, :mount_current_scope}] do
      live "/users/register", UserLive.Registration, :new
      live "/users/log-in", UserLive.Login, :new
      live "/users/log-in/:token", UserLive.Confirmation, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end
end
