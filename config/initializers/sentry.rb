# frozen_string_literal: true

# Error tracking (Sentry), in every environment that has the DSN of a Sentry
# project in SENTRY_DSN. Without the variable, with an empty value, with
# spaces only or with false, Sentry is off. The test environment removes the
# variable
# (config/environments/test.rb). By default the development environment has
# no SENTRY_DSN: Rails shows the error in the browser and in the log, and the
# application sends the error to no server. Sentry does not need the tracing
# or a log collector.
#
# This file is the only reader of the switch. Sentryable and SentryHelper read
# sentry_enabled of the configuration.
Rails.application.config.sentry_enabled =
  ActiveModel::Type::Boolean.new.cast(ENV.fetch("SENTRY_DSN", nil).presence) || false

if Rails.application.config.sentry_enabled
  require "sentry-ruby"
  require_relative "../../lib/otel_logging/sentry_trace_tag"
  require_relative "../../lib/otel_logging/sentry_trace_tag_middleware"

  Sentry.init do |config|
    config.dsn = ENV.fetch("SENTRY_DSN", nil)
    config.environment = ENV["SENTRY_ENVIRONMENT"] || Rails.env
    # MP_VERSION is "<compose project> <commit>" in the docker deployments;
    # the commit is the release of the events.
    config.release = ENV.fetch("MP_VERSION", "").split.last
    # The share of the requests stored as transactions.
    config.traces_sample_rate = ENV.fetch("SENTRY_TRACES_SAMPLE_RATE", "0.01").to_f
    config.send_default_pii = true
    # Errors reported with Rails.error.report go to Sentry too. Exceptions
    # Sentry has already captured are not sent again.
    config.rails.register_error_subscriber = true
  end

  # All variants and all instances report to one Sentry project. The two tags
  # tell the events apart. config/initializers/variants.rb is not loaded yet
  # here, thus the variant comes from config/variants.yml directly. The
  # instance is the host of ROOT_URL.
  Sentry.set_tags(
    {
      variant: Rails.application.config_for(:variants)[:current],
      instance: URI.parse(ENV.fetch("ROOT_URL", "")).host
    }.compact
  )

  # With tracing on (config/initializers/opentelemetry.rb), each event has the
  # tag otel_trace_id: the id of the trace in Grafana and the trace_id field
  # of the log entries. The event processor reads the span of the request.
  # The Sidekiq middleware sets the tag during the job: Sentry reports a
  # failed job after the span ends. This initializer runs after the
  # OpenTelemetry initializer, thus the middleware is inside the span.
  sentry_trace_tag = OtelLogging::SentryTraceTag.new
  Sentry.add_global_event_processor { |event, hint| sentry_trace_tag.call(event, hint) }
  Sidekiq.configure_server do |sidekiq|
    sidekiq.server_middleware { |chain| chain.add OtelLogging::SentryTraceTagMiddleware, sentry_trace_tag }
  end
end
