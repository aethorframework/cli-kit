# frozen_string_literal: true

require "io/console"

require_relative "../text_wrap"
require_relative "../style"

module AethorKit
  module Report
    # Writes the lines of a report (`aethor doctor`, `aethor init`) to a Thor shell, wrapped to the terminal
    # and aligned with the message column of +say_status+.
    class Writer
      # The width of the status word in +say_status+, and the column its message starts at.
      STATUS_WIDTH = 12
      INDENT = " " * (STATUS_WIDTH + 2)
      DEFAULT_WIDTH = 80
      MIN_WIDTH = 20

      # @param shell [Thor::Shell]
      # @param width [Integer, nil] the terminal width; the console's when nil
      def initialize(shell, width: nil)
        @shell = shell
        @width = width
      end

      # @return [Thor::Shell]
      attr_reader :shell

      # @param label [Symbol]
      # @param text [String]
      # @param color [Symbol]
      # @return [void]
      # The status column of +say_status+, written here because Thor's takes only its named colors and
      # prints any other in green.
      def status(label, text, color)
        word = shell.set_color(label.to_s.rjust(STATUS_WIDTH), color, :bold)
        shell.say("#{word}  #{TextWrap.hanging(text, width: wrap_width, indent: INDENT)}\n")
      end

      # Writes +text+ after +lead+, at +indent+; the lines it wraps onto line up after +lead+.
      #
      # @param text [String]
      # @param lead [String] e.g. `- `, `-> `, `1. `
      # @param indent [String]
      # @yieldparam line [String] each wrapped line, to style it on its own (e.g. {#muted})
      # @yieldreturn [String]
      # @return [void]
      def item(text, lead:, indent: INDENT)
        leads = [lead, " " * Style.width(lead)]
        room = [columns - indent.size - leads.last.size, MIN_WIDTH].max
        TextWrap.words(text, width: room).each_with_index do |line, index|
          shell.say("#{indent}#{leads[[index, 1].min]}#{block_given? ? yield(line) : line}")
        end
      end

      # @param text [String]
      # @return [void]
      def line(text = "")
        shell.say(text)
      end

      # @param text [String]
      # @param color [Symbol]
      # @return [String]
      def bold(text, color)
        shell.set_color(text, color, true)
      end

      # @param text [String] a command or a URL
      # @return [String] +text+ in Ice, bold, when the shell shows color
      def strong(text)
        ink.strong(text)
      end

      # @param text [String] a description, a hint, the purpose of a step
      # @return [String] +text+ in Fog, when the shell shows color
      def muted(text)
        ink.muted(text)
      end

      # @param text [String] a section or category title
      # @return [String] +text+ in the accent of the brand, when the shell shows color
      def accent(text)
        ink.accent(text)
      end

      private

      def ink
        @ink ||= Style.on(shell)
      end

      # The width a status message wraps to: the one given, else the terminal's. Into a pipe or a file it does not
      # wrap (its lines stay whole, for the tools that read them), though its own line breaks still line up.
      def wrap_width
        return @width if @width

        terminal? ? columns : Float::INFINITY
      end

      def terminal?
        shell.__send__(:stdout).tty? # Thor keeps the stream of its shells protected
      end

      # A pseudo-terminal can report 0 columns; that counts as unknown.
      def columns
        @width || [IO.console&.winsize&.last.to_i, DEFAULT_WIDTH].find(&:positive?)
      rescue StandardError
        DEFAULT_WIDTH
      end
    end
  end
end
