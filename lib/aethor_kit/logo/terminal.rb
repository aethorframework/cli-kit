# frozen_string_literal: true

require "io/console"

module AethorKit
  class Logo
    # What the terminal can show the logo with: whether to draw it at all, whether truecolor is wanted and
    # available, how many columns it has and the height / width of its cell.
    Terminal = Data.define(:art, :truecolor, :columns, :cell_ratio) do
      class << self
        # @param env [Hash, ENV]
        # @param out [IO]
        # @param input [IO]
        # @return [Terminal]
        def detect(env: ENV, out: $stdout, input: $stdin)
          terminal = out.tty?
          new(
            art: Capabilities.art?(env, out),
            truecolor: Capabilities.truecolor?(env),
            columns: (Capabilities.columns(out) if terminal),
            cell_ratio: (CellRatio.ask(out, input) if terminal && input.tty?) || CellRatio::DEFAULT,
          )
        end
      end
    end

    # What the environment says about color (NO_COLOR, FORCE_COLOR, TERM, COLORTERM).
    module Capabilities
      TRUECOLOR = /\A(truecolor|24bit)\z/i

      module_function

      # @return [Boolean] whether to draw the logo: 256 colors on a terminal, or color forced; never with
      #   NO_COLOR or TERM=dumb
      def art?(env, out)
        term = env["TERM"].to_s
        return false if set?(env, "NO_COLOR") || term == "dumb"

        forced?(env) || (out.tty? && (truecolor?(env) || term.include?("256color")))
      end

      # @return [Boolean] whether FORCE_COLOR asks for color whatever the output
      def forced?(env)
        !["", "0"].include?(env["FORCE_COLOR"].to_s)
      end

      # @return [Boolean] whether the terminal says it shows 24-bit color
      def truecolor?(env)
        env["COLORTERM"].to_s.match?(TRUECOLOR) || set?(env, "WT_SESSION")
      end

      # @return [Integer, nil] the width of the terminal, nil when it does not say
      def columns(out)
        width = out.winsize.last
        width if width.positive?
      rescue StandardError
        nil
      end

      def set?(env, name)
        !env[name].to_s.empty?
      end
    end

    # The height / width of the terminal's cell, asked with CSI 16 t (xterm, iTerm2, kitty and WezTerm
    # answer `CSI 6 ; height ; width t`).
    module CellRatio
      DEFAULT = 2.0
      QUERY = "\e[16t"
      ANSWER = /\e\[6;(\d+);(\d+)t/
      TIMEOUT = 0.3

      module_function

      # @return [Float, nil] nil when the terminal does not answer in time
      def ask(out, input)
        answer = input.raw { exchange(out, input) }
        height, width = answer.match(ANSWER)&.captures&.map(&:to_f)
        height / width if height && width&.positive?
      rescue StandardError
        nil
      end

      def exchange(out, input)
        out.write(QUERY)
        out.flush
        read_answer(input)
      end

      def read_answer(input)
        answer = +""
        while input.wait_readable(TIMEOUT) && (char = input.getc)
          answer << char
          break if char == "t"
        end
        answer
      end
    end
  end
end
