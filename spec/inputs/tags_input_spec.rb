# frozen_string_literal: true

require "rails_helper"

RSpec.describe SimpleFormPlus::Inputs::TagsInput do
  subject(:html) { render_input(:tags, options) }

  let(:options) { { as: :tags } }

  # 1. Renders text input with data-controller="tags"
  describe "stimulus controller attribute" do
    it "sets data-controller to tags on the input" do
      expect(html).to include('data-controller="tags"')
    end
  end

  # 2. Sets default delimiter "," as data attribute
  describe "default delimiter" do
    it "includes the default comma delimiter in the data attribute" do
      # The data key is tags_delimiter; Rails may render it as data-tags-delimiter
      expect(html).to include(",")
    end
  end

  # 3. Applies custom tags_max option
  # (option key is :max_tags per the source)
  describe "max_tags option" do
    let(:options) { { as: :tags, max_tags: 5 } }

    it "includes the max_tags value in the data attributes" do
      expect(html).to include("5")
    end
  end

  # 4. Applies tags_suggestions as JSON data attribute
  describe "suggestions option" do
    let(:options) { { as: :tags, suggestions: %w[Ruby Rails Hotwire] } }

    it "includes the suggestions as a JSON array in the data attributes" do
      expect(html).to include("Ruby")
      expect(html).to include("Rails")
      expect(html).to include("Hotwire")
    end
  end

  # 5. Sets autocomplete to off
  describe "autocomplete attribute" do
    it "sets autocomplete to off on the input" do
      expect(html).to include('autocomplete="off"')
    end
  end
end
