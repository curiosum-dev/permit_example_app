defmodule BlogNewWeb.PageController do
  use BlogNewWeb, :controller

  # PageController doesn't need Permit authorization for the home page
  @impl Permit.Phoenix.Controller
  def except, do: [:home]

  def home(conn, _params) do
    render(conn, :home)
  end
end
