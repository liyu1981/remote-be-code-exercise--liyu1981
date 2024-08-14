defmodule Exercise.Employees do
  import Ecto.Query, warn: false
  alias Exercise.Countries
  alias Exercise.Repo

  alias Exercise.Employee
  alias Exercise.Services.CurrencyConverter

  def list_employees do
    Repo.all(Employee)
  end

  def get_employee!(id), do: Repo.get!(Employee, id)

  def get_employees_by_country_id(id) do
    Repo.all(
      from e in Employee,
        where: e.country_id == ^id,
        select: e
    )
  end

  def get_employees_by_job_title(job_title) do
    Repo.all(
      from e in Employee,
        where: e.job_title == ^job_title,
        select: e
    )
  end

  defp create_employee_impl(attrs, sanitize) when is_boolean(sanitize) do
    sanitized_attrs =
      if sanitize do
        if Map.has_key?(attrs, :currency_id) and Map.has_key?(attrs, :salary) do
          %{:currency_id => currency_id, :salary => salary} = attrs
          currency_row = Countries.get_currency!(currency_id)
          {:ok, salary_in_usd} = CurrencyConverter.convert(currency_row.code, "USD", salary)
          Map.put(attrs, :salary_in_usd, salary_in_usd)
        else
          attrs
        end
      else
        attrs
      end

    %Employee{}
    |> Employee.changeset(sanitized_attrs)
    |> Repo.insert()
  end

  def create_employee(attrs \\ %{}) do
    create_employee_impl(attrs, true)
  end

  def create_employee_with_currency_code(attrs \\ %{}, currency_code)
      when is_binary(currency_code) do
    payload = gen_employee_payload_with_currency_code(attrs, currency_code)
    create_employee_impl(payload, false)
  end

  def update_employee(%Employee{} = employee, attrs) do
    employee
    |> Employee.changeset(attrs)
    |> Repo.update()
  end

  def delete_employee(%Employee{} = employee) do
    Repo.delete(employee)
  end

  def change_employee(%Employee{} = employee, attrs \\ %{}) do
    Employee.changeset(employee, attrs)
  end

  def gen_employee_payload_with_currency_code(attrs \\ %{}, currency_code)
      when is_binary(currency_code) do
    cond do
      Map.has_key?(attrs, :salary) ->
        salary = Map.get(attrs, :salary)

        salary_in_usd =
          case currency_code do
            "USD" ->
              salary

            _ ->
              case CurrencyConverter.convert(currency_code, "USD", salary) do
                {:ok, result} ->
                  result
              end
          end

        Map.put(attrs, :salary_in_usd, salary_in_usd)

      true ->
        attrs
    end
  end
end
