# frozen_string_literal: true

# Takes the Credit price of an Order's Offer from its user's balance. Run it in
# the database transaction that creates the Order: it raises when the price
# isn't the one the user saw or the balance is too small, so a failed charge
# leaves no Order.
class Credits::Charge < ApplicationService
  class PriceChanged < StandardError
    # The current price; nil when the Order costs no Credits any more.
    attr_reader :price

    def initialize(price:)
      @price = price
      super("The price of the Order is now #{price.inspect}")
    end
  end

  class InsufficientCredits < StandardError
    attr_reader :price, :balance

    def initialize(price:, balance:)
      @price = price
      @balance = balance
      super("The Order costs #{price} Credits, but the balance is #{balance}")
    end
  end

  # shown_price is the price the order summary showed, as it sent it back.
  def initialize(project_item, shown_price:, configuration: Mp::Application.config.credits)
    super()
    @project_item = project_item
    @shown_price = shown_price
    @configuration = configuration
  end

  def call
    # The shown price is only compared; the amount charged is the Offer's own.
    price = Credits::Pricing.order_price(@project_item, configuration: @configuration)
    raise PriceChanged.new(price:) if @shown_price.to_s != price.to_s
    return if price.nil?

    Credits::LockedBalance.call(@project_item.user, configuration: @configuration) do |balance|
      raise InsufficientCredits.new(price:, balance: balance.total) if price > balance.total

      take(balance, price)
    end
  end

  private

  # Automatic credits first: they are the ones that expire.
  def take(balance, price)
    automatic_change = -[price, balance.automatic_amount].min
    added_change = -(price + automatic_change)
    balance.update!(automatic_amount: balance.automatic_amount + automatic_change,
                    added_amount: balance.added_amount + added_change)
    CreditTransaction.create!(user_id: balance.user_id, kind: :charge, automatic_change:, added_change:,
                              balance_after: balance.total, project_item_id: @project_item.id)
  end
end
