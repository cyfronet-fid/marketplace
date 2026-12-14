# frozen_string_literal: true

require "sentry-ruby"
require_relative "sentry_trace_tag"

module OtelLogging
  # Sidekiq server middleware that sets the trace tag on the Sentry scope of
  # the job. Sentry reports a failed job after the span of the job ends, thus
  # the event processor finds no active span. Sentry keeps the scope of a
  # failed job until the report. The middleware must be in the chain after the
  # middleware of OpenTelemetry and after the middleware of Sentry.
  class SentryTraceTagMiddleware
    def initialize(sentry_trace_tag = SentryTraceTag.new)
      @sentry_trace_tag = sentry_trace_tag
    end

    # The interface of a Sidekiq server middleware.
    def call(_job_instance, _job, _queue)
      Sentry.set_tags(@sentry_trace_tag.to_h)
      yield
    end
  end
end
