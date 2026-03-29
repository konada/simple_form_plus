# frozen_string_literal: true
module SimpleFormPlus
  module Inputs
    # CalendarInput generates a date/time picker compatible with Flatpickr + stimulus-flatpickr.
    #
    # Outputs a text input with `data-controller="flatpickr"` and all flatpickr config
    # as data attributes, matching the `flatpickr_controller.js` / `stimulus-flatpickr` pattern.
    # Wraps in a Bootstrap 5 `input-group` with a calendar icon prepend by default.
    #
    # Usage:
    #   f.input :start_date, as: :calendar
    #   f.input :start_date, as: :calendar, mode: :range
    #   f.input :meeting_at, as: :calendar, enable_time: true, date_format: "Y-m-d H:i"
    #   f.input :arrival, as: :calendar, min_date: Date.today, max_date: 1.year.from_now
    #
    # Options:
    #   mode:            :single (default), :multiple, :range, :time
    #   enable_time:     include time picker (default: true for :datetime columns)
    #   no_calendar:     hide calendar, show only time picker (default: true for :time columns)
    #   date_format:     Flatpickr date format string (default: "Y-m-d" / "H:i" / "Y-m-d H:i")
    #   min_date:        minimum selectable date (Date, Time, or string)
    #   max_date:        maximum selectable date (Date, Time, or string)
    #   default_date:    pre-selected date
    #   locale:          locale string for Flatpickr i18n (default: I18n.locale)
    #   week_start:      first day of week 0=Sun, 1=Mon (default: nil = Flatpickr default)
    #   inline:          render calendar inline, always visible (default: false)
    #   allow_input:     allow typing directly in the field (default: false)
    #   disable_mobile:  disable native mobile date input (default: false)
    #   icon:            show calendar icon prepend (default: true)
    #   clear_button:    show clear button in input group (default: false)
    #
    class CalendarInput < SimpleForm::Inputs::StringInput
      enable :placeholder, :readonly

      MODES = %w[single multiple range time].freeze
      DEFAULT_FORMATS = {
        date:     "Y-m-d",
        time:     "H:i",
        datetime: "Y-m-d H:i"
      }.freeze

      def input(wrapper_options = nil)
        input_html_classes.unshift("calendar-input")
        input_html_options[:type]         = "text"
        input_html_options[:autocomplete] = "off"
        apply_flatpickr_data_attrs!

        merged_input_options = merge_wrapper_options(input_html_options, wrapper_options)
        field = @builder.text_field(attribute_name, merged_input_options)

        input_group? ? build_input_group(field) : field
      end

      private

      def apply_flatpickr_data_attrs!
        input_html_options[:data] = (input_html_options[:data] || {}).merge(
          controller:                "flatpickr",
          flatpickr_date_format:     resolved_date_format,
          flatpickr_mode:            calendar_mode,
          flatpickr_enable_time:     enable_time?,
          flatpickr_no_calendar:     no_calendar?,
          flatpickr_min_date:        stringify_date(options[:min_date]),
          flatpickr_max_date:        stringify_date(options[:max_date]),
          flatpickr_default_date:    stringify_date(options[:default_date]),
          flatpickr_locale:          options[:locale]&.to_s || I18n.locale.to_s,
          flatpickr_week_starts:     options[:week_start],
          flatpickr_inline:          options.fetch(:inline, false) || nil,
          flatpickr_allow_input:     options.fetch(:allow_input, false) || nil,
          flatpickr_disable_mobile:  options.fetch(:disable_mobile, false) || nil
        ).compact
      end

      def build_input_group(field)
        template.content_tag(:div, class: "input-group") do
          parts = "".html_safe
          parts += template.content_tag(:span, calendar_icon, class: "input-group-text") if show_icon?
          parts += field
          if clear_button?
            parts += template.content_tag(:button, "&times;".html_safe,
                       type: "button",
                       class: "btn btn-outline-secondary",
                       data: { flatpickr_clear: true },
                       aria: { label: I18n.t("simple_form.calendar.clear", default: "Clear date") })
          end
          parts
        end
      end

      def calendar_icon
        <<~SVG.html_safe
          <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="currentColor"
               viewBox="0 0 16 16" aria-hidden="true">
            <path d="M3.5 0a.5.5 0 0 1 .5.5V1h8V.5a.5.5 0 0 1 1 0V1h1a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2H2a2 2 0 0 1-2-2V3a2 2 0 0 1 2-2h1V.5a.5.5 0 0 1 .5-.5zM1 4v10a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V4H1z"/>
          </svg>
        SVG
      end

      def calendar_mode
        mode = options[:mode]&.to_s
        MODES.include?(mode) ? mode : nil
      end

      def resolved_date_format
        return options[:date_format] if options[:date_format]
        DEFAULT_FORMATS[input_type] || DEFAULT_FORMATS[:date]
      end

      def enable_time?
        options.fetch(:enable_time, input_type == :datetime) || nil
      end

      def no_calendar?
        options.fetch(:no_calendar, input_type == :time) || nil
      end

      def stringify_date(value)
        return nil if value.nil?
        return value if value.is_a?(String)
        value.respond_to?(:strftime) ? value.strftime("%Y-%m-%d") : value.to_s
      end

      def input_group?
        show_icon? || clear_button?
      end

      def show_icon?
        options.fetch(:icon, true)
      end

      def clear_button?
        options.fetch(:clear_button, false)
      end
    end
  end
end
