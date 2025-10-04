defmodule WatchTogether.Auditing.AuditLog do
  use Ecto.Schema
  import Ecto.Changeset

  alias WatchTogether.Accounts.User

  # Нужно е, защото actor_id е UUID, който сочи към users.
  @foreign_key_type :binary_id

  # Тази таблица също има стандартен bigint primary key.
  # НЕ слагаме @primary_key.

  schema "audit_logs" do
    field :action, :string
    field :resource_type, :string
    field :resource_id, :string
    field :payload, :map, default: %{}

    # Въпреки че миграцията не създаде "твърд" външен ключ,
    # ние можем да дефинираме връзката тук, за да е по-лесно да работим с нея.
    belongs_to :actor, User, foreign_key: :actor_id

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(audit_log, attrs) do
    audit_log
    |> cast(attrs, [:action, :resource_type, :resource_id, :payload, :actor_id])
    |> validate_required([:action, :resource_type, :resource_id, :actor_id])
    |> assoc_constraint(:actor)
  end
end
