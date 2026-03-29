# frozen_string_literal: true

require "rails_helper"

RSpec.describe SimpleFormPlus::Inputs::ToggleInput do
  subject(:html) { render_input(:active, options) }

  let(:options) { { as: :toggle } }

  # 1. Renders checkbox with form-check-input class
  describe "checkbox CSS class" do
    it "renders a checkbox input with form-check-input class" do
      expect(html).to include('type="checkbox"')
      expect(html).to include("form-check-input")
    end
  end

  # 2. Renders wrapper with form-check form-switch classes
  describe "wrapper classes" do
    it "wraps the checkbox in a div with form-check and form-switch classes" do
      expect(html).to include("form-check")
      expect(html).to include("form-switch")
    end
  end

  # 3. Renders hidden field for unchecked state
  describe "hidden field" do
    it "renders a hidden input to handle unchecked state" do
      expect(html).to include('type="hidden"')
    end
  end

  # 4. Renders label alongside the toggle
  describe "label rendering" do
    it "renders a label element for the toggle" do
      expect(html).to include("<label")
    end
  end

  # 5. Applies size: :lg option adding form-switch-lg class
  describe "size option" do
    let(:options) { { as: :toggle, size: :lg } }

    it "adds form-switch-lg class to the wrapper" do
      expect(html).to include("form-switch-lg")
    end
  end

  # 6. Applies reverse: true adding form-check-reverse class
  describe "reverse option" do
    let(:options) { { as: :toggle, reverse: true } }

    it "adds form-check-reverse class to the wrapper" do
      expect(html).to include("form-check-reverse")
    end
  end
end
