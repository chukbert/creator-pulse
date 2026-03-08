defmodule CreatorPulseWeb.ProductJSON do
  alias CreatorPulseWeb.CreatorJSON

  def index(%{products: products}) do
    %{data: for(product <- products, do: product(product))}
  end

  def show(%{product: product}) do
    %{data: product(product)}
  end

  defp product(product) do
    %{
      id: product.id,
      title: product.title,
      product_type: product.product_type,
      price_idr: product.price_idr,
      is_active: product.is_active,
      creator_id: product.creator_id,
      inserted_at: product.inserted_at,
      updated_at: product.updated_at
    }
  end
end
