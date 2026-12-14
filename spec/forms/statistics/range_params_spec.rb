# frozen_string_literal: true

require "rails_helper"

RSpec.describe Statistics::RangeParams, :backend do
  it "gives neither dates nor periods for a query without values or with blank ones" do
    queries = [{}, { start_date: "", end_date: "", interval: "" }]

    expect(queries.map { |query| described_class.from_query(ActionController::Parameters.new(query)) })
      .to all(be_valid.and(have_attributes(dates: nil, interval: nil, periods: nil)))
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

  it "leaves the range open on the side of a missing or blank date" do
    queries = [{ start_date: "2027-01-10" }, { start_date: "", end_date: "2027-01-20" }]

    expect(queries.map { |query| described_class.from_query(ActionController::Parameters.new(query)).dates })
      .to eq([Date.new(2027, 1, 10).., ..Date.new(2027, 1, 20)])
  end

  {
    { start_date: "2027-1-10" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "2027-02-30" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "2027-13-01" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "10.01.2027" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "20270110" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "10000-01-10" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "-0001-01-10" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: "2027-01-10T00:00:00Z" } => "'start_date' must be a date as YYYY-MM-DD",
    { start_date: ["2027-01-10"] } => "'start_date' must be a date as YYYY-MM-DD",
    { end_date: { "a" => "2027-01-10" } } => "'end_date' must be a date as YYYY-MM-DD",
    { end_date: "yesterday" } => "'end_date' must be a date as YYYY-MM-DD",
    { start_date: "2027-01-10", end_date: "2027-01-09" } => "'end_date' must not be before 'start_date'",
    { start_date: "2027-01-10", end_date: "2027-1-9" } => "'end_date' must be a date as YYYY-MM-DD"
  }.each do |query, message|
    it "refuses #{CGI.unescape(query.to_query)}" do
      range_params = described_class.from_query(ActionController::Parameters.new(query)).tap(&:validate)

      expect(range_params.errors.map(&:message)).to eq([message])
    end
  end

  it "tells both dates when neither is well-formed" do
    query = ActionController::Parameters.new(start_date: "x", end_date: "y")

    expect(described_class.from_query(query).tap(&:validate).errors.attribute_names).to eq(%i[start_date end_date])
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
      { interval: "day" } => "'interval' needs a 'start_date'",
      { end_date: "2027-01-20", interval: "day" } => "'interval' needs a 'start_date'",
      { start_date: "x", interval: "day" } => "'start_date' must be a date as YYYY-MM-DD",
      { start_date: "2027-01-01", interval: "day" } =>
        "'interval' must give at most 366 periods from 'start_date' to 'end_date' or today",
      { start_date: "2027-12-31", end_date: "2028-12-31", interval: "day" } =>
        "'interval' must give at most 366 periods from 'start_date' to 'end_date' or today",
      { start_date: "1662-12-31", interval: "year" } =>
        "'interval' must give at most 366 periods from 'start_date' to 'end_date' or today"
    }.each do |query, message|
      it "refuses #{CGI.unescape(query.to_query)}" do
        range_params = described_class.from_query(ActionController::Parameters.new(query)).tap(&:validate)

        expect(range_params.errors.map(&:message)).to eq([message])
      end
    end

    [
      { start_date: "2028-01-01", interval: "day" },
      { start_date: "2028-01-01", end_date: "2999-01-01", interval: "day" },
      { start_date: "1663-07-01", interval: "year" }
    ].each do |query|
      it "accepts #{CGI.unescape(query.to_query)}" do
        expect(described_class.from_query(ActionController::Parameters.new(query))).to be_valid
      end
    end

    it "ends the range today without end_date" do
      query = ActionController::Parameters.new(start_date: "2028-12-01", interval: "week")

      expect(described_class.from_query(query).dates).to eq(Date.new(2028, 12, 1)..Date.new(2028, 12, 31))
    end

    it "gives the periods from start_date, the first one cut to begin on it" do
      query = ActionController::Parameters.new(start_date: "2028-12-01", end_date: "2028-12-20", interval: "week")

      expect(described_class.from_query(query).periods.map { |period| [period.begin.day, period.end.day] })
        .to eq([[1, 3], [4, 10], [11, 17], [18, 20]])
    end

    it "leaves out the days after today" do
      query = ActionController::Parameters.new(start_date: "2028-12-30", end_date: "2029-01-05", interval: "day")

      expect(described_class.from_query(query).periods.to_a)
        .to eq([Date.new(2028, 12, 30)..Date.new(2028, 12, 30), Date.new(2028, 12, 31)..Date.new(2028, 12, 31)])
    end

    it "accepts a range entirely in the future, with no periods" do
      query = ActionController::Parameters.new(start_date: "2029-01-01", interval: "day")

      expect(described_class.from_query(query)).to be_valid.and have_attributes(periods: [])
    end

    it "keeps the day it read first, for a request that spans midnight" do
      query = ActionController::Parameters.new(start_date: "2028-12-01", interval: "day")
      range_params = described_class.from_query(query).tap(&:validate)
      travel 1.hour

      expect(range_params.periods.to_a.last).to eq(Date.new(2028, 12, 31)..Date.new(2028, 12, 31))
    end
  end

  it "gives no periods without interval" do
    expect(described_class.from_query(ActionController::Parameters.new(start_date: "2027-01-10")).periods).to be_nil
  end
end
