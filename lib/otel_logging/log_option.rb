# frozen_string_literal: true

require "active_model"

module OtelLogging
  # The log option of a process. Each environment has two options:
  #
  # - The Grafana option. Each log entry is one JSON object on the output of
  #   the process. A log collector reads the output and sends the entries to
  #   the log store of Grafana.
  # - The file option. The log entries go to the log file of the environment.
  #
  # The variable RAILS_LOG_TO_STDOUT selects the option: `true` selects the
  # Grafana option, `false` selects the file option. Without a value, the
  # environment gives the option:
  #
  # - The production environment uses the Grafana option. With the file
  #   option, the log file has the same JSON entries.
  # - A local environment (development or test) uses the file option, with
  #   the default logger of Rails: text lines, not JSON entries.
  class LogOption
    VARIABLE = "RAILS_LOG_TO_STDOUT"

    # local: the environment is the development or the test environment.
    def initialize(env, local:)
      @env = env
      @local = local
    end

    # The log entries go to the output of the process.
    def grafana?
      selected = ActiveModel::Type::Boolean.new.cast(@env[VARIABLE])
      selected.nil? ? !@local : selected
    end

    # The log entries are JSON objects (lib/otel_logging/json_formatter.rb).
    # If not, the process keeps the default logger of Rails.
    def json?
      !@local || grafana?
    end
  end
end
