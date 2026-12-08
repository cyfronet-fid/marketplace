# frozen_string_literal: true

require "active_support"
require "active_support/logger"

module OtelLogging
  # The destination of the log entries of the application, for a log option
  # (lib/otel_logging/log_option.rb). The entries are JSON objects or text
  # lines: the formatter gives the format.
  #
  # - With the output option, the entries go to the output of the process.
  # - With the file option, the entries go to the log file of the environment.
  #
  # The log file has the rotation of the default logger of Rails. With a size
  # limit in the configuration, the logger keeps the current file and one old
  # file. If the log file cannot open, the entries go to the error output, as
  # the default logger of Rails does.
  class LogDestination
    # The number of old log files that the logger keeps.
    OLD_FILES = 1

    def initialize(log_option, config, output: $stdout, error_output: $stderr)
      @log_option = log_option
      @config = config
      @output = output
      @error_output = error_output
    end

    # A logger that writes each entry with the formatter to the destination.
    # A new log file has no header line: each line of the file is an entry.
    def logger(formatter)
      ActiveSupport::Logger.new(*logger_arguments, skip_header: true).tap { |logger| logger.formatter = formatter }
    end

    private

    def logger_arguments
      @log_option.stdout? ? [@output] : file_arguments
    rescue SystemCallError
      [@error_output]
    end

    # Without a size limit the logger does not rotate the log file.
    def file_arguments
      file_size = @config.log_file_size
      file_size ? [@config.default_log_file, OLD_FILES, file_size] : [@config.default_log_file]
    end
  end
end
