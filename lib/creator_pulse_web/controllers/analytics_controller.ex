defmodule CreatorPulseWeb.AnalyticsController do
  use CreatorPulseWeb, :controller

  alias CreatorPulse.{Repo, Transaction, Product, PageView}
  import Ecto.Query

  action_fallback CreatorPulseWeb.FallbackController

  def summary(conn, %{"creator_id" => creator_id}) do
    now = DateTime.utc_now()
    thirty_days_ago = DateTime.add(now, -30 * 24 * 3600, :second)
    seven_days_ago = DateTime.add(now, -7 * 24 * 3600, :second)

    # Get products for this creator
    products = Product |> Product.by_creator(creator_id) |> Repo.all()
    product_ids = Enum.map(products, & &1.id)

    if Enum.empty?(product_ids) do
      json(conn, %{data: %{
        monthly_revenue: 0,
        weekly_revenue: 0,
        transaction_count: 0,
        page_views: 0,
        conversion_rate: 0.0,
        product_count: 0
      }})
    else
      # Monthly revenue
      monthly_revenue_query = from t in Transaction,
        where: t.product_id in ^product_ids,
        where: t.status == "success",
        where: t.purchased_at >= ^thirty_days_ago,
        select: sum(t.amount_paid_idr)

      monthly_revenue = Repo.one(monthly_revenue_query) || 0

      # Weekly revenue
      weekly_revenue_query = from t in Transaction,
        where: t.product_id in ^product_ids,
        where: t.status == "success",
        where: t.purchased_at >= ^seven_days_ago,
        select: sum(t.amount_paid_idr)

      weekly_revenue = Repo.one(weekly_revenue_query) || 0

      # Transaction count (last 30 days)
      transaction_count_query = from t in Transaction,
        where: t.product_id in ^product_ids,
        where: t.status == "success",
        where: t.purchased_at >= ^thirty_days_ago,
        select: count(t.id)

      transaction_count = Repo.one(transaction_count_query) || 0

      # Page views (last 30 days)
      page_views_query = from pv in PageView,
        where: pv.product_id in ^product_ids,
        where: pv.viewed_at >= ^thirty_days_ago,
        select: count(pv.id)

      page_views = Repo.one(page_views_query) || 0

      # Conversion rate
      conversion_rate = if page_views > 0 do
        Float.round(transaction_count / page_views * 100, 2)
      else
        0.0
      end

      render(conn, :summary, %{
        monthly_revenue: monthly_revenue,
        weekly_revenue: weekly_revenue,
        transaction_count: transaction_count,
        page_views: page_views,
        conversion_rate: conversion_rate,
        product_count: length(product_ids)
      })
    end
  end

  def revenue(conn, %{"creator_id" => creator_id}) do
    now = DateTime.utc_now()
    thirty_days_ago = DateTime.add(now, -30 * 24 * 3600, :second)

    products = Product |> Product.by_creator(creator_id) |> Repo.all()
    product_ids = Enum.map(products, & &1.id)

    if Enum.empty?(product_ids) do
      json(conn, %{data: []})
    else
      revenue_by_day_query = from t in Transaction,
        where: t.product_id in ^product_ids,
        where: t.status == "success",
        where: t.purchased_at >= ^thirty_days_ago,
        select: {fragment("date_trunc('day', purchased_at)"), sum(t.amount_paid_idr)},
        group_by: fragment("date_trunc('day', purchased_at)"),
        order_by: fragment("date_trunc('day', purchased_at)")

      results = Repo.all(revenue_by_day_query)

      revenue_data = Enum.map(results, fn {date, revenue} ->
        %{
          date: NaiveDateTime.to_date(date) |> Date.to_string(),
          revenue: revenue || 0
        }
      end)

      render(conn, :revenue, revenue: revenue_data)
    end
  end

  def product_sales(conn, %{"creator_id" => creator_id}) do
    products = Product |> Product.by_creator(creator_id) |> Repo.all()
    product_ids = Enum.map(products, & &1.id)

    if Enum.empty?(product_ids) do
      json(conn, %{data: []})
    else
      query = from t in Transaction,
        join: p in Product, on: t.product_id == p.id,
        where: t.product_id in ^product_ids,
        where: t.status == "success",
        select: %{
          product_id: p.id,
          title: p.title,
          product_type: p.product_type,
          sales_count: count(t.id),
          revenue: sum(t.amount_paid_idr)
        },
        group_by: [p.id, p.title, p.product_type],
        order_by: [desc: sum(t.amount_paid_idr)]

      results = Repo.all(query)
      json(conn, %{data: results})
    end
  end

  def type_distribution(conn, %{"creator_id" => creator_id}) do
    products = Product |> Product.by_creator(creator_id) |> Repo.all()
    product_ids = Enum.map(products, & &1.id)

    if Enum.empty?(product_ids) do
      json(conn, %{data: []})
    else
      query = from t in Transaction,
        join: p in Product, on: t.product_id == p.id,
        where: t.product_id in ^product_ids,
        where: t.status == "success",
        select: %{
          product_type: p.product_type,
          sales_count: count(t.id),
          revenue: sum(t.amount_paid_idr)
        },
        group_by: p.product_type,
        order_by: [desc: sum(t.amount_paid_idr)]

      results = Repo.all(query)
      json(conn, %{data: results})
    end
  end
end
