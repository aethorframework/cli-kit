# frozen_string_literal: true

require "io/console"

require_relative "palette"

module AethorKit
  module Style
    # Whether the terminal's background is dark or light, so the palette keeps its contrast on it.
    #
    # +AETHOR_THEME+ (+dark+ or +light+) decides first, then +COLORFGBG+ (set by some terminals and by
    # rxvt), then the terminal's own answer to OSC 11 (its background color), asked only when stdin and
    # stdout are terminals and awaited {TIMEOUT} seconds. Without an answer it is dark.
    module Background
      # COLORFGBG background indexes that are light: white and bright white.
      LIGHT_INDEXES = [7, 15].freeze
      QUERY = "\e]11;?\e\\"
      ANSWER = %r{\e\]11;rgb:(\h+)/(\h+)/(\h+)}
      TIMEOUT = 0.2

      module_function

      # @param env [Hash, ENV]
      # @param ends [Array(IO, IO)] the output and the input of the terminal
      # @return [Symbol] +:dark+ or +:light+
      def detect(env = ENV, ends = [$stdout, $stdin])
        chosen = env["AETHOR_THEME"].to_s.downcase.to_sym
        return chosen if Palette::THEMES.key?(chosen)

        from_colorfgbg(env["COLORFGBG"]) || (ask(*ends) if ends.all?(&:tty?)) || :dark
      end

      # @param value [String, nil] +foreground;background+, e.g. +15;0+
      # @return [Symbol, nil]
      def from_colorfgbg(value)
        index = value.to_s.split(";").last
        return unless index&.match?(/\A\d+\z/)

        LIGHT_INDEXES.include?(Integer(index)) ? :light : :dark
      end

      # @return [Symbol, nil] nil when the terminal does not answer in time
      def ask(out, input)
        channels = query(out, input).match(ANSWER)&.captures
        channels && theme_of(channels)
      rescue StandardError
        nil
      end

      # @return [String] what the terminal answers to OSC 11, read in raw mode
      def query(out, input)
        input.raw do
          out.write(QUERY)
          out.flush
          read_answer(input)
        end
      end

      # @param channels [Array<String>] the hex channels of the answer, 1 to 4 digits each
      # @return [Symbol] +:light+ when its luminance is over one half
      def theme_of(channels)
        red, green, blue = channels.map { |channel| Integer(channel, 16).fdiv((16**channel.size) - 1) }
        luminance = (0.2126 * red) + (0.7152 * green) + (0.0722 * blue)
        luminance > 0.5 ? :light : :dark
      end

      # The answer ends with BEL or with ST (ESC \).
      def read_answer(input)
        answer = +""
        while input.wait_readable(TIMEOUT) && (char = input.getc)
          answer << char
          break if char == "\a" || answer.end_with?("\e\\")
        end
        answer
      end
    end
  end
end
