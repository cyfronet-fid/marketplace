# frozen_string_literal: true

module Statistics
  # The Views and unique views of each Service, Datasources included: the sums
  # of its synced daily Views and visits (ViewStatistic), all-time or over a
  # range of dates, either end of which may be open. A visit with several
  # Views of the Service counts once, but tracking is cookieless, so one
  # person on two days counts twice: unique views are visits, not people.
  class ViewCounts < ApplicationService
    Count = Data.define(:views, :visits)
    NONE = Count.new(views: 0, visits: 0)

    def initialize(services, dates: nil)
      super()
      @services = services
      @dates = dates
    end

    # { service id => Count }, zeros for a Service without any, in one query;
    # nil for a range whose Views are unknown.
    def call
      return if @dates && !tracked_in_range?

      service_ids = @services.map(&:id)
      statistics = ViewStatistic.where(viewable_type: Service.polymorphic_name, viewable_id: service_ids)
      statistics = statistics.where(date: @dates) if @dates
      counts =
        statistics
        .group(:viewable_id)
        .pluck(:viewable_id, ViewStatistic.arel_table[:views].sum, ViewStatistic.arel_table[:visits].sum)
        .to_h { |id, views, visits| [id, Count.new(views:, visits:)] }

      service_ids.index_with { |id| counts.fetch(id, NONE) }
    end

    private

    # Whether the range ends on or after the first tracked day: the earliest
    # day for which the Node has synced Views of any record. Before it, and on
    # a Node with no synced Views yet, Views are unknown, not 0.
    def tracked_in_range?
      first_tracked_day = ViewStatistic.minimum(:date)
      first_tracked_day.present? && (@dates.end.nil? || @dates.end >= first_tracked_day)
    end
  end
end
