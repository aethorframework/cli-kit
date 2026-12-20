# frozen_string_literal: true

require_relative "bolt"

module AethorKit
  module Spinner
    # The indeterminate bar of the {Heartbeat}: the bolt of the logo bounces from side to side of the bar,
    # changing through the shades of the {Bolt} flicker at each step. Without color it is a plain bolt.
    #
    # Answers the calls the {Heartbeat} makes of a bar: +start+, +advance+ and +finish+.
    class BoltBar
      CLEAR_LINE = "\r\e[2K"
      HIDE_CURSOR = "\e[?25l"
      SHOW_CURSOR = "\e[?25h"

      # Counts the time since it started and tells it as +1m12s+.
      class Stopwatch
        def initialize(clock)
          @clock = clock
          @started_at = nil
        end

        # @return [void]
        def start
          @started_at = @clock.call
        end

        # @return [String]
        def to_s
          minutes, seconds = (@clock.call - @started_at).to_i.divmod(60)
          minutes.zero? ? "#{seconds}s" : "#{minutes}m#{seconds}s"
        end
      end

      # What is drawn before and inside the bar.
      Layout = Data.define(:label, :width)

      # @param label [String] text before the bar
      # @param output [IO] where the bar draws
      # @param width [Integer] cells the bolt moves through
      # @param clock [#call] seconds, monotonic
      def initialize(label, output:, width:, clock: -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) })
        @layout = Layout.new(label:, width:)
        @output = output
        @watch = Stopwatch.new(clock)
        @step = 0
      end

      # @return [void]
      def start
        @watch.start
        @output.print(HIDE_CURSOR)
        draw
      end

      # Moves the bolt one cell and draws it in the next shade.
      #
      # @return [void]
      def advance
        @step += 1
        draw
      end

      # Clears the bar and shows the cursor again.
      #
      # @return [void]
      def finish
        @output.print(CLEAR_LINE, SHOW_CURSOR)
        @output.flush
      end

      # @return [String] the line as drawn now: label, bar and elapsed time
      def line
        cells = Array.new(@layout.width, " ").tap { |row| row[position] = Bolt.glyph(@step, @output) }
        "#{@layout.label} [#{cells.join}] #{@watch}"
      end

      private

      # The cell of the bolt: out to the last cell, then back.
      def position
        width = @layout.width
        turn = 2 * (width - 1)
        cell = @step % turn
        cell < width ? cell : turn - cell
      end

      def draw
        @output.print(CLEAR_LINE, line)
        @output.flush
      end
    end
  end
end
