defmodule CreatorPulseWeb.CoreComponents do
  use Phoenix.Component

  def format_number(nil), do: "0"
  def format_number(number) when is_integer(number) do
    number |> Integer.to_string() |> String.pad_leading(1) |> String.reverse() |> String.pad_leading(4, ",") |> String.reverse() |> String.replace(",", ".")
  end
end
