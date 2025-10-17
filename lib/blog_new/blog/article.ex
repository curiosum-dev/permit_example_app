defmodule BlogNew.Blog.Article do
  use Ecto.Schema
  import Ecto.Changeset

  schema "articles" do
    field :name, :string
    field :content, :string

    belongs_to :user, BlogNew.Accounts.User
    has_many :comments, BlogNew.Blog.Comment

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(article, attrs) do
    article
    |> cast(attrs, [:name, :content, :user_id])
    |> validate_required([:name, :content, :user_id])
  end
end

