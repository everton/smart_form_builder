require 'test_helper'

class FormBuilderSubmitTest < Minitest::Test
  def setup
    lookup  = ActionView::LookupContext.new([])
    @template = ActionView::Base.new(lookup, {}, nil)
  end

  def builder(object: Post.new, object_name: :post)
    SmartFormBuilder::FormBuilder.new(object_name, object, @template, {})
  end

  def test_sets_default_disable_with
    html = builder.submit

    assert_match(/disable_with/, html)
  end

  def test_default_disable_with_for_new_record
    html = builder.submit

    assert_match(/Create Post/, html)
  end

  def test_default_disable_with_for_persisted_record
    post = Post.new
    post.define_singleton_method(:persisted?) { true }

    html = builder(object: post).submit

    assert_match(/Update Post/, html)
  end

  def test_custom_disable_with_string
    html = builder.submit(nil, disable_with: 'Please wait...')

    assert_match(/Please wait\.\.\./, html)
  end

  def test_does_not_override_disable_with_false
    html = builder.submit(nil, disable_with: false)

    refute_match(/disable_with="Create Post"/, html)
  end

  def test_does_not_override_disable_with_nil
    html = builder.submit(nil, disable_with: nil)

    refute_match(/disable_with="Create Post"/, html)
  end

  def test_sets_default_data_hash
    html = builder.submit

    assert_match(/data-disable-with/, html)
  end

  def test_preserves_custom_data_hash
    html = builder.submit(nil, data: { turbo: false })

    assert_match(/data-turbo="false"/, html)
  end

  def test_custom_value
    html = builder.submit('Go!')

    assert_match(/value="Go!"/, html)
  end

  def test_uses_i18n_when_available
    I18n.backend.store_translations(:en, helpers: { disable_with: { create: 'Creating %{model}...' } })

    html = builder.submit

    assert_match(/Creating Post\.\.\./, html)
  ensure
    I18n.backend.store_translations(:en, helpers: { disable_with: { create: nil } })
  end

  def test_disable_with_when_object_name_differs_from_model_name
    html = builder(object_name: :custom_name).submit

    assert_match(/disable_with/, html)
  end

  def test_disable_with_for_object_without_model_name
    obj = Object.new
    obj.define_singleton_method(:to_key)     { nil }
    obj.define_singleton_method(:persisted?) { false }
    obj.define_singleton_method(:to_model)   { self }
    obj.define_singleton_method(:to_partial_path) { 'objects/object' }

    html = builder(object: obj, object_name: :thing).submit

    assert_match(/Create Thing/, html)
  end

  def test_disable_with_uses_model_scoped_i18n_key
    I18n.backend.store_translations(:en, helpers: { disable_with: { post: { create: 'Publishing %{model}...' } } })

    html = builder.submit

    assert_match(/Publishing Post\.\.\./, html)
  ensure
    I18n.backend.store_translations(:en, helpers: { disable_with: { post: { create: nil } } })
  end

  def test_disable_with_falls_back_to_humanized_string
    I18n.backend.store_translations(:en, helpers: { disable_with: {} })

    html = builder.submit

    assert_match(/Create Post/, html)
  end

  def test_disable_with_when_object_is_nil
    html = builder(object: nil, object_name: :post).submit

    assert_match(/disable_with="Submit Post"/, html)
  end
end
