# frozen_string_literal: true

class Services::SummariesController < Services::ApplicationController
  before_action :ensure_in_session!

  def show
    if prev_visible_step.valid?
      @step = step(session[session_key])
      setup_show_variables!
    else
      redirect_to url_for([@service, prev_visible_step_key]), alert: prev_visible_step.error
    end
  end

  def create
    @step = step(summary_params)
    @bundle_params = session[session_key][:bundled_parameters] || []

    if @step.valid? & verify_recaptcha(model: @step, attribute: :verified_recaptcha)
      do_create(@step.project_item, @bundle_params)
    else
      setup_show_variables!
      render :show, status: :unprocessable_entity, alert: @step.error
    end
  end

  private

  def next_title
    @offer.orderable? ? _("Send access request") : _("Pin!")
  end

  def do_create(project_item_template, bundle_params)
    authorize(project_item_template)

    project_item = ProjectItem::Create.new(project_item_template, message_text,
                                           bundle_params: bundle_params, shown_credit_price: params[:credit_price]).call

    if project_item.persisted?
      session.delete(session_key)
      session.delete(:selected_project)
      send_user_action
      Matomo::PendingEvents.new(flash).add(category: "Service", action: "AddToProject", name: project_item.service.pid)
      notice = project_item.orderable? ? "Offer ordered successfully" : "Offer pinned successfully"
      flash[:notice] = notice
      redirect_to project_service_path(project_item.project, project_item)
    else
      flash[:alert] = "Service request configuration is invalid"
      redirect_to url_for([@service, prev_visible_step_key]), alert: "Service request configuration is invalid"
    end
  rescue Credits::Charge::PriceChanged => e
    render_again(price_changed_message(e.price))
  rescue Credits::Charge::InsufficientCredits => e
    render_again(_("This Order costs %{price}, but your balance is %{balance}.") %
                   { price: helpers.credit_amount(e.price), balance: helpers.credit_amount(e.balance) })
  end

  def price_changed_message(price)
    if price
      _("The price of this Order has changed to %{price}. Please confirm the Order again.") %
        { price: helpers.credit_amount(price) }
    else
      _("This Order no longer costs Credits. Please confirm the Order again.")
    end
  end

  def render_again(alert)
    flash.now[:alert] = alert
    setup_show_variables!
    render :show, status: :unprocessable_content
  end

  def step_key
    :summary
  end

  def summary_params
    session[session_key].merge(params.require(:customizable_project_item).permit(:project_id, :additional_comment))
  end

  def setup_show_variables!
    @projects = policy_scope(current_user.projects.active)
    @offer = @step.offer
    @bundle = @step.bundle
    @bundle_params = session[session_key][:bundled_parameters] || []
    # Sent back with the Order, so a user never pays a price they haven't seen.
    @credit_price = Credits::Pricing.order_price(@step.project_item)
    @credit_balance = current_user.credit_balance&.total || 0
  end

  def message_text
    params[:customizable_project_item][:additional_comment]
  end

  def project_item_template
    CustomizableProjectItem.new(session[session_key])
  end

  def send_user_action
    return if Mp::Application.config.recommender_host.nil?

    source_id = SecureRandom.uuid

    request_body = {
      timestamp: Time.now.utc.iso8601,
      source: JSON.parse(@recommendation_previous),
      target: {
        page_id: polymorphic_url(@service, routing_type: :path),
        visit_id: source_id
      },
      action: {
        order: true,
        type: "button",
        text: ""
      },
      user_id: current_user.id,
      unique_id: cookies[:client_uid],
      client_id: "marketplace"
    }

    if %w[all recommender_lib].include? Mp::Application.config.user_actions_target
      Probes::ProbesJob.perform_later(request_body.to_json)
    end

    Jms::PublishJob.perform_later(request_body.to_json, :user_actions) if publish_user_actions_to_jms?
  end
end
