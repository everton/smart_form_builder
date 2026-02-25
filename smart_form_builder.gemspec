require_relative 'lib/smart_form_builder/version'

Gem::Specification.new do |spec|
  spec.name    = 'smart_form_builder'
  spec.version = SmartFormBuilder::VERSION
  spec.authors = ['Everton J. Carpes']
  spec.email   = ['everton.carpes@gmail.com']

  spec.summary     = 'Rails form builder that reflects model validations into HTML attributes and renders base errors automatically.'
  spec.description = <<~DESC
    SmartFormBuilder extends ActionView::Helpers::FormBuilder with three behaviours:

    1. HTML inputs automatically receive `required`, `minlength`, and `maxlength`
       attributes derived from the model's ActiveModel validators — no duplication
       between the model and the view.

    2. A custom `field_error_proc` wraps errored inputs in a
       `.field_with_errors` div and appends one `.error_message` span per
       error, while leaving labels untouched so they can be styled with
       the CSS `:has()` pseudo-class.

    3. Base errors (`errors[:base]`) are rendered in a `#error_explanation`
       div before the `<form>` tag automatically — no manual error block
       needed in views.

    The gem also auto-sets `data-disable-with` on submit buttons using I18n
    keys under `helpers.disable_with.*`.
  DESC

  spec.homepage = 'https://github.com/everton/smart_form_builder'
  spec.license  = 'MIT'

  spec.required_ruby_version = '>= 3.1'

  spec.files = Dir[
    'lib/**/*.rb',
    'smart_form_builder.gemspec',
    'README.org',
    'LICENSE'
  ]

  spec.require_paths = ['lib']

  spec.add_dependency 'railties',    '>= 7.0'
  spec.add_dependency 'actionview',  '>= 7.0'
  spec.add_dependency 'activemodel', '>= 7.0'
end
