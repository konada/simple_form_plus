# frozen_string_literal: true
module SimpleFormPlus
  module Inputs
    # TagsInput renders a text input decorated with `data-controller="tags"` attributes
    # for hooking into a Stimulus tags controller (or any JS tags library like Tagify,
    # Tom Select, or a custom implementation).
    #
    # The input stores tag values as a delimiter-separated string (default: comma).
    # The JS controller is responsible for rendering the chip/pill UI.
    #
    # Usage:
    #   f.input :tags, as: :tags
    #   f.input :categories, as: :tags, suggestions: %w[Ruby Rails Hotwire Stimulus]
    #   f.input :skills, as: :tags, max_tags: 5, delimiter: " "
    #   f.input :labels, as: :tags, allow_custom: false, suggestions: Label.pluck(:name)
    #
    # Options:
    #   delimiter:     character separating tags in the stored value (default: ",")
    #   suggestions:   array of autocomplete suggestions rendered as data attribute
    #   max_tags:      maximum number of tags allowed (default: nil = unlimited)
    #   min_chars:     minimum characters before autocomplete triggers (default: 1)
    #   allow_custom:  allow user-typed values not in suggestions (default: true)
    #   enforce_list:  only allow values from the suggestions list (default: false)
    #   placeholder:   placeholder text shown in the tag input (inherited from SimpleForm)
    #
    class TagsInput < SimpleForm::Inputs::StringInput
      enable :placeholder

      def input(wrapper_options = nil)
        input_html_classes.unshift("tags-input")
        input_html_options[:type]         = "text"
        input_html_options[:autocomplete] = "off"
        apply_tags_data_attrs!

        merged_input_options = merge_wrapper_options(input_html_options, wrapper_options)
        @builder.text_field(attribute_name, merged_input_options)
      end

      private

      def apply_tags_data_attrs!
        input_html_options[:data] = (input_html_options[:data] || {}).merge(
          controller:          "tags",
          tags_delimiter:      options.fetch(:delimiter, ","),
          tags_max:            options[:max_tags],
          tags_min_chars:      options.fetch(:min_chars, 1),
          tags_allow_custom:   options.fetch(:allow_custom, true),
          tags_enforce_list:   options.fetch(:enforce_list, false) || nil,
          tags_suggestions:    suggestions_json
        ).compact
      end

      def suggestions_json
        suggestions = options[:suggestions]
        return nil if suggestions.nil? || suggestions.empty?
        suggestions.to_json
      end
    end
  end
end
