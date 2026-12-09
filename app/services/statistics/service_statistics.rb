# frozen_string_literal: true

module Statistics
  # The Service statistics the Statistics API sends, one hash per Service, in
  # the order given. Datasources are Services too. Each figure takes one
  # query for all the Services.
  #
  # Without dates the figures are all-time and match ESS: the stored
  # counters, and the Orders as usage_counts_downloads
  # (Statistics::OrderCounts). usage_counts_unique_views, which ESS doesn't
  # send, sums the synced visits (Statistics::ViewCounts).
  #
  # With dates, a range of days whose ends may be open, the figures count
  # what happened on those days: Project items and Orders by the Project
  # item's creation, Opinions by their own, both in UTC, and Views and visits
  # by the day they were synced for. offers_count stays the current number.
  #
  # Views and unique views are nil on a Node that doesn't sync them, where 0
  # would read as "nobody viewed it". With dates they are also nil for a
  # range that ends before the first tracked day (Statistics::ViewCounts).
  class ServiceStatistics < ApplicationService
    def initialize(services, dates: nil, matomo: Mp::Application.config.matomo)
      super()
      @services = services
      @dates = dates
      @matomo = matomo
    end

    def call
      views = ViewCounts.call(@services, dates: @dates) if @matomo.views_synced?
      figures = (@dates ? counted_figures(views) : stored_figures(views)).merge(
        usage_counts_unique_views: views&.transform_values(&:visits),
        usage_counts_downloads: OrderCounts.call(@services, created_in: @dates)
      )

      @services.map do |service|
        { pid: service.pid, offers_count: service.offers_count }
          .merge(figures.transform_values { |counts| counts&.fetch(service.id) })
      end
    end

    private

    # { figure => { service id => value } }, or { figure => nil } for a
    # figure that is nil for every Service; in the order the API sends them.
    def stored_figures(views)
      {
        service_opinion_count: stored(:service_opinion_count),
        project_items_count: stored(:project_items_count),
        usage_counts_views: (stored(:usage_counts_views) if views)
      }
    end

    def counted_figures(views)
      {
        service_opinion_count: CountsByService.call(@services, ServiceOpinion.joins(project_item: :offer),
                                                    created_in: @dates),
        project_items_count: CountsByService.call(@services, ProjectItem.joins(:offer), created_in: @dates),
        usage_counts_views: views&.transform_values(&:views)
      }
    end

    def stored(counter)
      @services.to_h { |service| [service.id, service.public_send(counter)] }
    end
  end
end
