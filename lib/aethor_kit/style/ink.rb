# frozen_string_literal: true

module AethorKit
  module Style
    # Styles text for one Thor shell, in the roles of the palette. Each method returns what Thor's
    # +set_color+ makes of the text, so the colors go away when the shell shows none. Built with
    # {Style.on}.
    Ink = Data.define(:shell) do
      # @param text [String]
      # @return [String] +text+ in bold
      def bold(text)
        shell.set_color(text, :bold)
      end

      # @param text [String] a command or a URL
      # @return [String] +text+ in Ice, bold
      def strong(text)
        shell.set_color(text, *Style.escape(:strong), :bold)
      end

      # @param text [String] a section or category title
      # @return [String] +text+ in the violet of the brand, bold
      def accent(text)
        shell.set_color(text, *Style.escape(:accent), :bold)
      end

      # @param text [String] a description, a hint, the purpose of a step
      # @return [String] +text+ in Fog, or as it is where the palette has no Fog
      def muted(text)
        color = Style.escape(:muted)
        color ? shell.set_color(text, color) : text
      end
    end
  end
end
