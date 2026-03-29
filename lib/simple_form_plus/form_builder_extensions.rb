# frozen_string_literal: true

module SimpleFormPlus
  # FormBuilderExtensions is included into SimpleForm::FormBuilder by the Railtie.
  # It adds the `f.step` method for building multi-step wizard forms.
  #
  # Usage:
  #
  #   <%= simple_form_for @article, html: { data: { controller: "form-steps" } } do |f| %>
  #     <%= f.step 1, title: "Basic Info" do |s| %>
  #       <%= s.input :title %>
  #       <%= s.step_actions %>
  #     <% end %>
  #     <%= f.step 2, title: "Publish", last: true do |s| %>
  #       <%= s.input :published_at, as: :calendar %>
  #       <%= s.step_actions %>
  #     <% end %>
  #   <% end %>
  #
  module FormBuilderExtensions
    # Renders a single step in a multi-step wizard form.
    #
    # Wraps the block content in a step container div with Stimulus data attributes
    # compatible with a `data-controller="form-steps"` controller.
    # Yields a SimpleFormPlus::StepBuilder which delegates all input/association methods
    # back to the parent form builder.
    #
    # == Options
    #   title:       heading shown at the top of the step
    #   description: sub-heading / helper text below the title
    #   last:        mark this as the final step (step_actions renders Submit instead of Next)
    #
    def step(number, options = {}, &block)
      raise ArgumentError, "f.step requires a block" unless block_given?

      step_builder = SimpleFormPlus::StepBuilder.new(self, number, options)

      active    = number == 1
      step_data = {
        form_steps_target: "step",
        form_step_number:  number
      }

      wrapper_classes = ["form-step"]
      wrapper_classes << "form-step--active" if active

      template.content_tag(:div, class: wrapper_classes.join(" "),
                            data: step_data,
                            style: active ? nil : "display: none;") do
        parts = "".html_safe
        parts += step_builder.step_header if options[:title] || options[:description]
        parts += template.capture(step_builder, &block)
        parts
      end
    end
  end
end
