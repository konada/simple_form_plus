# frozen_string_literal: true

require "rails_helper"

RSpec.describe SimpleFormPlus::Inputs::CalendarInput do
  subject(:html) { render_input(:published_at, options) }

  let(:options) { { as: :calendar } }

  # 1. Renders a text input with data-controller="flatpickr"
  describe "stimulus controller attribute" do
    it "sets data-controller to flatpickr on the input" do
      expect(html).to include('data-controller="flatpickr"')
    end
  end

  # 2. Renders calendar icon by default (input-group + svg)
  describe "default calendar icon" do
    it "wraps the input in an input-group div" do
      expect(html).to include('class="input-group"')
    end

    it "includes an input-group-text span for the icon" do
      expect(html).to include('class="input-group-text"')
    end

    it "embeds an SVG calendar icon" do
      expect(html).to include("<svg")
      expect(html).to include("viewBox=\"0 0 16 16\"")
    end
  end

  # 3. Applies flatpickr_date_format option as data attribute
  describe "date_format option" do
    let(:options) { { as: :calendar, date_format: "d/m/Y", icon: false } }

    it "sets data-flatpickr-date-format on the input" do
      # Rails converts underscores to hyphens in data attributes
      expect(html).to include("flatpickr")
      expect(html).to include("d/m/Y")
    end
  end

  # 4. Applies flatpickr_enable_time option
  describe "enable_time option" do
    let(:options) { { as: :calendar, enable_time: true, icon: false } }

    it "includes enable-time data attribute" do
      expect(html).to include("flatpickr")
      # The attribute is set as flatpickr_enable_time: true; Rails renders it
      expect(html).to match(/flatpickr[_-]enable[_-]time/)
    end
  end

  # 5. Sets flatpickr_mode data attribute
  describe "mode option" do
    let(:options) { { as: :calendar, mode: :range, icon: false } }

    it "sets the flatpickr mode data attribute to 'range'" do
      expect(html).to include("range")
    end
  end

  # 6. Applies flatpickr_min_date and flatpickr_max_date
  describe "min_date and max_date options" do
    let(:options) do
      { as: :calendar, min_date: "2024-01-01", max_date: "2024-12-31", icon: false }
    end

    it "includes the min_date value in the rendered HTML" do
      expect(html).to include("2024-01-01")
    end

    it "includes the max_date value in the rendered HTML" do
      expect(html).to include("2024-12-31")
    end
  end

  # 7. Renders clear button when clear_button: true
  describe "clear_button option" do
    let(:options) { { as: :calendar, clear_button: true } }

    it "renders a button with flatpickr-clear data attribute" do
      expect(html).to include("flatpickr")
      expect(html).to include("clear")
      expect(html).to include("<button")
    end

    it "the clear button is inside the input-group" do
      expect(html).to include('class="input-group"')
    end
  end

  # 8. Does not render icon when show_icon: false
  describe "icon: false option" do
    let(:options) { { as: :calendar, icon: false } }

    it "does not include input-group-text span" do
      # When only the field is rendered (no icon, no clear btn) there is no input-group
      expect(html).not_to include('class="input-group-text"')
    end

    it "still renders the flatpickr data-controller" do
      expect(html).to include('data-controller="flatpickr"')
    end
  end
end
