# NOTE good for containerised dev/test/prod
# TODO always check the sync with actual repo files
# also, should probably be upgraded away with 'subpath'd docker volumes
unless (RAILS_VAR_PATH = ENV['RAILS_VAR_PATH']).to_s.empty?
  require 'fileutils'
  %w[tmp app/assets/builds public/assets node_modules].each do |var_dir|
    FileUtils.mkdir_p File.join(RAILS_VAR_PATH, var_dir.gsub('/', '-'))
  end
end

ENV['BUNDLE_GEMFILE'] ||= File.expand_path('../Gemfile', __dir__)

require 'bundler/setup' # Set up gems listed in the Gemfile.
require 'bootsnap/setup' # Speed up boot time by caching expensive operations.
