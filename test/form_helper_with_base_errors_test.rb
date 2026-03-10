require 'test_helper'

unless ActionView::Helpers::FormHelper < SmartFormBuilder::FormHelperWithBaseErrors
  ActionView::Helpers::FormHelper.prepend SmartFormBuilder::FormHelperWithBaseErrors
end

class ErrorPost
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :title, :string

  def persisted? = false
  def to_key     = nil
end

class FormHelperWithBaseErrorsTest < Minitest::Test
  def setup
    lookup    = ActionView::LookupContext.new([])
    @template = ActionView::Base.new(lookup, {}, nil)
  end

  def render_form(model)
    @template.output_buffer = ActionView::OutputBuffer.new
    form = @template.form_with(model: model, url: '/posts') { |f| f.text_field(:title) }
    @template.output_buffer.to_s + form.to_s
  end

  def test_renders_base_errors_before_form
    post = ErrorPost.new
    post.errors.add(:base, 'something went wrong')

    html = render_form(post)

    assert_match(/id="error_explanation"/, html)
    assert_match(/<li class="error">Something went wrong<\/li>/, html)
  end

  def test_renders_multiple_base_errors
    post = ErrorPost.new
    post.errors.add(:base, 'first error')
    post.errors.add(:base, 'second error')

    html = render_form(post)

    assert_match(/First error/, html)
    assert_match(/Second error/, html)
  end

  def test_does_not_render_error_explanation_when_no_base_errors
    post = ErrorPost.new

    html = render_form(post)

    refute_match(/error_explanation/, html)
  end

  def test_does_not_render_error_explanation_for_field_errors_only
    post = ErrorPost.new
    post.errors.add(:title, "can't be blank")

    html = render_form(post)

    refute_match(/error_explanation/, html)
  end

  def test_still_renders_the_form
    post = ErrorPost.new
    post.errors.add(:base, 'oops')

    html = render_form(post)

    assert_match(/<form/, html)
    assert_match(/name="error_post\[title\]"/, html)
  end

  def test_skips_error_explanation_when_model_is_nil
    html = @template.form_with(url: '/posts') { |f| f.text_field(:title) }

    refute_match(/error_explanation/, html)
  end

  def test_skips_error_explanation_when_model_is_array
    post = ErrorPost.new
    post.errors.add(:base, 'oops')

    html = @template.form_with(model: [:admin, post], url: '/admin/posts') { |f| f.text_field(:title) }

    refute_match(/error_explanation/, html)
  end
end
