# frozen_string_literal: true

# # Puma can serve each request in a thread from an internal thread pool.
# The `threads` method setting takes two numbers: a minimum and maximum.
# Any libraries that use thread pools should be configured to match
# the maximum value specified for Puma. Default is set to 5 threads for minimum
# and maximum; this matches the default thread size of Active Record.
#
max_threads_count = ENV.fetch("RAILS_MAX_THREADS", 5)
min_threads_count = ENV.fetch("RAILS_MIN_THREADS", max_threads_count)
threads min_threads_count, max_threads_count

# Specifies the `worker_timeout` threshold that Puma will use to wait before
# terminating a worker in development environments.
#
worker_timeout 3600 if ENV.fetch("RAILS_ENV", "development") == "development"

# Specifies the `port` that Puma will listen on to receive requests; default is 3000.
#
port        ENV.fetch("PORT", 3000)

# Specifies the `environment` that Puma will run in.
#
environment ENV.fetch("RAILS_ENV", "development")

# Specifies the `pidfile` that Puma will use.
pidfile ENV.fetch("PIDFILE", "tmp/pids/server.pid")

# Specifies the number of `workers` to boot in clustered mode.
# Workers are forked web server processes. If using threads and workers together
# the concurrency of the application would be max `threads` * `workers`.
# Workers do not work on JRuby or Windows (both of which do not support
# processes).
#
# workers ENV.fetch("WEB_CONCURRENCY") { 2 }

# Use the `preload_app!` method when specifying a `workers` number.
# This directive tells Puma to first boot the application and load code
# before forking the application. This takes advantage of Copy On Write
# process behavior so workers use less memory.
#
# preload_app!

# Allow puma to be restarted by `rails restart` command.
plugin :tmp_restart

# With JSON log entries (lib/otel_logging/log_option.rb), the Puma log has the
# same JSON entries as the Rails log (config/application.rb). Rails is not
# loaded here.
require_relative "../lib/otel_logging/log_option"

# The environment of Rails is RAILS_ENV. Without RAILS_ENV, the environment of
# Rails is the environment of Puma: Puma sets RACK_ENV after it reads this
# file. The environment of Puma is the value of the option `-e`. Without the
# option, the environment of Puma is the value of the `environment` call above.
# Puma::Configuration#environment is not available while Puma reads this file.
puma_environment = ENV.fetch("RAILS_ENV") { @config._options[:environment] }
puma_local = %w[development test].include?(puma_environment)
# A direct start of Puma (`bundle exec puma`) reads this file before Rails
# loads the .env files. The .env files are loaded here too, in the order of
# dotenv-rails, thus Puma and Rails select the same log option. A value from
# the environment of the process has precedence over a value from a file. The
# dotenv gem is in the development and test groups only.
if puma_local
  require "dotenv"

  Dotenv.load(
    *[
      ".env.#{puma_environment}.local",
      (".env.local" unless puma_environment == "test"),
      ".env.#{puma_environment}",
      ".env"
    ].compact.map { |file| File.expand_path("../#{file}", __dir__) }
  )
end
if OtelLogging::LogOption.new(ENV).json?
  require_relative "../lib/otel_logging/json_formatter"
  require_relative "../lib/otel_logging/resource"

  puma_log_formatter =
    OtelLogging::JsonFormatter.new(contexts: [OtelLogging::Resource.from_env(ENV, service_name: "web")])
  log_formatter { |message| puma_log_formatter.entry("INFO", Time.now.utc, message) }
end

require "sentry-ruby"

# The hook is necessary only when PUMA_KILLER_ENABLE is set. Without workers
# Puma does not run the hook and writes a warning as a text line, not as a log
# entry.
if ENV.key?("PUMA_KILLER_ENABLE")
  before_fork do
    require "puma_worker_killer"

    PumaWorkerKiller.config do |config|
      config.ram = ENV.fetch("PUMA_KILLER_MACHINE_RAM_MB", 7168).to_i
      config.frequency = ENV.fetch("PUMA_KILLER_CHECK_FREQ", 10).to_i
      config.percent_usage = ENV.fetch("PUMA_KILLER_RAM_UTILIZATION_PERCENT", 0.07).to_f

      # Prevent logging puma killer info about RAM consumption
      config.reaper_status_logs = false

      # Prevent killing all puma workers, kill only largest one a time
      config.rolling_restart_frequency = false

      config.pre_term = lambda { |worker|
        Sentry.capture_message(
          "Puma worker #{worker.instance_variable_get("@index")} " \
          "(pid: #{worker.instance_variable_get("@pid")}) " \
          "#{worker.instance_variable_get("@stage")}, " \
          "phase: #{worker.instance_variable_get("@phase")} " \
          "will be terminated"
        )
      }
    end

    PumaWorkerKiller.start
  end
end
