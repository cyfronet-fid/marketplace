# frozen_string_literal: true

module Statistics
  # The dates of a Statistics API request, on either endpoint:
  # start_date=2027-01-01&end_date=2027-01-31. Both are optional and
  # inclusive. The validations check the values as the client sent them, so
  # only YYYY-MM-DD is a date: not "2027-1-5", which ActiveModel would read as
  # 5 January, nor "2027-02-30" or start_date[]=….
  class RangeParams
    include ActiveModel::Model
    include ActiveModel::Attributes

    PARAMETERS = %i[start_date end_date].freeze

    attribute :start_date, :date
    attribute :end_date, :date

    validate :dates_well_formed
    validate :end_date_not_before_start_date

    # A blank date counts as missing.
    def self.from_query(params)
      new(PARAMETERS.index_with { |name| params[name].presence }.compact)
    end

    # The range of days to count, with an open end for a missing date, or nil
    # without dates: all-time.
    def dates
      start_date..end_date if start_date || end_date
    end

    private

    def dates_well_formed
      PARAMETERS.each { |name| errors.add(name, :invalid) unless well_formed?(name) }
    end

    # Missing, or a real day that reads back as sent: ActiveModel reads more
    # forms than YYYY-MM-DD, and none of them reads back the same.
    def well_formed?(name)
      sent = @attributes[name.to_s].value_before_type_cast
      sent.nil? || (sent.is_a?(String) && public_send(name)&.iso8601 == sent)
    end

    def end_date_not_before_start_date
      return unless errors.empty? && start_date && end_date && end_date < start_date

      errors.add(:end_date, :before_start_date)
    end
  end
end
