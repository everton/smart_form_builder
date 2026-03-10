require 'test_helper'

class FormBuilderGroupTest < Minitest::Test
  def setup
    lookup    = ActionView::LookupContext.new([])
    @template = ActionView::Base.new(lookup, {}, nil)
  end

  def builder
    SmartFormBuilder::FormBuilder.new(:post, Post.new, @template, {})
  end

  def test_wraps_block_in_div_with_group_class
    html = builder.group { 'content' }

    assert_match(/<div class="group">content<\/div>/, html)
  end
end
