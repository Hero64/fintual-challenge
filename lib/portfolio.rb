##
# Portfolio allows you to manage and evaluate stocks
##
class Portfolio
  attr_reader :stocks

  def initialize()
    @stocks = {}
    @allocated_stocks = {}
  end

  ##
  # buy_stocks allows you to add a quantity of stock to the portfolio.
  # If the stock already exists, it adds the new value to the previous one.
  #
  # @param [Stock] instance of the stock class
  # @param [Numeric] quantity of stock to buy
  ##
  def buy_stocks(stock, quantity)
    validate_stocks stock, quantity

    unless @stocks.has_key? stock.code
      @stocks[stock.code] = {
        stock: stock,
        quantity: 0,
      }
    end

    @stocks[stock.code][:quantity] += quantity
  end

  ##
  # sold_stocks allows you to remove stocks from the portfolio
  #
  # @param [Stock] instance of the stock class
  # @param [Numeric] quantity of stock to sold
  ##
  def sold_stocks(stock, quantity)
    validate_stocks stock, quantity
    raise KeyError, "The stock does not exist, please add it first" unless @stocks.has_key? stock.code

    @stocks[stock.code][:quantity] -= quantity
  end

  ##
  # allocated_stocks= set list of allocated_stocks
  #
  # @param [Hash<String, Numeric>] allocated_stocks is a hash with code has key and percentage has value, percentage should be in a number from 0 to 100 accept decimals
  ##
  def allocated_stocks=(allocated_stocks)
    # verify that a hash is received
    raise ArgumentError, "allocated_stocks should be a hash" unless allocated_stocks.instance_of? Hash

    total_percentage = allocated_stocks.values.sum do |value|
      # validate that the elements are between 0 and 100
      raise "allocated stocks should be between 0 and 100" if value < 0 || value > 100
      value
    end

    # validates that the sum of all elements is 100%
    raise "percentage total should be 100%" unless total_percentage == 100

    @allocated_stocks = allocated_stocks
  end

  ##
  # rebalance calculates how many stocks should be bought and sold, providing a plan of action to be taken
  #
  # @return [Array]
  ##
  def rebalance
    validate_allocated_stocks
    allocated = @allocated_stocks.clone

    total = 0
    @stocks.each do |key, value|
      allocated[key] = 0 unless allocated.has_key? key
      total += value[:quantity]
    end

    balance_result = []
    allocated.each do |key, value|
      difference = (total * value.to_f / 100) - @stocks[key][:quantity] || 0

      case
      when difference > 0
        balance_result.append({ code: key, quantity: difference, action: "buy" })
      when difference < 0
        balance_result.append({ code: key, quantity: difference.abs, action: "sell" })
      end
    end

    balance_result
  end

  ##
  # total calculates the actual value of the portfolio
  #
  # @return [Numeric]
  ##
  def total
    @stocks.values.sum do |stock_quantity|
      stock_quantity[:stock].current_price * stock_quantity[:quantity]
    end
  end

  ##
  # verify that the portfolio is balanced
  #
  # @return [boolean]
  ##
  def balanced?
    validate_allocated_stocks

    rebalance.empty?
  end

  private

  def validate_stocks(stock, quantity)
    raise ArgumentError, "stock should be instance of #{Stock.class}" unless stock.instance_of? Stock
    raise ArgumentError, "total should be great or equal to zero" if quantity < 0
  end

  def validate_allocated_stocks
    raise "add an allocated_stock before checking if it is balanced" if @allocated_stocks.keys.length.zero?
  end
end
