defmodule Exercise.Employees do
  import Ecto.Query, warn: false
  alias Exercise.Repo

  alias Exercise.Employee
  alias Exercise.Services.CurrencyConverter

  def create_employee(attrs \\ %{}) do
    %Employee{}
    |> Employee.changeset(attrs)
    |> Repo.insert()
  end

  def create_employee_with_currency_code(currency_code, attrs \\ %{})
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

        {:ok, _} = create_employee(Map.put(attrs, :salary_in_usd, salary_in_usd))

      true ->
        {:ok, _} = create_employee(attrs)
    end
  end
end
