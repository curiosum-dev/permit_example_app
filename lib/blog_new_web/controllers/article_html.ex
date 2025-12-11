defmodule BlogNewWeb.ArticleHTML do
  use BlogNewWeb, :html

  embed_templates "article_html/*"

  @doc """
  Renders a article form.

  The form is defined in the template at
  article_html/article_form.html.heex
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true
  attr :return_to, :string, default: nil

  def article_form(assigns)
end
