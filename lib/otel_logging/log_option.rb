# frozen_string_literal: true

require "active_model"

module OtelLogging
  # The log option of a process. Each environment writes the log entries as
  # JSON objects (lib/otel_logging/json_formatter.rb). The variable
  # RAILS_LOG_TO_STDOUT selects the destination of the entries:
  #
  # - Without the variable, with an empty value, with spaces only or with
  #   false, the file option applies: the entries go to the log file of the
  #   environment. An instance with the file option needs no log collector.
  # - With true, the output option applies: the entries go to the output of
  #   the process. A log collector reads the output and sends the entries to
  #   the log store of Grafana.
  class LogOption
    def initialize(env)
      @env = env
    end

    # The log entries go to the output of the process.
    def stdout?
      ActiveModel::Type::Boolean.new.cast(@env["RAILS_LOG_TO_STDOUT"].presence) || false
    end
  end
end
