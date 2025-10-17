defmodule BlogNew.Blog.Comment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "comments" do
    field :content, :string

    belongs_to :article, BlogNew.Blog.Article
    belongs_to :user, BlogNew.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(comment, attrs) do
    comment
    |> cast(attrs, [:content, :article_id, :user_id])
    |> validate_required([:content, :article_id, :user_id])
    |> validate_length(:content, min: 1, max: 1000)
  end
end

