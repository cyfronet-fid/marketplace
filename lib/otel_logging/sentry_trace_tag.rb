# frozen_string_literal: true

require_relative "trace_context"

module OtelLogging
  # The Sentry tag with the trace id of the active OpenTelemetry span. With
  # the tag, a Sentry event leads to the trace and to the log entries of the
  # same request or job. Sentry has a trace id of its own: the name of the tag
  # tells the two ids apart. The object is a Sentry event processor.
  class SentryTraceTag
    NAME = :otel_trace_id

    def initialize(trace_context: TraceContext.new)
      @trace_context = trace_context
    end

    # Without an active span the Hash is empty.
    def to_h
      trace_id = @trace_context.to_h["trace_id"]
      trace_id ? { NAME => trace_id } : {}
    end

    # The interface of a Sentry event processor. Sentry calls the processor in
    # the thread that reports the event. An event without tags, for example a
    # Sentry log event, stays as it is.
    def call(event, _hint = nil)
      event.tags = event.tags.merge(to_h) if event.respond_to?(:tags=)
      event
    end
  end
end
