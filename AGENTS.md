# Agent context for aethor-cli-kit

A Ruby gem with the terminal identity shared by the `aethor` and `aethorify` command line tools: palette,
logo, report writer, spinners and the Thor help. This file is the index; the detail is in `docs/`.

## Commands

```bash
bundle exec rspec
bundle exec rubocop
bundle exec reek lib spec         # with paths: without them it checks nothing
gem build aethor-cli-kit.gemspec
bin/sandbox build                 # install the gem from this checkout in the sandbox; then `demo` or `shell`
bin/bump patch                    # X.Y.Z|patch|minor|major: version, changelog, lockfile
```

## What to read, and when

| Before you... | Read |
|---|---|
| Touch anything | [`docs/architecture.md`](docs/architecture.md) |
| Write or review code or specs | [`docs/agents/standards.md`](docs/agents/standards.md) |
| Do a task that comes back (release, add a spinner or a palette role) | [`docs/agents/workflows.md`](docs/agents/workflows.md) |
| Contribute | [`CONTRIBUTING.md`](CONTRIBUTING.md) |

## Rules that decide what is a bug

- Output is a contract: `aethor` and `aethorify` compare it byte for byte in their fixtures. A change to a
  color, a frame or a layout is a breaking change for them and goes in `CHANGELOG.md`.
- The kit knows no program: no `Aethor::` constants, no I18n, no Thor outside `aethor_kit/thor`. The program
  gives its version and words through `AethorKit.configure`.
- Public files must not name any other edition or its commands: `spec/package/forbidden_terms_spec.rb`
  fails on them.
- RuboCop and Reek stay at their strict defaults. Never relax a cop or add a suppression comment.
- No row of the logo ends in a space (Thor's `say` adds no newline after one).
