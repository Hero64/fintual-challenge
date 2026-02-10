# frozen_string_literal: true

require "minitest/spec"
require_relative "../lib/stock"

describe Stock do
  it "should fail when it receives an empty code" do
    _ { Stock.new("", 1000) }.must_raise ArgumentError
  end

  it "should fail when it receives a not numeric price" do
    _ { Stock.new("AMZN", "price error") }.must_raise ArgumentError
  end

  it "should fail when it receives a prices lower than zero" do
    _ { Stock.new("AMZN", -1000) }.must_raise ArgumentError
  end

  it "should exist current_prices get and set methods" do
    amzn_stock = Stock.new("AMZN", 1000)

    _(amzn_stock.methods).must_include :current_price
    _(amzn_stock.methods).must_include :current_price=
  end

  it "should set current price" do
    amzn_stock = Stock.new("AMZN", 1000)

    _(amzn_stock.current_price).must_equal 1000
    amzn_stock.current_price = 1200

    _(amzn_stock.current_price).must_equal 1200
  end
end
