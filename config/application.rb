require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module Shouter
  class Application < Rails::Application
    config.load_defaults 8.1
    config.active_storage.draw_routes = false
    config.active_storage.analyzers = []
    config.active_storage.variant_processor = :disabled
  end
end
