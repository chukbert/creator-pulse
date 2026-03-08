defmodule CreatorPulseWeb.CreatorJSONTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulseWeb.CreatorJSON
  alias CreatorPulse.Creator
  alias CreatorPulse.Product

  test "renders index/1" do
    creator = %Creator{
      id: "user-123",
      name: "Creator",
      email: "creator@example.com",
      inserted_at: ~U[2024-01-01 00:00:00Z],
      updated_at: ~U[2024-01-01 00:00:00Z],
      products: %Ecto.Association.NotLoaded{}
    }

    assert CreatorJSON.index(%{creators: [creator]}) == %{
             data: [
               %{
                 id: "user-123",
                 name: "Creator",
                 email: "creator@example.com",
                 inserted_at: ~U[2024-01-01 00:00:00Z],
                 updated_at: ~U[2024-01-01 00:00:00Z]
               }
             ]
           }
  end

  test "renders show/1 without products" do
    creator = %Creator{
      id: "user-123",
      name: "Creator",
      email: "creator@example.com",
      inserted_at: ~U[2024-01-01 00:00:00Z],
      updated_at: ~U[2024-01-01 00:00:00Z],
      products: %Ecto.Association.NotLoaded{}
    }

    assert CreatorJSON.show(%{creator: creator}) == %{
             data: %{
               id: "user-123",
               name: "Creator",
               email: "creator@example.com",
               inserted_at: ~U[2024-01-01 00:00:00Z],
               updated_at: ~U[2024-01-01 00:00:00Z]
             }
           }
  end

  test "renders show/1 with loaded products list" do
    product = %Product{
      id: "prod-123",
      title: "Test Product",
      product_type: "ebook",
      price_idr: 100_000,
      is_active: true,
      creator_id: "user-123",
      inserted_at: ~U[2024-01-01 00:00:00Z],
      updated_at: ~U[2024-01-01 00:00:00Z]
    }

    creator = %Creator{
      id: "user-123",
      name: "Creator",
      email: "creator@example.com",
      inserted_at: ~U[2024-01-01 00:00:00Z],
      updated_at: ~U[2024-01-01 00:00:00Z],
      products: %Ecto.Association.NotLoaded{}
    }

    assert CreatorJSON.show(%{creator: creator, products: [product]}) == %{
             data: %{
               id: "user-123",
               name: "Creator",
               email: "creator@example.com",
               inserted_at: ~U[2024-01-01 00:00:00Z],
               updated_at: ~U[2024-01-01 00:00:00Z],
               products: [
                 %{
                   id: "prod-123",
                   title: "Test Product",
                   product_type: "ebook",
                   price_idr: 100_000,
                   is_active: true,
                   creator_id: "user-123",
                   inserted_at: ~U[2024-01-01 00:00:00Z],
                   updated_at: ~U[2024-01-01 00:00:00Z]
                 }
               ]
             }
           }
  end

  test "renders show/1 with preloaded Ecto association" do
    product = %Product{
      id: "prod-123",
      title: "Test Product",
      product_type: "ebook",
      price_idr: 100_000,
      is_active: true,
      creator_id: "user-123",
      inserted_at: ~U[2024-01-01 00:00:00Z],
      updated_at: ~U[2024-01-01 00:00:00Z]
    }

    creator = %Creator{
      id: "user-123",
      name: "Creator",
      email: "creator@example.com",
      inserted_at: ~U[2024-01-01 00:00:00Z],
      updated_at: ~U[2024-01-01 00:00:00Z],
      products: [product]
    }

    # Only pass creator; the base creator(creator, nil) function is called
    assert CreatorJSON.show(%{creator: creator}) == %{
             data: %{
               id: "user-123",
               name: "Creator",
               email: "creator@example.com",
               inserted_at: ~U[2024-01-01 00:00:00Z],
               updated_at: ~U[2024-01-01 00:00:00Z],
               products: [
                 %{
                   id: "prod-123",
                   title: "Test Product",
                   product_type: "ebook",
                   price_idr: 100_000,
                   is_active: true,
                   creator_id: "user-123",
                   inserted_at: ~U[2024-01-01 00:00:00Z],
                   updated_at: ~U[2024-01-01 00:00:00Z]
                 }
               ]
             }
           }
  end
end
