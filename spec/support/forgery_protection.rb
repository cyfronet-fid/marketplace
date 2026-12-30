# frozen_string_literal: true

# config/environments/test.rb turns forgery protection off. Controllers and the
# OmniAuth token verifier read ActionController::Base.config, so a stub would
# not reach them: the setting is switched for the example instead.
RSpec.shared_context "with forgery protection on" do
  around do |example|
    protection = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = protection
  end
end
