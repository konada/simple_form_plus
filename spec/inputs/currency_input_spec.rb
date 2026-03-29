# frozen_string_literal: true

require "rails_helper"

RSpec.describe SimpleFormPlus::Inputs::CurrencyInput do
  subject(:html) { render_input(:price, options) }

  let(:options) { { as: :currency } }

  # 1. Renders a number input (type="number")
  describe "input type" do
    it "renders a number input element" do
      expect(html).to include('type="number"')
    end

    it "does not set a Stimulus data-controller" do
      expect(html).not_to include('data-controller')
    end
  end

  # 2. Renders default $ symbol prepended
  describe "default currency symbol" do
    it "renders the $ symbol in an input-group-text span" do
      expect(html).to include('class="input-group-text"')
      expect(html).to include("$")
    end
  end

  # 3. Renders custom symbol when currency_symbol: "€" passed
  # (the option key in the source is :symbol)
  describe "custom symbol option" do
    let(:options) { { as: :currency, symbol: "€" } }

    it "renders the custom € symbol" do
      expect(html).to include("€")
    end

    it "does not render the default $ symbol" do
      expect(html).not_to include("$")
    end
  end

  # 4. Renders currency code when show_currency: true
  describe "show_currency option" do
    let(:options) { { as: :currency, show_currency: true } }

    it "appends a span with the currency code" do
      # Default code is USD
      expect(html).to include("USD")
    end

    it "renders two input-group-text spans (symbol + code)" do
      expect(html.scan('class="input-group-text"').size).to eq(2)
    end
  end

  # 5. Sets step attribute to 0.01 by default
  describe "default step attribute" do
    it "sets step to 0.01 on the number input" do
      expect(html).to include('step="0.01"')
    end
  end

  # 6. Wraps in Bootstrap input-group
  describe "Bootstrap input-group wrapper" do
    it "wraps the field in a div with class input-group" do
      expect(html).to include('class="input-group"')
    end
  end
end
