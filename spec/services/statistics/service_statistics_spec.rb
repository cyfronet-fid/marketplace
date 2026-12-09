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
      lambda do |services, dates|
        queries = []
        count_query = ->(*, payload) { queries << payload[:sql] unless payload[:name] == "SCHEMA" }
        ActiveSupport::Notifications.subscribed(count_query, "sql.active_record") do
          described_class.call(services, dates:, matomo:)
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
  end
end
