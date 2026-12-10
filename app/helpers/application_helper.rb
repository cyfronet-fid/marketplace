# frozen_string_literal: true

module ApplicationHelper
  include Pagy::Frontend

  # Check if a particular controller is the current one
  #
  # args - One or more controller names to check
  #
  # Examples
  #
  #   # On TreeController
  #   current_controller?(:tree)           # => true
  #   current_controller?(:commits)        # => false
  #   current_controller?(:commits, :tree) # => true
  def current_controller?(*args)
    args.any? { |v| v.to_s.downcase == controller.controller_name }
  end

  # Check if a partcular action is the current one
  #
  # args - One or more action names to check
  #
  # Examples
  #
  #   # On Projects#new
  #   current_action?(:new)           # => true
  #   current_action?(:create)        # => false
  #   current_action?(:new, :create)  # => true
  def current_action?(*args)
    args.any? { |v| v.to_s.downcase == action_name }
  end

  def back_link_to(title, record, options = {})
    prefix = options.delete(:prefix)
    to_obj = record.persisted? ? record : record.class
    to = prefix ? [prefix, to_obj] : to_obj
    link_to(title, to, options)
  end

  def meta_robots
    if ENV["MP_INSTANCE"].present? || Rails.env.development?
      "<meta name=\"robots\" content=\"noindex, nofollow\">".html_safe
    else
      "<meta name=\"robots\" content=\"index, follow\">".html_safe
    end
  end

  def yield_content!(content_key)
    view_flow.content.delete(content_key)
  end

  def placeholder(variant, text = "Placeholder - link to about", link = about_path)
    render "layouts/placeholder", text: text, link: link, variant: variant
  end

  def eosc_commons_custom_tabs
    links = []

    if policy(%i[backoffice backoffice]).show?
      links.push({ href: backoffice_path, caption: _("Backoffice"), "data-e2e": "backoffice" })
    end
    links.push({ href: admin_path, caption: _("Admin") }) if policy(%i[admin admin]).show?
    if credits_enabled? && user_signed_in?
      links.push({ href: credits_path, caption: _("Credits"), "data-e2e": "credits" })
    end
    links.push({ href: api_docs_path, caption: "Marketplace API" })

    [id: "provider", name: "Provider", links: links].to_json
  end

  def meta_og_title_content
    ENV.fetch(
      "MP_META_TITLE",
      "I've come across the interesting EOSC resource. Please have a look when you get a chance!"
    )
  end

  def meta_og_description_content
    ENV.fetch(
      "MP_META_DESCRIPTION",
      "This scientific record comes from the EOSC Catalogue & Marketplace,
    a platform where you can browse, save, and order a wide variety of scientific resources.
    You can choose from publications, data, software, services, data sources, training materials and other.
    Explore this huge European database of science."
    )
  end

  def external_search_url(include_query: false)
    if Rails.configuration.enable_external_search && Rails.configuration.search_service_base_url.present?
      query = ""
      if include_query
        category = request.query_parameters["return_path"] || "search/all"
        search_params = CGI.unescape(request.query_parameters["search_params"] || "")
        query = "/#{category}?#{search_params}"
      end

      Rails.configuration.search_service_base_url + query
    end
  end

  def whitelabel
    Mp::Variant.whitelabel?
  end

  # pl's layouts switch the EOSC Commons header/footer with ENABLE_COMMONS.
  def enable_commons
    Mp::Application.config.enable_commons
  end

  # pl's EOSC Commons footer attributes.
  def footer_params
    if external_search_enabled
      {
        "terms-of-use": "#{external_search_url}/acceptable-use-policy",
        "privacy-policy": "#{external_search_url}/privacy-policy"
      }
    else
      {}
    end
  end

  # pl's "learn more" lead cards.
  def lead_class(card_counter, card_length)
    if card_counter.zero?
      "top"
    elsif card_counter < (card_length - 1)
      "middle"
    else
      "bottom"
    end
  end

  def render_turbo_stream_flash
    turbo_stream.replace "flash-messages", partial: "layouts/flash"
  end

  # RECAPTCHA_ENABLED (config/initializers/customization.rb) switches the widget off per deployment.
  def recaptcha_tags(options = {})
    return unless Rails.application.config.recaptcha_enabled

    super
  end

  def eosc_helpdesk_form_link
    Rails.configuration.eosc_helpdesk_form_link
  end

  def unescaped_link_to(name = nil, raw_url = nil, html_options = nil)
    parser = URI::Parser.new
    url = parser.unescape(url_target(name, raw_url))
    link_to(name, url, html_options)
  end

  def safe_external_url(url)
    uri = URI.parse(url.to_s)
    uri.to_s if uri.is_a?(URI::HTTP)
  rescue URI::InvalidURIError
    nil
  end
end
