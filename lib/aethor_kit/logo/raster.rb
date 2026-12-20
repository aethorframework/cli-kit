# frozen_string_literal: true

module AethorKit
  class Logo
    # A box of the raster, in raster pixels: from (+left+, +top+) to (+right+, +bottom+).
    Box = Data.define(:left, :top, :right, :bottom) do
      # @param width [Integer] the width of the raster
      # @param height [Integer] the height of the raster
      # @return [Array<Array(Integer, Integer)>] the column and row of each pixel it covers
      def cells(width, height)
        rows = (top.floor...[bottom.ceil, height].min).to_a
        columns = (left.floor...[right.ceil, width].min).to_a
        rows.product(columns).map(&:reverse)
      end
    end

    # The logo the terminal mark is sampled from: +aethor.rgba+, a header line (+AETHOR width height+) and
    # the RGBA bytes row by row, written by +dev/logo/build.rb+.
    Raster = Data.define(:width, :height, :bytes) do
      class << self
        # @param path [String]
        # @return [Raster]
        def load(path = File.join(__dir__, "aethor.rgba"))
          header, bytes = File.binread(path).split("\n", 2)
          _name, width, height = header.split
          new(width: Integer(width), height: Integer(height), bytes:)
        end
      end

      # @param box [Box]
      # @return [Array(Array<Integer>, Float), Array(nil, Float)] the average color of the box, weighted by
      #   opacity (nil when it is empty), and how much of it is opaque
      def sample(box)
        Blend.call(box.cells(width, height).map { |column, row| pixel(column, row) })
      end

      private

      def pixel(column, row)
        bytes.byteslice(((row * width) + column) * 4, 4).unpack("C4")
      end
    end

    # Mixes RGBA pixels into one color, each weighted by its opacity.
    module Blend
      module_function

      # @param pixels [Array<Array<Integer>>] RGBA values
      # @return [Array(Array<Integer>, Float), Array(nil, Float)]
      def call(pixels)
        weights = pixels.map { |pixel| pixel.last / 255.0 }
        opacity = weights.sum
        return [nil, 0.0] if opacity.zero?

        [mix(pixels, weights, opacity), opacity / pixels.size]
      end

      # @return [Array<Integer>] the RGB of the pixels, each weighted by its opacity
      def mix(pixels, weights, opacity)
        [0, 1, 2].map { |channel| (weighted(pixels, weights, channel) / opacity).round }
      end

      # @return [Float] the sum of one channel, each pixel weighted by its opacity
      def weighted(pixels, weights, channel)
        pixels.zip(weights).sum { |pixel, weight| pixel[channel] * weight }
      end
    end
  end
end
