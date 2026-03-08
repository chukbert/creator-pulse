defmodule Mix.Tasks.Seed do
  use Mix.Task

  def run(_args) do
    Mix.Task.run("app.start", [])

    alias CreatorPulse.{Repo, Creator, Product, Transaction, PageView}
    import Ecto.Query

    IO.puts("Seeding database...")

    # Clear existing data
    Repo.delete_all(PageView)
    Repo.delete_all(Transaction)
    Repo.delete_all(Product)
    Repo.delete_all(Creator)

    # Create creators
    creators = [
      %{name: "Alice Creator", email: "alice@example.com"},
      %{name: "Bob Builder", email: "bob@example.com"},
      %{name: "Charlie Course", email: "charlie@example.com"}
    ]

    {:ok, creators} =
      Enum.reduce(creators, {:ok, []}, fn attrs, {:ok, acc} ->
        case Repo.insert(Creator.changeset(%Creator{}, attrs)) do
          {:ok, creator} -> {:ok, [creator | acc]}
          error -> error
        end
      end)

    IO.puts("Created #{length(creators)} creators")

    # Create products
    product_data = [
      %{title: "Ultimate Notion Template", type: "template", price: 150_000},
      %{title: "Productivity E-Book", type: "ebook", price: 75_000},
      %{title: "Advanced Excel Course", type: "course", price: 500_000},
      %{title: "SEO Software License", type: "software", price: 250_000},
      %{title: "Social Media Templates", type: "template", price: 100_000},
      %{title: "Trading Guide E-Book", type: "ebook", price: 200_000},
      %{title: "Python Mastery Course", type: "course", price: 750_000},
      %{title: "Analytics Tool License", type: "software", price: 400_000}
    ]

    products =
      for creator <- creators,
          {data, _idx} <- Enum.with_index(product_data) do
        {:ok, product} =
          Repo.insert(Product.changeset(struct(Product, []), %{
            title: "#{data.title} by #{creator.name}",
            product_type: data.type,
            price_idr: data.price,
            creator_id: creator.id,
            is_active: true
          }))

        product
      end

    IO.puts("Created #{length(products)} products")

    # Generate transactions over 6 months
    now = DateTime.utc_now() |> DateTime.truncate(:second)
    six_months_ago = DateTime.add(now, -180 * 24 * 3600, :second)

    buyer_emails = [
      "buyer1@mail.com", "buyer2@mail.com", "buyer3@mail.com",
      "buyer4@mail.com", "buyer5@mail.com", "buyer6@mail.com",
      "buyer7@mail.com", "buyer8@mail.com", "buyer9@mail.com",
      "buyer10@mail.com"
    ]

    statuses = ["success", "success", "success", "success", "pending", "failed"]

    transactions =
      for _ <- 1..100 do
        product = Enum.random(products)
        days_ago = :rand.uniform(180)
        hours_ago = :rand.uniform(24)
        purchased_at = DateTime.add(six_months_ago, days_ago * 24 * 3600 + hours_ago * 3600, :second)

        {:ok, transaction} =
          Repo.insert(Transaction.changeset(struct(Transaction, []), %{
            product_id: product.id,
            buyer_email: Enum.random(buyer_emails),
            amount_paid_idr: product.price_idr,
            status: Enum.random(statuses),
            purchased_at: purchased_at
          }))

        transaction
      end

    IO.puts("Created #{length(transactions)} transactions")

    # Generate page views
    for _ <- 1..500 do
      product = Enum.random(products)
      days_ago = :rand.uniform(180)
      hours_ago = :rand.uniform(24)
      viewed_at = DateTime.add(six_months_ago, days_ago * 24 * 3600 + hours_ago * 3600, :second)

      Repo.insert!(%PageView{
        product_id: product.id,
        visitor_id: "visitor_#{:rand.uniform(10000)}",
        viewed_at: viewed_at
      })
    end

    IO.puts("Created 500 page views")
    IO.puts("Seeding complete!")
  end
end
