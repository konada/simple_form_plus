# frozen_string_literal: true
require "rails/railtie"

module SimpleFormPlus
  class Railtie < Rails::Railtie
    initializer "simple_form_plus.configure_inputs" do
      ActiveSupport.on_load(:action_view) do
        # Register custom input namespace so simple_form resolves
        # SimpleFormPlus::Inputs::CalendarInput when as: :calendar is used.
        SimpleForm.setup do |config|
          config.custom_inputs_namespaces << "SimpleFormPlus::Inputs"
        end
      end
    end

    initializer "simple_form_plus.extend_form_builder" do
      ActiveSupport.on_load(:action_view) do
        SimpleForm::FormBuilder.include(SimpleFormPlus::FormBuilderExtensions)
      end
    end

    initializer "simple_form_plus.view_helpers" do
      ActiveSupport.on_load(:action_view) do
        ActionView::Base.include(SimpleFormPlus::Helpers::ModalHelper)
        ActionView::Base.include(SimpleFormPlus::Helpers::StepsHelper)
      end
    end
  end
end
