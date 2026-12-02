# frozen_string_literal: true

require_relative "resource"

module OtelLogging
  # Traces (spans) sent over OTLP to a collector (Alloy -> Tempo). Off unless
  # OTEL_EXPORTER_OTLP_ENDPOINT is set, so a deployment without a collector, the
  # test environment and a local run load nothing and send nothing.
  #
  # Only traces: logs stay on stdout (read by the host log agent), so no entry is
  # stored twice. The entries carry trace_id and span_id of the active span
  # (OtelLogging::TraceContext), which links a log line to its trace.
  #
  # The standard variables apply: OTEL_EXPORTER_OTLP_ENDPOINT, OTEL_EXPORTER_OTLP_PROTOCOL
  # (http/protobuf), OTEL_TRACES_SAMPLER and OTEL_TRACES_SAMPLER_ARG (e.g.
  # parentbased_traceidratio, 0.1), OTEL_TRACES_EXPORTER=none to switch it off.
  module Tracing
    INSTRUMENTATIONS = {
      "OpenTelemetry::Instrumentation::Rails" => {},
      "OpenTelemetry::Instrumentation::PG" => { db_statement: :obfuscate },
      "OpenTelemetry::Instrumentation::Redis" => {},
      "OpenTelemetry::Instrumentation::Sidekiq" => {},
      "OpenTelemetry::Instrumentation::Net::HTTP" => {}
    }.freeze

    def self.enabled?(env)
      env["OTEL_EXPORTER_OTLP_ENDPOINT"].to_s.strip != ""
    end

    def self.configure(env, service_name:)
      return false unless enabled?(env)

      require "opentelemetry/sdk"
      require "opentelemetry/exporter/otlp"
      %w[rails pg redis sidekiq net/http].each { |name| require "opentelemetry/instrumentation/#{name}" }

      attributes = Resource.from_env(env, service_name: service_name).to_h
      OpenTelemetry::SDK.configure do |config|
        config.service_name = service_name
        config.resource = OpenTelemetry::SDK::Resources::Resource.create(attributes)
        INSTRUMENTATIONS.each { |name, options| config.use name, options }
      end
      true
    end
  end
end
