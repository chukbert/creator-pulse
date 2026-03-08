defmodule CreatorPulseWeb.FallbackControllerTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulseWeb.FallbackController

  setup %{conn: conn} do
    # Configure the conn to accept JSON so that the rendering engine
    # knows which format to use when rendering the error view.
    conn = Phoenix.Controller.accepts(conn, ["json"])
      
    {:ok, conn: conn}
  end

  describe "call/2" do
    test "handles {:error, :not_found}", %{conn: conn} do
      conn = FallbackController.call(conn, {:error, :not_found})

      assert conn.status == 404
      assert json_response(conn, 404) == %{"errors" => %{"detail" => "Not Found"}}
    end

    test "handles {:error, :unauthorized}", %{conn: conn} do
      conn = FallbackController.call(conn, {:error, :unauthorized})

      assert conn.status == 403
      assert json_response(conn, 403) == %{"errors" => %{"detail" => "Forbidden"}}
    end

    test "handles {:error, changeset}", %{conn: conn} do
      # Create an invalid Ecto changeset
      data = %{}
      types = %{name: :string, email: :string}
      changeset =
        {data, types}
        |> Ecto.Changeset.cast(%{}, [:name, :email])
        |> Ecto.Changeset.validate_required([:name, :email])

      conn = FallbackController.call(conn, {:error, changeset})

      assert conn.status == 422
      response = json_response(conn, 422)
      assert %{"errors" => errors} = response
      assert errors["name"] == ["can't be blank"]
      assert errors["email"] == ["can't be blank"]
    end
  end
end
