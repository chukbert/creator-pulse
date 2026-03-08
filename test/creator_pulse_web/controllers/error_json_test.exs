defmodule CreatorPulseWeb.ErrorJSONTest do
  use CreatorPulseWeb.ConnCase, async: true
  alias CreatorPulseWeb.ErrorJSON

  test "renders 422" do
    types = %{name: :string}
    changeset = Ecto.Changeset.cast({%{}, types}, %{}, [:name]) 
                |> Ecto.Changeset.validate_required([:name])

    assert %{errors: %{name: ["can't be blank"]}} = ErrorJSON.render("422.json", %{changeset: changeset})
  end

  test "renders 404" do
    assert %{errors: %{detail: "Not Found"}} == ErrorJSON.render("404.json", %{})
  end

  test "renders 500" do
    assert %{errors: %{detail: "Internal Server Error"}} == ErrorJSON.render("500.json", %{})
  end
end
