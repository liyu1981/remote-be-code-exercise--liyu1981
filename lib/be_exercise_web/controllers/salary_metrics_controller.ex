defmodule ExerciseWeb.SalaryMetricsController do
  use ExerciseWeb, :controller

  alias Exercise.Countries
  alias Exercise.Employees

  action_fallback ExerciseWeb.FallbackController

  def index(conn, _params) do
    r400_with_usage(conn)
  end

  def show(conn, %{"id" => type, "country" => country}) do
    case String.downcase(type) do
      "min" ->
        render(conn, "index.json", data: country_aggregate(type, country))

      "max" ->
        render(conn, "index.json", data: country_aggregate(type, country))

      "avg" ->
        render(conn, "index.json", data: country_aggregate(type, country))

      _ ->
        r400_with_usage(conn)
    end
  end

  def show(conn, %{"id" => type, "job_title" => job_title}) do
    case String.downcase(type) do
      "avg" ->
        {salary_avg_in_usd, _} =
          Employees.get_employees_by_job_title(job_title)
          |> Enum.with_index()
          |> Enum.reduce({0, 0}, fn {employee_row, index}, {sum, _count} ->
            {sum + employee_row.salary_in_usd, index}
          end)

        render(conn, "index.json",
          data: %{
            salary: %{
              avg: salary_avg_in_usd,
              currency: "USD"
            },
            job_title: job_title
          }
        )

      _ ->
        r400_with_usage(conn)
    end
  end

  defp r400_with_usage(conn) do
    conn
    |> put_status(400)
    |> html("<pre>
      usage:
        /api/salary_metrics/&lt;<type>&gt;?country=&lt;country code&gt; or
        /api/salary_metrics/&lt;<type>&gt;?job_title=&lt;job title&gt;

        &lt;type&gt; = min/max/avg for country, avg for job_title
        &lt;country code&gt; = AUS/CAN/FRA/JPN/ITA/LIE/NZL/PRT/ESP/CHE/GBR/USA
        &lt;job title&gt; = ...
      </pre>")
  end

  defp country_aggregate(type, country) do
    country_row = Countries.get_country_by_code!(country)
    # IO.inspect(country_row)
    currency_row = Countries.get_currency!(country_row.currency_id)
    # IO.inspect(currency_row)

    case type do
      "min" ->
        %{
          salary: %{
            min:
              Employees.get_employees_by_country_id(country_row.id)
              |> Enum.map(fn employee_row -> employee_row.salary end)
              |> Enum.min(),
            currency: currency_row.code
          },
          country: country
        }

      "max" ->
        %{
          salary: %{
            max:
              Employees.get_employees_by_country_id(country_row.id)
              |> Enum.map(fn employee_row -> employee_row.salary end)
              |> Enum.max(),
            currency: currency_row.code
          },
          country: country
        }

      "avg" ->
        {salary_sum, count} =
          Employees.get_employees_by_country_id(country_row.id)
          |> Enum.with_index()
          |> Enum.reduce({0, 0}, fn {employee_row, index}, {sum, _count} ->
            {sum + employee_row.salary, index + 1}
          end)

        %{
          salary: %{
            avg: salary_sum / count,
            currency: currency_row.code
          },
          country: country
        }
    end
  end
end
