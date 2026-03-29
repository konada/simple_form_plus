# frozen_string_literal: true
module SimpleFormPlus
  module Inputs
    # CurrencyInput renders a Bootstrap 5 input-group with a currency symbol prepend.
    #
    # Mirrors the currency input pattern commonly used in compliance and financial apps
    # (e.g. the `<div class="input-group"><span class="input-group-text">$</span>` pattern).
    #
    # Usage:
    #   f.input :amount, as: :currency
    #   f.input :contract_value, as: :currency, symbol: "€", currency: "EUR"
    #   f.input :price, as: :currency, symbol: "$", show_currency: true, step: "1"
    #   f.input :fee, as: :currency, min: 0, max: 10_000
    #
    # Options:
    #   symbol:        currency symbol prepend text (default: I18n currency unit or "$")
    #   currency:      currency code appended after the field (e.g. "USD") — only shown when show_currency: true
    #   show_currency: append ISO currency code after the field (default: false)
    #   step:          number step increment (default: "0.01")
    #   min:           minimum value
    #   max:           maximum value
    #   placeholder:   placeholder text (enabled by default for currency inputs)
    #
    class CurrencyInput < SimpleForm::Inputs::NumericInput
      enable :placeholder, :min_max

      def input(wrapper_options = nil)
        input_html_classes.unshift("currency-input")
        merged_input_options = merge_wrapper_options(input_html_options, wrapper_options)
        merged_input_options[:step] ||= options.fetch(:step, "0.01")

        field = @builder.number_field(attribute_name, merged_input_options)
        build_currency_group(field)
      end

      private

      def build_currency_group(field)
        template.content_tag(:div, class: "input-group") do
          parts = "".html_safe
          parts += template.content_tag(:span, currency_symbol, class: "input-group-text")
          parts += field
          parts += template.content_tag(:span, currency_code, class: "input-group-text") if show_currency?
          parts
        end
      end

      def currency_symbol
        options[:symbol] || I18n.t("number.currency.format.unit", default: "$")
      end

      def currency_code
        options[:currency] || "USD"
      end

      def show_currency?
        options.fetch(:show_currency, false)
      end
    end
  end
end
