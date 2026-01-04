defmodule WatchTogetherWeb.SessionController do
  use WatchTogetherWeb, :controller

  alias WatchTogether.Accounts

  @doc """
  POST /api/sessions/login
  Logs in a user and returns an authentication token.
  """
  def login(conn, %{"email" => email, "password" => password}) do
    case Accounts.authenticate_user(email, password) do
      {:ok, user} ->
        token = Accounts.generate_user_session_token(user)

        json(conn, %{
          data: %{
            id: user.id,
            email: user.email,
            token: token
          }
        })

      {:error, :invalid_credentials} ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Invalid email or password"})
    end
  end

  def login(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Email and password are required"})
  end

  @doc """
  DELETE /api/sessions/logout
  Logs out the current user.
  For token-based auth, the frontend just needs to delete the token.
  """
  def logout(conn, _params) do
    json(conn, %{message: "Logged out successfully"})
  end

  @doc """
  GET /api/sessions/me
  Returns the current authenticated user.
  """
  def me(conn, _params) do
    case conn.assigns[:current_user] do
      %{id: id, email: email} = user ->
        json(conn, %{
          data: %{
            id: id,
            email: email
          }
        })

      nil ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Not authenticated"})
    end
  end
end
