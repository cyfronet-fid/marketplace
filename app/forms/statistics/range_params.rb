# frozen_string_literal: true

module Statistics
  # The dates and interval of a Statistics API request, on either endpoint:
  # start_date=2027-01-01&end_date=2027-01-31&interval=month. All are
  # optional; the dates are inclusive. interval, which asks for a series,
  # needs a start_date and gives at most MAX_PERIODS periods
  # (Statistics::Periods). The validations check the values as the client
  # sent them, so only YYYY-MM-DD is a date: not "2027-1-5", which
  # ActiveModel would read as 5 January, nor "2027-02-30" or start_date[]=….
  class RangeParams
    include ActiveModel::Model
    include ActiveModel::Attributes

    PARAMETERS = %i[start_date end_date interval].freeze
    DATES = %i[start_date end_date].freeze
    MAX_PERIODS = 366
    DATE_FORMAT = /\A\d{4}-\d{2}-\d{2}\z/

    attribute :start_date, :date
    attribute :end_date, :date
    attribute :interval, :string

    validate :dates_well_formed
    validate :end_date_not_before_start_date
    validates :interval, inclusion: { in: Periods::INTERVALS }, allow_nil: true
    validate :interval_with_start_date
    validate :periods_not_too_many

    # A blank value counts as missing.
    def self.from_query(params)
      new(PARAMETERS.index_with { |name| params[name].presence }.compact)
    end

    # The range of days to count, with an open end for a missing date, or nil
    # without dates: all-time. With interval, end_date defaults to today.
    def dates
      start_date..(end_date || (today if interval)) if start_date || end_date
    end

    # The periods of the series, or nil without interval.
    def periods
      Periods.of(dates, interval, today:) if interval
    end

    private

    # Read once, so the checks, the totals and the series of a request that
    # spans midnight all end on the same day.
    def today
      @today ||= Periods.today
    end

    def dates_well_formed
      DATES.each { |name| errors.add(name, :invalid) unless well_formed?(name) }
    end

    # Missing, or YYYY-MM-DD naming a real day: one that reads back as sent.
    # ActiveModel reads more forms, some of which read back the same, such as
    # a year of five digits or a negative one.
    def well_formed?(name)
      sent = @attributes[name.to_s].value_before_type_cast
      sent.nil? || (sent.is_a?(String) && DATE_FORMAT.match?(sent) && public_send(name)&.iso8601 == sent)
    end

    def end_date_not_before_start_date
      return unless errors.empty? && start_date && end_date && end_date < start_date

      errors.add(:end_date, :before_start_date)
    end

    def interval_with_start_date
      return unless interval && @attributes["start_date"].value_before_type_cast.nil?

      errors.add(:interval, :without_start_date)
    end

    # Counts no further than one period past the maximum.
    def periods_not_too_many
      return unless errors.empty? && interval && periods.first(MAX_PERIODS + 1).size > MAX_PERIODS

      errors.add(:interval, :too_many_periods, count: MAX_PERIODS)
    end
  end
end
