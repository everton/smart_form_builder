require 'test_helper'

class FormBuilderGroupTest < Minitest::Test
  include SmartFormBuilderTestHelper

  def test_wraps_block_in_div_with_group_class
    html = builder.group { 'content' }

    assert_match(/<div class="group">content<\/div>/, html)
  end
end
