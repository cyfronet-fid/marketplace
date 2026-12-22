# frozen_string_literal: true

module AutoImport
  # The settings of the scheduled import (Tasks::ImportAllJob), read from the
  # AUTO_IMPORT_ALL_* env vars, the names the whitelabel repository used.
  # config/application.rb builds it once at boot as config.auto_import; no
  # other code reads AUTO_IMPORT_ALL_*. Only the whitelabel variant imports on
  # a schedule: on another variant the import is off, AUTO_IMPORT_ALL_ENABLED
  # has no effect and #warning says so.
  #
  # config/application.rb requires this file before autoloading exists, so
  # lib/auto_import is outside Zeitwerk.
  class Configuration
    # Reported, not raised, after boot when AUTO_IMPORT_ALL_ENABLED is true on
    # another variant: the setting does not stop the processes of the instance.
    class IgnoredSetting < StandardError
    end

    DEFAULT_CRON = "*/3 * * * *"
    VARIANT = "whitelabel"

    attr_reader :cron

    def initialize(env, variant:)
      @requested = ActiveModel::Type::Boolean.new.cast(env.fetch("AUTO_IMPORT_ALL_ENABLED", false)) || false
      @cron = env["AUTO_IMPORT_ALL_CRON"].presence || DEFAULT_CRON
      @variant = variant.to_s
    end

    def enabled?
      @requested && @variant == VARIANT
    end

    # Why AUTO_IMPORT_ALL_ENABLED=true has no effect, or nil when it has one.
    def warning
      return unless @requested && !enabled?

      "AUTO_IMPORT_ALL_ENABLED is true, but only the #{VARIANT} variant imports on a schedule " \
        "(MARKETPLACE_VARIANT is #{@variant.inspect}); the scheduled import is off"
    end
  end
end
