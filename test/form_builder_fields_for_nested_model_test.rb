require 'test_helper'

class FormBuilderFieldsForNestedModelTest < Minitest::Test
  def setup
    lookup    = ActionView::LookupContext.new([])
    @template = ActionView::Base.new(lookup, {}, nil)
  end

  def builder
    SmartFormBuilder::FormBuilder.new(:post, Post.new, @template, {})
  end

  def test_wraps_in_fieldset_with_dom_class
    comment = Comment.new
    block   = proc { |cf| cf.text_field(:body) }

    html = builder.send(:fields_for_nested_model, :comments, comment, {}, block)

    assert_match(/<fieldset class="comment new">/, html)
  end

  def test_omits_new_class_for_persisted_record
    comment = Comment.new(id: 1)
    comment.define_singleton_method(:new_record?) { false }
    comment.define_singleton_method(:persisted?)   { true }
    comment.define_singleton_method(:to_key)       { [1] }

    block = proc { |cf| cf.text_field(:body) }

    html = builder.send(:fields_for_nested_model, :comments, comment, {}, block)

    assert_match(/<fieldset class="comment">/, html)
    refute_match(/\bnew\b/, html.match(/<fieldset[^>]*>/)[0])
  end
end
