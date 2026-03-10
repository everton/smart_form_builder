require 'simplecov'

SimpleCov.start do
  enable_coverage :branch

  add_filter '/test/'
end

require 'minitest/autorun'
require 'action_view'
require 'active_model'
require 'smart_form_builder'
