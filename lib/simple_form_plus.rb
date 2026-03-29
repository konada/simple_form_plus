# frozen_string_literal: true
require "simple_form"

require "simple_form_plus/version"

module SimpleFormPlus
  extend ActiveSupport::Autoload

  autoload :FormBuilderExtensions
  autoload :StepBuilder

  module Inputs
    extend ActiveSupport::Autoload
    autoload :CalendarInput
    autoload :CurrencyInput
    autoload :SlugInput
    autoload :TagsInput
    autoload :ToggleInput
    autoload :UploaderInput
  end

  module Helpers
    extend ActiveSupport::Autoload
    autoload :ModalHelper
    autoload :StepsHelper
  end
end

require "simple_form_plus/railtie" if defined?(Rails)
