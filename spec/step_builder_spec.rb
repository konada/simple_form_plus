# frozen_string_literal: true
require "rails_helper"

RSpec.describe SimpleFormPlus::StepBuilder do
  include FormSpecHelpers

  def builder_for_step(number, options = {})
    with_builder do |f|
      SimpleFormPlus::StepBuilder.new(f, number, options)
    end
  end

  describe "#number" do
    it "returns the step number" do
      expect(builder_for_step(3).number).to eq(3)
    end

    it "coerces string numbers to integer" do
      expect(builder_for_step("2").number).to eq(2)
    end
  end

  describe "#last?" do
    it "returns false by default" do
      expect(builder_for_step(1).last?).to be false
    end

    it "returns true when last: true is passed" do
      expect(builder_for_step(1, last: true).last?).to be true
    end
  end

  describe "#step_header" do
    it "returns empty string when no title or description given" do
      result = builder_for_step(1).step_header
      expect(result.to_s).to eq("")
    end

    it "renders title in h4.form-step__title when title provided" do
      s = builder_for_step(1, title: "Basic Info")
      html = s.step_header.to_s
      expect(html).to include("form-step__title")
      expect(html).to include("Basic Info")
    end

    it "renders description in p.form-step__description when provided" do
      s = builder_for_step(1, description: "Fill in the basics")
      html = s.step_header.to_s
      expect(html).to include("form-step__description")
      expect(html).to include("Fill in the basics")
    end

    it "renders both title and description when both provided" do
      s = builder_for_step(1, title: "Step One", description: "Some help text")
      html = s.step_header.to_s
      expect(html).to include("Step One")
      expect(html).to include("Some help text")
    end
  end

  describe "#step_actions" do
    it "renders a Next button by default" do
      s = builder_for_step(2)
      html = s.step_actions.to_s
      expect(html).to include("Next")
      expect(html).to include('data-action="form-steps#next"')
    end

    it "renders a Submit button on the last step" do
      s = builder_for_step(3, last: true)
      html = s.step_actions.to_s
      expect(html).to include("Submit")
      expect(html).to include('type="submit"')
    end

    it "does not render a Submit button on non-last steps" do
      s = builder_for_step(2)
      expect(s.step_actions.to_s).not_to include('type="submit"')
    end

    it "hides Back button on step 1 by default" do
      s = builder_for_step(1)
      html = s.step_actions.to_s
      expect(html).not_to include('data-action="form-steps#back"')
    end

    it "renders Back button on step 2 and beyond" do
      s = builder_for_step(2)
      html = s.step_actions.to_s
      expect(html).to include("Back")
      expect(html).to include('data-action="form-steps#back"')
    end

    it "accepts custom next_label" do
      s = builder_for_step(2)
      html = s.step_actions(next_label: "Continue").to_s
      expect(html).to include("Continue")
    end

    it "accepts custom back_label" do
      s = builder_for_step(2)
      html = s.step_actions(back_label: "Previous").to_s
      expect(html).to include("Previous")
    end

    it "accepts custom submit_label on last step" do
      s = builder_for_step(3, last: true)
      html = s.step_actions(submit_label: "Publish").to_s
      expect(html).to include("Publish")
    end

    it "applies custom next_class" do
      s = builder_for_step(2)
      html = s.step_actions(next_class: "btn btn-success").to_s
      expect(html).to include("btn btn-success")
    end

    it "can force Back button visible on step 1 via skip_back: false" do
      s = builder_for_step(1)
      html = s.step_actions(skip_back: false).to_s
      expect(html).to include('data-action="form-steps#back"')
    end
  end

  describe "delegation" do
    it "delegates input to the parent form builder" do
      s = builder_for_step(1)
      expect(s).to respond_to(:input)
    end

    it "delegates hidden_field to the parent form builder" do
      s = builder_for_step(1)
      expect(s).to respond_to(:hidden_field)
    end

    it "exposes template from the parent form builder" do
      with_builder do |f|
        s = SimpleFormPlus::StepBuilder.new(f, 1)
        expect(s.template).to eq(f.template)
      end
    end

    it "exposes object from the parent form builder" do
      post = Post.new
      with_builder(post) do |f|
        s = SimpleFormPlus::StepBuilder.new(f, 1)
        expect(s.object).to eq(post)
      end
    end
  end
end
