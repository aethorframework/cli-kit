# Architecture

```text
lib/aethor_kit.rb          loads everything except Thor
lib/aethor_kit/
├── settings.rb            program_version, logo_env, translator (AethorKit.configure)
├── text.rb                the words the kit prints, English defaults, translator hook
├── style.rb + style/      palette, ink, background detection, NO_COLOR / FORCE_COLOR
├── logo.rb + logo/        half blocks, raster (aethor.rgba), terminal capabilities, words beside the mark
├── spinner.rb + spinner/  drivers and sessions (spinner.rb), bolt, bolt bar, heartbeat, registry
├── failure_output.rb      error output of a failed quiet command, held while a spinner is open
├── text_wrap.rb           word wrapping for the report writer
├── report/writer.rb       status column and wrapped items
├── cli/                   Thor shell and help renderer (needs `require "aethor_kit/thor"`)
└── thor.rb                entry point of the Thor pieces
```

`Style` is the base: `Logo`, `Spinner` and `Report` ask it for colors. `Text` and `Settings` are the only
way a program reaches in. `Logo` samples `aethor.rgba` (header line `AETHOR width height`, then RGBA bytes
row by row) at display time to fit the terminal's cell ratio.

The gem depends on `tty-spinner`. Thor is not a dependency: the program that loads `aethor_kit/thor`
supplies it.
