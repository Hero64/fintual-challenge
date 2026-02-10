# frozen_string_literal: true

require "minitest/spec"
require_relative "../lib/portfolio"
require_relative "../lib/stock"

describe Portfolio do
  AMZN = Stock.new("AMZN", 1000)
  APPL = Stock.new("APPL", 1500)
  META = Stock.new("META", 400)

  describe "buy_stocks" do
    it "should add new stock when calls buy method" do
      portfolio = Portfolio.new()
      portfolio.buy_stocks(AMZN, 2)

      _(portfolio.stocks).must_equal({
        "AMZN" => {
          stock: AMZN,
          quantity: 2,
        },
      })
    end

    it "should add stocks with floating values" do
      portfolio = Portfolio.new()
      portfolio.buy_stocks(AMZN, 0.5)

      _(portfolio.stocks).must_equal({
        "AMZN" => {
          stock: AMZN,
          quantity: 0.5,
        },
      })
    end
  end

  describe "sold_stocks" do
    it "should remove stocks when calls sold method" do
      portfolio = Portfolio.new()
      portfolio.buy_stocks(AMZN, 2)
      portfolio.sold_stocks(AMZN, 1)

      _(portfolio.stocks).must_equal({
        "AMZN" => {
          stock: AMZN,
          quantity: 1,
        },
      })
    end

    it "should fail when selling stock that does not exist" do
      portfolio = Portfolio.new()

      _ { portfolio.sold_stocks(AMZN, 1) }.must_raise KeyError
    end
  end

  describe "rebalance" do
    it "should return the stocks that should be sold and bought" do
      portfolio = Portfolio.new()
      portfolio.buy_stocks(AMZN, 20)
      portfolio.buy_stocks(APPL, 20)
      portfolio.buy_stocks(META, 10)

      portfolio.allocated_stocks = {
        "AMZN" => 50,
        "APPL" => 20,
        "META" => 30,
      }

      _(portfolio.rebalance).must_equal(
        [
          { code: "AMZN", quantity: 5.0, action: "buy" },
          { code: "APPL", quantity: 10.0, action: "sell" },
          { code: "META", quantity: 5.0, action: "buy" },
        ]
      )
    end

    it "should return an empty array with balanced portfolio" do
      portfolio = Portfolio.new()
      portfolio.buy_stocks(AMZN, 20)
      portfolio.buy_stocks(APPL, 20)
      portfolio.allocated_stocks = {
        "AMZN" => 50,
        "APPL" => 50,
      }
      _(portfolio.rebalance).must_equal([])
    end

    it "should validate rebalance value is a hash" do
      portfolio = Portfolio.new()

      _ { portfolio.rebalance(1) }.must_raise ArgumentError
    end

    it "should validate that the elements have a value between 0 and 100" do
      portfolio = Portfolio.new()

      _ {
        portfolio.rebalance({
          "AMZN" => 150,
        })
      }.must_raise
    end

    it "should validate that the sum of all values must equal 100" do
      portfolio = Portfolio.new()

      _ {
        portfolio.rebalance({
          "AMZN" => 40,
          "APPL" => 50,
        })
      }.must_raise
    end
  end

  describe "total" do
    it "should obtain the total value of the portfolio" do
      portfolio = Portfolio.new()

      portfolio.buy_stocks(AMZN, 2)
      portfolio.buy_stocks(APPL, 1)

      _(portfolio.total).must_equal 3500
    end
  end

  describe "balanced?" do
    it "should return if the portfolio is balanced" do
      portfolio = Portfolio.new()

      portfolio.buy_stocks(AMZN, 2)
      portfolio.buy_stocks(APPL, 2)

      portfolio.allocated_stocks = { "AMZN" => 50, "APPL" => 50 }
      _(portfolio.balanced?).must_equal true
    end

    it "should fail when it does not have allocated_stocks" do
      portfolio = Portfolio.new()

      portfolio.buy_stocks(AMZN, 2)
      portfolio.buy_stocks(APPL, 2)

      _ { portfolio.balanced? }.must_raise
    end
  end
end
