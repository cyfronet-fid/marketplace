# frozen_string_literal: true

module OtelLogging
  # A span exporter that removes the query of the request URL from each span
  # and gives the spans to a different exporter. The Rack instrumentation of
  # OpenTelemetry records the full query, and the parameter filter of Rails
  # does not apply to span attributes. A query can hold a secret, for example
  # the code of the Check-in callback. The log entries have no request
  # parameters too (lib/otel_logging/request_entry.rb).
  class QuerylessSpanExporter
    # The attribute of the stable HTTP conventions: the query only.
    QUERY = "url.query"
    # The attribute of the old HTTP conventions: the path and the query.
    TARGET = "http.target"
    QUERY_SEPARATOR = "?"

    def initialize(exporter)
      @exporter = exporter
    end

    # The interface of OpenTelemetry::SDK::Trace::Export::SpanExporter.
    def export(span_datas, timeout: nil)
      @exporter.export(span_datas.map { |span_data| without_query(span_data) }, timeout: timeout)
    end

    def force_flush(timeout: nil)
      @exporter.force_flush(timeout: timeout)
    end

    def shutdown(timeout: nil)
      @exporter.shutdown(timeout: timeout)
    end

    private

    # The span of the SDK does not change: the exporter gets a copy.
    def without_query(span_data)
      attributes = span_data.attributes
      return span_data unless query?(attributes)

      span_data.dup.tap { |copy| copy.attributes = queryless(attributes) }
    end

    def query?(attributes)
      return false if attributes.nil?

      attributes.key?(QUERY) || attributes[TARGET].to_s.include?(QUERY_SEPARATOR)
    end

    def queryless(attributes)
      queryless = attributes.except(QUERY)
      queryless[TARGET] = path(queryless[TARGET]) if queryless.key?(TARGET)
      queryless.freeze
    end

    def path(target)
      target.to_s.split(QUERY_SEPARATOR, 2).first
    end
  end
end
