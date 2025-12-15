defmodule WatchTogetherWeb.UserController do
  use WatchTogetherWeb, :controller

  alias WatchTogether.Accounts

  @doc """
  POST /api/users/register
  Registers a new user.
  """
  def register(conn, %{"email" => email, "password" => password}) do
    case Accounts.register_user(%{email: email, password: password}) do
      {:ok, user} ->
        token = Accounts.generate_user_session_token(user)

        conn
        |> put_status(:created)
        |> json(%{
          data: %{
            id: user.id,
            email: user.email,
            token: token
          }
        })

      {:error, %Ecto.Changeset{} = changeset} ->
        errors = translate_changeset_errors(changeset)

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: errors})
    end
  end

  def register(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Email and password are required"})
  end

  defp translate_changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end
end
