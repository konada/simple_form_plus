# frozen_string_literal: true
require "rails_helper"

RSpec.describe SimpleFormPlus::Helpers::StepsHelper do
  include FormSpecHelpers
  include SimpleFormPlus::Helpers::StepsHelper
  include ActionView::Helpers::TagHelper
  include ActionView::Helpers::CaptureHelper
  include ActionView::Helpers::OutputSafetyHelper
  include ActionView::Helpers::NumberHelper

  def output_buffer
    @output_buffer ||= ActionView::OutputBuffer.new
  end

  attr_writer :output_buffer

  describe "#simple_form_steps_progress" do
    context "with :bar style (default)" do
      it "renders a .progress element" do
        html = simple_form_steps_progress(total: 3, current: 1)
        expect(html).to include('class="progress"')
      end

      it "renders a .progress-bar element" do
        html = simple_form_steps_progress(total: 3, current: 1)
        expect(html).to include("progress-bar")
      end

      it "calculates percentage correctly (step 2 of 4 = 50%)" do
        html = simple_form_steps_progress(total: 4, current: 2)
        expect(html).to include("width: 50%")
      end

      it "calculates percentage correctly (step 3 of 3 = 100%)" do
        html = simple_form_steps_progress(total: 3, current: 3)
        expect(html).to include("width: 100%")
      end

      it "sets aria-valuenow to the percentage" do
        html = simple_form_steps_progress(total: 4, current: 2)
        expect(html).to include('aria-valuenow="50"')
      end

      it "renders the step label" do
        html = simple_form_steps_progress(total: 3, current: 2)
        expect(html).to include("form-steps-progress__label")
      end
    end

    context "with :dots style" do
      it "renders a .form-steps-dots container" do
        html = simple_form_steps_progress(steps: %w[A B C], current: 1, style: :dots)
        expect(html).to include("form-steps-dots")
      end

      it "renders one dot button per step" do
        html = simple_form_steps_progress(steps: %w[A B C], current: 1, style: :dots)
        expect(html.scan("form-steps-dot").length).to be >= 3
      end

      it "marks the current dot as active" do
        html = simple_form_steps_progress(steps: %w[A B C], current: 2, style: :dots)
        expect(html).to include("form-steps-dot--active")
      end

      it "marks prior dots as completed" do
        html = simple_form_steps_progress(steps: %w[A B C], current: 3, style: :dots)
        expect(html).to include("form-steps-dot--completed")
      end
    end

    context "with :numbered style" do
      it "renders an <ol> with form-steps-numbered class" do
        html = simple_form_steps_progress(steps: %w[A B C], current: 1, style: :numbered)
        expect(html).to include("form-steps-numbered")
        expect(html).to include("<ol")
      end

      it "renders one numbered circle per step" do
        html = simple_form_steps_progress(steps: %w[A B C], current: 1, style: :numbered)
        expect(html.scan("form-steps-numbered__circle").length).to eq(3)
      end

      it "renders step labels" do
        html = simple_form_steps_progress(steps: ["Info", "Content", "Review"], current: 1, style: :numbered)
        expect(html).to include("Info")
        expect(html).to include("Content")
        expect(html).to include("Review")
      end
    end

    context "when neither :total nor :steps given" do
      it "raises ArgumentError" do
        expect { simple_form_steps_progress(current: 1) }.to raise_error(ArgumentError)
      end
    end

    context "when :total is 0" do
      it "raises ArgumentError" do
        expect { simple_form_steps_progress(total: 0) }.to raise_error(ArgumentError)
      end
    end
  end

  describe "#simple_form_steps_nav" do
    it "renders a <nav> element" do
      html = simple_form_steps_nav(steps: %w[A B C], current: 1)
      expect(html).to include("<nav")
    end

    it "renders an <ol> inside the nav" do
      html = simple_form_steps_nav(steps: %w[A B C], current: 1)
      expect(html).to include("<ol")
    end

    it "renders one button per step" do
      html = simple_form_steps_nav(steps: %w[A B C], current: 1)
      expect(html.scan('type="button"').length).to eq(3)
    end

    it "marks the current step button with aria-current='step'" do
      html = simple_form_steps_nav(steps: %w[A B C], current: 2)
      expect(html).to include('aria-current="step"')
    end

    it "emits form-steps#goToStep Stimulus action on each button" do
      html = simple_form_steps_nav(steps: %w[A B], current: 1)
      expect(html).to include("form-steps#goToStep")
    end

    it "sets data-form-steps-number on each button" do
      html = simple_form_steps_nav(steps: %w[A B C], current: 1)
      expect(html).to include('data-form-steps-number="1"')
      expect(html).to include('data-form-steps-number="2"')
    end

    it "marks future steps as disabled when locked: true (default)" do
      html = simple_form_steps_nav(steps: %w[A B C], current: 1)
      expect(html).to include("disabled")
    end

    it "does not disable future steps when locked: false" do
      html = simple_form_steps_nav(steps: %w[A B C], current: 1, locked: false)
      expect(html).not_to include("disabled")
    end

    it "raises ArgumentError when steps array is empty" do
      expect { simple_form_steps_nav(steps: []) }.to raise_error(ArgumentError, /steps/)
    end

    it "renders step labels in the nav" do
      html = simple_form_steps_nav(steps: ["Basic Info", "Content"], current: 1)
      expect(html).to include("Basic Info")
      expect(html).to include("Content")
    end
  end
end
