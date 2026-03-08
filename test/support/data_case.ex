defmodule CreatorPulse.DataCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      alias CreatorPulse.Repo

      import Ecto
      import Ecto.Changeset
      import Ecto.Query
      import CreatorPulse.DataCase
    end
  end

  setup tags do
    CreatorPulse.DataCase.setup_sandbox(tags)
    :ok
  end

  def setup_sandbox(tags) do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(CreatorPulse.Repo, shared: not pid_nil?(tags))
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(pid) end)
  end

  defp pid_nil?(tags), do: tags[:async]
end
