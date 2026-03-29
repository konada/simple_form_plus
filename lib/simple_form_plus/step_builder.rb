# frozen_string_literal: true
module SimpleFormPlus
  # StepBuilder wraps a single step in a multi-step form wizard.
  #
  # Obtained via `f.step` inside a `simple_form_for` block. Delegates all
  # SimpleForm input methods to the parent FormBuilder while wrapping rendered
  # content in a step container recognised by the `data-controller="form-steps"`
  # Stimulus controller.
  #
  # Usage (inside simple_form_for):
  #
  #   <%= simple_form_for @article, html: { data: { controller: "form-steps" } } do |f| %>
  #     <%= f.step 1, title: "Basic Info" do |s| %>
  #       <%= s.input :title %>
  #       <%= s.input :category_id, as: :select, collection: Category.all %>
  #       <%= s.step_actions %>
  #     <% end %>
  #
  #     <%= f.step 2, title: "Content" do |s| %>
  #       <%= s.input :body, as: :text %>
  #       <%= s.step_actions %>
  #     <% end %>
  #
  #     <%= f.step 3, title: "Publish", last: true do |s| %>
  #       <%= s.input :published_at, as: :calendar %>
  #       <%= s.step_actions %>
  #     <% end %>
  #   <% end %>
  #
  class StepBuilder
    delegate :template, :object, :object_name, to: :@form_builder

    # Methods delegated directly to the parent FormBuilder so steps behave
    # identically to the outer form builder inside the block.
    DELEGATED_METHODS = %i[
      input input_field association button error full_error hint label
      collection_radio_buttons collection_check_boxes
      fields_for simple_fields_for error_notification
      hidden_field text_field text_area check_box radio_button select
      file_field number_field email_field password_field url_field
      date_field time_field datetime_local_field
    ].freeze

    delegate(*DELEGATED_METHODS, to: :@form_builder)

    def initialize(form_builder, step_number, options = {})
      @form_builder = form_builder
      @step_number  = step_number.to_i
      @title        = options[:title]
      @description  = options[:description]
      @last         = options.fetch(:last, false)
    end

    # Renders an optional header for this step (title + description).
    # Called automatically when a title is present unless header: false is passed.
    #
    def step_header(options = {})
      return "".html_safe unless @title || @description

      template.content_tag(:div, class: "form-step__header") do
        parts = "".html_safe
        if @title
          parts += template.content_tag(:h4, @title, class: "form-step__title")
        end
        if @description
          parts += template.content_tag(:p, @description, class: "form-step__description text-muted")
        end
        parts
      end
    end

    # Renders Back / Next (or Submit on the last step) action buttons
    # for this step.
    #
    # Options:
    #   next_label:   label for the Next button (default: "Next")
    #   back_label:   label for the Back button (default: "Back")
    #   submit_label: label for the Submit button on the last step (default: "Submit")
    #   next_class:   CSS class for Next/Submit button (default: "btn btn-primary")
    #   back_class:   CSS class for Back button (default: "btn btn-secondary")
    #   skip_back:    hide Back button on first step (default: true)
    #
    def step_actions(options = {})
      next_label   = options.fetch(:next_label,   I18n.t("simple_form.steps.next",   default: "Next"))
      back_label   = options.fetch(:back_label,   I18n.t("simple_form.steps.back",   default: "Back"))
      submit_label = options.fetch(:submit_label, I18n.t("simple_form.steps.submit", default: "Submit"))
      next_class   = options.fetch(:next_class,   "btn btn-primary")
      back_class   = options.fetch(:back_class,   "btn btn-secondary")
      skip_back    = options.fetch(:skip_back,    @step_number == 1)

      template.content_tag(:div, class: "form-step__actions d-flex gap-2 mt-3") do
        parts = "".html_safe

        unless skip_back
          parts += template.content_tag(:button, back_label,
                     type:  "button",
                     class: back_class,
                     data:  { form_steps_target: "back", action: "form-steps#back" })
        end

        if @last
          parts += template.content_tag(:button, submit_label,
                     type:  "submit",
                     class: next_class)
        else
          parts += template.content_tag(:button, next_label,
                     type:  "button",
                     class: next_class,
                     data:  { form_steps_target: "next", action: "form-steps#next" })
        end

        parts
      end
    end

    # The step number (1-based).
    def number
      @step_number
    end

    # Whether this is the final step.
    def last?
      @last
    end
  end
end
