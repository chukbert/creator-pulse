defmodule CreatorPulse.CreatorTest do
  use CreatorPulse.DataCase, async: true

  alias CreatorPulse.{Creator, Repo}

  describe "creators" do
    @valid_attrs %{name: "Test Creator", email: "test@example.com"}
    @invalid_attrs %{name: "", email: ""}

    test "creates creator with valid attrs" do
      changeset = Creator.changeset(%Creator{}, @valid_attrs)
      assert changeset.valid?
    end

    test "validates email format" do
      attrs = Map.put(@valid_attrs, :email, "invalid-email")
      changeset = Creator.changeset(%Creator{}, attrs)
      refute changeset.valid?
    end

    test "requires name and email" do
      changeset = Creator.changeset(%Creator{}, @invalid_attrs)
      refute changeset.valid?
      assert %{name: ["can't be blank"], email: ["can't be blank"]} = errors_on(changeset)
    end

    test "enforces unique email" do
      attrs = @valid_attrs
      Repo.insert!(Creator.changeset(%Creator{}, attrs))

      changeset = Creator.changeset(%Creator{}, attrs)
      assert {:error, changeset} = Repo.insert(changeset)
      assert errors_on(changeset)[:email]
    end
  end

  defp errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Regex.replace(~r"%{(\w+)}", msg, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
