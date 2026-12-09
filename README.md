# Shouter

Shouter is a small Rails app inspired by the Thoughtbot Upcase exercise. Create an account, post text or photos, follow people, and see your own and followed accounts' shouts on your dashboard. Search matches literal text; clicking a hashtag shows text shouts with that exact tag, regardless of letter case.

## Get started

Install the Ruby version in [`.ruby-version`](.ruby-version) and Bundler. The app uses SQLite, local disk storage, and server-rendered HTML; no JavaScript build, Solr server, or image-processing tools are required.

```sh
bin/setup
bin/rails server
```

Open <http://localhost:3000>, sign up, and create a second account to try following. Shouts and images are visible to any signed-in user, not just followers. Text shouts can contain up to 280 characters. Uploads accept JPEG, PNG, GIF, and WebP up to 5 MiB.

## Checks

```sh
bin/rails db:migrate
bin/rails test
bundle exec rubocop
```

The GitHub Actions workflow runs a fresh migration, the test suite, and RuboCop.

## Upgrading a Rails 4 checkout

1. Stop the old app and back up its SQLite databases and `public/system` files. Move any remaining legacy uploads out of the public web root before starting the new app.
2. Run `bin/rails db:migrate` in the environment you are upgrading. Email addresses are trimmed and lowercased; if two accounts would collide, the migration stops and an administrator must resolve the collision first. The follow migration removes duplicate, self, and orphaned relationships. Existing bcrypt password digests still work, but old sessions expire.
3. Import existing photo originals into Active Storage. Point at the former `public/system/photo_shouts/images` directory in your backup:

   ```sh
   LEGACY_PHOTO_ROOT=/absolute/path/to/backup/photo_shouts/images bin/rails shouter:import_photos
   ```

   Add `RAILS_ENV=production` for a production database. Already imported photos are skipped. Missing, oversized, and unsupported originals are reported without deleting their database rows. Back up the database and the new `storage/` directory together.

## Deployment notes

This is a single-instance tutorial app, not a ready-to-run public service. If deploying it, use HTTPS (enforced in production), set a persistent `SECRET_KEY_BASE`, mount persistent storage for SQLite and uploads, and run migrations before starting the server. Run `RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile` when building deployment assets. Keep the storage and database directories outside the web root, and set a request-body limit at the proxy so oversized uploads are blocked before reaching Rails.
