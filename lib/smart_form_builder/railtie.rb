require 'rails/railtie'

module SmartFormBuilder
  class Railtie < Rails::Railtie
    # Replace the default form builder for every controller that inherits from
    # ActionController::Base.
    initializer 'smart_form_builder.set_default_form_builder' do
      ActiveSupport.on_load(:action_controller_base) do
        default_form_builder SmartFormBuilder::FormBuilder
      end
    end

    # Wire up the two ActionView patches and the custom field_error_proc.
    initializer 'smart_form_builder.patch_action_view' do
      ActiveSupport.on_load(:action_view) do
        # Inject required / minlength / maxlength from model validators into
        # every input / select / textarea / label tag.
        ActionView::Helpers::Tags::Base.prepend \
          SmartFormBuilder::InputTagsReflectValidationFromModel

        # Render errors[:base] as #error_explanation before the <form> tag.
        ActionView::Helpers::FormHelper.prepend \
          SmartFormBuilder::FormHelperWithBaseErrors

        # Wrap errored fields in .field_with_errors + .error_message spans;
        # leave labels unwrapped so they can be styled with CSS :has().
        ActionView::Base.field_error_proc = proc do |html_tag, instance|
          next html_tag.html_safe if html_tag =~ /^<label/

          content_tag :div, class: 'field_with_errors' do
            concat html_tag

            instance.error_message.each do |err|
              concat content_tag :span, err, class: 'error_message'
            end
          end
        end
      end
    end
  end
end
