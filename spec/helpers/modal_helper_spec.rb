# frozen_string_literal: true
require "rails_helper"

RSpec.describe SimpleFormPlus::Helpers::ModalHelper do
  include FormSpecHelpers
  include SimpleFormPlus::Helpers::ModalHelper
  include ActionView::Helpers::TagHelper
  include ActionView::Helpers::CaptureHelper
  include ActionView::Helpers::OutputSafetyHelper

  # ActionView helpers need an output_buffer
  def output_buffer
    @output_buffer ||= ActionView::OutputBuffer.new
  end

  attr_writer :output_buffer

  describe "#simple_modal" do
    it "raises ArgumentError when :id is missing" do
      expect { simple_modal(title: "Test") {} }.to raise_error(ArgumentError, /:id/)
    end

    it "renders an element with the modal class and given id" do
      html = simple_modal(id: "my-modal") { "" }
      expect(html).to include('id="my-modal"')
      expect(html).to include('class="modal fade"')
    end

    it "renders the title in .modal-title" do
      html = simple_modal(id: "test-modal", title: "Hello") { "" }
      expect(html).to include('class="modal-title"')
      expect(html).to include("Hello")
    end

    it "renders a close button when closable: true (default)" do
      html = simple_modal(id: "m1") { "" }
      expect(html).to include('data-bs-dismiss="modal"')
      expect(html).to include('class="btn-close"')
    end

    it "does not render a close button when closable: false" do
      html = simple_modal(id: "m1", closable: false) { "" }
      expect(html).not_to include('class="btn-close"')
    end

    it "applies modal-lg class when size: :lg" do
      html = simple_modal(id: "m1", size: :lg) { "" }
      expect(html).to include("modal-lg")
    end

    it "applies modal-dialog-centered when centered: true" do
      html = simple_modal(id: "m1", centered: true) { "" }
      expect(html).to include("modal-dialog-centered")
    end

    it "applies modal-dialog-scrollable when scrollable: true" do
      html = simple_modal(id: "m1", scrollable: true) { "" }
      expect(html).to include("modal-dialog-scrollable")
    end

    it "applies modal-fullscreen when fullscreen: true" do
      html = simple_modal(id: "m1", fullscreen: true) { "" }
      expect(html).to include("modal-fullscreen")
    end

    it "applies breakpoint fullscreen class when fullscreen: :lg" do
      html = simple_modal(id: "m1", fullscreen: :lg) { "" }
      expect(html).to include("modal-fullscreen-lg-down")
    end

    it "sets data-bs-backdrop when backdrop: 'static'" do
      html = simple_modal(id: "m1", backdrop: "static") { "" }
      expect(html).to include('data-bs-backdrop="static"')
    end

    it "renders block content in the modal body" do
      html = simple_modal(id: "m1") { "<p>Body text</p>".html_safe }
      expect(html).to include("Body text")
      expect(html).to include('class="modal-body"')
    end

    it "sets aria-labelledby referencing the title element id" do
      html = simple_modal(id: "my-modal", title: "Test") { "" }
      expect(html).to include('aria-labelledby="my-modal-title"')
    end
  end

  describe "#modal_trigger" do
    it "raises ArgumentError when :target is missing" do
      expect { modal_trigger("Open") }.to raise_error(ArgumentError, /:target/)
    end

    it "renders a button with data-bs-toggle='modal'" do
      html = modal_trigger("Open", target: "#my-modal")
      expect(html).to include('data-bs-toggle="modal"')
    end

    it "sets data-bs-target to the given selector" do
      html = modal_trigger("Open", target: "#my-modal")
      expect(html).to include('data-bs-target="#my-modal"')
    end

    it "renders a <button> by default" do
      html = modal_trigger("Open", target: "#m")
      expect(html).to include("<button")
    end

    it "renders an <a> tag when tag: :a specified" do
      html = modal_trigger("Open", target: "#m", tag: :a)
      expect(html).to include("<a")
    end

    it "renders block content as label" do
      html = modal_trigger(target: "#m") { "Custom <strong>label</strong>".html_safe }
      expect(html).to include("Custom")
    end

    it "applies given CSS class" do
      html = modal_trigger("Open", target: "#m", class: "btn btn-primary")
      expect(html).to include("btn btn-primary")
    end
  end

  describe "#modal_dismiss" do
    it "renders a button with data-bs-dismiss='modal'" do
      html = modal_dismiss
      expect(html).to include('data-bs-dismiss="modal"')
    end

    it "renders default Close label" do
      html = modal_dismiss
      expect(html).to include("Close")
    end

    it "renders custom label when provided" do
      html = modal_dismiss("Cancel")
      expect(html).to include("Cancel")
    end

    it "sets type='button'" do
      html = modal_dismiss
      expect(html).to include('type="button"')
    end
  end

  describe "#modal_footer" do
    it "renders a div with modal-footer class" do
      html = modal_footer { "actions".html_safe }
      expect(html).to include('class="modal-footer"')
    end

    it "merges additional classes" do
      html = modal_footer(class: "text-end") { "" }
      expect(html).to include("text-end")
      expect(html).to include("modal-footer")
    end
  end
end
