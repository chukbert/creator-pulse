defmodule CreatorPulse.BoilerplateTest do
  use ExUnit.Case

  test "CreatorPulseWeb macros" do
    assert is_tuple(CreatorPulseWeb.controller())
    assert is_tuple(CreatorPulseWeb.router())
    assert is_tuple(CreatorPulseWeb.verified_routes())
  end

  test "Application config_change" do
    assert CreatorPulse.Application.config_change([], [], []) == :ok
  end

  test "Telemetry metrics and measurements" do
    assert is_list(CreatorPulse.Telemetry.metrics())
  end

  test "ErrorHTML renders templates directly" do
    assert is_binary(CreatorPulseWeb.ErrorHTML.render("404.html", %{}))
    assert is_binary(CreatorPulseWeb.ErrorHTML.render("500.html", %{}))
  end
end
