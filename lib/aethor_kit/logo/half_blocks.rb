# frozen_string_literal: true

require_relative "raster"

module AethorKit
  class Logo
    # Draws a {Raster} with half blocks: each cell shows two pixels, the upper one as the color of +▀+ and
    # the lower one as the background, so a pixel is a cell wide and half a cell high.
    class HalfBlocks
      UPPER = "▀"
      LOWER = "▄"
      # The top row of the mark, when it only has its lower pixel: three quarters of the cell, so the apex
      # starts where the capitals of the wordmark beside it start, not at the middle of the row.
      APEX = "▆"
      RESET = "\e[0m"
      # Below this coverage a pixel is left empty.
      COVERAGE = 0.5

      # @param raster [Raster]
      # @param columns [Integer] the width of the logo, in cells
      # @param cell_ratio [Float] the height / width of the terminal's cell
      # @param palette [#foreground, #background] {Truecolor} or {Cube}
      def initialize(raster, columns:, cell_ratio:, palette:)
        @raster = raster
        @columns = columns
        @cell_ratio = cell_ratio
        @palette = palette
      end

      # @return [Array<String>] the lines of the logo, each +columns+ cells wide
      def lines
        apex = pairs.index { |top, bottom| (top + bottom).any? }
        pairs.each_with_index.map { |pair, at| row(*pair, at == apex ? APEX : LOWER) }
      end

      private

      # @return [Array<Array>] the upper and the lower pixel row of each cell row
      def pairs
        pixels.each_slice(2).map { |top, bottom| [top, bottom || Array.new(@columns)] }
      end

      # One color (or nil) per pixel: +columns+ across, as many rows as keep the logo's proportions.
      def pixels
        step = @raster.width.to_f / @columns
        height = step * @cell_ratio / 2
        rows = (@raster.height / height).round
        (0...rows).to_a.product((0...@columns).to_a).map do |row, column|
          pixel(
            Box.new(
              left: column * step,
              top: row * height,
              right: (column + 1) * step,
              bottom: (row + 1) * height,
            )
          )
        end.each_slice(@columns).to_a
      end

      def pixel(box)
        color, coverage = @raster.sample(box)
        color if coverage >= COVERAGE
      end

      def row(top, bottom, lower)
        top.zip(bottom).map { |up, down| cell(up, down, lower) }.join
      end

      def cell(up, down, lower)
        return " " unless up || down
        return paint(down, lower) unless up

        paint(up, UPPER, down)
      end

      def paint(color, glyph, background = nil)
        "#{@palette.foreground(color)}#{@palette.background(background) if background}#{glyph}#{RESET}"
      end

      # 24-bit escape codes.
      module Truecolor
        module_function

        # @param rgb [Array<Integer>]
        # @return [String]
        def foreground(rgb) = "\e[38;2;#{rgb.join(";")}m"

        # @param rgb [Array<Integer>]
        # @return [String]
        def background(rgb) = "\e[48;2;#{rgb.join(";")}m"
      end

      # The 6x6x6 color cube of the 256-color palette.
      module Cube
        module_function

        # @param rgb [Array<Integer>]
        # @return [Integer] the index of the nearest cube color
        def index(rgb)
          red, green, blue = rgb.map { |value| (value / 255.0 * 5).round }
          16 + (36 * red) + (6 * green) + blue
        end

        # @param rgb [Array<Integer>]
        # @return [String]
        def foreground(rgb) = "\e[38;5;#{index(rgb)}m"

        # @param rgb [Array<Integer>]
        # @return [String]
        def background(rgb) = "\e[48;5;#{index(rgb)}m"
      end
    end
  end
end
