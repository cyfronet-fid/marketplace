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
  # With periods, a Statistics::Periods, each Service also gets a series: one
  # entry per period, oldest first, with the figures counted as with dates,
  # but offers_count. The figures of the series take one more query each.
  #
  # Views and unique views are nil on a Node that doesn't sync them, where 0
  # would read as "nobody viewed it". With dates they are also nil for a
  # range, or a period, that ends before the first tracked day
  # (Statistics::ViewCounts).
  class ServiceStatistics < ApplicationService
    def initialize(services, dates: nil, periods: nil, matomo: Mp::Application.config.matomo)
      super()
      @services = services
      @dates = dates
      @periods = periods
      @matomo = matomo
    end

    def call
      figures = totals
      figures_by_period = series_figures if @periods

      @services.map do |service|
        statistics = { pid: service.pid, offers_count: service.offers_count }
                     .merge(figures.transform_values { |counts| counts&.fetch(service.id) })
        figures_by_period ? statistics.merge(series: series_of(service, figures_by_period)) : statistics
      end
    end

    private

    # { figure => { service id => value } }, or { figure => nil } for a
    # figure that is nil for every Service; in the order the API sends them.
    def totals
      views = ViewCounts.call(@services, dates: @dates) if @matomo.views_synced?

      (@dates ? counted_figures(views) : stored_figures(views)).merge(
        usage_counts_unique_views: views&.transform_values(&:visits),
        usage_counts_downloads: OrderCounts.call(@services, created_in: @dates)
      )
    end

    # { figure => { service id => [value of each period] } }, or
    # { figure => nil }.
    def series_figures
      views = ViewCounts.call(@services, per: @periods) if @matomo.views_synced?

      {
        service_opinion_count: CountsByService.call(@services, ServiceOpinion.joins(project_item: :offer),
                                                    per: @periods),
        project_items_count: CountsByService.call(@services, ProjectItem.joins(:offer), per: @periods),
        usage_counts_views: views&.transform_values { |counts| counts.map { |count| count&.views } },
        usage_counts_unique_views: views&.transform_values { |counts| counts.map { |count| count&.visits } },
        usage_counts_downloads: OrderCounts.call(@services, per: @periods)
      }
    end

    def series_of(service, figures_by_period)
      @periods.each_with_index.map do |period, index|
        { period_start: period.begin }
          .merge(figures_by_period.transform_values { |counts| counts&.fetch(service.id)&.[](index) })
      end
    end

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
