# frozen_string_literal: true

module AethorKit
  # Prints the error output of a failed quiet command in the kit's layout.
  #
  # While a spinner is open ({.hold}) the text waits, so it does not break the spinner line;
  # {.release} prints it under the spinner's outcome. Lines are indented to the message column
  # of +say_status+, and a long output keeps its first and last lines ({Block}).
  module FailureOutput
    MAX_LINES = 10
    # Leading lines always shown when the output is cut.
    HEAD_LINES = 3
    # Width of the +say_status+ status column plus its two-space gap.
    INDENT = " " * 14

    # Error output kept while something holds it.
    class Pending
      def initialize
        @mutex = Mutex.new
        @holders = []
        @blocks = []
      end

      # @param block [String]
      # @return [Boolean] whether +block+ waits (something holds the output)
      def defer(block)
        @mutex.synchronize do
          held = !@holders.empty?
          @blocks << block if held
          held
        end
      end

      # @param holder [Object]
      # @return [void]
      def hold(holder)
        @mutex.synchronize { @holders << holder unless @holders.include?(holder) }
      end

      # @param holder [Object]
      # @return [Array<String>] the waiting blocks once nothing holds the output, else none
      def release(holder)
        @mutex.synchronize do
          @holders.delete(holder)
          @holders.empty? ? @blocks.slice!(0..) : []
        end
      end
    end

    # The shown part of one command's error output.
    class Block
      # @param text [String]
      def initialize(text)
        @lines = text.to_s.lines.map(&:rstrip).reject(&:empty?)
      end

      # The first {HEAD_LINES} lines usually name the error and the last ones its cause, so a
      # long output keeps both ends with a hint where lines were hidden.
      #
      # @return [String] at most {MAX_LINES} lines, indented
      def to_s
        shown.map { |line| "#{INDENT}#{line}" }.join("\n")
      end

      private

      def shown
        hidden = @lines.size - MAX_LINES
        return @lines unless hidden.positive?

        [
          *@lines.first(HEAD_LINES),
          Text.lookup("failure_output.hidden", count: hidden),
          *@lines.last(MAX_LINES - HEAD_LINES),
        ]
      end
    end

    PENDING = Pending.new

    class << self
      # @param text [String] error output of the failed command
      # @param io [IO]
      # @return [void]
      def report(text, io: $stderr)
        block = format(text)
        io.puts(block) unless block.empty? || PENDING.defer(block)
      end

      # @param holder [Object] usually a spinner session
      # @return [void]
      def hold(holder)
        PENDING.hold(holder)
      end

      # Ends +holder+'s hold; prints the waiting text once nothing holds it. Safe to call twice.
      #
      # @param holder [Object]
      # @param io [IO]
      # @return [void]
      def release(holder, io: $stderr)
        PENDING.release(holder).each { |block| io.puts(block) }
      end

      # @param text [String]
      # @return [String]
      def format(text)
        Block.new(text).to_s
      end
    end
  end
end
