# frozen_string_literal: true

require_relative "boot"

require "rails/all"
require "humanize"
require_relative "../lib/matomo/configuration"
require_relative "../lib/accounting/configuration"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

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

    # lib/matomo and lib/accounting are required above: config.matomo and
    # config.accounting are built before autoloading.
    # config/environments/production.rb and config/puma.rb require
    # lib/otel_logging: the log formatter is built before autoloading.
    config.autoload_lib(ignore: %w[accounting assets matomo otel_logging tasks versions])

    default_redis_url = Rails.env.test? ? "redis://localhost:6379/1" : "redis://localhost:6379/0"

    config.redis_url = ENV.fetch("REDIS_URL", default_redis_url)

    config.active_storage.queues.analysis = :active_storage_analysis
    config.active_storage.queues.purge = :active_storage_purge

    # Hierachical locales file structure
    # see https://guides.rubyonrails.org/i18n.html#configure-the-i18n-module
    config.i18n.load_path += Rails.root.glob("config/locales/**/*.{rb,yml}")

    # Views and locales customization
    # The dir structure pointed by `$CUSTOMIZATION_PATH` should looks as follow:
    #   - views          // custom views
    #   - javascript     // custom scss files (see `config/webpack/environment.js`)
    #   - config/locales // custom locales

    config.is_recommendation_panel = ActiveModel::Type::Boolean.new.cast(ENV.fetch("SHOW_RECOMMENDATION_PANEL", true))
    if ENV["CUSTOMIZATION_PATH"].present?
      config.paths["app/views"].unshift(File.join(ENV["CUSTOMIZATION_PATH"], "views"))
      config.i18n.load_path +=
        Dir[Pathname.new(ENV["CUSTOMIZATION_PATH"]).join("config", "locales", "**", "*.{rb,yml}")]
    end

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

    # Raises Accounting::Configuration::Error when ACCOUNTING_ENABLED is true with malformed settings.
    config.accounting = Accounting::Configuration.new(ENV)

    config.federation_api_base_url = ENV.fetch("FEDERATION_API_BASE_URL", "http://federatedsearch.service.eosc-beyond.eu/federation/services")
    config.aggregator_type = ENV.fetch("AGGREGATOR_TYPE", "pc")
  end
end
