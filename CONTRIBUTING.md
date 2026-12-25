# Contributing to aethor-cli-kit

```bash
bundle install
bundle exec rspec
bundle exec rubocop
bundle exec reek .               # with a path: without one it checks nothing
```

RSpec, RuboCop and Reek pass with zero failures and offenses before a change is done. RuboCop and Reek
stay at their strict defaults: fix the code or the spec, never relax a cop or add a suppression comment.

## Trying a change

`bin/sandbox` builds the gem from your checkout and installs it in a sandbox apart from the gems of your machine:

```bash
bin/sandbox build [--reset]   # build and install (--reset removes the installed gems first)
bin/sandbox demo              # draw the logo, the palette, a report and a spinner with that install
bin/sandbox shell             # a shell where `require "aethor_kit"` finds the sandbox install
bin/sandbox pwd | env | reset | clean
```

The sandbox is `${XDG_CACHE_HOME:-~/.cache}/aethor-cli-kit/sandbox`; set `AETHOR_KIT_SANDBOX` to move it. `aethor` and
`aethorify` have the same commands, so a change here can be tried in each of them.

Specs mirror `lib/aethor_kit/` under `spec/aethor_kit/`. Any spec that compares CLI output pins the
palette (`spec_helper` does) and the terminal width.

## Contributor License Agreement

Contributors accept [CLA.md](CLA.md) by commenting `I have read the CLA and I agree to it` on their pull
request. Contributions on behalf of a company need a corporate agreement: write to
<dev@aethorframework.org> first.

## Releasing

Run `bin/bump <X.Y.Z|patch|minor|major>`: it changes `AethorKit::VERSION`, folds `[Unreleased]` in `CHANGELOG.md` into a dated section and syncs `Gemfile.lock`. Commit those files in a pull request. Merging it
into `main` runs the **Release** workflow, which tags `vX.Y.Z` and publishes the gem to RubyGems.org with
trusted publishing. A published version cannot be reused, only yanked.

## Security

Do not open a public issue for a vulnerability. Write to <dev@aethorframework.org>.
