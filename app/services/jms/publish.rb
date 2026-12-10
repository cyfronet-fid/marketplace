# frozen_string_literal: true

class Jms::Publish
  # The entries go to the Rails logger, thus the entries are JSON objects and
  # have the destination of the log option (lib/otel_logging/log_option.rb).
  def initialize(message, destination = nil, logger: Rails.logger)
    @message = message
    @logger = logger
    @destination = destination
  end

  def call
    unless @message.respond_to?(:to_json)
      raise ArgumentError, "Message must have a :to_json method, passed: #{@message}"
    end

    if publisher_disabled?
      @logger.info("Publisher disabled, ignoring message: #{@message}")
      return
    end

    @publisher_instance = publisher
    Jms::DoPublish.new(@message.to_json, @publisher_instance, @logger).call
  ensure
    finalize!
  end

  private

  def publisher_disabled?
    !Mp::Application.config.mp_stomp_publisher_enabled
  end

  def destination(stomp_config)
    case @destination
    when :mp_db_events
      stomp_config["mp_db_events_topic"]
    when :user_actions
      stomp_config["user_actions_topic"]
    else
      stomp_config["topic"]
    end
  end

  def publisher
    stomp_config = Mp::Application.config_for(:stomp_publisher)

    Jms::Publisher.new(
      destination(stomp_config),
      stomp_config["login"],
      stomp_config["password"],
      stomp_config["host"],
      stomp_config["ssl_enabled"],
      @logger
    )
  end

  # The logger stays open: the logger is the logger of the application.
  def finalize!
    close_publisher!
  end

  def close_publisher!
    @publisher_instance&.close
  rescue Error => e
    @logger.warn("Cannot close publisher #{e}")
    Sentry.capture_exception(e)
  end
end
