defmodule Exercise.Repo.Migrations.AddSalaryInUsd do
  use Ecto.Migration

  def change do
    alter table(:employees) do
      add :salary_in_usd, :float
    end
  end
end
