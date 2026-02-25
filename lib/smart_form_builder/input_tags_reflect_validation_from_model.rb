module SmartFormBuilder
  # Prepended into ActionView::Helpers::Tags::Base.
  #
  # Inspects the ActiveModel validators declared on the object being rendered
  # and injects matching HTML attributes into the tag options before the tag
  # is built — eliminating duplication between model validations and views:
  #
  # * +PresenceValidator+ → +required="required"+ on the input; +class="required"+ on the label
  # * +LengthValidator+ with +:minimum+ → +minlength=N+
  # * +LengthValidator+ with +:maximum+ → +maxlength=N+
  #
  # Attributes that are already explicitly set in the view are never overwritten.
  module InputTagsReflectValidationFromModel
    def initialize(object_name, method_name, template_object, options = {})
      return super unless options[:object].class.respond_to? :validators_on

      validators  = options[:object].class.validators_on(method_name)
      validations = {}

      # Use has_key? so that an explicit `required: nil` suppresses the attribute.
      unless options.has_key? :required
        if validators.any? ActiveModel::Validations::PresenceValidator
          validations[:required] = true
        end
      end

      length_validators = validators.select do |validator|
        validator.is_a? ActiveModel::Validations::LengthValidator
      end

      length_validators.each do |validator|
        if options[:minlength].blank? && validator.options[:minimum]
          validations[:minlength] = validator.options[:minimum]
        end

        if options[:maxlength].blank? && validator.options[:maximum]
          validations[:maxlength] = validator.options[:maximum]
        end
      end

      if self.class == ActionView::Helpers::Tags::Label
        # Add "required" to the label's CSS class list so it can be styled
        # (e.g. with an asterisk via CSS content:) without extra markup.
        options[:class] = [*options[:class], *validations.keys].join(' ')
      else
        # Some tags (e.g. select) store HTML options in @html_options which is
        # set up before super is called, so we must target it when present.
        (@html_options || options).reverse_merge! validations
      end

      super
    end
  end
end
