# frozen_string_literal: true

require "opentelemetry"

module OtelLogging
  # The active OpenTelemetry span as a destination of log fields. A field
  # becomes an attribute of the span with the same name and the same value,
  # thus a search in the traces uses the names of the log entries. Without a
  # tracing SDK the span records nothing.
  class ActiveSpan
    # A field without a value gives no attribute.
    def add(fields)
      attributes = fields.compact
      OpenTelemetry::Trace.current_span.add_attributes(attributes) unless attributes.empty?
    end
  end
end
