# frozen_string_literal: true

module OtelLogging
  # A span exporter that removes the text of the exception from each SQL span
  # and gives the spans to a different exporter. The PG instrumentation of
  # OpenTelemetry records each exception of a statement, also an exception
  # that the application handles. The message of a PostgreSQL error can hold
  # the values of a row, for example the key of a unique violation. A value
  # can be personal data. The stack trace starts with the message. The
  # exception event keeps the class of the exception.
  class MessagelessSqlSpanExporter
    # The name of the instrumentation that makes the SQL spans.
    SQL_SCOPE = "OpenTelemetry::Instrumentation::PG"
    # The name of the event that Span#record_exception adds.
    EXCEPTION = "exception"
    TYPE = "exception.type"

    def initialize(exporter)
      @exporter = exporter
    end

    # The interface of OpenTelemetry::SDK::Trace::Export::SpanExporter.
    def export(span_datas, timeout: nil)
      @exporter.export(span_datas.map { |span_data| without_message(span_data) }, timeout: timeout)
    end

    def force_flush(timeout: nil)
      @exporter.force_flush(timeout: timeout)
    end

    def shutdown(timeout: nil)
      @exporter.shutdown(timeout: timeout)
    end

    private

    # The span of the SDK does not change: the exporter gets a copy.
    def without_message(span_data)
      return span_data unless sql?(span_data) && exception?(span_data.events)

      span_data.dup.tap { |copy| copy.events = span_data.events.map { |event| messageless(event) }.freeze }
    end

    def sql?(span_data)
      span_data.instrumentation_scope&.name == SQL_SCOPE
    end

    def exception?(events)
      events.to_a.any? { |event| event.name == EXCEPTION }
    end

    def messageless(event)
      return event unless event.name == EXCEPTION

      event.dup.tap { |copy| copy.attributes = event.attributes.to_h.slice(TYPE).freeze }
    end
  end
end
