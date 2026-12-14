# Shouter

A small social app from thoughtbot's [Intermediate Ruby on Rails](https://thoughtbot.com/upcase/intermediate-ruby-on-rails) course. Sign up, post text or photo shouts, and follow people to see their posts on your dashboard. Search looks for literal text, and clicking a hashtag shows shouts tagged with that exact tag.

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

Open <http://localhost:3000> and sign up. Create a second account to try following. Text shouts can be up to 280 characters; photo shouts accept JPEG, PNG, GIF, and WebP up to 5 MiB.

## Checks

```sh
bin/rails test
bundle exec rubocop app test
```

GitHub Actions runs both checks. For an existing checkout, back up the database and run `bin/rails db:migrate`; the follow migration removes duplicate, orphaned, and self-follow links.

## Configuration

Development and test generate their own secret key base in `tmp/`. In production set:

- `SECRET_KEY_BASE`
- `RAILS_SERVE_STATIC_FILES` (optional) to serve `public/` from Rails

Production requires HTTPS. For a deployment, precompile assets with `RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile`. Keep the database and `public/system/` on persistent storage, and cap request bodies at the reverse proxy. Photo shout pages require sign-in, but Paperclip image URLs are public; do not use them to share private images.

Login and signup limits use the address of the direct connection, not a forwarded header. When deploying behind a reverse proxy, configure it to rate-limit individual clients as well.

## Documentation

- [Wiki seed pages](wiki/Home.md) in this repository (to be published to the GitHub wiki)
- [Contributing](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [Code of conduct](CODE_OF_CONDUCT.md)

## Licence

MIT — see [LICENSE](LICENSE).
