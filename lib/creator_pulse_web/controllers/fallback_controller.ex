defmodule CreatorPulseWeb.FallbackController do
  use CreatorPulseWeb, :controller

  def call(conn, {:error, :not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: CreatorPulseWeb.ErrorJSON)
    |> render(:"404")
  end

  def call(conn, {:error, :unauthorized}) do
    conn
    |> put_status(:forbidden)
    |> put_view(json: CreatorPulseWeb.ErrorJSON)
    |> render(:"403")
  end

  def call(conn, {:error, changeset}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: CreatorPulseWeb.ErrorJSON)
    |> render(:"422", changeset: changeset)
  end
end
