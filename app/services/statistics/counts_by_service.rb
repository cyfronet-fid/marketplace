# frozen_string_literal: true

module Statistics
  # The number of rows of a relation that joins the Offers of Project items,
  # such as Project items or Opinions, for each Service, Datasources included,
  # in one query. A row counts toward the Service of its own Offer, so a
  # bundled Project item counts toward its Offer's Service, not the Bundle's.
  # Offers of Deployable Services are left out: their ids can equal a
  # Service's. With dates, only the rows created from the first through the
  # last day, in UTC, count; either end may be open. With per, a
  # Statistics::Periods given instead of dates, the rows created on the days
  # of the periods count, by period.
  class CountsByService < ApplicationService
    def initialize(services, rows, created_in: nil, per: nil)
      super()
      @services = services
      @rows = rows
      @created_in = per&.dates || created_in
      @per = per
    end

    # { service id => rows }, 0 for a Service without any. With per,
    # { service id => [rows of each period] }, oldest first.
    def call
      service_ids = @services.map(&:id)
      rows = @rows.where(offers: { orderable_type: Service.polymorphic_name, orderable_id: service_ids })
      rows = rows.where(created_at:) if @created_in
      return by_period(service_ids, rows) if @per

      counts = rows.group("offers.orderable_id").count
      service_ids.index_with { |id| counts.fetch(id, 0) }
    end

    private

    def by_period(service_ids, rows)
      counts = rows.group("offers.orderable_id", @per.start_of("#{rows.quoted_table_name}.created_at")).count

      service_ids.index_with { |id| @per.map { |period| counts.fetch([id, period.begin], 0) } }
    end

    # From midnight UTC of the first day to midnight UTC after the last.
    def created_at
      (@created_in.begin&.to_time(:utc))...(@created_in.end&.next_day&.to_time(:utc))
    end
  end
end
