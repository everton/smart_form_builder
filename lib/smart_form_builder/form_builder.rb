module SmartFormBuilder
  class FormBuilder < ActionView::Helpers::FormBuilder
    delegate :content_tag, :dom_class, to: :@template

    def fields_for_nested_model(name, object, fields_options, block)
      classes  = dom_class(object)
      classes += ' new' if object.new_record?

      content_tag(:fieldset, super, class: classes)
    end

    def group(&block)
      content_tag(:div, class: 'group', &block)
    end

    def submit(value = nil, options = {})
      options[:data        ] = {}                          unless options.key?(:data)
      options[:disable_with] = submit_default_disable_with unless options.key?(:disable_with)

      super(value, options)
    end

    private

    # Mirrors ActionView::Helpers::FormBuilder#submit_default_value but for
    # the data: { disable_with: '...' } option.
    #
    # Looks up I18n keys under +helpers.disable_with+, falling back to a
    # humanised "Create ModelName" / "Update ModelName" string:
    #
    #   en:
    #     helpers:
    #       disable_with:
    #         create: "Creating a %{model}..."
    #         update: "Saving %{model}..."
    #
    # You can also scope a key to a specific model:
    #
    #   en:
    #     helpers:
    #       disable_with:
    #         post:
    #           create: "Publishing %{model}..."
    #
    def submit_default_disable_with
      object = convert_to_model(@object)
      key    = object ? (object.persisted? ? :update : :create) : :submit

      model = if object.respond_to?(:model_name)
                object.model_name.human
              else
                @object_name.to_s.humanize
              end

      defaults = []
      if object.respond_to?(:model_name) && object_name.to_s == model.downcase
        defaults << :"helpers.disable_with.#{object.model_name.i18n_key}.#{key}"
      else
        defaults << :"helpers.disable_with.#{object_name}.#{key}"
      end
      defaults << :"helpers.disable_with.#{key}"
      defaults << "#{key.to_s.humanize} #{model}"

      I18n.t(defaults.shift, model: model, default: defaults)
    end
  end
end
