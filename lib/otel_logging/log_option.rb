# frozen_string_literal: true

require "active_model"

module OtelLogging
  # The log option of a process. Two variables select the option, in each
  # environment:
  #
  # - RAILS_LOG_FORMAT=json selects the JSON entries
  #   (lib/otel_logging/json_formatter.rb). Without the value, the log has
  #   text lines.
  # - RAILS_LOG_TO_STDOUT=true selects the output option: the entries go to
  #   the output of the process. Without the value, or with false, the file
  #   option applies: the entries go to the log file of the environment.
  #
  # An instance with a log collector sets the two variables. The collector
  # reads the JSON entries from the output of the process and sends the
  # entries to the log store of Grafana. An instance without the variables
  # needs no log collector.
  class LogOption
    def initialize(env)
      @env = env
    end

    # The log entries are JSON objects.
    def json?
      @env["RAILS_LOG_FORMAT"] == "json"
    end

    # The log entries go to the output of the process.
    def stdout?
      ActiveModel::Type::Boolean.new.cast(@env["RAILS_LOG_TO_STDOUT"]) || false
    end
  end
end
