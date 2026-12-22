# frozen_string_literal: true

module AutoImport
  # The settings of the scheduled import (Tasks::ImportAllJob), read from the
  # AUTO_IMPORT_ALL_* env vars, the names the whitelabel repository used.
  # config/application.rb builds it once at boot as config.auto_import; no
  # other code reads AUTO_IMPORT_ALL_*. Only the whitelabel variant imports on
  # a schedule.
  #
  # config/application.rb requires this file before autoloading exists, so
  # lib/auto_import is outside Zeitwerk.
  class Configuration
    # Raised at boot when the scheduled import is enabled on another variant.
    class Error < StandardError
    end

    DEFAULT_CRON = "*/3 * * * *"
    VARIANT = "whitelabel"

    attr_reader :cron

    def initialize(env, variant:)
      @enabled = ActiveModel::Type::Boolean.new.cast(env.fetch("AUTO_IMPORT_ALL_ENABLED", false))
      @cron = env["AUTO_IMPORT_ALL_CRON"].presence || DEFAULT_CRON
      @variant = variant.to_s

      validate! if enabled?
    end

    def enabled?
      @enabled
    end

    private

    def validate!
      return if @variant == VARIANT

      raise Error, "AUTO_IMPORT_ALL_ENABLED is true, but only the #{VARIANT} variant imports on a schedule " \
                   "(MARKETPLACE_VARIANT is #{@variant.inspect})"
    end
  end
end
