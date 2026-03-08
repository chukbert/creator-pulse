defmodule CreatorPulseWeb.PageHTML do
  use Phoenix.Component

  def home(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>CreatorPulse</title>
        <script src="https://cdn.tailwindcss.com"></script>
      </head>
      <body>
        <div class="container mx-auto px-4 py-8">
          <h1 class="text-3xl font-bold mb-8">CreatorPulse</h1>
          <p class="text-lg mb-8">Discover digital products from creators</p>

          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <%= for creator <- @creators do %>
              <a href={"/store/#{creator.id}"} class="block p-6 border rounded-lg hover:shadow-lg transition">
                <h2 class="text-xl font-semibold"><%= creator.name %></h2>
                <p class="text-gray-600"><%= creator.email %></p>
                <p class="text-sm text-gray-500 mt-2"><%= length(creator.products) %> products</p>
              </a>
            <% end %>
          </div>
        </div>
      </body>
    </html>
    """
  end

  def store(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>CreatorPulse</title>
        <script src="https://cdn.tailwindcss.com"></script>
      </head>
      <body>
        <div class="container mx-auto px-4 py-8">
          <a href="/" class="text-blue-500 hover:underline mb-4 inline-block">&larr; Back to all creators</a>
          <h1 class="text-3xl font-bold mb-2"><%= @creator.name %></h1>
          <p class="text-gray-600 mb-8"><%= @creator.email %></p>

          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <%= for product <- @products do %>
              <a href={"/product/#{product.id}"} class="block p-6 border rounded-lg hover:shadow-lg transition">
                <h3 class="text-lg font-semibold"><%= product.title %></h3>
                <p class="text-sm text-gray-500"><%= product.product_type %></p>
                <p class="text-xl font-bold mt-2">Rp <%= Number.Delimit.number_to_delimited(product.price_idr) %></p>
              </a>
            <% end %>
          </div>
        </div>
      </body>
    </html>
    """
  end

  def product(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>CreatorPulse</title>
        <script src="https://cdn.tailwindcss.com"></script>
      </head>
      <body>
        <div class="container mx-auto px-4 py-8">
          <a href={"/store/#{@creator.id}"} class="text-blue-500 hover:underline mb-4 inline-block">&larr; Back to store</a>

          <div class="max-w-2xl">
            <h1 class="text-3xl font-bold mb-2"><%= @product.title %></h1>
            <p class="text-gray-600 mb-4">by <%= @creator.name %></p>
            <p class="text-gray-500 text-sm mb-4">Type: <%= @product.product_type %></p>
            <p class="text-4xl font-bold mb-6">Rp <%= Number.Delimit.number_to_delimited(@product.price_idr) %></p>

            <button class="bg-blue-500 text-white px-6 py-3 rounded-lg hover:bg-blue-600">
              Buy Now
            </button>
          </div>
        </div>
      </body>
    </html>
    """
  end
end
