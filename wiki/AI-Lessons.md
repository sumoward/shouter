# AI Lessons Learned — Shouter

This page captures what I learned while building, modernizing, and testing **shouter** with AI coding tools.

## Key Takeaways

- Modernizing an older Rails app with AI caught subtle UX and validation mismatches, such as preserving rejected text shout drafts and aligning character limits between UI and Rails validations.
- Adding integration and smoke tests gave me confidence to refactor controllers and views without breaking core sign-in and feed flows.
- Running the full Rails test suite in GitHub Actions keeps future Ruby/Rails upgrades safe.

## Workflow Notes

- I keep verification automated (unit tests, linters, or offline checks) so AI-assisted changes are validated objectively rather than by eye.
- I review security-sensitive paths—credentials, proxy headers, serialization, and file I/O—explicitly before publishing a repository.
