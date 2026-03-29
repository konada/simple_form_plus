# frozen_string_literal: true

require "rails_helper"

RSpec.describe SimpleFormPlus::Inputs::SlugInput do
  subject(:html) { render_input(:slug, options) }

  let(:options) { { as: :slug, source: :title } }

  # 1. Renders text input with data-controller="slug"
  describe "stimulus controller attribute" do
    it "sets data-controller to slug on the input" do
      expect(html).to include('data-controller="slug"')
    end
  end

  # 2. Resolves source field to title by default (source: :title)
  describe "source field id" do
    it "sets the slug-source data attribute to the expected DOM id" do
      # source_field_id builds "post_title"
      expect(html).to include("post_title")
    end
  end

  # 3. Uses explicit slug_source: :body option
  describe "explicit source option" do
    let(:options) { { as: :slug, source: :body } }

    it "sets the slug-source data attribute to post_body" do
      expect(html).to include("post_body")
    end
  end

  # 4. Sets input as readonly by default
  describe "readonly by default" do
    it "renders the input with readonly attribute" do
      expect(html).to include("readonly")
    end
  end

  # 5. Allows editing when allow_edit: true
  describe "allow_edit option" do
    let(:options) { { as: :slug, source: :title, allow_edit: true } }

    it "does not set readonly on the input" do
      expect(html).not_to include("readonly")
    end
  end

  # 6. Renders prefix when slug_prefix: "/posts/" given
  # (the option key is :prefix per the source)
  describe "prefix option" do
    let(:options) { { as: :slug, source: :title, prefix: "/posts/" } }

    it "wraps in an input-group" do
      expect(html).to include('class="input-group"')
    end

    it "renders the prefix text in a slug-prefix span" do
      expect(html).to include("slug-prefix")
      expect(html).to include("/posts/")
    end
  end

  # 7. Raises ArgumentError when no source field found on model
  describe "missing source option" do
    it "raises ArgumentError when :source is not provided" do
      expect {
        render_input(:slug, as: :slug)
      }.to raise_error(ArgumentError, /SlugInput requires a :source option/)
    end
  end
end
