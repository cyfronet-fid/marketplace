# frozen_string_literal: true

# The Problem schema of the Backoffice API Contract, from a WebApi::Problem.
# detail and errors are left out when the problem has none.
class WebApi::ProblemSerializer
  include Alba::Resource

  attributes :type, :title, :status
  attributes :detail, if: proc { |problem| !problem.detail.nil? }

  many :errors, if: proc { |problem| problem.errors.any? } do
    attributes :pointer, :code, :detail
  end
end
