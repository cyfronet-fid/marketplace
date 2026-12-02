# frozen_string_literal: true

# Traces over OTLP, only when OTEL_EXPORTER_OTLP_ENDPOINT is set
# (lib/otel_logging/tracing.rb). The service name is the one of the log entries.
require_relative "../../lib/otel_logging/tracing"

OtelLogging::Tracing.configure(ENV, service_name: Sidekiq.server? ? "worker" : "web") unless Rails.env.test?
