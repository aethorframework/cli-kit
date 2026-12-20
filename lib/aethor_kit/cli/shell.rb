# frozen_string_literal: true

require "thor"
require_relative "../style"

module AethorKit
  module Cli
    # The Thor shell of every command: Thor's color shell, with its color names shown in the palette of the
    # brand ({Style}), so a step that writes +say_status(:ok, ..., :green)+ prints mint, and
    # +:yellow+, +:red+ and +:cyan+ print amber, coral and violet.
    class Shell < Thor::Shell::Color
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
    end
  end
end
