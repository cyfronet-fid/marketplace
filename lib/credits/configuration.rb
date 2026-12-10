# frozen_string_literal: true

module Credits
  # Every Credits setting of this Node, read from the CREDITS_* env vars
  # (ADR-0007 D2). config/application.rb builds it once at boot as
  # config.credits; no other code reads CREDITS_*.
  #
  # config/application.rb requires this file before autoloading exists, so
  # lib/credits is outside Zeitwerk; the rest of the Credits namespace
  # (app/services/credits) is autoloaded as usual.
  class Configuration
    # Raised at boot when a setting is not a whole number in its range.
    class Error < StandardError
    end

    DEFAULT_GRANT_AMOUNT = 1000
    DEFAULT_PERIOD_DAYS = 90
    WHOLE_NUMBER = /\A-?\d+\z/

    # Automatic credits each user receives per Credit period, and its length in days.
    attr_reader :grant_amount, :period_days

    def initialize(env)
      @enabled = ActiveModel::Type::Boolean.new.cast(env.fetch("CREDITS_ENABLED", false))
      @grant_amount = whole_number(env, "CREDITS_GRANT_AMOUNT", DEFAULT_GRANT_AMOUNT, minimum: 0)
      @period_days = whole_number(env, "CREDITS_PERIOD_DAYS", DEFAULT_PERIOD_DAYS, minimum: 1)
    end

    # Off by default, so an upgrade doesn't change how ordering works.
    def enabled?
      @enabled
    end

    def period
      period_days.days
    end

    private

    def whole_number(env, name, default, minimum:)
      value = env[name].presence&.strip
      return default if value.nil?

      number = Integer(value, 10) if WHOLE_NUMBER.match?(value)
      return number if number && number >= minimum

      raise Error, "#{name} must be a whole number of at least #{minimum} (got #{value.inspect})"
    end
  end
end
