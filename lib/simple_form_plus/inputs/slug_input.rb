# frozen_string_literal: true
module SimpleFormPlus
  module Inputs
    # SlugInput renders a text field that auto-generates a URL-safe slug
    # from another field, driven by a `data-controller="slug"` Stimulus controller.
    #
    # The field is readonly by default (slug is generated, not typed).
    # Setting `allow_edit: true` makes it editable so users can customise the slug.
    #
    # Usage:
    #   f.input :slug, as: :slug, source: :title
    #   f.input :slug, as: :slug, source: :name, separator: "_"
    #   f.input :slug, as: :slug, source: :title, allow_edit: true
    #   f.input :permalink, as: :slug, source: :title, prefix: "/posts/"
    #
    # Options:
    #   source:      (required) attribute name on the same form whose value is used
    #                to generate the slug (e.g. :title, :name)
    #   separator:   character that replaces spaces and special chars (default: "-")
    #   allow_edit:  make the field editable so users can override the slug (default: false)
    #   prefix:      static prefix shown before the slug field (e.g. "/articles/")
    #   lowercase:   force the slug to lowercase (default: true)
    #   max_length:  truncate generated slug to this length (default: nil)
    #
    class SlugInput < SimpleForm::Inputs::StringInput
      enable :placeholder, :maxlength

      def input(wrapper_options = nil)
        input_html_classes.unshift("slug-input")
        input_html_options[:type] = "text"
        apply_slug_data_attrs!

        unless options.fetch(:allow_edit, false)
          input_html_options[:readonly] = true
        end

        merged_input_options = merge_wrapper_options(input_html_options, wrapper_options)
        field = @builder.text_field(attribute_name, merged_input_options)

        prefix? ? build_slug_group(field) : field
      end

      private

      def apply_slug_data_attrs!
        source_id = source_field_id

        input_html_options[:data] = (input_html_options[:data] || {}).merge(
          controller:        "slug",
          slug_source:       source_id,
          slug_separator:    options.fetch(:separator, "-"),
          slug_lowercase:    options.fetch(:lowercase, true),
          slug_max_length:   options[:max_length],
          slug_allow_edit:   options.fetch(:allow_edit, false) || nil
        ).compact
      end

      def build_slug_group(field)
        template.content_tag(:div, class: "input-group") do
          parts = "".html_safe
          parts += template.content_tag(:span, slug_prefix, class: "input-group-text slug-prefix")
          parts += field
          parts
        end
      end

      # Resolves the DOM id of the source field so the Stimulus controller
      # can observe its input events. Handles both symbol and string forms.
      def source_field_id
        source = options[:source]
        raise ArgumentError, "SlugInput requires a :source option (e.g. source: :title)" unless source

        source_attr = source.to_s
        # Matches Rails' default id convention: object_name + "_" + attribute
        "#{object_name}_#{source_attr}"
      end

      def prefix?
        options[:prefix].present?
      end

      def slug_prefix
        options[:prefix]
      end
    end
  end
end
