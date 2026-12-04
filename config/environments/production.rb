# frozen_string_literal: true

require "active_support/core_ext/integer/time"

# lib/otel_logging is not autoloaded: the log formatter is built here.
%w[
  json_formatter
  resource
  trace_context
  request_context
  request_context_middleware
  job_context
  request_entry
  active_span
].each { |file| require_relative "../../lib/otel_logging/#{file}" }

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.cache_classes = true

  # Eager load code on boot. This eager loads most of Rails and
  # your application in memory, allowing both threaded web servers
  # and those relying on copy on write to perform better.
  # Rake tasks automatically ignore this option for performance.
  config.eager_load = true

  # Full error reports are disabled and caching is turned on.
  config.consider_all_requests_local       = false
  config.action_controller.perform_caching = true

  # Ensures that a master key has been made available in either ENV["RAILS_MASTER_KEY"]
  # or in config/master.key. This key is used to decrypt credentials (and other encrypted files).
  # config.require_master_key = true

  # Disable serving static files from the `/public` folder by default since
  # Apache or NGINX already handles this.
  config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present?

  # Compress CSS using a preprocessor.
  # config.assets.css_compressor = :sass

  # Do not fallback to assets pipeline if a precompiled asset is missed.
  config.assets.compile = false

  # Enable serving of images, stylesheets, and JavaScripts from an asset server.
  # config.asset_host = 'http://assets.example.com'

  # Specifies the header that your server uses for sending files.
  # config.action_dispatch.x_sendfile_header = 'X-Sendfile' # for Apache
  # config.action_dispatch.x_sendfile_header = 'X-Accel-Redirect' # for NGINX

  # Store uploaded files on the local file system (see config/storage.yml for options).
  config.active_storage.service = :local
  config.active_storage.service = :s3 if ENV["S3_STORAGE"] == "true"

  # Mount Action Cable outside main process or domain.
  # config.action_cable.mount_path = nil
  # config.action_cable.url = 'wss://example.com/cable'
  # config.action_cable.allowed_request_origins = [ 'http://example.com', /http:\/\/example.*/ ]

  # Force all access to the app over SSL, use Strict-Transport-Security, and use secure cookies.
  # config.force_ssl = true

  # Include generic and useful information about system operation, but avoid logging too much
  # information to avoid inadvertent exposure of personally identifiable information (PII).
  # RAILS_LOG_LEVEL changes the level without a new image. At the debug level
  # the entries have the SQL statements with their values.
  config.log_level = ENV["RAILS_LOG_LEVEL"].presence || "info"

  # Use a different cache store in production.
  # config.cache_store = :mem_cache_store

  # Use a real queuing backend for Active Job (and separate queues per environment).
  # config.active_job.queue_adapter     = :resque
  # config.active_job.queue_name_prefix = "mp_production"

  config.action_mailer.perform_caching = false

  # Ignore bad email addresses and do not raise email delivery errors.
  # Set this to true and configure the email server for immediate delivery to raise delivery errors.
  # config.action_mailer.raise_delivery_errors = false

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  config.i18n.fallbacks = true

  # Send deprecation notices to registered listeners.
  config.active_support.deprecation = :stderr

  # Log disallowed deprecations.
  config.active_support.disallowed_deprecation = :log

  # Tell Active Support which deprecation messages to disallow.
  config.active_support.disallowed_deprecation_warnings = []

  # Each log entry is one JSON object with OpenTelemetry field names
  # (lib/otel_logging). The contexts add the fields of the process, of the
  # active span, of the request and of the Sidekiq job.
  config.log_formatter =
    OtelLogging::JsonFormatter.new(
      contexts: [
        OtelLogging::Resource.from_env(ENV, service_name: Sidekiq.server? ? "worker" : "web"),
        OtelLogging::TraceContext.new,
        OtelLogging::RequestContext,
        OtelLogging::JobContext.new
      ]
    )

  # The logger has no ActiveSupport::TaggedLogging: a tag prefix is not a JSON
  # field. The request id is a field of the entries. If the log file cannot
  # open, the logger writes to stderr, as the default logger of Rails does.
  log_destination =
    begin
      ENV["RAILS_LOG_TO_STDOUT"].present? ? $stdout : config.default_log_file
    rescue SystemCallError
      $stderr
    end
  config.logger = ActiveSupport::Logger.new(log_destination).tap { |logger| logger.formatter = config.log_formatter }
  config.middleware.insert_after ActionDispatch::RequestId, OtelLogging::RequestContextMiddleware
  # The middleware is in each backtrace. Without the silencer, an exception
  # from a gem shows the middleware as the only application line.
  Rails.backtrace_cleaner.add_silencer { |line| line.include?("lib/otel_logging/") }

  # One entry for each HTTP request. The fields from the controller go to the
  # span of the request too: the traces and the log entries have the same
  # user id.
  request_entry = OtelLogging::RequestEntry.new
  active_span = OtelLogging::ActiveSpan.new
  config.lograge.enabled = true
  config.lograge.formatter = request_entry
  config.lograge.custom_options = request_entry.method(:event_fields)
  config.lograge.custom_payload do |controller|
    request_entry.controller_fields(controller).tap { |fields| active_span.add(fields) }
  end

  # Sidekiq writes the same entries in the web process and in the worker. The
  # web process uses the Sidekiq logger too, for example when it connects to
  # Redis. The queue is a field of the job entries.
  Sidekiq.logger.formatter = config.log_formatter
  Sidekiq.configure_server { |sidekiq| sidekiq[:logged_job_attributes] += ["queue"] }

  # The default logger of OmniAuth writes text lines to stdout at the DEBUG
  # level. With the logger of the application, OmniAuth writes JSON entries
  # and obeys config.log_level.
  OmniAuth.config.logger = config.logger

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false

  # Inserts middleware to perform automatic connection switching.
  # The `database_selector` hash is used to pass options to the DatabaseSelector
  # middleware. The `delay` is used to determine how long to wait after a write
  # to send a subsequent read to the primary.
  #
  # The `database_resolver` class is used by the middleware to determine which
  # database is appropriate to use based on the time delay.
  #
  # The `database_resolver_context` class is used by the middleware to set
  # timestamps for the last write to the primary. The resolver uses the context
  # class timestamps to determine how long to wait before reading from the
  # replica.
  #
  # By default Rails will store a last write timestamp in the session. The
  # DatabaseSelector middleware is designed as such you can define your own
  # strategy for connection switching and pass that into the middleware through
  # these configuration options.
  # config.active_record.database_selector = { delay: 2.seconds }
  # config.active_record.database_resolver = ActiveRecord::Middleware::DatabaseSelector::Resolver
  # config.active_record.database_resolver_context = ActiveRecord::Middleware::DatabaseSelector::Resolver::Session

  Rails.application.routes.default_url_options[:host] = ENV.fetch("ROOT_URL", nil)

  # Mailer settings
  config.action_mailer.default_url_options = { host: ENV.fetch("ROOT_URL", nil) }
  config.action_mailer.delivery_method = :smtp

  # SMTP settings. The misspelled SMPT_* names stay as a fallback: the
  # marketplace and whitelabel deployments set them.
  config.action_mailer.smtp_settings = {
    address: ENV.fetch("SMTP_ADDRESS", nil).presence || ENV.fetch("SMPT_ADDRESS", nil),
    port: ENV.fetch("SMTP_PORT", 587).to_i,
    user_name: ENV.fetch("SMTP_USERNAME", nil).presence || ENV.fetch("SMPT_USERNAME", nil),
    password: ENV.fetch("SMTP_PASSWORD", nil).presence || ENV.fetch("SMPT_PASSWORD", nil),
    authentication: ENV.fetch("SMTP_AUTHENTICATION", "plain"),
    enable_starttls_auto: ENV.fetch("SMTP_STARTTLS", "true") == "true"
  }

  # custom error pages with webpage layout
  config.exceptions_app = routes

  config.robots = ENV["MP_INSTANCE"].present? ? "development" : "production"
end
