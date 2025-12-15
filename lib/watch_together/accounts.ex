# lib/watch_together/accounts.ex

defmodule WatchTogether.Accounts do
  import Ecto.Query
  alias WatchTogether.Repo
  alias WatchTogether.Accounts.User

  @doc """
  Gets a user by ID.
  """
  def get_user(id), do: Repo.get(User, id)

  @doc """
  Gets a user by ID, raising if not found.
  """
  def get_user!(id), do: Repo.get!(User, id)

  @doc """
  Gets a user by email.
  """
  def get_user_by_email(email) when is_binary(email) do
    Repo.get_by(User, email: email)
  end

  @doc """
  Gets a user by email, raising if not found.
  """
  def get_user_by_email!(email) do
    Repo.get_by!(User, email: email)
  end

  @doc """
  Registers a new user.
  """
  def register_user(attrs) do
    %User{}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Authenticates a user by email and password.
  Returns {:ok, user} if credentials are valid, {:error, :invalid_credentials} otherwise.
  """
  def authenticate_user(email, password) when is_binary(email) and is_binary(password) do
    user = get_user_by_email(email)

    cond do
      user && Pbkdf2.verify_pass(password, user.password_hash) ->
        {:ok, user}

      user ->
        Pbkdf2.no_user_verify()
        {:error, :invalid_credentials}

      true ->
        Pbkdf2.no_user_verify()
        {:error, :invalid_credentials}
    end
  end

  @doc """
  Generates an authentication token for a user.
  For simplicity, we'll use Phoenix.Token.
  """
  def generate_user_session_token(user) do
    Phoenix.Token.sign(WatchTogetherWeb.Endpoint, "user auth", user.id)
  end

  @doc """
  Verifies an authentication token and returns the user.
  Token is valid for 30 days.
  """
  def get_user_by_session_token(token) do
    case Phoenix.Token.verify(WatchTogetherWeb.Endpoint, "user auth", token, max_age: 2_592_000) do
      {:ok, user_id} -> get_user(user_id)
      {:error, _} -> nil
    end
  end
end
