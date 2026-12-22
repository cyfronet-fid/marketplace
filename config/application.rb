# frozen_string_literal: true

require_relative "boot"

require "rails/all"
require "humanize"
require_relative "../lib/matomo/configuration"
require_relative "../lib/credits/configuration"
require_relative "../lib/frontend/directories"
require_relative "../lib/frontend/node_assets"
require_relative "../lib/frontend/node_assets_server"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

# lib/otel_logging is not autoloaded: the log formatter is built in the
# application class below.
%w[
  json_formatter
  resource
  trace_context
  request_context
  request_context_middleware
  job_context
  request_entry
  active_span
  log_option
  log_destination
  sidekiq_logger
].each { |file| require_relative "../lib/otel_logging/#{file}" }

module Mp
  class Application < Rails::Application
    # IMPORTANT!!! Prevent crashing workers on thread error !!!
    # The most common errored place is Image Magic conversion to PNG
    # This flag will influence all threads in the application
    Thread.abort_on_exception = true

    # config.assets.enabled = false

    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.1

    # Settings in config/environments/* take precedence over those specified here.
    # Application configuration can go into files in config/initializers
    # -- all .rb files in that directory are automatically loaded after loading
    # the framework and any gems in your application.

    # Don't generate system test files.
    config.generators.system_tests = nil

    config.action_dispatch.return_only_request_media_type_on_content_type = false
    config.active_storage.multiple_file_field_include_hidden = true
    config.active_storage.variant_processor = :vips
    config.active_support.cache_format_version = 7.1
    config.active_support.disable_to_s_conversion = true

    # lib/matomo, lib/credits and lib/frontend are required above: config.matomo,
    # config.credits, config.frontend_directories and config.node_assets are
    # built before autoloading.
    # This file and config/puma.rb require lib/otel_logging: the log formatter
    # is built before autoloading.
    config.autoload_lib(ignore: %w[assets credits frontend matomo otel_logging tasks versions])

    # Each environment writes the log entries as JSON objects, one object on
    # one line (lib/otel_logging). The application has no text log.
    #
    # By default the entries go to the log file log/<environment>.jsonl, for
    # example log/production.jsonl. The application does not write to
    # log/<environment>.log: a text log of an earlier release stays as it is.
    # The log file has a size limit of 100 MiB, and the logger keeps five old
    # files (lib/otel_logging/log_destination.rb).
    #
    # RAILS_LOG_TO_STDOUT=true sends the entries to the output of the process,
    # for a log collector (lib/otel_logging/log_option.rb).
    config.paths.add "log", with: "log/#{Rails.env}.jsonl"
    config.log_file_size = 100.megabytes

    # The contexts add the fields of the process, of the active span, of the
    # request and of the Sidekiq job. The field names follow OpenTelemetry.
    config.log_formatter =
      OtelLogging::JsonFormatter.new(
        contexts: [
          OtelLogging::Resource.from_env(ENV, service_name: Sidekiq.server? ? "worker" : "web"),
          OtelLogging::TraceContext.new,
          OtelLogging::RequestContext,
          OtelLogging::JobContext.new
        ]
      )

    # The logger has no ActiveSupport::TaggedLogging: a tag prefix is not a
    # JSON field. The request id is a field of the entries.
    config.logger =
      OtelLogging::LogDestination.new(OtelLogging::LogOption.new(ENV), config).logger(config.log_formatter)
    config.middleware.insert_after ActionDispatch::RequestId, OtelLogging::RequestContextMiddleware
    # The middleware is in each backtrace. Without the silencer, an exception
    # from a gem shows the middleware as the only application line.
    Rails.backtrace_cleaner.add_silencer { |line| line.include?("lib/otel_logging/") }

    # One entry for each HTTP request. The fields from the controller go to
    # the span of the request too: the traces and the log entries have the
    # same user id.
    request_entry = OtelLogging::RequestEntry.new
    active_span = OtelLogging::ActiveSpan.new
    config.lograge.enabled = true
    config.lograge.formatter = request_entry
    config.lograge.custom_options = request_entry.method(:event_fields)
    config.lograge.custom_payload do |controller|
      request_entry.controller_fields(controller).tap { |fields| active_span.add(fields) }
    end

    # Sidekiq writes the same entries in the web process and in the worker.
    # The web process uses the Sidekiq logger too, for example when it
    # connects to Redis. The queue is a field of the job entries. Before
    # Rails builds its logger, the default logger of Sidekiq writes JSON
    # entries to the output of the process. Then Sidekiq uses the logger of
    # the application: the entries of Sidekiq go to the destination of the
    # log option too. The initializer runs before the after_initialize hook
    # in which Sidekiq adds its logger to the Rails logger
    # (lib/otel_logging/sidekiq_logger.rb).
    Sidekiq.logger.formatter = config.log_formatter
    Sidekiq.configure_server { |sidekiq| sidekiq[:logged_job_attributes] += ["queue"] }
    initializer "otel_logging.sidekiq_logger" do
      OtelLogging::SidekiqLogger.new(Sidekiq.default_configuration).use(Rails.logger)
    end

    # The default logger of OmniAuth writes text lines to stdout at the DEBUG
    # level. With the logger of the application, OmniAuth writes JSON entries
    # and obeys config.log_level.
    OmniAuth.config.logger = config.logger

    default_redis_url = Rails.env.test? ? "redis://localhost:6379/1" : "redis://localhost:6379/0"

    config.redis_url = ENV.fetch("REDIS_URL", default_redis_url)

    config.active_storage.queues.analysis = :active_storage_analysis
    config.active_storage.queues.purge = :active_storage_purge

    # Hierachical locales file structure
    # see https://guides.rubyonrails.org/i18n.html#configure-the-i18n-module
    config.i18n.load_path += Rails.root.glob("config/locales/**/*.{rb,yml}")

    # The frontend comes from three layers: the directory of the node
    # (CUSTOMIZATION_PATH), the frontend of the variant
    # (customization/<variant>) and the repository. docs/customization.md
    # gives the structure of a directory. The initializers fast_gettext,
    # breadcrumbs and assets use the same object.
    variants = config_for(:variants)
    config.frontend_directories =
      Frontend::Directories.new(
        node_path: ENV.fetch("CUSTOMIZATION_PATH", nil),
        variant: variants[:current],
        root: Rails.root,
        customizable_by_nodes: variants[:customizable_by_nodes].include?(variants[:current])
      )
    config.paths["app/views"].unshift(*config.frontend_directories.paths("views").map(&:to_s))
    config.i18n.load_path += config.frontend_directories.files("config/locales/**/*.{rb,yml}")

    # The images and the stylesheet of the node have no build: the application
    # sends them from the directory of the node (config/initializers/node_assets.rb
    # has the part for the views). The server is before the public files and
    # before the log entry of the request, and does not need
    # RAILS_SERVE_STATIC_FILES.
    config.node_assets = Frontend::NodeAssets.new(config.frontend_directories.node)
    config.middleware.insert_after Rack::Sendfile, Frontend::NodeAssetsServer, config.node_assets
    # As for lib/otel_logging above: the middleware is in each backtrace.
    Rails.backtrace_cleaner.add_silencer { |line| line.include?("lib/frontend/node_assets_server") }

    config.is_recommendation_panel = ActiveModel::Type::Boolean.new.cast(ENV.fetch("SHOW_RECOMMENDATION_PANEL", true))

    config.portal_base_url = ENV.fetch("PORTAL_BASE_URL", "https://eosc-portal.eu")

    config.providers_dashboard_url = ENV.fetch("PROVIDERS_DASHBOARD_URL", "https://integration.providers.sandbox.eosc-beyond.eu/")

    config.monitoring_data_enabled = ActiveModel::Type::Boolean.new.cast(ENV.fetch("MONITORING_DATA_ENABLED", false))
    config.monitoring_data_host = ENV.fetch("MONITORING_DATA_URL", "https://api.devel.argo.grnet.gr/api")
    config.monitoring_data_token = ENV.fetch("MONITORING_DATA_TOKEN",
                                             Rails.application.credentials.dig(:monitoring_data, :access_token))
    config.monitoring_data_ui_url = ENV.fetch("MONITORING_DATA_UI_URL", "https://eosc.ui.devel.argo.grnet.gr")
    config.monitoring_data_path = ENV.fetch("MONITORING_DATA_UI_PATH",
                                            "eosc/report-ar-group-details/Default/SERVICEGROUPS/")

    config.similar_services_host = ENV["SIMILAR_SERVICES_HOST"] || "http://149.156.182.238:8081"
    config.recommender_host = ENV.fetch("RECOMMENDER_HOST", nil)
    config.user_actions_target = ENV.fetch("USER_ACTIONS_TARGET", "all")
    config.recommendation_engine = ENV["RECOMMENDATION_ENGINE"] || "RL"
    config.auth_mock = ActiveModel::Type::Boolean.new.cast(ENV.fetch("AUTH_MOCK", false))

    config.eosc_commons_enabled = ActiveModel::Type::Boolean.new.cast(ENV.fetch("EOSC_COMMONS_ENABLED", true))
    config.eosc_commons_base_url = ENV.fetch("EOSC_COMMONS_BASE_URL", "https://s3.cloud.cyfronet.pl/eosc-portal-common/")
    config.eosc_commons_env = ENV.fetch("EOSC_COMMONS_ENV", "production")
    # pl's layouts switch the EOSC Commons header/footer with this flag (ApplicationHelper#enable_commons).
    config.enable_commons = ActiveModel::Type::Boolean.new.cast(ENV.fetch("ENABLE_COMMONS", true))

    config.home_page_external_links_enabled = ActiveModel::Type::Boolean.new.cast(
      ENV.fetch("HOME_PAGE_EXTERNAL_LINKS_ENABLED", false)
    )
    config.search_service_base_url = ENV.fetch("SEARCH_SERVICE_BASE_URL", "https://search.marketplace.eosc-portal.eu")
    config.search_service_research_product_endpoint = ENV.fetch("SEARCH_SERVICE_RESEARCH_PRODUCT_ENDPOINT",
                                                                "/api/web/research-product/")
    config.user_dashboard_url = ENV.fetch("USER_DASHBOARD_URL",
                                          "https://eosc-user-dashboard.docker-fid.grid.cyf-kr.edu.pl")

    config.resource_cache_ttl = ENV.fetch("ESS_RESOURCE_CACHE_TTL", "60").to_i.seconds

    # Defaults to enabled: ApplicationController#publish_user_actions_to_jms? is the
    # only reader of this flag, so flipping the default preserves today's
    # unconditional-publish behavior for any deployment that doesn't set it.
    config.mp_stomp_publisher_enabled = ActiveModel::Type::Boolean.new.cast(
      ENV.fetch("MP_STOMP_PUBLISHER_ENABLED", true)
    )

    config.eosc_helpdesk_form_link = ENV.fetch("EOSC_HELPDESK_FORM_URL",
                                               "https://helpdesk.sandbox.eosc-beyond.eu/assets/form/form.js")
    # Reply address and "Contact helpdesk" links of the provider onboarding emails (pl).
    config.helpdesk_email = ENV.fetch("MP_HELPDESK_EMAIL", "helpdesk@eosc.pl")
    # Logo of the email header; no logo when blank.
    config.mail_logo_path = ENV["MAIL_LOGO_PATH"].presence&.then { |path| Rails.root.join(path) }

    config.enable_external_search = ActiveModel::Type::Boolean.new.cast(ENV.fetch("MP_ENABLE_EXTERNAL_SEARCH", false))

    config.bos_base_url = ENV.fetch("BOS_API_URL", "http://localhost:8000")
    config.bos_api_key = ENV.fetch("BOS_API_KEY", "")
    config.bos_enabled = ActiveModel::Type::Boolean.new.cast(ENV.fetch("BOS_ENABLED", false))

    # Raises Matomo::Configuration::Error when MP_MATOMO_ENABLED is true without a valid URL and site ID.
    config.matomo = Matomo::Configuration.new(ENV)

    # Raises Credits::Configuration::Error when CREDITS_GRANT_AMOUNT or CREDITS_PERIOD_DAYS is not a whole number.
    config.credits = Credits::Configuration.new(ENV)

    config.federation_api_base_url = ENV.fetch("FEDERATION_API_BASE_URL", "http://federatedsearch.service.eosc-beyond.eu/federation/services")
    config.aggregator_type = ENV.fetch("AGGREGATOR_TYPE", "pc")
  end
end
