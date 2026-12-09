# frozen_string_literal: true

require "rails_helper"

RSpec.describe Statistics::PageParams, :backend do
  it "takes the defaults for a query without values or with blank ones" do
    queries = [{}, { from_id: "", limit: "" }].map { |query| ActionController::Parameters.new(query) }

    expect(queries.map { |query| described_class.from_query(query) }).to all(
      be_valid.and(have_attributes(from_id: 0, limit: 100, pids: nil))
    )
  end

  it "reads from_id and limit of the query as integers and pid[] as the PIDs" do
    query = ActionController::Parameters.new(from_id: "12", limit: "1000", pid: %w[21.T15999/a 21.T15999/b])

    expect(described_class.from_query(query)).to be_valid
      .and have_attributes(from_id: 12, limit: 1000, pids: %w[21.T15999/a 21.T15999/b])
  end

  it "keeps an empty pid[], which matches no Service" do
    expect(described_class.from_query(ActionController::Parameters.new(pid: []))).to have_attributes(pids: [])
  end

  {
    { from_id: "-1" } => "'from_id' must be a non-negative integer",
    { from_id: "abc" } => "'from_id' must be a non-negative integer",
    { from_id: "5abc" } => "'from_id' must be a non-negative integer",
    { from_id: ["1"] } => "'from_id' must be a non-negative integer",
    { limit: "0" } => "'limit' must be an integer from 1 to 1000",
    { limit: "1001" } => "'limit' must be an integer from 1 to 1000",
    { limit: "5abc" } => "'limit' must be an integer from 1 to 1000",
    { limit: "1.5" } => "'limit' must be an integer from 1 to 1000",
    { limit: ["1"] } => "'limit' must be an integer from 1 to 1000",
    { pids: "21.T15999/a" } => "'pid' must be a list of PIDs: pid[]=…&pid[]=…",
    { pids: { "a" => "21.T15999/a" } } => "'pid' must be a list of PIDs: pid[]=…&pid[]=…",
    { pids: ["a" => "21.T15999/a"] } => "'pid' must be a list of PIDs: pid[]=…&pid[]=…",
    { pids: Array.new(101) { |n| "21.T15999/#{n}" } } => "'pid' must hold at most 100 PIDs"
  }.each do |attributes, message|
    it "refuses #{attributes.keys.sole} #{attributes.values.sole.inspect.truncate(30)}" do
      page_params = described_class.new(**attributes)

      expect(page_params.tap(&:validate).errors.map(&:message)).to eq([message])
    end
  end

  it "accepts 100 PIDs" do
    expect(described_class.new(pids: Array.new(100) { |n| "21.T15999/#{n}" })).to be_valid
  end

  it "tells every value that isn't valid" do
    page_params = described_class.new(from_id: "-1", limit: "0", pids: "21.T15999/a").tap(&:validate)

    expect(page_params.errors.attribute_names).to eq(%i[from_id limit pids])
  end

  it "reads start_date and end_date of the query as the range of days, both included" do
    query = ActionController::Parameters.new(start_date: "2027-01-10", end_date: "2027-01-20")

    expect(described_class.from_query(query)).to be_valid
      .and have_attributes(dates: Date.new(2027, 1, 10)..Date.new(2027, 1, 20))
  end

  it "accepts a range of one day" do
    query = ActionController::Parameters.new(start_date: "2027-01-10", end_date: "2027-01-10")

    expect(described_class.from_query(query)).to be_valid
  end

  it "leaves the range open on the side of a missing or blank date, and gives none without dates" do
    queries = [
      { start_date: "2027-01-10" }, { start_date: "", end_date: "2027-01-20" }, { start_date: "", end_date: "" }
    ]

    expect(queries.map { |query| described_class.from_query(ActionController::Parameters.new(query)).dates })
      .to eq([Date.new(2027, 1, 10).., ..Date.new(2027, 1, 20), nil])
  end

  {
    { start_date: "2027-1-10" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "2027-02-30" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "2027-13-01" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "10.01.2027" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "20270110" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "2027-01-10T00:00:00Z" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: ["2027-01-10"] } => "'start_date' must be a date as YYYY-MM-DD",
    { end_date: { "a" => "2027-01-10" } } => "'end_date' must be a date as YYYY-MM-DD",
    { end_date: "yesterday" } => "'end_date' must be a date as YYYY-MM-DD",
    { start_date: "2027-01-10", end_date: "2027-01-09" } => "'end_date' must not be before 'start_date'"
  }.each do |query, message|
    it "refuses #{CGI.unescape(query.to_query)}" do
      page_params = described_class.from_query(ActionController::Parameters.new(query)).tap(&:validate)

      expect(page_params.errors.map(&:message)).to eq([message])
    end
  end

  describe "with interval" do
    around { |example| travel_to(Time.utc(2028, 12, 31, 23, 30)) { example.run } }

    it "reads interval of the query, and takes a blank one as missing" do
      queries = [{ start_date: "2027-01-10", interval: "week" }, { start_date: "2027-01-10", interval: "" }]

      expect(queries.map { |query| described_class.from_query(ActionController::Parameters.new(query)) })
        .to all(be_valid).and(contain_exactly(have_attributes(interval: "week"), have_attributes(interval: nil)))
    end

    {
      { start_date: "2027-01-10", interval: "hour" } => "'interval' must be day, week, month or year",
      { start_date: "2027-01-10", interval: ["day"] } => "'interval' must be day, week, month or year",
      { start_date: "2027-01-10", interval: "hour", limit: "500" } => "'interval' must be day, week, month or year",
      { interval: "day" } => "'interval' needs a 'start_date'",
      { end_date: "2027-01-20", interval: "day" } => "'interval' needs a 'start_date'",
      { start_date: "2027-01-01", interval: "day" } =>
        "'interval' must give at most 366 periods from 'start_date' to 'end_date' or today",
      { start_date: "2027-12-31", end_date: "2028-12-31", interval: "day" } =>
        "'interval' must give at most 366 periods from 'start_date' to 'end_date' or today",
      { start_date: "1662-12-31", interval: "year" } =>
        "'interval' must give at most 366 periods from 'start_date' to 'end_date' or today",
      { start_date: "2027-01-10", interval: "month", limit: "101" } => "'limit' must be an integer from 1 to 100"
    }.each do |query, message|
      it "refuses #{CGI.unescape(query.to_query)}" do
        page_params = described_class.from_query(ActionController::Parameters.new(query)).tap(&:validate)

        expect(page_params.errors.map(&:message)).to eq([message])
      end
    end

    [
      { start_date: "2028-01-01", interval: "day" },
      { start_date: "2028-01-01", end_date: "2999-01-01", interval: "day" },
      { start_date: "1663-07-01", interval: "year" },
      { start_date: "2027-01-10", interval: "month", limit: "100" }
    ].each do |query|
      it "accepts #{CGI.unescape(query.to_query)}" do
        expect(described_class.from_query(ActionController::Parameters.new(query))).to be_valid
      end
    end

    it "accepts a range entirely in the future, with no periods" do
      query = ActionController::Parameters.new(start_date: "2029-01-01", interval: "day")

      expect(described_class.from_query(query)).to be_valid.and have_attributes(periods: [])
    end

    it "keeps the maximum limit of 1000 without interval" do
      query = ActionController::Parameters.new(start_date: "2027-01-10", limit: "1000")

      expect(described_class.from_query(query)).to be_valid
    end

    it "ends the range today without end_date" do
      query = ActionController::Parameters.new(start_date: "2028-12-01", interval: "week")

      expect(described_class.from_query(query).dates).to eq(Date.new(2028, 12, 1)..Date.new(2028, 12, 31))
    end

    it "gives no periods without interval" do
      expect(described_class.from_query(ActionController::Parameters.new(start_date: "2027-01-10")).periods).to be_nil
    end
  end

  it "tells every value of the query that isn't valid, the dates included" do
    query = ActionController::Parameters.new(from_id: "-1", limit: "0", start_date: "x", end_date: "y")

    expect(described_class.from_query(query).tap(&:validate).errors.attribute_names)
      .to eq(%i[from_id limit start_date end_date])
  end
end
