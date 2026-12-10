# frozen_string_literal: true

module Statistics
  # The query of a Statistics API list request:
  # from_id=0&limit=100&pid[]=…&start_date=…&end_date=…&interval=…, its dates
  # and interval read by Statistics::RangeParams. With interval, a page holds
  # at most MAX_SERIES_LIMIT Services, as each has a series. The validations check the values as the client
  # sent them, so "5abc" or limit[]=1 is refused, not read as 5 or 0, and tell
  # every value that isn't valid, the dates included.
  class PageParams
    include ActiveModel::Model
    include ActiveModel::Attributes

    DEFAULT_LIMIT = 100
    MAX_LIMIT = 1000
    MAX_SERIES_LIMIT = 100
    MAX_PIDS = 100

    # Before the attributes, so that each of them gets the method.
    attribute_method_suffix "_before_type_cast", parameters: false

    attribute :from_id, :integer, default: 0
    attribute :limit, :integer, default: DEFAULT_LIMIT
    attribute :pids
    attribute :range, default: -> { RangeParams.new }

    validates :from_id, numericality: { only_integer: true, greater_than_or_equal_to: 0, message: :invalid }
    validates :limit, numericality: { only_integer: true, in: 1..MAX_LIMIT, message: :invalid, max: MAX_LIMIT },
                      unless: :series?
    validates :limit, numericality: { only_integer: true, in: 1..MAX_SERIES_LIMIT, message: :invalid,
                                      max: MAX_SERIES_LIMIT },
                      if: :series?
    validates :pids, length: { maximum: MAX_PIDS }, if: :pids_listed?
    validate :pids_listed
    validate :range_valid

    delegate :dates, :interval, :periods, to: :range

    # A blank from_id or limit takes its default; pid[] fills pids.
    def self.from_query(params)
      new(
        {
          from_id: params[:from_id].presence,
          limit: params[:limit].presence,
          pids: params[:pid],
          range: RangeParams.from_query(params)
        }.compact
      )
    end

    private

    # The value as the client sent it, which the numericality validator reads
    # when the model has it. ActiveRecord has it; ActiveModel::Attributes of
    # Rails 7.2 doesn't.
    def attribute_before_type_cast(name)
      @attributes[name].value_before_type_cast
    end

    # Only a valid interval asks for a series.
    def series?
      Periods::INTERVALS.include?(interval)
    end

    def pids_listed?
      pids.is_a?(Array) && pids.all?(String)
    end

    def pids_listed
      errors.add(:pids, :not_a_list) unless pids.nil? || pids_listed?
    end

    def range_valid
      range.errors.each { |error| errors.import(error) } if range.invalid?
    end
  end
end
