require 'simplecov'

SimpleCov.start do
  enable_coverage :branch

  add_filter '/test/'
  add_filter 'lib/smart_form_builder.rb'    # entry-point with only requires
  add_filter 'lib/smart_form_builder/railtie.rb'
end

require 'minitest/autorun'
require 'action_view'
require 'active_model'
require 'smart_form_builder'

class Post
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

class Comment
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :id,   :integer
  attribute :body, :string

  def persisted?  = false
  def new_record? = true
  def to_key      = nil
end

class PlainObject
  def persisted? = false
  def to_key     = nil
  def title      = 'hello'
end

module SmartFormBuilderTestHelper
  def setup
    @template = build_template
  end

  private

  def build_template
    lookup = ActionView::LookupContext.new([])
    ActionView::Base.new(lookup, {}, nil)
  end

  def builder(object: Post.new, object_name: :post)
    SmartFormBuilder::FormBuilder.new(object_name, object, @template, {})
  end
end
