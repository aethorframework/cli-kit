# frozen_string_literal: true

require_relative "../style"

module AethorKit
  module Spinner
    # The spinner of the CLI: the bolt of the logo, flickering through the shades of Thor with a flash, in
    # the status column, where the status word of the line it ends as appears.
    module Bolt
      GLYPH = "ϟ"
      # Without color it blinks.
      PLAIN = [GLYPH, GLYPH, GLYPH, " "].freeze
      # Frames per second.
      INTERVAL = 8
      # The width of the status column of +say_status+.
      COLUMN = 12

      module_function

      # @param out [IO] where the spinner draws: its color depends on that stream, not on stdout
      # @return [Array<String>] one bolt per shade of the palette's flicker, or {PLAIN} without color
      def frames(out = $stdout)
        return PLAIN unless Style.color?(ENV, out)

        Style.palette.flicker.map { |color| "#{color}#{GLYPH}#{Style::RESET}" }
      end

      # @param step [Integer] how many times the spinner has moved
      # @param out [IO] where the spinner draws
      # @return [String] the bolt of +step+ in its shade of the flicker; the plain bolt without color
      def glyph(step, out = $stdout)
        frames = frames(out)
        frames == PLAIN ? GLYPH : frames.fetch(step % frames.size)
      end

      # @return [String] the line of the spinner: the bolt right-aligned in the status column, then the title
      def template
        "#{" " * (COLUMN - 1)}:spinner  :title"
      end
    end
  end
end
