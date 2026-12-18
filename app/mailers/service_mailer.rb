# frozen_string_literal: true

class ServiceMailer < ApplicationMailer
  def new_question(recipient_email, author, email, text, service)
    @service = service
    @message = text
    @author = author
    @email = email

    mail(to: recipient_email, subject: "Question about #{@service.name} service", template_name: "new_question")
  end

  def new_service(service, common_categories, common_scientific_domains, subscriber_email)
    @service = service
    @common_categories = common_categories
    @common_scientific_domains = common_scientific_domains
    logo = logo_content(@service.logo)
    attachments.inline["logo.png"] = logo if logo
    interests = []
    interests << ("categories" if @common_categories.present?) <<
      ("scientific domains" if @common_scientific_domains.present?)
    subject = "New service in your #{interests.join(" and ")} of interests"
    mail(to: subscriber_email, subject: subject, template_name: "new_service")
  end

  private

  # An email client does not show an SVG image, thus an SVG logo becomes a PNG
  # image. The email has no logo if the conversion is not possible.
  def logo_content(logo)
    return unless logo.attached? && logo.variable?

    content = File.binread(ActiveStorage::Blob.service.send(:path_for, logo.key))
    logo.content_type == Svg::RasterVariation::CONTENT_TYPE ? Svg::ConvertToPng.call(content) : content
  rescue Svg::ConvertToPng::Error => e
    Rails.logger.error "Error on processing logo of the service #{@service.id}: #{e.message}"

    nil
  end
end
