# frozen_string_literal: true

module Credits
  # A coordinator's Credit adjustment as entered in the backoffice: a whole
  # number of Credits other than zero, negative for a deduction, and a reason.
  # #save makes it through Credits::Adjustment, which alone can tell whether a
  # deduction fits the balance, since it holds the balance locked.
  class AdjustmentForm
    include ActiveModel::Model
    include ActiveModel::Attributes

    # Keeps balances far from the limit of their integer columns.
    MAX_AMOUNT = 1_000_000

    # Kept as sent, so the validation sees "1.5" rather than the 1 an integer
    # attribute would read it as.
    attribute :amount
    attribute :reason, :string

    attr_reader :user

    validates :amount, presence: true
    validates :amount, numericality: { only_integer: true, other_than: 0, in: -MAX_AMOUNT..MAX_AMOUNT },
                       allow_blank: true
    validates :reason, presence: true

    def self.model_name
      ActiveModel::Name.new(self, nil, "CreditAdjustment")
    end

    def initialize(user:, coordinator:, **attributes)
      super(**attributes)
      @user = user
      @coordinator = coordinator
    end

    def save
      return false if invalid?
      return true if Credits::Adjustment.call(user, amount: Integer(amount.to_s, 10), reason: reason.strip,
                                                    coordinator: @coordinator)

      errors.add(:amount, :larger_than_balance)
      false
    end
  end
end
