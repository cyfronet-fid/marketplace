# frozen_string_literal: true

# A complete, enabled set of ACCOUNTING_* variables (ADR-0008 D7). Set the
# listed Offers with accounted_offer_ids, override other entries with
# super().merge(...) in a nested context, and build Accounting::Configuration
# from it.
RSpec.shared_context "with Accounting settings" do
  let(:accounted_offer_ids) { "" }
  let(:accounting_env) do
    {
      "ACCOUNTING_ENABLED" => "true",
      "ACCOUNTING_API_URL" => "https://accounting.example.org",
      "ACCOUNTING_TOKEN_URL" => "https://proxy.example.org/auth/realms/core/protocol/openid-connect/token",
      "ACCOUNTING_CLIENT_ID" => "marketplace",
      "ACCOUNTING_CLIENT_SECRET" => "secret",
      "ACCOUNTING_PROJECT_ID" => "beyond",
      "ACCOUNTING_INSTALLATION_ID" => "installation-1",
      "ACCOUNTING_METRIC_DEFINITION_ID" => "cpu-hours",
      "ACCOUNTING_OFFER_IDS" => accounted_offer_ids
    }
  end
end
