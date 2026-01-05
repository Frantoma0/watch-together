# priv/repo/seeds.exs

alias WatchTogether.Accounts

# Create a test user
# Email: test@example.com
# Password: password123

case Accounts.register_user(%{email: "test@example.com", password: "password123"}) do
  {:ok, _user} ->
    IO.puts("✅ Test user created!")
    IO.puts("   Email: test@example.com")
    IO.puts("   Password: password123")

  {:error, %Ecto.Changeset{errors: errors}} ->
    if Keyword.get(errors, :email) == {"has already been taken", [constraint: :unique, constraint_name: "users_email_index"]} do
      IO.puts("ℹ️  Test user already exists.")
      IO.puts("   Email: test@example.com")
      IO.puts("   Password: password123")
    else
      IO.puts("❌ Error creating test user: #{inspect(errors)}")
    end
end
