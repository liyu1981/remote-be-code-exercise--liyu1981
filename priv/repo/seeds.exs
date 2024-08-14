# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Exercise.Repo.insert!(%Exercise.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.
#
# The code below demonstrates initial data insertion for currencies and countries.
# Please feel free to update the code if you consider it necessary.

alias Exercise.Repo
alias Exercise.Countries
alias Exercise.Employees
alias Exercise.Employee
alias Exercise.Countries.Currency
alias Exercise.Countries.Country

Repo.delete_all(Employee)
Repo.delete_all(Country)
Repo.delete_all(Currency)

max_employees = 10_000

# Seed the 8 supported currencies
# Euro (EUR)
# UK Pound Sterling (GBP)
# Australian Dollar (AUD)
# New Zealand Dollar (NZD)
# Unites States Dollar (USD)
# Canadian Dollar (CAD)
# Swiss Franc (CHF)
# Japanese Yen (JPY)
currency_data = [
  ["European Euro", "EUR", "€"],
  ["United Kingdom Pound Sterling", "GBP", "£"],
  ["Australian Dollar", "AUD", "$"],
  ["New Zealand Dollar", "NZD", "$"],
  ["United States Dollar", "USD", "$"],
  ["Canadian Dollar", "CAD", "$"],
  ["Swiss Franc", "CHF", "₣"],
  ["Japanese Yen", "JPY", "¥"]
]

currency_code_id_map =
  Enum.reduce(currency_data, %{}, fn currency, acc ->
    [name, code, symbol] = currency

    case Countries.create_currency(%{
           name: name,
           code: code,
           symbol: symbol
         }) do
      {:ok, currency_row} ->
        Map.put(acc, code, currency_row.id)
    end
  end)

IO.inspect(currency_code_id_map)

# Seed the 12 supported countries
country_data = [
  ["Australia", "AUS", "AUD"],
  ["Canada", "CAN", "CAD"],
  ["France", "FRA", "EUR"],
  ["Japan", "JPN", "JPY"],
  ["Italy", "ITA", "EUR"],
  ["Liechtenstein", "LIE", "CHF"],
  ["New Zealand", "NZL", "NZD"],
  ["Portugal", "PRT", "EUR"],
  ["Spain", "ESP", "EUR"],
  ["Switzerland", "CHE", "CHF"],
  ["United Kingdom", "GBR", "GBP"],
  ["United States", "USA", "USD"]
]

country_code_id_map =
  Enum.reduce(country_data, %{}, fn [name, code, currency_code], acc ->
    currency_id = Map.get(currency_code_id_map, currency_code)

    case Countries.create_country(%{
           name: name,
           code: code,
           currency_id: currency_id
         }) do
      {:ok, country_row} ->
        Map.put(acc, code, country_row.id)
    end
  end)

IO.inspect(country_code_id_map)

first_names_path = Path.dirname(__ENV__.file) |> Path.join("../data/first_names.txt")

first_names =
  File.stream!(first_names_path)
  |> Stream.map(&String.trim_trailing/1)

last_names_path = Path.dirname(__ENV__.file) |> Path.join("../data/last_names.txt")

last_names =
  File.stream!(last_names_path)
  |> Stream.map(&String.trim_trailing/1)

job_titles_path = Path.dirname(__ENV__.file) |> Path.join("../data/job_titles.txt")

job_titles_subset =
  File.stream!(job_titles_path)
  |> Stream.map(&String.trim_trailing/1)
  |> Enum.take_random(100)

defmodule Seeds.Data.Employees do
  def gen_random_names_and_job_titles([], first_names, last_names, job_titles, max)
      when is_integer(max) and max > 0 do
    [{Enum.random(first_names), Enum.random(last_names), Enum.random(job_titles)}]
    |> gen_random_names_and_job_titles(first_names, last_names, job_titles, max)
  end

  def gen_random_names_and_job_titles(list, first_names, last_names, job_titles, max)
      when is_list(list) and is_integer(max) and max > 0 do
    if length(list) + 1 == max do
      [{Enum.random(first_names), Enum.random(last_names), Enum.random(job_titles)} | list]
    else
      [{Enum.random(first_names), Enum.random(last_names), Enum.random(job_titles)} | list]
      |> gen_random_names_and_job_titles(
        first_names,
        last_names,
        job_titles,
        max
      )
    end
  end
end

random_10k_names_and_job_titles =
  Seeds.Data.Employees.gen_random_names_and_job_titles(
    [],
    first_names,
    last_names,
    job_titles_subset,
    max_employees
  )

# IO.inspect(hd(random_10k_names_and_job_titles))

max_salary = 1_000_000

random_10k_employee_payloads =
  Enum.map(
    random_10k_names_and_job_titles,
    fn {first_name, last_name, job_title} ->
      [_, country_code, currency_code] = Enum.random(country_data)

      payload = %{
        full_name: "#{first_name} #{last_name}",
        job_title: job_title,
        salary: :rand.uniform(max_salary),
        country_id: country_code_id_map[country_code],
        currency_id: currency_code_id_map[currency_code]
      }

      # IO.puts("adding employee: [#{country_code}]#{inspect(payload)}")

      # {:ok, _employee} =
      #  Employees.create_employee_with_currency_code(currency_code, payload)
      Employees.gen_employee_payload_with_currency_code(payload, currency_code)
    end
  )

IO.inspect(hd(random_10k_employee_payloads))

{:ok, _} =
  random_10k_employee_payloads
  |> Enum.with_index()
  |> Enum.reduce(Ecto.Multi.new(), fn {payload, index}, tx ->
    Ecto.Multi.insert(tx, "employee#{index}", Employees.change_employee(%Employee{}, payload))
  end)
  |> Repo.transaction()
