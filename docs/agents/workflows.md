# Workflows

## Release

1. `bin/bump <X.Y.Z|patch|minor|major>`, then commit what it lists in a pull request.
2. Merge into `main`: `.github/workflows/release.yml` tags `vX.Y.Z` and publishes the gem.
   If the workflow fails after the merge (the tag is still missing), fix the cause and run it again from
   the Actions tab (`workflow_dispatch`). The usual cause is the RubyGems trusted publisher: it must name
   this repository, `release.yml` and the `release` environment. If the run failed after `rake release`
   pushed the tag but before the gem was pushed, delete the remote tag `vX.Y.Z` first: with the tag in
   place the workflow believes the version is released. (Releasing a gem that does not exist yet needs a
   *pending* trusted publisher and the id of the RubyGems.org account as the `owner` input of
   `rubygems/release-gem`; 0.1.0 needed it and it was removed afterwards.)
3. Bump the dependency in `aethor` and `aethorify` in their own changes and review their fixture diffs.

## Add a palette role or a spinner frame

1. Change `style/palette.rb` or `spinner/bolt.rb`.
2. Update the specs that pin the output.
3. `bin/sandbox build` and `bin/sandbox demo`, then run the fixtures of `aethor` and `aethorify` against the branch (`gem "aethor-cli-kit", path: ...`).
4. Note the change in `CHANGELOG.md`; it is visible output for both tools.
