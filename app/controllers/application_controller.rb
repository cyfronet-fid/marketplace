# frozen_string_literal: true

class ApplicationController < ActionController::Base
  COMMONS_ENABLED = Mp::Application.config.eosc_commons_enabled
  EXTERNAL_SEARCH_ENABLED = Mp::Application.config.enable_external_search

  include Pagy::Backend
  include Sentryable
  include Pundit::Authorization
  include Devise::StoreLocation
  include FastGettext::Translation
  include Recommendation::Followable
  include Tourable

  before_action :load_root_categories!, unless: :external_search_enabled?
  before_action :welcome_popup, :report, :set_locale, :set_gettext_locale, :action, :set_variant
  before_action :grant_credits, if: -> { request.get? && user_signed_in? && credits_enabled? }
  helper_method :turbo_frame_request?, :credits_enabled?

  protect_from_forgery

  rescue_from ActiveRecord::RecordNotFound do |_|
    redirect_back_or_to("/404")
  end

  rescue_from Pundit::NotAuthorizedError do |exception|
    redirect_to root_path(anchor: ""), alert: not_authorized_message(exception)
  end

  def tour_disabled?
    false
  end

  # pl/whitelabel's layouts call `controller.tour_disabled` without the question mark.
  def tour_disabled
    tour_disabled?
  end

  def load_root_categories!
    @root_categories = Category.roots.order(:name)
  end

  def credits_enabled?
    Mp::Application.config.credits.enabled?
  end

  def publish_user_actions_to_jms?
    Mp::Application.config.mp_stomp_publisher_enabled &&
      %w[all jms].include?(Mp::Application.config.user_actions_target)
  end

  private

  # RECAPTCHA_ENABLED (config/initializers/customization.rb) switches the widget off per deployment.
  # Without the widget, a form sends no reCAPTCHA token. Skip the verification then.
  def verify_recaptcha(*args)
    return true unless Rails.application.config.recaptcha_enabled

    super
  end

  # Templates that differ per deployment variant live next to the marketplace
  # ones as `<name>.html+pl.haml` / `<name>.html+whitelabel.haml`
  # (Action Pack variants, also honoured by ViewComponent).
  def set_variant
    request.variant = Mp::Variant.current unless Mp::Variant.marketplace?
  end

  def load_query_params_from_session
    @query_params = session[:query] || {}
  end

  def welcome_popup
    @show_welcome_modal = current_user&.show_welcome_popup || false
    current_user.update(show_welcome_popup: false) if @show_welcome_modal && !tour_disabled?
  end

  def report
    @report = Report.new
  end

  # The first signed-in page view starts the user's Credit period.
  def grant_credits
    Credits::Grant.call(current_user)
  end

  def not_authorized_message(exception)
    policy_name = exception.policy.class.to_s.underscore
    I18n.t "#{policy_name}.#{exception.query}", scope: :pundit, default: :default
  end

  def set_locale
    FastGettext.available_locales = ["en"]
    FastGettext.text_domain = "marketplace"

    FastGettext.locale = "en"
    # #if you want automatic language detection:
    #   - replace line `FastGettext.locale = "en"` with below lines:
    #     FastGettext.set_locale(params[:locale] || session[:locale] || request.env['HTTP_ACCEPT_LANGUAGE'])
    #     session[:locale] = I18n.locale = FastGettext.locale
    #   - put specific language shortcut (for example "pl") to the `FastGettext.available_locales` array above
    #   - put specific language shortcut (for example "pl") to the `FastGettext.default_available_locales`
    #     in the file `config/initializers/fast_gettext.rb`
  end

  def choose_layout
    case params[:from]
    when "backoffice_service"
      "backoffice"
    when "ordering_configuration"
      "ordering_configuration"
    else
      "application"
    end
  end

  def ensure_frame_response
    return unless Rails.env.development?

    redirect_to root_path unless turbo_frame_request?
  end

  def init_flash
    render turbo_stream: turbo_stream.replace("flash-messages", partial: "layouts/flash")
  end

  def turbo_frame_request?
    request.headers["Turbo-Frame"].present?
  end

  def action
    @action ||= action_name
  end

  def bundled
    if @service.offers.published.select(&:bundled?).present?
      @service
        .offers
        .published
        .select(&:bundled?)
        .map { |o| policy_scope(o.bundles).reject { |b| b.service.status.in?(Statusable::HIDEABLE_STATUSES) } }
        .flatten
        .uniq
    else
      []
    end
  end

  def commons_enabled?
    COMMONS_ENABLED
  end

  def external_search_enabled?
    EXTERNAL_SEARCH_ENABLED
  end
end
