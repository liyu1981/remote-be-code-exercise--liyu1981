defmodule ExerciseWeb.SalaryMetricsView do
  use ExerciseWeb, :view

  def render("index.json", %{data: data}) do
    %{data: data}
  end
end
