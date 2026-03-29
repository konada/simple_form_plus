# frozen_string_literal: true
require "rails_helper"

RSpec.describe SimpleFormPlus::Inputs::UploaderInput do
  include FormSpecHelpers

  def html(options = {})
    render_input(:cover_image, { as: :uploader, direct_upload: false }.merge(options))
  end

  it "renders a file input" do
    expect(html).to include('type="file"')
  end

  it "adds uploader-file-input class to the input" do
    expect(html).to include("uploader-file-input")
  end

  it "wraps in a dropzone container by default" do
    expect(html).to include('data-controller="dropzone"')
    expect(html).to include('class="uploader-container"')
  end

  it "does not wrap in dropzone when drop_zone: false" do
    result = html(drop_zone: false)
    expect(result).not_to include('data-controller="dropzone"')
  end

  it "sets data-dropzone-max-files-value from max_files option" do
    expect(html(max_files: 5)).to include('data-dropzone-max-files-value="5"')
  end

  it "sets data-dropzone-accepted-files-value from accept option" do
    expect(html(accept: "image/*")).to include('data-dropzone-accepted-files-value="image/*"')
  end

  it "sets multiple attribute when multiple: true" do
    expect(html(multiple: true)).to include("multiple")
  end

  it "does not set multiple by default" do
    # multiple should not appear as a standalone flag by default
    result = html
    # file input itself should not have multiple unless requested
    expect(result).not_to match(/input[^>]+multiple="multiple"/)
  end

  it "renders preview area by default" do
    expect(html).to include("dropzone-previews")
  end

  it "does not render preview area when preview: false" do
    expect(html(preview: false)).not_to include("dropzone-previews")
  end

  it "renders drop zone label with upload icon" do
    expect(html).to include("uploader-drop-zone-label")
    expect(html).to include("uploader-icon")
  end

  it "uses custom drop_zone_text when provided" do
    expect(html(drop_zone_text: "Drop it here")).to include("Drop it here")
  end

  it "sets accept attribute on the file field when accept option given" do
    expect(html(accept: "image/*")).to include('accept="image/*"')
  end
end
