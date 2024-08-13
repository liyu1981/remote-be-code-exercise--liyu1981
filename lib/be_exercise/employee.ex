defmodule Exercise.Employee do
  use Ecto.Schema
  import Ecto.Changeset

  schema "employees" do
    field :full_name, :string
    field :job_title, :string
    field :salary, :float
    field :salary_in_usd, :float
    field :country_id, :id
    field :currency_id, :id

    timestamps()
  end

  @doc false
  def changeset(employee, attrs) do
    employee
    |> cast(attrs, [:full_name, :job_title, :salary, :salary_in_usd, :country_id, :currency_id])
    |> validate_required([
      :full_name,
      :job_title,
      :salary,
      :salary_in_usd,
      :country_id,
      :currency_id
    ])
  end
end
