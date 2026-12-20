# aethor-cli-kit

The terminal identity of the Aethor command line tools, in one gem: the color palette, the logo drawn
with half blocks, the status-column report writer, the bolt spinners and the help layout for Thor.
`aethor` and `aethorify` use it, so a change to a color or a spinner frame happens here once.

## Install

```ruby
gem "aethor-cli-kit", "~> 0.1"
```

Needs Ruby 4.0 or later. The Thor pieces are optional: add `thor` to your own gemspec and
`require "aethor_kit/thor"`.

## Use

```ruby
require "aethor_kit"

AethorKit.configure do |settings|
  settings.program_version = MyTool::VERSION
  settings.translator = ->(key, **values) { I18n.t("my_tool.#{key}", **values, default: nil) }
end

puts AethorKit::Logo.lines(side: ["usage: my_tool COMMAND"])
puts AethorKit::Style.paint("ready", :ok)
```

| Piece | What it does |
|---|---|
| `AethorKit::Style` | The palette (violet, amber, mint, coral), roles and the rules for `NO_COLOR` and `FORCE_COLOR`. |
| `AethorKit::Logo` | The mark in 256 colors or truecolor, sized to the terminal's cell ratio, with text beside it. Nothing is drawn on a pipe. |
| `AethorKit::Spinner` | Bolt spinners with a heartbeat for long steps. |
| `AethorKit::Report::Writer` | A status column (`ok`, `warning`, `error`) with wrapped items. |
| `AethorKit::Cli::Shell`, `HelpRenderer` | A Thor shell in the palette and the help with usage and examples. |

Words the kit prints (`AethorKit::Text::DEFAULTS`) are English; a program translates them through
`settings.translator`, which gets the key and the values and returns the text or `nil`.

Environment: `NO_COLOR`, `FORCE_COLOR`, `AETHOR_THEME` (`dark` or `light`) and `AETHOR_LOGO=truecolor`
(the variable name is `settings.logo_env`).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions need the CLA ([CLA.md](CLA.md)). Licensed under
Apache-2.0 ([LICENSE.txt](LICENSE.txt)); the Aethor name and logo are trademarks ([TRADEMARKS.md](TRADEMARKS.md)).
