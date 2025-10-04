# lib/watch_together/accounts.ex

defmodule WatchTogether.Accounts do
  # Правим "прякори", за да можем да пишем `Repo` и `User` вместо пълните им имена.
  alias WatchTogether.Repo
  alias WatchTogether.Accounts.User

  @doc """
  Намира потребител по неговия имейл.
  Ако потребителят не бъде намерен, тази функция ще предизвика грешка (error).
  Знакът "!" в края на името на функцията е конвенция в Elixir,
  която показва, че функцията или успява, или "гърми".
  """
  def get_user_by_email!(email) do
    Repo.get_by!(User, email: email)
  end

  # В бъдеще тук ще добавим и други функции, като:
  # def create_user(attrs) do ... end
  # def change_password(user, new_password) do ... end
end
