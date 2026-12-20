# Standards

- Ruby, strict RuboCop (Shopify) and Reek with no suppressions.
- Specs mirror `lib/aethor_kit/`. `spec_helper` pins a dark 256-color palette and resets `AethorKit`
  settings before each example. Pin the terminal width in any spec that compares help output.
- In an example group, order definitions as the lib file does (`let`, `subject`, `before`, then examples).
- Every string the kit prints is a `Text::DEFAULTS` key, not a literal in a class.
- Comments are YARD, in English. Commit messages, changelog and docs are English.
- After a bulk move, `grep -rn 'require_relative "\."' lib` and load each file alone.
