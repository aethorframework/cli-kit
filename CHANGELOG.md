## [Unreleased]

## [0.1.4] - 2026-12-24

### Fixed

- `TRADEMARKS.md`, which ships in the gem, and `CLA.md` name this project, `aethor-cli-kit`, instead of `aethor`.

## [0.1.3] - 2026-12-24

### Fixed

- A status message that fits in the room keeps its spacing. Since 0.1.1 the wrap split every message on whitespace and joined it back with single spaces, so a message that lines its own columns up (`Workspace     4 images`) lost the padding even when it was not wrapped.

## [0.1.2] - 2026-12-20

### Fixed

- A status message wraps to the terminal only when it is written to one. Into a pipe, a file or a CI log it stays whole, as it was before 0.1.1, so a tool that reads those lines (or a test that compares them) does not depend on a width nobody set; its own line breaks still line up under the message. A width given to `Report::Writer` still wraps to that width.

## [0.1.1] - 2026-12-20

### Fixed

- A status message longer than the terminal wraps under itself, in the message column, instead of under the status word: `Cli::Shell#say_status` and `Report::Writer#status` break it to the room that column leaves, keeping its own line breaks (`TextWrap.hanging`). A line keeps the indentation it starts with, and a list item (`- `, `* `, `1. `) wraps under its text, so a message can end with a list of files.

## [0.1.0] - 2026-12-20

### Added

- Extracted from aethor: palette, style, logo, spinners, report writer and Thor help renderer.
- The title beside the logo is one line, the wordmark and the version (`A E T H O R · 0.1.0`), and the pointer to the site (`logo.more`) stands on the last row of the mark when it fits.
- The detail help of `AethorKit::Cli::HelpRenderer` takes the styling of the brand where the shell shows color: the titles in violet, the examples and the options in bold and the option descriptions in grey. Without color the text is unchanged.
- The option tables of `AethorKit::Cli::HelpRenderer` list each option as it is typed (`-v, --verbose`, `--profile NAME`, `--no-follow` for a switch on by default), with its default only when it takes a value and the values it accepts as `(one of: ...)`.
