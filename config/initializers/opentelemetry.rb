# frozen_string_literal: true

# Tracing (OpenTelemetry), in every environment that sets
# OTEL_EXPORTER_OTLP_ENDPOINT. The test environment and a local deploy leave
# the variable unset. The SDK reads the OTEL_* variables: the endpoint, the
# protocol and the sampler.
if ENV["OTEL_EXPORTER_OTLP_ENDPOINT"].present?
  require "opentelemetry/sdk"
  require "opentelemetry/exporter/otlp"
  require "opentelemetry/instrumentation/rack"
  require "opentelemetry/instrumentation/action_pack"
  require "opentelemetry/instrumentation/sidekiq"
  require_relative "../../lib/otel_logging/resource"
  require_relative "../../lib/otel_logging/queryless_span_exporter"

  OpenTelemetry::SDK.configure do |config|
    # The SDK writes its messages as log entries, not as text lines.
    config.logger = Rails.logger
    # The spans have the same resource fields as the log entries
    # (config/environments/production.rb). The service name is the name of the
    # container service, thus Grafana can go from a span to the log entries.
    config.resource =
      OpenTelemetry::SDK::Resources::Resource.create(
        OtelLogging::Resource.from_env(ENV, service_name: Sidekiq.server? ? "worker" : "web").to_h
      )
    # The spans go to the collector with OTLP, without the query of the
    # request URL: a query can hold a secret. With a span processor set here,
    # the SDK does not read OTEL_TRACES_EXPORTER.
    config.add_span_processor(
      OpenTelemetry::SDK::Trace::Export::BatchSpanProcessor.new(
        OtelLogging::QuerylessSpanExporter.new(OpenTelemetry::Exporter::OTLP::Exporter.new)
      )
    )
    # One span for each HTTP request and one span for each Sidekiq job. A log
    # entry in the span has the fields trace_id and span_id
    # (lib/otel_logging/trace_context.rb).
    config.use "OpenTelemetry::Instrumentation::Rack"
    config.use "OpenTelemetry::Instrumentation::ActionPack"
    config.use "OpenTelemetry::Instrumentation::Sidekiq", { span_naming: :job_class }
  end
end
