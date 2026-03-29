# frozen_string_literal: true
module SimpleFormPlus
  module Inputs
    # ToggleInput renders a Bootstrap 5 form-switch style toggle for boolean attributes.
    #
    # Extends BooleanInput behavior but wraps the checkbox in Bootstrap's
    # `form-check form-switch` container so it renders as a sliding toggle switch.
    #
    # Usage:
    #   f.input :active, as: :toggle
    #   f.input :notifications_enabled, as: :toggle, size: :lg
    #   f.input :feature_flag, as: :toggle, label: "Enable feature", inline_label: true
    #
    # Options:
    #   size:          :sm or :lg to apply sizing class (default: nil = normal)
    #   inline_label:  show label inline next to the toggle (default: true)
    #   label:         custom label text (inherited from SimpleForm)
    #
    class ToggleInput < SimpleForm::Inputs::BooleanInput
      def input(wrapper_options = nil)
        merged_input_options = merge_wrapper_options(input_html_options, wrapper_options)
        apply_toggle_attrs!(merged_input_options)

        build_hidden_field_for_checkbox +
          template.content_tag(:div, class: switch_wrapper_classes) do
            build_check_box_without_hidden_field(merged_input_options)
          end
      end

      def label_input(wrapper_options = nil)
        merged_input_options = merge_wrapper_options(input_html_options, wrapper_options)
        apply_toggle_attrs!(merged_input_options)

        build_hidden_field_for_checkbox +
          template.content_tag(:div, class: switch_wrapper_classes) do
            build_check_box_without_hidden_field(merged_input_options) + toggle_label
          end
      end

      private

      def apply_toggle_attrs!(opts)
        opts[:role]  = "switch"
        opts[:class] = (Array(opts[:class]) + ["form-check-input"]).join(" ")
      end

      def switch_wrapper_classes
        classes = %w[form-check form-switch]
        classes << "form-check-reverse" if options[:reverse]
        classes << toggle_size_class if toggle_size_class
        classes.join(" ")
      end

      def toggle_size_class
        case options[:size]&.to_sym
        when :lg then "form-switch-lg"
        when :sm then "form-switch-sm"
        end
      end

      def toggle_label
        label_content = options[:label].is_a?(String) ? options[:label] : label_text
        template.content_tag(:label, label_content,
          class: "form-check-label",
          for: "#{object_name}_#{attribute_name}")
      end
    end
  end
end
