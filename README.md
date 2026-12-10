# Shouter

Intermediate Ruby on Rails on upcase: https://thoughtbot.com/upcase/intermediate-ruby-on-rails

## Requirements

- Ruby 4.0.10 (see `.ruby-version`)
- Rails 8.1
- SQLite 3
- ImageMagick (`convert`) and `file`, used by kt-paperclip for photo shouts

## Setup

```sh
bundle install
bin/rails db:prepare
bin/rails server
```

## Tests

```sh
bin/rails test
```

## Configuration

Development and test generate their own secret key base in `tmp/`. In production set:

- `SECRET_KEY_BASE`
- `RAILS_SERVE_STATIC_FILES` (optional) to serve `public/` from Rails
