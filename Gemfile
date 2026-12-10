source 'https://rubygems.org'

ruby file: '.ruby-version'

gem 'rails', '~> 8.1.4'
gem 'sqlite3', '~> 2.1'
gem 'puma', '~> 8.1.4'

gem 'sprockets-rails'
gem 'jquery-rails'
gem 'turbolinks', '~> 5.2'
gem 'jbuilder'

gem 'oath', '~> 1.1'
gem 'oath-generators'

# monban was renamed to oath (same API, Oath:: namespace).
# Paperclip is no longer maintained; kt-paperclip is the maintained drop-in fork.
gem 'kt-paperclip', '~> 8.0'

gem 'tzinfo-data', platforms: %i[windows jruby]

group :development, :test do
  gem 'debug', '1.11.1', platforms: %i[mri windows], require: 'debug/prelude'
  gem 'rubocop-rails-omakase', require: false
end

group :development do
  gem 'web-console', '~> 4.3'
end
