# frozen_string_literal: true

module Statistics
  # The Views and unique views of each Service, Datasources included: the sums
  # of its synced daily Views and visits (ViewStatistic), all-time, over a
  # range of dates, either end of which may be open, or by period. A visit
  # with several Views of the Service counts once, but tracking is cookieless,
  # so one person on two days counts twice: unique views are visits, not
  # people.
  #
  # Views are unknown, not 0, before the first tracked day: the earliest day
  # for which the Node has synced Views of any record. So are all dated ones
  # on a Node with no synced Views yet.
  class ViewCounts < ApplicationService
    Count = Data.define(:views, :visits)
    NONE = Count.new(views: 0, visits: 0)

    # With per, a Statistics::Periods given instead of dates, those of each
    # period.
    def initialize(services, dates: nil, per: nil)
      super()
      @services = services
      @dates = per&.dates || dates
      @per = per
    end

    # { service id => Count }, zeros for a Service without any, in one query;
    # nil for a range whose Views are unknown. With per, { service id =>
    # [Count, or nil for a period that ends before the first tracked day] };
    # nil on a Node with no synced Views yet.
    def call
      return if @dates && !tracked_in_range?

      service_ids = @services.map(&:id)
      statistics = ViewStatistic.where(viewable_type: Service.polymorphic_name, viewable_id: service_ids)
      statistics = statistics.where(date: @dates) if @dates
      return by_period(service_ids, statistics) if @per

      counts = sums(statistics, :viewable_id).to_h { |id, views, visits| [id, Count.new(views:, visits:)] }
      service_ids.index_with { |id| counts.fetch(id, NONE) }
    end

    private

    def by_period(service_ids, statistics)
      counts =
        sums(statistics, :viewable_id, @per.start_of(ViewStatistic.arel_table[:date]))
        .to_h { |id, start, views, visits| [[id, start], Count.new(views:, visits:)] }

      service_ids.index_with do |id|
        @per.map { |period| counts.fetch([id, period.begin], NONE) unless period.end < first_tracked_day }
      end
    end

    def sums(statistics, *groups)
      statistics.group(*groups)
                .pluck(*groups, ViewStatistic.arel_table[:views].sum, ViewStatistic.arel_table[:visits].sum)
    end

    # Whether the range ends on or after the first tracked day.
    def tracked_in_range?
      first_tracked_day.present? && (@dates.end.nil? || @dates.end >= first_tracked_day)
    end

    def first_tracked_day
      return @first_tracked_day if defined?(@first_tracked_day)

      @first_tracked_day = ViewStatistic.minimum(:date)
    end
  end
end
