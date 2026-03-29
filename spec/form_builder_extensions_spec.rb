# frozen_string_literal: true
require "rails_helper"

RSpec.describe SimpleFormPlus::FormBuilderExtensions do
  include FormSpecHelpers

  it "adds #step to SimpleForm::FormBuilder" do
    expect(SimpleForm::FormBuilder.instance_methods).to include(:step)
  end

  describe "f.step" do
    it "raises ArgumentError when no block given" do
      with_builder do |f|
        expect { f.step(1) }.to raise_error(ArgumentError, /block/)
      end
    end

    it "wraps content in a .form-step div" do
      html = with_builder do |f|
        f.step(1) { |_s| "content".html_safe }
      end.to_s
      expect(html).to include("form-step")
    end

    it "sets data-form-steps-target='step'" do
      html = with_builder do |f|
        f.step(1) { |_s| "" }
      end.to_s
      expect(html).to include('data-form-steps-target="step"')
    end

    it "sets data-form-step-number to the step number" do
      html = with_builder do |f|
        f.step(2) { |_s| "" }
      end.to_s
      expect(html).to include('data-form-step-number="2"')
    end

    it "adds form-step--active class to step 1" do
      html = with_builder do |f|
        f.step(1) { |_s| "" }
      end.to_s
      expect(html).to include("form-step--active")
    end

    it "does not add form-step--active to step 2" do
      html = with_builder do |f|
        f.step(2) { |_s| "" }
      end.to_s
      expect(html).not_to include("form-step--active")
    end

    it "hides non-first steps with inline style" do
      html = with_builder do |f|
        f.step(2) { |_s| "" }
      end.to_s
      expect(html).to include("display: none")
    end

    it "yields a SimpleFormPlus::StepBuilder instance" do
      yielded = nil
      with_builder do |f|
        f.step(1) { |s| yielded = s }
      end
      expect(yielded).to be_a(SimpleFormPlus::StepBuilder)
    end

    it "renders step header when title: option given" do
      html = with_builder do |f|
        f.step(1, title: "My Title") { |_s| "" }
      end.to_s
      expect(html).to include("My Title")
      expect(html).to include("form-step__title")
    end

    it "does not render step header when no title or description" do
      html = with_builder do |f|
        f.step(1) { |_s| "" }
      end.to_s
      expect(html).not_to include("form-step__header")
    end

    it "captures block output inside the step div" do
      html = with_builder do |f|
        f.step(1) { |_s| "hello world".html_safe }
      end.to_s
      expect(html).to include("hello world")
    end
  end
end
