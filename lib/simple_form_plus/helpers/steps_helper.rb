# frozen_string_literal: true
module SimpleFormPlus
  module Helpers
    # StepsHelper provides view helpers for building multi-step wizard forms.
    #
    # Works alongside `f.step` in FormBuilder. The Stimulus controller
    # `data-controller="form-steps"` handles show/hide logic on the client side.
    #
    # Helpers:
    #   simple_form_steps_progress  — renders a step progress indicator
    #   simple_form_steps_nav       — renders a clickable step navigation bar
    #
    module StepsHelper
      # Renders a visual progress bar / step indicator for a multi-step form.
      #
      # Usage:
      #   <%= simple_form_steps_progress total: 3, current: 1 %>
      #   <%= simple_form_steps_progress steps: ["Basic Info", "Content", "Review"], current: 2 %>
      #
      # Options:
      #   total:    total number of steps (required if :steps not given)
      #   steps:    array of step label strings (overrides :total)
      #   current:  currently active step number, 1-based (default: 1)
      #   style:    :bar (default) — Bootstrap progress bar
      #             :dots          — circular dot indicators
      #             :numbered      — numbered circles with labels
      #
      def simple_form_steps_progress(options = {})
        steps   = resolve_steps(options)
        current = options.fetch(:current, 1).to_i
        style   = options.fetch(:style, :bar)

        case style
        when :dots
          render_dots_progress(steps, current)
        when :numbered
          render_numbered_progress(steps, current)
        else
          render_bar_progress(steps.size, current)
        end
      end

      # Renders a clickable step navigation bar (tabs style).
      # Each step is a clickable tab that emits a Stimulus action to jump to that step.
      #
      # Usage:
      #   <%= simple_form_steps_nav steps: ["Basic Info", "Content", "Review"], current: 1 %>
      #
      # Options:
      #   steps:    array of step label strings (required)
      #   current:  currently active step number, 1-based (default: 1)
      #   locked:   prevent navigating to future steps (default: true)
      #
      def simple_form_steps_nav(options = {})
        steps   = Array(options[:steps])
        current = options.fetch(:current, 1).to_i
        locked  = options.fetch(:locked, true)

        raise ArgumentError, "simple_form_steps_nav requires a :steps array" if steps.empty?

        content_tag(:nav, class: "form-steps-nav", aria: { label: "Form steps" }) do
          content_tag(:ol, class: "form-steps-nav__list") do
            steps.each_with_index.map do |label, idx|
              step_num = idx + 1
              state    = step_state(step_num, current)
              disabled = locked && step_num > current

              content_tag(:li, class: "form-steps-nav__item form-steps-nav__item--#{state}") do
                tag_opts = {
                  class:    "form-steps-nav__link",
                  data:     { action: "form-steps#goToStep", form_steps_number: step_num },
                  disabled: disabled || nil,
                  aria:     { current: (step_num == current ? "step" : nil) }
                }.compact

                content_tag(:button, type: "button", **tag_opts) do
                  parts = "".html_safe
                  parts += content_tag(:span, step_num.to_s, class: "form-steps-nav__number")
                  parts += content_tag(:span, label, class: "form-steps-nav__label")
                  parts
                end
              end
            end.join.html_safe
          end
        end
      end

      private

      def resolve_steps(options)
        return Array(options[:steps]) if options[:steps]
        total = options[:total].to_i
        raise ArgumentError, "simple_form_steps_progress requires :total or :steps" if total.zero?
        (1..total).map { |n| I18n.t("simple_form.steps.step_label", number: n, default: "Step %{number}" % { number: n }) }
      end

      def render_bar_progress(total, current)
        percentage = ((current.to_f / total) * 100).round
        label = I18n.t("simple_form.steps.progress",
                       current: current, total: total,
                       default: "Step %{current} of %{total}" % { current: current, total: total })

        content_tag(:div, class: "form-steps-progress mb-3") do
          parts = "".html_safe
          parts += content_tag(:div, class: "d-flex justify-content-between mb-1") do
            content_tag(:small, label, class: "text-muted form-steps-progress__label",
                        data: { form_steps_target: "progressLabel" })
          end
          parts += content_tag(:div, class: "progress", role: "progressbar",
                               aria: { valuenow: percentage, valuemin: 0, valuemax: 100 },
                               data: { form_steps_target: "progressBar" }) do
            content_tag(:div, "", class: "progress-bar", style: "width: #{percentage}%",
                        data: { form_steps_target: "progressFill" })
          end
          parts
        end
      end

      def render_dots_progress(steps, current)
        content_tag(:div, class: "form-steps-dots d-flex justify-content-center gap-2 mb-3",
                    data: { form_steps_target: "dotsNav" }) do
          steps.each_with_index.map do |label, idx|
            step_num = idx + 1
            state    = step_state(step_num, current)
            dot_class = "form-steps-dot form-steps-dot--#{state}"

            content_tag(:button,
                         content_tag(:span, label, class: "visually-hidden"),
                         type:  "button",
                         class: dot_class,
                         title: label,
                         data:  { action: "form-steps#goToStep", form_steps_number: step_num },
                         aria:  { label: label, current: (step_num == current ? "step" : nil) }.compact)
          end.join.html_safe
        end
      end

      def render_numbered_progress(steps, current)
        content_tag(:ol, class: "form-steps-numbered d-flex justify-content-between mb-3 p-0",
                    style: "list-style: none",
                    data: { form_steps_target: "numberedNav" }) do
          steps.each_with_index.map do |label, idx|
            step_num  = idx + 1
            state     = step_state(step_num, current)
            item_class = "form-steps-numbered__item form-steps-numbered__item--#{state} text-center flex-fill"

            content_tag(:li, class: item_class) do
              parts = "".html_safe
              parts += content_tag(:div, step_num.to_s, class: "form-steps-numbered__circle")
              parts += content_tag(:div, label, class: "form-steps-numbered__label small")
              parts
            end
          end.join.html_safe
        end
      end

      def step_state(step_num, current)
        if step_num < current
          :completed
        elsif step_num == current
          :active
        else
          :pending
        end
      end
    end
  end
end
