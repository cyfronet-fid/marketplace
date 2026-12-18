# frozen_string_literal: true

require "rails_helper"
require "active_storage/service/s3_service"

RSpec.describe ServiceMailer, :backend, type: :mailer do
  context "verification" do
    let(:recipient) { create(:user) }
    let(:author) { create(:user) }
    let(:service) { create(:service) }
    let(:public_contact) { create(:public_contact, service: service, email: recipient.email) }
    let(:question) do
      Service::Question.new(text: "text message", author: author, email: author.email, service: service)
    end
    let(:mail) do
      described_class.new_question(recipient.email, question.author, question.email, question.text, service).deliver_now
    end

    it "sends verification email to service representative" do
      expect { mail }.to change { ActionMailer::Base.deliveries.count }.by(1)

      expect(mail.to).to contain_exactly(recipient.email)
    end

    it "contains author message link" do
      encoded_body = mail.body.encoded

      expect(encoded_body).to have_content("text message")
    end
  end

  context "publish" do
    let(:user) { create(:user_with_interests) }
    let(:service1) { create(:service, scientific_domains: user.scientific_domains) }
    let(:service2) { create(:service, categories: user.categories) }
    let(:new_service_mail) do
      described_class.new_service(service1, user.categories, user.scientific_domains, user.email).deliver_now
    end

    it "sends email to interested users" do
      expect { new_service_mail }.to change { ActionMailer::Base.deliveries.count }.by(1)
    end
  end

  describe "#new_service" do
    let(:user) { create(:user_with_interests) }
    let(:service) { create(:service, scientific_domains: user.scientific_domains) }
    let(:mail) { described_class.new_service(service, user.categories, user.scientific_domains, user.email) }
    let(:logo) { mail.attachments["logo.png"] }

    context "when the logo of the service is a PNG file" do
      let(:file) { Rails.root.join("spec/fixtures/files/PhenoMeNal_logo.png") }

      before { service.logo.attach(io: file.open, filename: "logo.png", content_type: "image/png") }

      it "attaches the content of the file" do
        expect(logo.body.decoded.b).to eq(file.binread)
      end
    end

    context "when the logo of the service is an SVG file" do
      let(:file) { Rails.root.join("spec/fixtures/files/PDB_logo_rect_medium.svg") }

      before { service.logo.attach(io: file.open, filename: "logo.svg", content_type: "image/svg+xml") }

      it "attaches a PNG image" do
        expect(Vips::Image.new_from_buffer(logo.body.decoded, "").get("vips-loader")).to eq("pngload_buffer")
      end
    end

    context "when the storage of the files is not a disk" do
      let(:file) { Rails.root.join("spec/fixtures/files/PhenoMeNal_logo.png") }
      let(:storage) { instance_double(ActiveStorage::Service::S3Service, download: file.binread) }

      before do
        service.logo.attach(io: file.open, filename: "logo.png", content_type: "image/png")
        allow(ActiveStorage::Blob).to receive(:service).and_return(storage)
        allow(service.logo.blob).to receive(:service).and_return(storage)
      end

      it "attaches the content of the file" do
        expect(logo.body.decoded.b).to eq(file.binread)
      end
    end

    context "when the SVG logo of the service is damaged" do
      before do
        service.logo.attach(io: StringIO.new("not an image"), filename: "logo.svg", content_type: "image/svg+xml")
      end

      it "has no logo" do
        expect(logo).to be_nil
      end
    end
  end
end
