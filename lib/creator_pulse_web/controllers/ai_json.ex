defmodule CreatorPulseWeb.AIJSON do
  def query_result(%{question: question, sql: sql, result: result, cached: cached, chart_type: chart_type, summary: summary}) do
    %{
      data: %{
        question: question,
        sql: sql,
        result: result,
        cached: cached,
        chart_type: chart_type,
        summary: summary
      }
    }
  end
end
