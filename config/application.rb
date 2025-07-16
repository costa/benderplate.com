require_relative 'boot'

require 'rails/all'

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module BenderplateCom
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join('extras')

    config.action_controller.include_all_helpers = false

    # NOTE integrating https://github.com/actindi/act-fluent-logger-rails
    # (logging stuff moved from production.rb)

    # Use default logging formatter so that PID and timestamp are not suppressed.
    config.log_formatter = ::Logger::Formatter.new

    # Use a different logger for distributed setups.
    # require 'syslog/logger'
    # config.logger = ActiveSupport::TaggedLogging.new(Syslog::Logger.new 'app-name')

    config.log_level = ENV.fetch('RAILS_LOG_LEVEL', 'info')

    config.logger =
      if ENV['RAILS_LOG_TO_STDOUT'].present?
        logger = ActiveSupport::Logger.new(STDOUT)
        logger.formatter = config.log_formatter
        ActiveSupport::TaggedLogging.new logger
      else
        ActFluentLoggerRails::Logger.new settings: {
                                           host: ENV['FLUENTD_HOST'],
                                           port: ENV['FLUENTD_PORT'].to_i,
                                           tag: 'benderplatecom',
                                           messages_type: 'array',
                                           severity_key: '@tag'
                                         }
      end

    # Prevent health checks from clogging up the logs.
    config.silence_healthcheck_path = '/up'

    # NOTE from environments/production.rb previously
    config.hosts << 'localhost' <<
      'benderplate.com'  # TODO? constantise?
  end
end
