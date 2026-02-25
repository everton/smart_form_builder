module SmartFormBuilder
  # Prepended into ActionView::Helpers::FormHelper.
  #
  # When the model passed to +form_for+ / +form_with+ has errors on +:base+,
  # this module renders a +#error_explanation+ div containing an unordered
  # list of those errors *before* the +<form>+ tag — no manual error block
  # is needed in the view.
  #
  # Only +:base+ errors are handled here. Field-level errors are rendered
  # inline by the custom +field_error_proc+ (see Railtie).
  module FormHelperWithBaseErrors
    # form_with is called internally by form_for, so overriding it here
    # covers both helpers.
    def form_with(**args, &block)
      if args[:model] && !args[:model].is_a?(Array) && args[:model].errors[:base].present?
        concat(
          content_tag(:div, id: 'error_explanation') do
            content_tag(:ul) do
              args[:model].errors[:base].each do |error|
                concat content_tag(:li, error.capitalize, class: 'error')
              end
            end
          end
        )
      end

      super(**args, &block)
    end
  end
end
