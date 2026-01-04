defmodule WatchTogetherWeb.Plugs.Auth do
  @moduledoc """
  Authentication plugs for loading and requiring authenticated users.
  """
  import Plug.Conn
  import Phoenix.Controller

  alias WatchTogether.Accounts

  @doc """
  Loads the current user from the Authorization header token.
  Assigns :current_user to the conn.
  """
  def load_current_user(conn, _opts) do
    case get_req_header(conn, "authorization") do
      ["Bearer " <> token] ->
        case Accounts.get_user_by_session_token(token) do
          nil ->
            assign(conn, :current_user, nil)

          user ->
            assign(conn, :current_user, user)
        end

      _ ->
        assign(conn, :current_user, nil)
    end
  end

  @doc """
  Requires that a user is authenticated.
  Returns 401 if no user is present.
  """
  def require_authenticated_user(conn, _opts) do
    case conn.assigns[:current_user] do
      nil ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Authentication required"})
        |> halt()

      _user ->
        conn
    end
  end
end
