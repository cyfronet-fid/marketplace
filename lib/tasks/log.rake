# frozen_string_literal: true

require_relative "../otel_logging/json_log_files"

# The task log:clear of Rails truncates the files log/<environment>.log. The
# log files of the application are log/<environment>.jsonl. This action of
# the same task truncates the .jsonl files, with the same variable LOGS:
#
#   bin/rails log:clear                  # the files of all environments
#   bin/rails log:clear LOGS=test        # log/test.jsonl
#   bin/rails log:clear LOGS=all         # each .jsonl file of log/
#
# The action does not load the application, as the task of Rails does not.
namespace :log do
  task :clear do # rubocop:disable Rails/RakeEnvironment
    OtelLogging::JsonLogFiles.new(
      directory: "log",
      environments: Dir["config/environments/*.rb"].map { |file| File.basename(file, ".rb") },
      selection: ENV.fetch("LOGS", nil)
    ).clear
  end
end
