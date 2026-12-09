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
      lambda do |services|
        queries = []
        count_query = ->(*, payload) { queries << payload[:sql] unless payload[:name] == "SCHEMA" }
        ActiveSupport::Notifications.subscribed(count_query, "sql.active_record") do
          described_class.call(services, matomo:)
        end
        queries.size
      end
    end

    it "gives each Service its own figures, in the order given" do
      expect(statistics.pluck(:pid, :usage_counts_downloads, :usage_counts_unique_views))
        .to eq(services.map(&:pid).zip([0, 1, 2], [0, 2, 4]))
    end

    it "runs as many queries for several Services as for one" do
      expect(query_count.call(services)).to eq(query_count.call(services.first(1)))
    end
  end
end
