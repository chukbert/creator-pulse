defmodule CreatorPulseWeb.ConnCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      import Plug.Conn
      import Phoenix.ConnTest
      import CreatorPulseWeb.ConnCase

      alias CreatorPulseWeb.Router.Helpers, as: Routes

      @endpoint CreatorPulseWeb.Endpoint
    end
  end

  setup tags do
    CreatorPulse.DataCase.setup_sandbox(tags)
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
