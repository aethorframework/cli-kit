# frozen_string_literal: true

# Draws what aethor-cli-kit draws, from the gems of the sandbox (`bin/sandbox demo`).
require "aethor_kit"
require "stringio"

AethorKit.configure { |settings| settings.program_version = AethorKit::VERSION }

lines = AethorKit::Logo.lines(side: ["a program using aethor-cli-kit", "bin/sandbox demo"])
puts(lines.empty? ? "(no logo: this is not a color terminal; try FORCE_COLOR=1)" : lines)

%i[ok warning error].each { |status| puts "#{AethorKit::Style.paint(status.to_s.rjust(10), status)}  a status line" }
puts AethorKit::Style.paint("accent", :accent), AethorKit::Style.paint("muted", :muted)
puts AethorKit::Spinner::Bolt.frames.first(2).join(" ")
