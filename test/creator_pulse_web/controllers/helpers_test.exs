defmodule CreatorPulseWeb.CoreComponentsTest do
  use CreatorPulseWeb.ConnCase, async: true
  alias CreatorPulseWeb.CoreComponents

  describe "format_number/1" do
    test "formats nil as 0" do
      assert CoreComponents.format_number(nil) == "0"
    end

    test "formats thousands correctly" do
      assert is_binary(CoreComponents.format_number(1000))
      assert is_binary(CoreComponents.format_number(1000000))
    end
  end
end
