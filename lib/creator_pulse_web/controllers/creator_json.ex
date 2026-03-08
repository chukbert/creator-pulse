defmodule CreatorPulseWeb.CreatorJSON do
  def index(%{creators: creators}) do
    %{data: for(creator <- creators, do: creator(creator))}
  end

  def show(%{creator: creator, products: products}) do
    %{data: creator(creator, products)}
  end

  def show(%{creator: creator}) do
    %{data: creator(creator, nil)}
  end

  defp creator(creator, products \\ nil) do
    base = %{
      id: creator.id,
      name: creator.name,
      email: creator.email,
      inserted_at: creator.inserted_at,
      updated_at: creator.updated_at
    }

    cond do
      is_list(products) ->
        Map.put(base, :products, for(product <- products, do: CreatorPulseWeb.ProductJSON.show(%{product: product})[:data]))
      Ecto.assoc_loaded?(creator.products) ->
        Map.put(base, :products, for(product <- creator.products, do: CreatorPulseWeb.ProductJSON.show(%{product: product})[:data]))
      true ->
        base
    end
  end
end
