# frozen_string_literal: true

require "rails_helper"

RSpec.describe Statistics::ServiceStatistics do
  subject(:statistics) { described_class.call(services, matomo:) }

  let(:matomo) do
    Matomo::Configuration.new(
      "MP_MATOMO_ENABLED" => "true",
      "MP_MATOMO_URL" => "https://matomo.example.org/",
      "MP_MATOMO_SITE_ID" => "12",
      "MP_MATOMO_TOKEN_AUTH" => "secret"
    )
  end
  # Two Offers, two Orders, one open access Project item, which is no Order,
  # an Opinion, 1250 Views and 7 visits over two synced days.
  let(:service) do
    create(:service, pid: "21.T15999/abc", usage_counts_views: 1250).tap do |service|
      orders = create_list(:project_item, 2, offer: create(:offer, service:))
      create(:project_item, offer: create(:open_access_offer, service:))
      create(:service_opinion, project_item: orders.first)
      service.view_statistics.create!(date: Date.new(2026, 11, 8), views: 900, visits: 3)
      service.view_statistics.create!(date: Date.new(2026, 11, 9), views: 350, visits: 4)
    end
  end
  let(:services) { [service.reload] }

  it "gives the Service's figures" do
    expect(statistics.sole).to eq(
      pid: "21.T15999/abc", offers_count: 2, service_opinion_count: 1, project_items_count: 3,
      usage_counts_views: 1250, usage_counts_unique_views: 7, usage_counts_downloads: 2
    )
  end

  it "counts the visits of the Service only, not those of a Bundle with the same id" do
    create(:bundle, id: service.id).view_statistics.create!(date: Date.new(2026, 11, 9), views: 5, visits: 5)

    expect(statistics.sole).to include(usage_counts_unique_views: 7)
  end

  {
    "Matomo is off" => { "MP_MATOMO_ENABLED" => "false", "MP_MATOMO_TOKEN_AUTH" => "secret" },
    "MP_MATOMO_TOKEN_AUTH is not set" => {
      "MP_MATOMO_ENABLED" => "true",
      "MP_MATOMO_URL" => "https://matomo.example.org/",
      "MP_MATOMO_SITE_ID" => "12"
    }
  }.each do |reason, env|
    context "when #{reason}" do
      let(:matomo) { Matomo::Configuration.new(env) }

      it "gives no Views or unique views, as they aren't tracked" do
        expect(statistics.first).to include(
          usage_counts_views: nil, usage_counts_unique_views: nil, usage_counts_downloads: 2
        )
      end
    end
  end

  context "with dates" do
    subject(:statistics) { described_class.call(services, dates:, matomo:) }

    let(:dates) { Date.new(2027, 1, 10)..Date.new(2027, 1, 20) }
    # On the day before the range, its first and last days and the day after:
    # an Order, an open access Project item and an Opinion at each time, and
    # 10 Views and 1 visit on each day.
    let(:service) do
      create(:service, pid: "21.T15999/abc", usage_counts_views: 1250).tap do |service|
        offer = create(:offer, service:)
        open_access_offer = create(:open_access_offer, service:)
        last_seconds = [Time.utc(2027, 1, 9, 23, 59, 59), Time.utc(2027, 1, 20, 23, 59, 59)]
        first_seconds = [Time.utc(2027, 1, 10), Time.utc(2027, 1, 21)]
        (last_seconds + first_seconds).each do |time|
          create(:service_opinion, project_item: create(:project_item, offer:, created_at: time), created_at: time)
          create(:project_item, offer: open_access_offer, created_at: time)
          service.view_statistics.create!(date: time.to_date, views: 10, visits: 1)
        end
      end
    end

    it "counts what happened from the first through the last day, in UTC" do
      expect(statistics.sole).to eq(
        pid: "21.T15999/abc", offers_count: 2, service_opinion_count: 2, project_items_count: 4,
        usage_counts_views: 20, usage_counts_unique_views: 2, usage_counts_downloads: 2
      )
    end

    {
      "only a first day" => Date.new(2027, 1, 10)..,
      "only a last day" => ..Date.new(2027, 1, 20)
    }.each do |form, range|
      context "with #{form}" do
        let(:dates) { range }

        it "counts everything on the open side of it" do
          expect(statistics.sole).to include(
            service_opinion_count: 3, project_items_count: 6, usage_counts_views: 30,
            usage_counts_unique_views: 3, usage_counts_downloads: 3
          )
        end
      end
    end

    context "with an Opinion created on another day than its Project item" do
      let(:service) { create(:service) }

      before do
        offer = create(:offer, service:)
        create(:service_opinion, project_item: create(:project_item, offer:, created_at: Time.utc(2027, 1, 9)),
                                 created_at: Time.utc(2027, 1, 10))
        create(:service_opinion, project_item: create(:project_item, offer:, created_at: Time.utc(2027, 1, 20)),
                                 created_at: Time.utc(2027, 1, 21))
      end

      it "counts the Opinion by its own day" do
        expect(statistics.sole).to include(service_opinion_count: 1, project_items_count: 1)
      end
    end

    # Offers belong to a Service or a Deployable Service through one
    # polymorphic orderable_id, so the ids of the two can be equal.
    context "with a Deployable Service with the same id", variant: :marketplace do
      let(:service) { create(:service) }

      before do
        offer = create(:offer, deployable_service: create(:deployable_service, id: service.id))
        create(:service_opinion, project_item: create(:project_item, offer:, created_at: Time.utc(2027, 1, 15)),
                                 created_at: Time.utc(2027, 1, 15))
      end

      it "ignores its Project items, Orders and Opinions" do
        expect(statistics.sole).to include(service_opinion_count: 0, project_items_count: 0, usage_counts_downloads: 0)
      end
    end

    # The first tracked day is 2027-01-09, the first synced day of the Service.
    context "with a range that ends before the first tracked day" do
      let(:dates) { Date.new(2027, 1, 1)..Date.new(2027, 1, 8) }

      it "gives no Views or unique views, as they weren't tracked yet" do
        expect(statistics.sole).to include(
          usage_counts_views: nil, usage_counts_unique_views: nil, usage_counts_downloads: 0
        )
      end
    end

    context "with a range that ends on the first tracked day" do
      let(:dates) { Date.new(2027, 1, 1)..Date.new(2027, 1, 9) }

      it { expect(statistics.sole).to include(usage_counts_views: 10, usage_counts_unique_views: 1) }
    end

    context "with a range before the Service's first synced day but not the Node's" do
      let(:dates) { Date.new(2027, 1, 1)..Date.new(2027, 1, 8) }

      before { create(:provider).view_statistics.create!(date: Date.new(2027, 1, 8), views: 1, visits: 1) }

      it "gives no Views of the Service as 0" do
        expect(statistics.sole).to include(usage_counts_views: 0, usage_counts_unique_views: 0)
      end
    end

    context "when the Node has no synced Views yet" do
      let(:service) { create(:service) }

      it "gives no Views or unique views, as none were tracked" do
        expect(statistics.sole).to include(usage_counts_views: nil, usage_counts_unique_views: nil)
      end

      it "gives all-time ones as 0" do
        expect(described_class.call(services, matomo:).sole)
          .to include(usage_counts_views: 0, usage_counts_unique_views: 0)
      end
    end

    context "when Matomo is off" do
      let(:matomo) { Matomo::Configuration.new("MP_MATOMO_ENABLED" => "false") }

      it "gives no Views or unique views" do
        expect(statistics.sole).to include(usage_counts_views: nil, usage_counts_unique_views: nil)
      end
    end
  end

  context "with periods" do
    subject(:statistics) { described_class.call(services, dates:, periods:, matomo:) }

    around { |example| travel_to(Time.utc(2027, 3, 10, 12)) { example.run } }

    let(:dates) { Date.new(2027, 1, 15)..Date.new(2027, 3, 31) }
    let(:periods) { Statistics::Periods.of(dates, "month") }
    # On 2027-01-14, 01-15, 01-31, 02-01 and 03-10: an Order, an open access
    # Project item and an Opinion at the last second of the day, and 10 Views
    # and 1 visit.
    let(:service) do
      create(:service).tap do |service|
        offer = create(:offer, service:)
        open_access_offer = create(:open_access_offer, service:)
        [Date.new(2027, 1, 14), Date.new(2027, 1, 15), Date.new(2027, 1, 31), Date.new(2027, 2, 1),
         Date.new(2027, 3, 10)].each do |day|
          time = day.to_time(:utc).end_of_day
          create(:service_opinion, project_item: create(:project_item, offer:, created_at: time), created_at: time)
          create(:project_item, offer: open_access_offer, created_at: time)
          service.view_statistics.create!(date: day, views: 10, visits: 1)
        end
      end
    end

    it "gives the totals of the range" do
      expect(statistics.sole).to include(service_opinion_count: 4, project_items_count: 8, usage_counts_views: 40,
                                         usage_counts_unique_views: 4, usage_counts_downloads: 4)
    end

    it "gives a series by month from the start_date through today" do
      expect(statistics.sole[:series].map(&:values)).to eq(
        [[Date.new(2027, 1, 15), 2, 4, 20, 2, 2], [Date.new(2027, 2, 1), 1, 2, 10, 1, 1],
         [Date.new(2027, 3, 1), 1, 2, 10, 1, 1]]
      )
    end

    it "gives each period the figures in the order the API sends them" do
      expect(statistics.sole[:series].first.keys).to eq(
        %i[period_start service_opinion_count project_items_count usage_counts_views usage_counts_unique_views
           usage_counts_downloads]
      )
    end

    {
      "day" => [Date.new(2027, 1, 14)..Date.new(2027, 1, 16), [[2027, 1, 14, 1], [2027, 1, 15, 1], [2027, 1, 16, 0]]],
      "week" => [Date.new(2027, 1, 13)..Date.new(2027, 2, 2),
                 [[2027, 1, 13, 2], [2027, 1, 18, 0], [2027, 1, 25, 1], [2027, 2, 1, 1]]],
      "year" => [Date.new(2026, 6, 1)..Date.new(2027, 12, 31), [[2026, 6, 1, 0], [2027, 1, 1, 5]]]
    }.each do |interval, (range, expected)|
      context "with interval #{interval}" do
        let(:dates) { range }
        let(:periods) { Statistics::Periods.of(dates, interval) }

        it "gives every period, those without activity with zeros, the first starting on the start_date" do
          expect(statistics.sole[:series].pluck(:period_start, :usage_counts_downloads))
            .to eq(expected.map { |year, month, day, orders| [Date.new(year, month, day), orders] })
        end
      end
    end

    context "with weeks across the end of a year" do
      let(:dates) { Date.new(2026, 12, 30)..Date.new(2027, 1, 12) }
      let(:periods) { Statistics::Periods.of(dates, "week") }
      # Orders on the first and last days of the range, a Sunday between them
      # and the day after the range.
      let(:service) do
        create(:service).tap do |service|
          offer = create(:offer, service:)
          [Date.new(2026, 12, 30), Date.new(2027, 1, 3), Date.new(2027, 1, 12), Date.new(2027, 1, 13)].each do |day|
            create(:project_item, offer:, created_at: day.to_time(:utc))
          end
        end
      end

      it "cuts the first and last weeks to the range, and starts the others on Monday" do
        expect(statistics.sole[:series].pluck(:period_start, :usage_counts_downloads)).to eq(
          [[Date.new(2026, 12, 30), 2], [Date.new(2027, 1, 4), 0], [Date.new(2027, 1, 11), 1]]
        )
      end
    end

    context "with a range that ends after today" do
      let(:dates) { Date.new(2027, 3, 9)..Date.new(2027, 3, 31) }
      let(:periods) { Statistics::Periods.of(dates, "day") }

      it "leaves out the days after today" do
        expect(statistics.sole[:series].pluck(:period_start)).to eq([Date.new(2027, 3, 9), Date.new(2027, 3, 10)])
      end
    end

    context "with a range in the future" do
      let(:dates) { Date.new(2027, 3, 11).. }
      let(:periods) { Statistics::Periods.of(dates, "day") }

      it "gives an empty series" do
        expect(statistics.sole).to include(series: [], usage_counts_downloads: 0)
      end
    end

    # The first tracked day is 2027-01-14, the first synced day of the Service.
    context "with periods before the first tracked day" do
      let(:dates) { Date.new(2027, 1, 12)..Date.new(2027, 1, 15) }
      let(:periods) { Statistics::Periods.of(dates, "day") }

      it "gives no Views or unique views for them, and the other figures" do
        expect(statistics.sole[:series].pluck(:usage_counts_views, :usage_counts_unique_views,
                                              :usage_counts_downloads))
          .to eq([[nil, nil, 0], [nil, nil, 0], [10, 1, 1], [10, 1, 1]])
      end
    end

    context "with a period that contains the first tracked day" do
      let(:dates) { Date.new(2027, 1, 4)..Date.new(2027, 1, 17) }
      let(:periods) { Statistics::Periods.of(dates, "week") }

      it "gives its Views and unique views" do
        expect(statistics.sole[:series].pluck(:usage_counts_views, :usage_counts_unique_views))
          .to eq([[nil, nil], [20, 2]])
      end
    end

    context "with a range that ends before the first tracked day" do
      let(:dates) { Date.new(2027, 1, 1)..Date.new(2027, 1, 13) }
      let(:periods) { Statistics::Periods.of(dates, "week") }

      it "gives no Views or unique views in any period" do
        expect(statistics.sole[:series].pluck(:usage_counts_views, :usage_counts_unique_views))
          .to eq([[nil, nil]] * 3)
      end
    end

    context "when the Node has no synced Views yet" do
      let(:service) { create(:service) }

      it "gives no Views or unique views in any period" do
        expect(statistics.sole[:series].pluck(:usage_counts_views, :usage_counts_unique_views))
          .to all(eq([nil, nil]))
      end
    end

    context "when Matomo is off" do
      let(:matomo) { Matomo::Configuration.new("MP_MATOMO_ENABLED" => "false") }

      it "gives no Views or unique views in any period" do
        expect(statistics.sole[:series].pluck(:usage_counts_views, :usage_counts_unique_views))
          .to all(eq([nil, nil]))
      end
    end

    context "with a Deployable Service with the same id", variant: :marketplace do
      before do
        offer = create(:offer, deployable_service: create(:deployable_service, id: service.id))
        time = Time.utc(2027, 2, 15)
        create(:service_opinion, project_item: create(:project_item, offer:, created_at: time), created_at: time)
      end

      it "ignores its Project items, Orders and Opinions" do
        expect(statistics.sole[:series].second)
          .to include(service_opinion_count: 1, project_items_count: 2, usage_counts_downloads: 1)
      end
    end
  end

  context "with several Services" do
    # No Order and no synced day, then one of each, then two, in that order;
    # 2 visits on each synced day.
    let!(:services) do
      create_list(:service, 3).each_with_index.map do |service, n|
        create_list(:project_item, n, offer: create(:offer, service:))
        n.times { |day| service.view_statistics.create!(date: Date.new(2026, 11, 1) + day, views: 2, visits: 2) }
        service.reload
      end
    end
    # The SQL queries that building the statistics of the given Services runs.
    let(:query_count) do
      lambda do |services, dates, periods = nil|
        queries = []
        count_query = ->(*, payload) { queries << payload[:sql] unless payload[:name] == "SCHEMA" }
        ActiveSupport::Notifications.subscribed(count_query, "sql.active_record") do
          described_class.call(services, dates:, periods:, matomo:)
        end
        queries.size
      end
    end

    it "gives each Service its own figures, in the order given" do
      expect(statistics.pluck(:pid, :usage_counts_downloads, :usage_counts_unique_views))
        .to eq(services.map(&:pid).zip([0, 1, 2], [0, 2, 4]))
    end

    it "gives each Service its own figures with dates too" do
      expect(described_class.call(services, dates: Date.new(2026, 11, 2).., matomo:)
               .pluck(:pid, :project_items_count, :usage_counts_unique_views))
        .to eq(services.map(&:pid).zip([0, 1, 2], [0, 0, 2]))
    end

    [nil, Date.new(2026, 11, 1)..Date.new(2026, 11, 30)].each do |dates|
      it "runs as many queries for several Services as for one #{dates ? "with" : "without"} dates" do
        expect(query_count.call(services, dates)).to eq(query_count.call(services.first(1), dates))
      end
    end

    context "with periods" do
      around { |example| travel_to(Time.utc(2026, 12, 9)) { example.run } }

      let(:dates) { Date.new(2026, 11, 1)..Date.new(2026, 11, 2) }

      it "runs as many queries for several Services and periods as for one" do
        one_day = dates.begin..dates.begin

        expect(query_count.call(services, dates, Statistics::Periods.of(dates, "day")))
          .to eq(query_count.call(services.first(1), one_day, Statistics::Periods.of(one_day, "day")))
      end

      it "gives each Service its own series, with the same periods" do
        statistics = described_class.call(services, dates:, periods: Statistics::Periods.of(dates, "day"), matomo:)

        expect(statistics.map { |figures| figures[:series].pluck(:period_start, :usage_counts_views) })
          .to eq([[0, 0], [2, 0], [2, 2]].map { |views| dates.to_a.zip(views) })
      end
    end
  end
end
