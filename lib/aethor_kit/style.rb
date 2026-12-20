# frozen_string_literal: true

require_relative "logo/terminal"
require_relative "style/background"
require_relative "style/ink"
require_relative "style/palette"

module AethorKit
  # The colors and emphasis of the CLI, in one place: the {Palette} of the brand for the background of the
  # terminal ({Background}). The status words keep the colors a reader expects (mint for ok, amber for
  # warning, coral for error); the violet of the brand accents what organizes the output; commands and
  # URLs are Ice and bold; what is secondary is Fog.
  #
  # The methods that take a shell return what Thor's +set_color+ makes of the text, so Thor leaves the
  # colors out when the output is not a terminal or NO_COLOR is set. {Cli::Shell} maps Thor's color names
  # (+:green+, +:yellow+, +:red+, +:cyan+...) to the palette, so every +say_status+ takes it.
  module Style
    STATUS = {
      ok: :green,
      warning: :yellow,
      error: :red,
    }.freeze
    # Thor's color names and the role of the palette each one shows as.
    THOR_COLORS = {
      green: :ok,
      yellow: :warning,
      red: :error,
      cyan: :accent,
      blue: :accent,
      magenta: :accent,
      white: :strong,
    }.freeze
    BOLD = "\e[1m"
    RESET = "\e[0m"
    # Escape codes, to measure the width of styled text as it shows.
    ESCAPES = /\e\[[0-9;]*m/

    # The palette of this process, detected the first time a color is needed.
    module Current
      @mutex = Mutex.new
      @palette = nil

      module_function

      # @return [Palette]
      def palette
        @mutex.synchronize do
          @palette ||= Palette.new(theme: Background.detect, truecolor: Logo::Capabilities.truecolor?(ENV))
        end
      end

      # @param palette [Palette, nil] the palette to use from now on; nil detects it again
      # @return [void]
      def use(palette)
        @mutex.synchronize { @palette = palette }
      end
    end

    class << self
      # @return [Palette] the palette for this terminal
      def palette
        Current.palette
      end

      # @param palette [Palette, nil] the palette to use from now on; nil detects it again
      # @return [void]
      def use_palette(palette)
        Current.use(palette)
      end

      # @param status [Symbol] +:ok+, +:warning+ or +:error+
      # @return [Symbol] the Thor color name of its status word ({Cli::Shell} shows it in the palette)
      def status(status)
        STATUS.fetch(status)
      end

      # @param role [Symbol] a role of the {Palette}
      # @return [String, nil] its escape code, nil for the terminal's own foreground
      def escape(role)
        palette.escape(role)
      end

      # @param color [Symbol, String, true] a Thor color name, an escape code, or +true+ (bold, in Thor's
      #   old +color, bold+ form)
      # @return [Symbol, String] the escape code of the palette for a Thor color name it maps; else +color+
      def thor_color(color)
        return :bold if color == true

        role = THOR_COLORS[color]
        (role && escape(role)) || color
      end

      # @param shell [Thor::Shell]
      # @return [Ink] styles text for +shell+ (+strong+, +accent+, +muted+, +bold+)
      def on(shell)
        Ink.new(shell:)
      end

      # For output that does not go through a Thor shell (prompts, spinners), to stdout.
      #
      # @param text [String]
      # @param role [Symbol] a role of the {Palette}
      # @return [String] +text+ in the color of +role+ when stdout shows color, else +text+
      def paint(text, role)
        color = escape(role) if color?
        color ? "#{color}#{text}#{RESET}" : text
      end

      # @param role [Symbol] a role of the {Palette}
      # @return [Proc] paints the text it is given in the color of +role+ ({#paint})
      def painter(role)
        ->(text) { paint(text, role) }
      end

      # @return [Boolean] whether +out+ shows color: a terminal, not TERM=dumb, no NO_COLOR
      def color?(env = ENV, out = $stdout)
        out.tty? && env["TERM"] != "dumb" && env["NO_COLOR"].to_s.empty?
      end

      # @param text [String]
      # @return [Integer] how many columns +text+ takes on screen
      def width(text)
        text.gsub(ESCAPES, "").size
      end
    end
  end
end
