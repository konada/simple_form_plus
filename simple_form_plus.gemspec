# frozen_string_literal: true
require_relative "lib/simple_form_plus/version"

Gem::Specification.new do |spec|
  spec.name          = "simple_form_plus"
  spec.version       = SimpleFormPlus::VERSION
  spec.authors       = ["konada"]
  spec.summary       = "Enhanced inputs and helpers for Simple Form"
  spec.description   = "Adds :uploader, :calendar, :toggle, :currency, :tags, :slug inputs, multi-step wizard forms, and Bootstrap 5 modal helpers to Simple Form."
  spec.homepage      = "https://github.com/konada/simple_form_plus"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 2.7.0"

  spec.files         = Dir["lib/**/*", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "simple_form", ">= 5.0"
  spec.add_dependency "railties",    ">= 7.0", "< 9"
end
