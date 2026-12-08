# frozen_string_literal: true

require "active_support/core_ext/integer/time"
require "rack_session_access/capybara"

# The test environment must not connect to an error tracking endpoint or to a
# tracing endpoint. A shell or a .env file can set the variables below: the
# development environment can use Sentry and tracing. Without the variables,
# Sentry
# (config/initializers/sentry.rb, SentryHelper, Sentryable) and the
# OpenTelemetry SDK (config/initializers/opentelemetry.rb) stay off. dotenv
# loads the .env files before this file.
#
# By default the log entries are the text lines of the default logger of
# Rails, in log/test.log. With RAILS_LOG_FORMAT=json and
# RAILS_LOG_TO_STDOUT=true the specs run with the JSON logger: JSON entries
# on the output of the process (config/application.rb).
%w[SENTRY_DSN OTEL_EXPORTER_OTLP_ENDPOINT].each { |name| ENV.delete(name) }

# The test environment is used exclusively to run your application's
# test suite. You never need to work with it otherwise. Remember that
# your test database is "scratch space" for the test suite and is wiped
# and recreated between test runs. Don't rely on the data there!

Rails.application.configure do
  config.log_level = :warn
  # Settings specified here will take precedence over those in config/application.rb.

  # Access to rack session
  config.middleware.use RackSessionAccess::Middleware

  config.cache_classes = false
  config.action_view.cache_template_loading = true

  # Do not eager load code on boot. This avoids loading your whole application
  # just for the purpose of running a single test. If you are using a tool that
  # preloads Rails for running tests, you may have to set it to true.
  config.eager_load = false

  # Configure public file server for tests with Cache-Control for performance.
  config.public_file_server.enabled = true
  config.public_file_server.headers = {
    "Cache-Control" => "public, max-age=#{1.hour.to_i}"
  }

  # Show full error reports and disable caching.
  config.consider_all_requests_local       = true
  config.action_controller.perform_caching = false
  config.cache_store = :null_store

  # Disable request forgery protection in test environment.
  config.action_controller.allow_forgery_protection = false

  # Store uploaded files on the local file system in a temporary directory.
  config.active_storage.service = :test

  config.action_mailer.perform_caching = false

  # Tell Action Mailer not to deliver emails to the real world.
  # The :test delivery method accumulates sent emails in the
  # ActionMailer::Base.deliveries array.
  config.action_mailer.delivery_method = :test
  config.action_mailer.default_url_options = { host: "localhost:3000" }

  # Print deprecation notices as errors.
  config.active_support.deprecation = :stderr

  # Raise exceptions for disallowed deprecations.
  config.active_support.disallowed_deprecation = :raise

  # Tell Active Support which deprecation messages to disallow.
  config.active_support.disallowed_deprecation_warnings = []

  # Raises error for missing translations.
  # config.i18n.raise_on_missing_translations = true

  # Annotate rendered view with file names.
  # config.action_view.annotate_rendered_view_with_filenames = true
end
