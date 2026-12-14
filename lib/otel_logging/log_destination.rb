# frozen_string_literal: true

require "active_support"
require "active_support/logger"

module OtelLogging
  # The destination of the JSON log entries of the application, for a log
  # option (lib/otel_logging/log_option.rb):
  #
  # - With the output option, the entries go to the output of the process.
  # - With the file option, the entries go to the log file of the environment.
  #   config/application.rb gives the name and the size limit of the log file.
  #
  # The log file has rotation. At the size limit, the logger moves the entries
  # to an old file: the name of the log file with the suffix .0. The logger
  # keeps the log file and five old files, from .0 (the newest) to .4, and
  # deletes the entries that are older. If the log file cannot open, the
  # entries go to the error output, as the default logger of Rails does.
  class LogDestination
    # The number of old log files that the logger keeps.
    OLD_FILES = 5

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

    # Without a size limit the logger does not rotate the log file. The file
    # count of the Ruby logger includes the log file: a count of six keeps
    # five old files.
    def file_arguments
      file_size = @config.log_file_size
      file_size ? [@config.default_log_file, OLD_FILES + 1, file_size] : [@config.default_log_file]
    end
  end
end
