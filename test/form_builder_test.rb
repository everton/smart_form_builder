require 'test_helper'

class FormBuilderTest < Minitest::Test
  def setup
    lookup    = ActionView::LookupContext.new([])
    @template = ActionView::Base.new(lookup, {}, nil)
  end

  def builder(object: Post.new, object_name: :post)
    SmartFormBuilder::FormBuilder.new(object_name, object, @template, {})
  end

  # -- group -------------------------------------------------------------------

  def test_group_wraps_block_in_div_with_group_class
    html = builder.group { 'content' }

    assert_match(/<div class="group">content<\/div>/, html)
  end

  # -- fields_for_nested_model -------------------------------------------------

  def test_fields_for_nested_model_wraps_in_fieldset_with_dom_class
    comment = Comment.new
    b       = builder
    block   = proc { |cf| cf.text_field(:body) }

    html = b.send(:fields_for_nested_model, :comments, comment, {}, block)

    assert_match(/<fieldset class="comment new">/, html)
  end

  def test_fields_for_nested_model_omits_new_class_for_persisted_record
    comment = Comment.new(id: 1)
    comment.define_singleton_method(:new_record?) { false }
    comment.define_singleton_method(:persisted?)   { true }
    comment.define_singleton_method(:to_key)       { [1] }

    b     = builder
    block = proc { |cf| cf.text_field(:body) }

    html = b.send(:fields_for_nested_model, :comments, comment, {}, block)

    assert_match(/<fieldset class="comment">/, html)
    refute_match(/\bnew\b/, html.match(/<fieldset[^>]*>/)[0])
  end

  # -- submit_default_disable_with branches ------------------------------------

  def test_submit_disable_with_when_object_name_differs_from_model_name
    html = builder(object_name: :custom_name).submit

    assert_match(/disable_with/, html)
  end

  def test_submit_disable_with_for_object_without_model_name
    obj = Object.new
    obj.define_singleton_method(:to_key)     { nil }
    obj.define_singleton_method(:persisted?) { false }
    obj.define_singleton_method(:to_model)   { self }
    obj.define_singleton_method(:to_partial_path) { 'objects/object' }

    html = builder(object: obj, object_name: :thing).submit

    assert_match(/Create Thing/, html)
  end

  def test_submit_disable_with_uses_model_scoped_i18n_key
    I18n.backend.store_translations(:en, helpers: { disable_with: { post: { create: 'Publishing %{model}...' } } })

    html = builder.submit

    assert_match(/Publishing Post\.\.\./, html)
  ensure
    I18n.backend.store_translations(:en, helpers: { disable_with: { post: { create: nil } } })
  end

  def test_submit_disable_with_falls_back_to_humanized_string
    I18n.backend.store_translations(:en, helpers: { disable_with: {} })

    html = builder.submit

    assert_match(/Create Post/, html)
  end

  def test_submit_disable_with_when_object_is_nil
    html = builder(object: nil, object_name: :post).submit

    assert_match(/disable_with="Submit Post"/, html)
  end
end

class Comment
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :id,   :integer
  attribute :body, :string

  def persisted?  = false
  def new_record? = true
  def to_key      = nil
end
