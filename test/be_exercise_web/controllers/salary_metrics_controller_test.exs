defmodule ExerciseWeb.SalaryMetricsControllerTest do
  use ExerciseWeb.ConnCase

  alias Exercise.Countries
  alias Exercise.Employees

  @valid_currency_aud %{name: "Australia", code: "AUD", symbol: "$"}
  @valid_currency_usd %{name: "USA", code: "USD", symbol: "$"}
  @valid_country_aus %{name: "Australia", code: "AUS", currency_code: "AUD"}
  @valid_country_usa %{name: "USA", code: "USA", currency_code: "USD"}
  @valid_attrs_1 %{
    full_name: "Yu Li AUS",
    job_title: "software engineer",
    salary: 20_000
  }
  @valid_attrs_2 %{
    full_name: "Yu Li AUS 2",
    job_title: "marketing",
    salary: 10_000
  }
  @valid_attrs_3 %{
    full_name: "Yu Li USA",
    job_title: "software engineer",
    salary: 10_000
  }

  def fixture() do
    {:ok, currency_aud_row} = Countries.create_currency(@valid_currency_aud)
    {:ok, currency_usd_row} = Countries.create_currency(@valid_currency_usd)

    {:ok, country_aus_row} =
      Countries.create_country(Enum.into(%{currency_id: currency_aud_row.id}, @valid_country_aus))

    {:ok, country_usa_row} =
      Countries.create_country(Enum.into(%{currency_id: currency_usd_row.id}, @valid_country_usa))

    {:ok, employee_aus_row} =
      %{}
      |> Enum.into(@valid_attrs_1)
      |> Map.put(:country_id, country_aus_row.id)
      |> Map.put(:currency_id, currency_aud_row.id)
      |> Employees.create_employee_with_currency_code(currency_aud_row.code)

    {:ok, employee_aus2_row} =
      %{}
      |> Enum.into(@valid_attrs_2)
      |> Map.put(:country_id, country_aus_row.id)
      |> Map.put(:currency_id, currency_aud_row.id)
      |> Employees.create_employee_with_currency_code(currency_aud_row.code)

    {:ok, employee_usa_row} =
      %{}
      |> Enum.into(@valid_attrs_3)
      |> Map.put(:country_id, country_usa_row.id)
      |> Map.put(:currency_id, currency_usd_row.id)
      |> Employees.create_employee_with_currency_code(currency_usd_row.code)

    {employee_aus_row, employee_aus2_row, employee_usa_row}
  end

  setup %{conn: conn} do
    {:ok, conn: put_req_header(conn, "accept", "application/json")}
  end

  describe "country" do
    setup [:seeds]

    test "min", %{conn: conn, aus_row: _aus_row, aus2_row: _aus2_row, usa_row: _usa_row} do
      conn = get(conn, Routes.salary_metrics_path(conn, :show, "min", %{country: "AUS"}))

      assert json_response(conn, 200)["data"] == %{
               "salary" => %{"min" => 10000.0, "currency" => "AUD"},
               "country" => "AUS"
             }
    end

    test "max", %{conn: conn, aus_row: _aus_row, aus2_row: _aus2_row, usa_row: _usa_row} do
      conn = get(conn, Routes.salary_metrics_path(conn, :show, "max", %{country: "AUS"}))

      assert json_response(conn, 200)["data"] == %{
               "salary" => %{"max" => 20000.0, "currency" => "AUD"},
               "country" => "AUS"
             }
    end

    test "avg", %{conn: conn, aus_row: _aus_row, aus2_row: _aus2_row, usa_row: _usa_row} do
      conn = get(conn, Routes.salary_metrics_path(conn, :show, "avg", %{country: "AUS"}))

      assert json_response(conn, 200)["data"] == %{
               "salary" => %{"avg" => 15000.0, "currency" => "AUD"},
               "country" => "AUS"
             }
    end
  end

  describe "job_title" do
    setup [:seeds]

    test "avg", %{conn: conn, aus_row: _aus_row, aus2_row: _aus2_row, usa_row: _usa_row} do
      conn =
        get(
          conn,
          Routes.salary_metrics_path(conn, :show, "avg", %{job_title: "software engineer"})
        )

      assert json_response(conn, 200)["data"] == %{
               "salary" => %{"avg" => 24787.4, "currency" => "USD"},
               "job_title" => "software engineer"
             }
    end
  end

  def seeds(_) do
    {employee_aus_row, employee_aus2_row, employee_usa_row} = fixture()
    %{aus_row: employee_aus_row, aus2_row: employee_aus2_row, usa_row: employee_usa_row}
  end
end
