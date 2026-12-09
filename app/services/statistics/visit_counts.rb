# frozen_string_literal: true

module Statistics
  # The unique views of each Service, Datasources included: the sum of its
  # synced daily visits (ViewStatistic), all-time. A visit with several Views
  # of the Service counts once, but tracking is cookieless, so one person on
  # two days counts twice: these are visits, not people.
  class VisitCounts < ApplicationService
    def initialize(services)
      super()
      @services = services
    end

    # { service id => visits }, 0 for a Service without any, in one query.
    def call
      service_ids = @services.map(&:id)
      counts =
        ViewStatistic
        .where(viewable_type: Service.polymorphic_name, viewable_id: service_ids)
        .group(:viewable_id)
        .sum(:visits)

      service_ids.index_with { |id| counts.fetch(id, 0) }
    end
  end
end
