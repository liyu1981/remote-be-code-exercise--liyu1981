defmodule Exercise.EmployeesTest do
  alias Exercise.Services.CurrencyConverter
  alias Exercise.Countries
  use Exercise.DataCase

  alias Exercise.Employees
  alias Exercise.Employee
  alias Exercise.Countries
  alias Exercise.Services.CurrencyConverter

  describe "employees" do
    @valid_currency %{name: "Australia", code: "AUD", symbol: "$"}
    @valid_country %{name: "Australia", code: "AUS", currency_code: "AUD"}
    @valid_attrs %{
      full_name: "Yu Li",
      job_title: "software engineer",
      salary: 10_000
    }
    @invalid_attrs %{
      full_name: "Yu Li",
      job_title: "software engineer",
      salary: 10_000
    }
    @update_attrs %{
      full_name: "Yu Li 2nd"
    }
    @invalid_update_attrs %{
      full_name: nil
    }

    def employee_fixture(attrs \\ %{}) do
      {:ok, currency_row} = Countries.create_currency(@valid_currency)

      {:ok, country_row} =
        Countries.create_country(Enum.into(%{currency_id: currency_row.id}, @valid_country))

      {:ok, employee_row} =
        attrs
        |> Enum.into(@valid_attrs)
        |> Map.put(:country_id, country_row.id)
        |> Map.put(:currency_id, currency_row.id)
        |> Employees.create_employee_with_currency_code(currency_row.code)

      employee_row
    end

    test "list_employees/0 returns all employees" do
      employee_row = employee_fixture()
      assert Employees.list_employees() == [employee_row]
    end

    test "get_employee!/1 returns the employee with given id" do
      employee_row = employee_fixture()
      assert Employees.get_employee!(employee_row.id) == employee_row
    end

    test "create_employee/1 with valid date creates an employee" do
      {:ok, currency_row} = Countries.create_currency(@valid_currency)

      {:ok, country_row} =
        Countries.create_country(Enum.into(%{currency_id: currency_row.id}, @valid_country))

      {:ok, employee_row} =
        %{}
        |> Enum.into(@valid_attrs)
        |> Map.put(:country_id, country_row.id)
        |> Map.put(:currency_id, currency_row.id)
        |> Employees.create_employee_with_currency_code(currency_row.code)

      assert employee_row.full_name == "Yu Li"
      assert employee_row.job_title == "software engineer"
      assert employee_row.country_id == country_row.id
      assert employee_row.currency_id == currency_row.id
      assert employee_row.salary == 10_000
      assert {:ok, employee_row.salary_in_usd} == CurrencyConverter.convert("AUD", "USD", 10_000)
    end

    test "create_employee/1 with wrong salary_in_usd will be fixed" do
      {:ok, currency_row} = Countries.create_currency(@valid_currency)

      {:ok, country_row} =
        Countries.create_country(Enum.into(%{currency_id: currency_row.id}, @valid_country))

      {:ok, employee_row} =
        %{}
        |> Enum.into(@valid_attrs)
        |> Map.put(:country_id, country_row.id)
        |> Map.put(:currency_id, currency_row.id)
        |> Map.put(:salary_in_usd, 0)
        |> Employees.create_employee()

      IO.puts("we are here")

      assert {:ok, employee_row.salary_in_usd} == CurrencyConverter.convert("AUD", "USD", 10_000)
    end

    test "create_employee/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Employees.create_employee(@invalid_attrs)
    end

    test "update_employee/2 with valid data updates the name" do
      employee_row = employee_fixture()

      assert {:ok, %Employee{} = employee_row_updated} =
               Employees.update_employee(employee_row, @update_attrs)

      assert employee_row_updated.full_name == "Yu Li 2nd"
    end

    test "update_employee/2 with invalid data returns error changeset" do
      employee_row = employee_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Employees.update_employee(employee_row, @invalid_update_attrs)

      assert employee_row == Employees.get_employee!(employee_row.id)
    end

    test "delete_employee/1 deletes the employee" do
      employee_row = employee_fixture()
      assert {:ok, %Employee{}} = Employees.delete_employee(employee_row)
      assert_raise Ecto.NoResultsError, fn -> Employees.get_employee!(employee_row.id) end
    end

    test "change_employee/1 returns an employee changeset" do
      employee_row = employee_fixture()
      assert %Ecto.Changeset{} = Employees.change_employee(employee_row)
    end

    test "get_employees_by_country_id/1 should work" do
      employee_row = employee_fixture()
      assert Employees.get_employees_by_country_id(employee_row.country_id) == [employee_row]
      assert Employees.get_employees_by_country_id(-1) == []
    end

    test "get_employees_by_job_title/1 should work" do
      employee_row = employee_fixture()
      assert Employees.get_employees_by_job_title(employee_row.job_title) == [employee_row]
      assert Employees.get_employees_by_job_title("") == []
    end
  end
end
