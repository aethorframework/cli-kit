# frozen_string_literal: true

require_relative "settings"
require_relative "text"
require_relative "style"
require_relative "logo/half_blocks"
require_relative "logo/raster"
require_relative "logo/terminal"
require_relative "logo/words"

module AethorKit
  # The Aethor mark for the terminal: half blocks in 256 colors, 16 columns wide, sampled for the cell of
  # the terminal so it keeps its proportions, with the wordmark, the version and any other lines beside it,
  # starting at its top. +truecolor+ in the logo variable ({Settings#logo_env}, +AETHOR_LOGO+ by default) draws it
  # in 24-bit color, and a terminal too narrow for it gets 12 columns (in truecolor when it has it). Where
  # 256 colors are not there (a pipe, NO_COLOR, TERM=dumb), nothing is drawn.
  class Logo
    COLUMNS = { wide: 16, narrow: 12 }.freeze
    # The columns the wide logo needs with its wordmark beside it.
    WIDE_NEEDS = 36
    INDENT = "  "
    GAP = "   "

    class << self
      # @param terminal [Terminal]
      # @param side [Array<String>, nil] lines beside the logo, after a blank one under the title (the URL
      #   of the apps portal, the usage)
      # @return [Array<String>] the lines to print before the output, none when the terminal cannot show it
      def lines(terminal = Terminal.detect, env: ENV, side: nil)
        return [] unless terminal.art

        new(terminal, preference: env[SETTINGS.logo_env]).lines(side ? ["", *side] : [])
      end

      # @param terminal [Terminal]
      # @param side [Array<String>] lines to write beside the logo
      # @return [Boolean] whether the widest of them fits beside the wide logo in the terminal
      def fits?(terminal, side)
        width = terminal.columns
        return true unless width

        side.map { |line| Style.width(line) }.max.to_i <= width - beside_column
      end

      # @return [Integer] the column the lines beside the logo start at
      def beside_column
        INDENT.size + COLUMNS.fetch(:wide) + GAP.size
      end

      # @param extra [Array<String>] lines after the title
      # @return [Array<String>] the title, the wordmark (spaced and bold) and the version in one line, then +extra+
      def beside(extra = [])
        [Words.title, *extra]
      end

      # @param side [Array<String>] the lines beside the mark
      # @param rows [Integer] how many rows the mark has
      # @param footer [String, nil] a line for the last row of the mark
      # @return [Array<String>] +side+ with +footer+ on the last row of the mark, unless +side+ reaches it
      def with_footer(side, rows, footer)
        gap = rows - 1 - side.size
        return side unless footer && gap >= 0

        [*side, *Array.new(gap), footer]
      end

      # @param art [Array<String>] the rows of the logo, each +width+ cells
      # @param side [Array<String>] the lines beside it, the first on the top row of the mark
      # @param width [Integer]
      # @return [Array<String>] the rows, longer than the logo when +side+ is
      def compose(art, side, width)
        padded(visible(art), side.size, width).zip(side).map do |line, text|
          "#{INDENT}#{line}#{"#{GAP}#{text}" if text}".rstrip
        end
      end

      # @param art [Array<String>]
      # @return [Array<String>] the rows of +art+ that draw something: the sampling can leave an empty row
      #   above or below the mark, and the text starts on the first row that shows
      def visible(art)
        drawn = art.each_index.select { |index| art.fetch(index).match?(/\S/) }
        drawn.empty? ? art : art[drawn.first..drawn.last]
      end

      # @return [Array<String>] +art+ with blank rows of +width+ cells until it has +rows+ rows
      def padded(art, rows, width)
        art + Array.new([rows - art.size, 0].max) { " " * width }
      end
    end

    # @param terminal [Terminal]
    # @param preference [String, nil] +truecolor+ to draw the wide logo in 24-bit color
    def initialize(terminal, preference: nil)
      @terminal = terminal
      @preference = preference
    end

    # @param extra [Array<String>] lines beside the logo, under the version
    # @return [Array<String>] the logo with the wordmark, the version and +extra+ beside it from the top, then a
    #   blank line
    def lines(extra = [])
      art = HalfBlocks.new(Raster.load, columns:, cell_ratio: @terminal.cell_ratio, palette:).lines
      logo = self.class
      side = logo.with_footer(logo.beside(extra), logo.visible(art).size, footer)
      logo.compose(art, side, columns) + [""]
    end

    private

    # The pointer to the site, when the terminal is wide enough for it beside the mark.
    def footer
      line = Words.more
      line if self.class.fits?(@terminal, [line])
    end

    def narrow?
      width = @terminal.columns
      width ? width < WIDE_NEEDS : false
    end

    def columns
      COLUMNS.fetch(narrow? ? :narrow : :wide)
    end

    def palette
      truecolor = narrow? ? @terminal.truecolor : @preference == "truecolor"
      truecolor ? HalfBlocks::Truecolor : HalfBlocks::Cube
    end
  end
end
