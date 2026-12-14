# frozen_string_literal: true

require "swagger_helper"
require "rails_helper"

RSpec.describe Api::V1::Statistics::ServicesController, swagger_doc: "v1/statistics_swagger.json" do
  before { allow(Mp::Application.config).to receive(:matomo).and_return(matomo) }

  # A Node that syncs Views.
  let(:matomo) do
    Matomo::Configuration.new(
      "MP_MATOMO_ENABLED" => "true",
      "MP_MATOMO_URL" => "https://matomo.example.org/",
      "MP_MATOMO_SITE_ID" => "12",
      "MP_MATOMO_TOKEN_AUTH" => "secret"
    )
  end
  # Any user: the Statistics API needs no role.
  let(:"X-User-Token") { create(:user).authentication_token }

  # The Service 21.T15999/history. From the day before a range of 2027-01-10
  # to 2027-01-20 through the day after: an Order, 5 Views and 2 visits on
  # each of those days.
  shared_context "with a Service with a history" do
    before do
      offer = create(:offer, service: create(:service, pid: "21.T15999/history"))
      [Date.new(2027, 1, 9), Date.new(2027, 1, 10), Date.new(2027, 1, 20), Date.new(2027, 1, 21)].each do |day|
        create(:project_item, offer:, created_at: day.to_time(:utc))
        offer.service.view_statistics.create!(date: day, views: 5, visits: 2)
      end
    end
  end

  date_format = { type: :string, format: :date, example: "2027-01-31" }
  start_date_description = "Count from this day on, in UTC, YYYY-MM-DD. Without it, from the beginning."
  end_date_description = "Count through this day, in UTC, YYYY-MM-DD; not before start_date. Without it, up to now."
  interval_format = { type: :string, enum: %w[day week month year] }
  interval_description =
    "Also give each Service a series of the figures, but offers_count, by calendar day, week from Monday, month " \
    "or year. Needs start_date; the first period starts on it, and the last ends on end_date or today, whichever " \
    "is earlier. At most 366 periods."

  path "/api/v1/statistics/services" do
    get "lists the statistics of Services, a page at a time" do
      tags "Service statistics"
      produces "application/json"
      security [authentication_token: []]
      parameter name: :from_id,
                in: :query,
                type: :integer,
                required: false,
                description: "List the Services with an id greater than from_id, 0 by default: next_from_id of the " \
                             "previous page"
      parameter name: :limit,
                in: :query,
                type: :integer,
                required: false,
                description: "Services on a page, 100 by default and 1000 at most, or 100 at most with interval"
      parameter name: "pid[]",
                getter: :pids,
                in: :query,
                required: false,
                schema: {
                  type: :array,
                  items: {
                    type: :string
                  },
                  maxItems: 100
                },
                description: "Only the Services with these PIDs, 100 at most. A PID that the Node doesn't publish " \
                             "(no published or errored Service has it) is left out of the page, with no error."
      parameter name: :start_date, in: :query, required: false, schema: date_format, description: start_date_description
      parameter name: :end_date, in: :query, required: false, schema: date_format, description: end_date_description
      parameter name: :interval, in: :query, required: false, schema: interval_format,
                description: interval_description

      response 200, "a page of statistics found" do
        schema "$ref" => "statistics/service_statistics_index.json"

        # 3 visits of the Service on one synced day, none of the others.
        let!(:visible) do
          [create(:service), create(:datasource), create(:service, status: :errored)].tap do |services|
            services.first.view_statistics.create!(date: Date.new(2026, 11, 9), views: 5, visits: 3)
          end
        end

        let(:expected) do
          visible.zip([3, 0, 0]).map do |service, unique_views|
            a_hash_including("pid" => service.pid, "usage_counts_unique_views" => unique_views)
          end
        end

        before { create(:service, status: :draft) }

        run_test! do |response|
          expect(response.parsed_body).to match("statistics" => expected, "next_from_id" => nil)
        end
      end

      context "with three Services" do
        let!(:services) { create_list(:service, 3) }
        let(:from_id) { services.first.id }

        response 200, "a page with a next page", document: false do
          schema "$ref" => "statistics/service_statistics_index.json"

          let(:limit) { 1 }

          run_test! do |response|
            expect(response.parsed_body).to match(
              "statistics" => [a_hash_including("pid" => services.second.pid)],
              "next_from_id" => services.second.id
            )
          end
        end

        response 200, "a full last page", document: false do
          schema "$ref" => "statistics/service_statistics_index.json"

          let(:limit) { 2 }

          run_test! do |response|
            expect(response.parsed_body).to match(
              "statistics" => services.drop(1).map { |service| a_hash_including("pid" => service.pid) },
              "next_from_id" => nil
            )
          end
        end
      end

      context "with more Services than the default limit" do
        let!(:services) { create_list(:service, 101) }

        response 200, "a page of 100 by default", document: false do
          schema "$ref" => "statistics/service_statistics_index.json"

          run_test! do |response|
            statistics, next_from_id = response.parsed_body.values_at("statistics", "next_from_id")

            expect([statistics.size, next_from_id]).to eq([100, services[99].id])
          end
        end
      end

      response 200, "statistics of the Services with the given PIDs found", document: false do
        schema "$ref" => "statistics/service_statistics_index.json"

        let!(:wanted) { create_list(:service, 2) }
        # Besides the wanted PIDs, an unknown one and a draft Service's.
        let(:pids) { [wanted.first.pid, "21.T15999/unknown", create(:service, status: :draft).pid, wanted.last.pid] }

        # A published Service not asked for.
        before { create(:service) }

        run_test! do |response|
          expect(response.parsed_body).to match(
            "statistics" => wanted.map { |service| a_hash_including("pid" => service.pid) },
            "next_from_id" => nil
          )
        end
      end

      response 400, "more than 100 PIDs", document: false do
        schema "$ref" => "error.json"

        let(:pids) { Array.new(101) { |n| "21.T15999/#{n}" } }

        run_test! { |response| expect(response.parsed_body).to eq("error" => "'pid' must hold at most 100 PIDs") }
      end

      response 200, "a page without Views or unique views when Matomo is off", document: false do
        schema "$ref" => "statistics/service_statistics_index.json"

        let(:matomo) { Matomo::Configuration.new("MP_MATOMO_ENABLED" => "false") }

        before do
          create(:service, usage_counts_views: 1250)
            .view_statistics.create!(date: Date.new(2026, 11, 9), views: 1250, visits: 7)
        end

        run_test! do |response|
          expect(response.parsed_body["statistics"].sole)
            .to include("usage_counts_views" => nil, "usage_counts_unique_views" => nil)
        end
      end

      response 200, "a page of the maximum limit", document: false do
        schema "$ref" => "statistics/service_statistics_index.json"

        let(:limit) { 1000 }

        run_test!
      end

      response 200, "a page of statistics for a date range found", document: false do
        schema "$ref" => "statistics/service_statistics_index.json"

        let(:start_date) { "2027-01-10" }
        let(:end_date) { "2027-01-20" }

        include_context "with a Service with a history"

        run_test! do |response|
          expect(response.parsed_body["statistics"].sole).to include(
            "project_items_count" => 2, "usage_counts_views" => 10, "usage_counts_unique_views" => 4,
            "usage_counts_downloads" => 2
          )
        end
      end

      # Up to today, 2027-01-20, as end_date defaults to it.
      context "with interval" do
        around { |example| travel_to(Time.utc(2027, 1, 20, 12)) { example.run } }

        let(:start_date) { "2027-01-10" }
        let(:interval) { "week" }

        include_context "with a Service with a history"

        response 200, "a page of statistics with a series by interval found", document: false do
          schema "$ref" => "statistics/service_statistics_index.json"

          # Besides 21.T15999/history, a Service without activity and an unknown PID.
          let(:pids) { ["21.T15999/history", create(:service, pid: "21.T15999/quiet").pid, "21.T15999/unknown"] }

          # The same periods for both, from 2027-01-10, a Sunday.
          run_test! do |response|
            series = response.parsed_body["statistics"].to_h { |entry| [entry["pid"], entry["series"]] }

            expect(series.transform_values { |entries| entries.pluck("period_start", "usage_counts_downloads") }).to eq(
              "21.T15999/history" => [["2027-01-10", 1], ["2027-01-11", 0], ["2027-01-18", 1]],
              "21.T15999/quiet" => [["2027-01-10", 0], ["2027-01-11", 0], ["2027-01-18", 0]]
            )
          end
        end

        response 200, "a page of 100 with interval", document: false do
          schema "$ref" => "statistics/service_statistics_index.json"

          let(:limit) { 100 }

          run_test!
        end

        response 400, "a limit above 100 with interval", document: false do
          schema "$ref" => "error.json"

          let(:limit) { 101 }

          run_test! do |response|
            expect(response.parsed_body).to eq("error" => "'limit' must be an integer from 1 to 100")
          end
        end
      end

      response 200, "a page of statistics without a series without interval", document: false do
        schema "$ref" => "statistics/service_statistics_index.json"

        let(:start_date) { "2027-01-10" }

        include_context "with a Service with a history"

        run_test! { |response| expect(response.parsed_body["statistics"].sole).not_to have_key("series") }
      end

      response 400, "from_id, limit, pid[], start_date, end_date or interval not valid" do
        schema "$ref" => "error.json"

        let(:limit) { 1001 }

        run_test! do |response|
          expect(response.parsed_body).to eq("error" => "'limit' must be an integer from 1 to 1000")
        end
      end

      response 400, "an end_date before the start_date", document: false do
        schema "$ref" => "error.json"

        let(:start_date) { "2027-01-10" }
        let(:end_date) { "2027-01-09" }

        run_test! do |response|
          expect(response.parsed_body).to eq("error" => "'end_date' must not be before 'start_date'")
        end
      end

      response 200, "a page without Views for a range before the first tracked day", document: false do
        schema "$ref" => "statistics/service_statistics_index.json"

        let(:end_date) { "2027-01-08" }

        include_context "with a Service with a history"

        run_test! do |response|
          expect(response.parsed_body["statistics"].sole).to include(
            "usage_counts_views" => nil, "usage_counts_unique_views" => nil, "usage_counts_downloads" => 0
          )
        end
      end

      response 400, "a limit and a start_date not valid", document: false do
        schema "$ref" => "error.json"

        let(:limit) { 0 }
        let(:start_date) { "2027-02-30" }

        run_test! do |response|
          expect(response.parsed_body).to eq(
            "error" => "'limit' must be an integer from 1 to 1000; 'start_date' must be a date as YYYY-MM-DD"
          )
        end
      end

      response 400, "limit of 0", document: false do
        schema "$ref" => "error.json"

        let(:limit) { 0 }

        run_test! do |response|
          expect(response.parsed_body).to eq("error" => "'limit' must be an integer from 1 to 1000")
        end
      end

      response 400, "negative from_id", document: false do
        schema "$ref" => "error.json"

        let(:from_id) { -1 }

        run_test! do |response|
          expect(response.parsed_body).to eq("error" => "'from_id' must be a non-negative integer")
        end
      end

      response 401, "user not recognized" do
        schema "$ref" => "error.json"

        let(:"X-User-Token") { "unknown" }

        run_test! do |response|
          expect(response.parsed_body).to eq("error" => "You need to sign in or sign up before continuing.")
        end
      end
    end
  end

  # rswag sends pid only as the list it documents.
  { "a single PID" => "21.T15999/abc", "a hash" => { "a" => "21.T15999/abc" } }.each do |form, pid|
    it "refuses pid given as #{form}, not as pid[]" do
      token = create(:user).authentication_token
      get "/api/v1/statistics/services", params: { pid: }, headers: { "X-User-Token" => token }

      expect(response.parsed_body).to eq("error" => "'pid' must be a list of PIDs: pid[]=…&pid[]=…")
    end
  end

  # rswag sends from_id and limit only as the integers it documents.
  {
    { from_id: "abc" } => "'from_id' must be a non-negative integer",
    { from_id: ["1"] } => "'from_id' must be a non-negative integer",
    { limit: "5abc" } => "'limit' must be an integer from 1 to 1000",
    { limit: ["1"] } => "'limit' must be an integer from 1 to 1000",
    { from_id: "-1", limit: "0" } =>
      "'from_id' must be a non-negative integer; 'limit' must be an integer from 1 to 1000"
  }.each do |query, error|
    it "refuses #{CGI.unescape(query.to_query)} with a 400" do
      token = create(:user).authentication_token
      get "/api/v1/statistics/services", params: query, headers: { "X-User-Token" => token }

      expect(response).to have_http_status(:bad_request).and have_attributes(parsed_body: { "error" => error })
    end
  end

  # rswag sends start_date and end_date only as the strings it documents.
  {
    "/api/v1/statistics/services" => ->(response) { response.parsed_body["statistics"].sole },
    "/api/v1/statistics/services/21.T15999/history" => ->(response) { response.parsed_body }
  }.each do |url, figures|
    context "with GET #{url}" do
      let(:headers) { { "X-User-Token" => create(:user).authentication_token } }

      include_context "with a Service with a history"

      {
        { start_date: "2027-1-10" } => "'start_date' must be a date as YYYY-MM-DD",
        { start_date: ["2027-01-10"] } => "'start_date' must be a date as YYYY-MM-DD",
        { end_date: { "a" => "2027-01-10" } } => "'end_date' must be a date as YYYY-MM-DD",
        { start_date: "x", end_date: "y" } =>
          "'start_date' must be a date as YYYY-MM-DD; 'end_date' must be a date as YYYY-MM-DD"
      }.each do |query, error|
        it "refuses #{CGI.unescape(query.to_query)} with a 400" do
          get(url, params: query, headers:)

          expect(response).to have_http_status(:bad_request).and have_attributes(parsed_body: { "error" => error })
        end
      end

      it "counts a range of one day" do
        get(url, params: { start_date: "2027-01-10", end_date: "2027-01-10" }, headers:)

        expect(figures.call(response)).to include("project_items_count" => 1, "usage_counts_views" => 5)
      end

      it "takes blank dates as missing" do
        get(url, params: { start_date: "", end_date: "" }, headers:)

        expect(figures.call(response)).to include("project_items_count" => 4, "usage_counts_unique_views" => 8)
      end

      context "with interval" do
        around { |example| travel_to(Time.utc(2028, 12, 31, 12)) { example.run } }

        # By week from 2027-01-10, a Sunday, through 2027-01-20, a Wednesday.
        let(:weekly_statistics) do
          {
            "pid" => "21.T15999/history", "offers_count" => 1, "service_opinion_count" => 0,
            "project_items_count" => 2, "usage_counts_views" => 10, "usage_counts_unique_views" => 4,
            "usage_counts_downloads" => 2,
            "series" => [
              { "period_start" => "2027-01-10", "service_opinion_count" => 0, "project_items_count" => 1,
                "usage_counts_views" => 5, "usage_counts_unique_views" => 2, "usage_counts_downloads" => 1 },
              { "period_start" => "2027-01-11", "service_opinion_count" => 0, "project_items_count" => 0,
                "usage_counts_views" => 0, "usage_counts_unique_views" => 0, "usage_counts_downloads" => 0 },
              { "period_start" => "2027-01-18", "service_opinion_count" => 0, "project_items_count" => 1,
                "usage_counts_views" => 5, "usage_counts_unique_views" => 2, "usage_counts_downloads" => 1 }
            ]
          }
        end

        {
          { start_date: "2027-01-10", interval: "hour" } => "'interval' must be day, week, month or year",
          { start_date: "2027-01-10", interval: ["day"] } => "'interval' must be day, week, month or year",
          { end_date: "2027-01-20", interval: "day" } => "'interval' needs a 'start_date'",
          { start_date: "2027-12-31", interval: "day" } =>
            "'interval' must give at most 366 periods from 'start_date' to 'end_date' or today"
        }.each do |query, error|
          it "refuses #{CGI.unescape(query.to_query)} with a 400" do
            get(url, params: query, headers:)

            expect(response).to have_http_status(:bad_request).and have_attributes(parsed_body: { "error" => error })
          end
        end

        it "accepts 366 periods, not counting the days after today" do
          get(url, params: { start_date: "2028-01-01", end_date: "2029-12-31", interval: "day" }, headers:)

          expect(figures.call(response)["series"].size).to eq(366)
        end

        it "takes a blank interval as missing" do
          get(url, params: { start_date: "2027-01-10", interval: "" }, headers:)

          expect(figures.call(response)).not_to have_key("series")
        end

        it "gives the totals and a series by week, the same on both endpoints" do
          get(url, params: { start_date: "2027-01-10", end_date: "2027-01-20", interval: "week" }, headers:)

          expect(figures.call(response)).to eq(weekly_statistics)
        end

        it "gives no Views or unique views in the periods before the first tracked day" do
          get(url, params: { start_date: "2027-01-07", end_date: "2027-01-09", interval: "day" }, headers:)

          expect(figures.call(response)["series"].pluck("usage_counts_views", "usage_counts_unique_views"))
            .to eq([[nil, nil], [nil, nil], [5, 2]])
        end

        it "gives an empty series for a range in the future" do
          get(url, params: { start_date: "2029-01-01", interval: "month" }, headers:)

          expect(figures.call(response)["series"]).to eq([])
        end
      end

      context "with interval when Matomo is off" do
        around { |example| travel_to(Time.utc(2028, 12, 31, 12)) { example.run } }

        let(:matomo) { Matomo::Configuration.new("MP_MATOMO_ENABLED" => "false") }

        it "gives no Views or unique views in any period" do
          get(url, params: { start_date: "2027-01-10", end_date: "2027-01-20", interval: "week" }, headers:)

          expect(figures.call(response)["series"].pluck("usage_counts_views", "usage_counts_unique_views"))
            .to eq([[nil, nil]] * 3)
        end
      end

      it "gives zeros for a range in the future" do
        get(url, params: { start_date: "2999-01-01" }, headers:)

        expect(figures.call(response)).to include(
          "project_items_count" => 0, "usage_counts_views" => 0, "usage_counts_unique_views" => 0
        )
      end
    end
  end

  # Without Accept: application/json too, which rswag always sends.
  it "refuses a request without a token with a 401, not a redirect to the sign-in page" do
    get "/api/v1/statistics/services"

    expect(response).to have_http_status(:unauthorized)
      .and have_attributes(parsed_body: { "error" => "You need to sign in or sign up before continuing." })
  end

  path "/api/v1/statistics/services/{pid}" do
    parameter name: :pid, in: :path, type: :string, description: "PID of the Service, which may contain one /"

    get "retrieves the statistics of a Service" do
      tags "Service statistics"
      produces "application/json"
      security [authentication_token: []]
      parameter name: :start_date, in: :query, required: false, schema: date_format, description: start_date_description
      parameter name: :end_date, in: :query, required: false, schema: date_format, description: end_date_description
      parameter name: :interval, in: :query, required: false, schema: interval_format,
                description: interval_description

      response 200, "statistics found" do
        schema "$ref" => "statistics/service_statistics_read.json"

        # Two Offers, two Orders, one open access Project item, which is no
        # Order, an Opinion, 1250 Views and 7 visits over two synced days.
        let(:pid) do
          create(:service, pid: "21.T15999/abc", usage_counts_views: 1250).tap do |service|
            orders = create_list(:project_item, 2, offer: create(:offer, service:))
            create(:project_item, offer: create(:open_access_offer, service:))
            create(:service_opinion, project_item: orders.first)
            service.view_statistics.create!(date: Date.new(2026, 11, 8), views: 900, visits: 3)
            service.view_statistics.create!(date: Date.new(2026, 11, 9), views: 350, visits: 4)
          end.pid
        end

        run_test! do |response|
          expect(response.parsed_body).to eq(
            "pid" => "21.T15999/abc", "offers_count" => 2, "service_opinion_count" => 1,
            "project_items_count" => 3, "usage_counts_views" => 1250, "usage_counts_unique_views" => 7,
            "usage_counts_downloads" => 2
          )
        end
      end

      response 200, "statistics for a date range found", document: false do
        schema "$ref" => "statistics/service_statistics_read.json"

        include_context "with a Service with a history"

        let(:pid) { "21.T15999/history" }
        let(:start_date) { "2027-01-10" }
        let(:end_date) { "2027-01-20" }

        run_test! do |response|
          expect(response.parsed_body).to eq(
            "pid" => "21.T15999/history", "offers_count" => 1, "service_opinion_count" => 0, "project_items_count" => 2,
            "usage_counts_views" => 10, "usage_counts_unique_views" => 4, "usage_counts_downloads" => 2
          )
        end
      end

      response 200, "statistics without Views for a range before the first tracked day", document: false do
        schema "$ref" => "statistics/service_statistics_read.json"

        include_context "with a Service with a history"

        let(:pid) { "21.T15999/history" }
        let(:end_date) { "2027-01-08" }

        run_test! do |response|
          expect(response.parsed_body).to include(
            "usage_counts_views" => nil, "usage_counts_unique_views" => nil, "usage_counts_downloads" => 0
          )
        end
      end

      # Up to today, 2027-01-20, as end_date defaults to it.
      response 200, "statistics with a series by interval found", document: false do
        schema "$ref" => "statistics/service_statistics_read.json"

        around { |example| travel_to(Time.utc(2027, 1, 20, 12)) { example.run } }

        include_context "with a Service with a history"

        let(:pid) { "21.T15999/history" }
        let(:start_date) { "2027-01-10" }
        let(:interval) { "week" }

        run_test! do |response|
          expect(response.parsed_body["series"].pluck("period_start", "usage_counts_views"))
            .to eq([["2027-01-10", 5], ["2027-01-11", 0], ["2027-01-18", 5]])
        end
      end

      response 400, "start_date, end_date or interval not valid" do
        schema "$ref" => "error.json"

        include_context "with a Service with a history"

        let(:pid) { "21.T15999/history" }
        let(:start_date) { "2027-02-30" }

        run_test! do |response|
          expect(response.parsed_body).to eq("error" => "'start_date' must be a date as YYYY-MM-DD")
        end
      end

      response 200, "statistics of a Datasource found", document: false do
        schema "$ref" => "statistics/service_statistics_read.json"

        let(:pid) { create(:datasource, pid: "21.T15999/data").pid }

        run_test! { |response| expect(response.parsed_body["pid"]).to eq("21.T15999/data") }
      end

      {
        "Matomo is off" => { "MP_MATOMO_ENABLED" => "false", "MP_MATOMO_TOKEN_AUTH" => "secret" },
        "MP_MATOMO_TOKEN_AUTH is not set" => {
          "MP_MATOMO_ENABLED" => "true",
          "MP_MATOMO_URL" => "https://matomo.example.org/",
          "MP_MATOMO_SITE_ID" => "12"
        }
      }.each do |reason, env|
        response 200, "statistics found without Views or unique views when #{reason}", document: false do
          schema "$ref" => "statistics/service_statistics_read.json"

          let(:matomo) { Matomo::Configuration.new(env) }
          let(:pid) do
            create(:service, usage_counts_views: 1250).tap do |service|
              service.view_statistics.create!(date: Date.new(2026, 11, 9), views: 1250, visits: 7)
            end.pid
          end

          run_test! do |response|
            expect(response.parsed_body).to include("usage_counts_views" => nil, "usage_counts_unique_views" => nil)
          end
        end
      end

      response 404, "the Node publishes no Service with the PID" do
        schema "$ref" => "error.json"

        let(:pid) { "21.T15999/unknown" }

        run_test! { |response| expect(response.parsed_body).to eq("error" => "Service not found") }
      end

      %i[draft suspended deleted].each do |status|
        response 404, "a #{status} Service not found", document: false do
          schema "$ref" => "error.json"

          let(:pid) { create(:service, status:).pid }

          run_test! { |response| expect(response.parsed_body).to eq("error" => "Service not found") }
        end
      end

      response 401, "user not recognized" do
        schema "$ref" => "error.json"

        let(:"X-User-Token") { "unknown" }
        let(:pid) { "21.T15999/abc" }

        run_test! do |response|
          expect(response.parsed_body).to eq("error" => "You need to sign in or sign up before continuing.")
        end
      end
    end
  end
end
