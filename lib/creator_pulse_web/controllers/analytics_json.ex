defmodule CreatorPulseWeb.AnalyticsJSON do
  def summary(%{monthly_revenue: monthly_revenue, weekly_revenue: weekly_revenue, transaction_count: transaction_count, page_views: page_views, conversion_rate: conversion_rate, product_count: product_count}) do
    %{
      data: %{
        monthly_revenue: monthly_revenue,
        weekly_revenue: weekly_revenue,
        transaction_count: transaction_count,
        page_views: page_views,
        conversion_rate: conversion_rate,
        product_count: product_count
      }
    }
  end

  def revenue(%{revenue: revenue}) do
    %{data: revenue}
  end
end
