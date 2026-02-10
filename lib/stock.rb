class Stock
  attr_reader :code, :current_price

  ##
  # @param [String] code represents a unique stock name
  # @param [Numeric] price current price of stock
  ##
  def initialize(code, price)
    raise ArgumentError, "code should not be empty" if code.to_s.empty?

    @code = code.to_s
    self.current_price = price
  end

  ##
  # current_price= allows you to modify the current share price
  #
  # @param [Numeric] price represent stock price
  ##
  def current_price=(price)
    raise ArgumentError, "price should be numeric" unless price.is_a?(Numeric)
    raise ArgumentError, "current price should be less or equal to zero" if price.negative?

    @current_price = price
  end
end
