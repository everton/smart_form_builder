require 'test_helper'

# Prepend the module just like the Railtie would, but only once.
unless ActionView::Helpers::Tags::Base < SmartFormBuilder::InputTagsReflectValidationFromModel
  ActionView::Helpers::Tags::Base.prepend SmartFormBuilder::InputTagsReflectValidationFromModel
end

class ValidatedPost
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :title,   :string
  attribute :body,    :string
  attribute :status,  :string

  validates :title,  presence: true, length: { minimum: 3, maximum: 100 }
  validates :body,   length: { maximum: 5000 }
  validates :status, presence: false

  def persisted? = false
  def to_key     = nil
end

class PlainObject
  def persisted? = false
  def to_key     = nil
  def title      = 'hello'
end

class InputTagsReflectValidationFromModelTest < Minitest::Test
  def setup
    lookup    = ActionView::LookupContext.new([])
    @template = ActionView::Base.new(lookup, {}, nil)
  end

  def builder(object: ValidatedPost.new, object_name: :validated_post)
    SmartFormBuilder::FormBuilder.new(object_name, object, @template, {})
  end

  # -- PresenceValidator → required --------------------------------------------

  def test_adds_required_attribute_for_presence_validator
    html = builder.text_field(:title)

    assert_match(/required="required"/, html)
  end

  def test_does_not_add_required_when_no_presence_validator
    html = builder.text_area(:body)

    refute_match(/required/, html)
  end

  def test_does_not_override_explicit_required_false
    html = builder.text_field(:title, required: false)

    refute_match(/required="required"/, html)
  end

  def test_does_not_override_explicit_required_nil
    html = builder.text_field(:title, required: nil)

    refute_match(/required="required"/, html)
  end

  # -- LengthValidator → minlength / maxlength ---------------------------------

  def test_adds_minlength_for_length_validator_with_minimum
    html = builder.text_field(:title)

    assert_match(/minlength="3"/, html)
  end

  def test_adds_maxlength_for_length_validator_with_maximum
    html = builder.text_field(:title)

    assert_match(/maxlength="100"/, html)
  end

  def test_adds_maxlength_without_minlength_when_only_maximum
    html = builder.text_area(:body)

    assert_match(/maxlength="5000"/, html)
    refute_match(/minlength/, html)
  end

  def test_does_not_override_explicit_minlength
    html = builder.text_field(:title, minlength: 10)

    assert_match(/minlength="10"/, html)
  end

  def test_does_not_override_explicit_maxlength
    html = builder.text_field(:title, maxlength: 50)

    assert_match(/maxlength="50"/, html)
  end

  # -- Label -------------------------------------------------------------------

  def test_label_gets_required_css_class
    html = builder.label(:title)

    assert_match(/class="[^"]*required[^"]*"/, html)
  end

  def test_label_preserves_existing_classes
    html = builder.label(:title, class: 'custom')

    assert_match(/class="custom required/, html)
  end

  def test_label_without_validations_has_no_extra_class
    html = builder.label(:status)

    refute_match(/required/, html)
  end

  # -- Object without validators_on -------------------------------------------

  def test_skips_validation_when_object_lacks_validators_on
    b = SmartFormBuilder::FormBuilder.new(:plain, PlainObject.new, @template, {})

    html = b.text_field(:title)

    assert_match(/name="plain\[title\]"/, html)
    refute_match(/required/, html)
  end

  # -- Select (uses @html_options) ---------------------------------------------

  def test_select_gets_required_attribute
    html = builder.select(:title, %w[a b c])

    assert_match(/required="required"/, html)
  end
end
