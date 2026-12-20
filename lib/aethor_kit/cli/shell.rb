# frozen_string_literal: true

require "thor"
require_relative "../style"
require_relative "../text_wrap"

module AethorKit
  module Cli
    # The Thor shell of every command: Thor's color shell, with its color names shown in the palette of the
    # brand ({Style}), so a step that writes +say_status(:ok, ..., :green)+ prints mint, and
    # +:yellow+, +:red+ and +:cyan+ print amber, coral and violet.
    class Shell < Thor::Shell::Color
      # The width of the status column of Thor's +say_status+.
      STATUS_WIDTH = 12

      # On a terminal, a status message longer than it wraps under itself, not under the status word: Thor puts
      # the lines after the first in the message column, this only breaks them to the room that column leaves.
      # Into a pipe or a file the message stays whole.
      #
      # @param status [String, Symbol]
      # @param message [String]
      # @param _rest [Array] Thor's +log_status+: false prints nothing, a color name colors the status
      # @return [void]
      def say_status(status, message, *)
        super(status, TextWrap.hanging(message, width: room, indent: ""), *)
      end

      # @param string [String]
      # @param colors [Array<Symbol, String, Boolean, nil>] Thor color names, escape codes, +:bold+, or the
      #   old +color, bold+ form (+true+ for bold)
      # @return [String]
      def set_color(string, *colors)
        styles =
          colors
            .compact
            .reject { |color| color == false }
            .map { |color| Style.thor_color(color) }
        return string if styles.empty? || !can_display_colors?

        super(string, *styles)
      end

      private

      # @return [Numeric] the room the message column leaves on a terminal; unlimited into a pipe or a file
      def room
        return Float::INFINITY unless stdout.tty?

        Thor::Shell::Terminal.terminal_width - STATUS_WIDTH - (2 * (padding + 1))
      end
    end
  end
end
