defmodule CreatorPulseWeb.CheckoutJSONTest do
  use CreatorPulseWeb.ConnCase, async: true
  alias CreatorPulseWeb.CheckoutJSON

  describe "CheckoutJSON views" do
    test "renders error/1" do
      assert %{error: "Something went wrong"} == CheckoutJSON.error(%{message: "Something went wrong"})
    end
  end
end
