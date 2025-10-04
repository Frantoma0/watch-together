# priv/repo/seeds.exs

alias WatchTogether.Repo
alias WatchTogether.Accounts.User

# Проверяваме дали потребителят вече съществува
if is_nil(Repo.get_by(User, email: "test@example.com")) do
  # Ако не съществува (резултатът е nil), го създаваме
  Repo.insert!(%User{
    email: "test@example.com",
    password_hash: "some_dummy_hash_for_now",
    role: "user"
  })
  IO.puts "Test user created!"
else
  # Ако вече съществува, просто изписваме съобщение
  IO.puts "Test user already exists. Skipping."
end
