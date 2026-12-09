# frozen_string_literal: true

# Tracing (OpenTelemetry), in every environment that has the address of an
# OTLP collector in OTEL_EXPORTER_OTLP_ENDPOINT. Without the variable, with an
# empty value, with spaces only or with false, the tracing is off. The test
# environment removes the variable (config/environments/test.rb). By default the development
# environment has no value in the variable. The SDK reads the OTEL_*
# variables: the endpoint, the protocol and the sampler. The tracing does not
# need Sentry.
if ActiveModel::Type::Boolean.new.cast(ENV.fetch("OTEL_EXPORTER_OTLP_ENDPOINT", nil).presence)
  require "opentelemetry/sdk"
  require "opentelemetry/exporter/otlp"
  require "opentelemetry/instrumentation/rack"
  require "opentelemetry/instrumentation/action_pack"
  require "opentelemetry/instrumentation/sidekiq"
  require "opentelemetry/instrumentation/pg"
  require_relative "../../lib/otel_logging/resource"
  require_relative "../../lib/otel_logging/queryless_span_exporter"
  require_relative "../../lib/otel_logging/messageless_sql_span_exporter"

  OpenTelemetry::SDK.configure do |config|
    # The SDK writes its messages as log entries, not as text lines.
    config.logger = Rails.logger
    # The spans have the same resource fields as the log entries
    # (config/application.rb). The service name is the name of the
    # container service, thus Grafana can go from a span to the log entries.
    config.resource =
      OpenTelemetry::SDK::Resources::Resource.create(
        OtelLogging::Resource.from_env(ENV, service_name: Sidekiq.server? ? "worker" : "web").to_h
      )
    # The spans go to the collector with OTLP, without the query of the
    # request URL: a query can hold a secret. The SQL spans go without the
    # text of an exception: the message of a database error can hold the
    # values of a row. With a span processor set here, the SDK does not read
    # OTEL_TRACES_EXPORTER.
    config.add_span_processor(
      OpenTelemetry::SDK::Trace::Export::BatchSpanProcessor.new(
        OtelLogging::QuerylessSpanExporter.new(
          OtelLogging::MessagelessSqlSpanExporter.new(OpenTelemetry::Exporter::OTLP::Exporter.new)
        )
      )
    )
    # One span for each HTTP request and one span for each Sidekiq job. A log
    # entry in the span has the fields trace_id and span_id
    # (lib/otel_logging/trace_context.rb).
    config.use "OpenTelemetry::Instrumentation::Rack"
    config.use "OpenTelemetry::Instrumentation::ActionPack"
    config.use "OpenTelemetry::Instrumentation::Sidekiq", { span_naming: :job_class }
    # One span for each SQL statement, in the span of the request or of the
    # job. The statement text has a placeholder in the position of each value:
    # a value can be personal data. A statement longer than the limit has no
    # text in the span. The default limit of 2000 characters is too small for
    # the statements with joins that the application makes. The row counts
    # show if a statement is slow because of the number of rows.
    config.use(
      "OpenTelemetry::Instrumentation::PG",
      {
        db_statement: :obfuscate,
        obfuscation_limit: 10_000,
        db_response_returned_rows: true,
        db_response_affected_rows: true
      }
    )
  end
end
