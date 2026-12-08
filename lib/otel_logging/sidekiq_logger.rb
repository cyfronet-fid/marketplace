# frozen_string_literal: true

module OtelLogging
  # Gives the logger of the application to Sidekiq. The default logger of
  # Sidekiq always writes to the output of the process. With the logger of
  # the application, the entries of Sidekiq have the destination, the
  # formatter and the level of the entries of Rails
  # (lib/otel_logging/log_destination.rb).
  #
  # In a worker, after the initialization of Rails, Sidekiq adds its logger to
  # the Rails logger when the two loggers are different objects and the Rails
  # logger does not write to the output of the process. With one logger, each
  # entry shows one time and in one destination.
  class SidekiqLogger
    def initialize(sidekiq_config)
      @sidekiq_config = sidekiq_config
    end

    def use(logger)
      @sidekiq_config.logger = logger
    end
  end
end
