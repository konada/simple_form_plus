# frozen_string_literal: true

require "action_view"
require "action_pack"
require "action_controller"
require "active_model"
require "simple_form"

# ---------------------------------------------------------------------------
# Minimal Rails application stub (required before loading simple_form_plus
# so the Railtie does not blow up looking for Rails::Application).
# ---------------------------------------------------------------------------
require "rails"
require "rails/railtie"

module TestApp
  class Application < Rails::Application
    config.eager_load           = false
    config.secret_key_base      = "test_secret_key_base_for_specs_only"
    config.active_support.deprecation = :silence
    config.log_level = :fatal
  end
end

# Boot the minimal app so Railties can fire
TestApp::Application.initialize! unless TestApp::Application.initialized?

require "simple_form_plus"

# ---------------------------------------------------------------------------
# Manually wire up what the Railtie does at boot time, since we skipped the
# normal Rails boot pipeline.
# ---------------------------------------------------------------------------
SimpleForm.setup do |config|
  config.custom_inputs_namespaces ||= []
  config.custom_inputs_namespaces << "SimpleFormPlus::Inputs" unless
    config.custom_inputs_namespaces.include?("SimpleFormPlus::Inputs")
end

SimpleForm::FormBuilder.include(SimpleFormPlus::FormBuilderExtensions)

ActionView::Base.include(SimpleFormPlus::Helpers::ModalHelper)
ActionView::Base.include(SimpleFormPlus::Helpers::StepsHelper)

# ---------------------------------------------------------------------------
# Plain-Ruby model used across all input specs
# ---------------------------------------------------------------------------
class Post
  include ActiveModel::Model
  include ActiveModel::AttributeMethods

  ATTRS = %i[id title body slug price active tags published_at cover_image].freeze

  attr_accessor(*ATTRS)

  def self.human_attribute_name(attr, _opts = {})
    attr.to_s.humanize
  end

  def self.validators_on(_attr)
    []
  end

  def persisted?
    false
  end

  def to_key
    nil
  end

  def to_model
    self
  end

  def to_param
    nil
  end

  def model_name
    ActiveModel::Name.new(self.class, nil, "Post")
  end
end

# ---------------------------------------------------------------------------
# Helper module included in every example group that needs HTML rendering.
# ---------------------------------------------------------------------------
module FormSpecHelpers
  # Returns an ActionView::Base instance with the helpers we need.
  def template
    @template ||= begin
      lookup_ctx = ActionView::LookupContext.new([])
      av = ActionView::Base.with_empty_template_cache.new(lookup_ctx, {}, nil)
      av
    end
  end

  # Build a SimpleForm::FormBuilder for the given object and yield it.
  def with_builder(object = Post.new, url: "/posts", &block)
    builder = SimpleForm::FormBuilder.new(
      object.model_name.param_key,
      object,
      template,
      {}
    )
    block ? block.call(builder) : builder
  end

  # Render a single SimpleForm input and return the raw HTML string.
  #
  #   render_input(:published_at, as: :calendar, icon: false)
  #
  def render_input(attribute, options = {})
    with_builder do |f|
      f.input(attribute, options).to_s
    end
  end
end

# ---------------------------------------------------------------------------
# RSpec configuration
# ---------------------------------------------------------------------------
RSpec.configure do |config|
  config.include FormSpecHelpers
end
