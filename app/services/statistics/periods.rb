# frozen_string_literal: true

module Statistics
  # The periods of a Statistics API series, oldest first, each a range of
  # days: calendar days, weeks from Monday, months or years, from the first
  # day through the last. The first period is cut to begin on the first day,
  # the last to end on the last one. Days after today, in UTC, are left out,
  # so a range entirely in the future has no periods.
  class Periods
    include Enumerable

    INTERVALS = %w[day week month year].freeze

    attr_reader :interval

    # The periods of dates, a range of days with a first day, by interval.
    def self.of(dates, interval, today: self.today)
      new(interval, dates.begin, [dates.end, today].compact.min)
    end

    # The UTC date.
    def self.today
      Time.now.utc.to_date
    end

    def initialize(interval, first_day, last_day)
      @interval = interval
      @first_day = first_day
      @last_day = last_day
    end

    # Builds the periods one at a time, so counting the first few of a long
    # range stays cheap.
    def each
      return enum_for(:each) unless block_given?

      start = @first_day
      while start <= @last_day
        following = next_start(start)
        yield start..[following.prev_day, @last_day].min
        start = following
      end
    end

    # The days of all the periods; an empty range without periods.
    def dates
      @first_day..@last_day
    end

    # SQL: the first day of the period of a date or timestamp column, an Arel
    # attribute, in UTC, for a row on the days of the periods. Built from Arel
    # nodes, so every value is quoted and no SQL is written by hand. Grouped,
    # because a grouped count aliases the node it selects, and a function
    # takes the alias on itself, into GROUP BY too.
    def start_of(column)
      timestamp = Arel::Nodes::NamedFunction.new("CAST", [column.as("timestamp")])
      truncated = Arel::Nodes::NamedFunction.new("date_trunc", [Arel::Nodes.build_quoted(interval), timestamp])
      day = Arel::Nodes::NamedFunction.new("CAST", [truncated.as("date")])

      Arel::Nodes::Grouping.new(Arel::Nodes::NamedFunction.new("GREATEST", [day, Arel::Nodes.build_quoted(@first_day)]))
    end

    private

    def next_start(day)
      case interval
      when "day" then day.next_day
      when "week" then day.beginning_of_week(:monday).next_day(7)
      when "month" then day.beginning_of_month.next_month
      when "year" then day.beginning_of_year.next_year
      end
    end
  end
end
