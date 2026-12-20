# frozen_string_literal: true

module AethorKit
  module Style
    # The colors of the brand for each role of the CLI, for a dark or a light terminal background, as
    # foreground escape codes in 24-bit color or in the nearest of the 256-color palette. The background of
    # the terminal is never painted.
    #
    # * +accent+: Aether, for what organizes the output (section titles, "Next steps:", the phases).
    # * +ok+, +warning+, +error+: the status words (mint, Thor amber, coral).
    # * +muted+: Fog, for what is secondary (descriptions, the purpose of a step, hints).
    # * +strong+: Ice, for commands and URLs, in bold.
    #
    # A role a theme leaves empty (+muted+ and +strong+ on a light background, where Fog and Ice do not
    # read) keeps the terminal's own foreground.
    class Palette
      ROLES = %i[accent ok warning error muted strong].freeze
      THEMES = {
        dark: {
          accent: "8E77FF", # Aether Light
          ok: "4FD1A5", # mint
          warning: "CC7705", # Thor Light
          error: "FF6B7A", # coral
          muted: "A9ACCB", # Fog
          strong: "F4F5FF", # Ice
        },
        light: {
          accent: "6943E0", # Aether Deep
          ok: "0F8A64", # deep mint
          warning: "9E4904", # Thor Deep
          error: "C7354A", # deep coral
          muted: nil,
          strong: nil,
        },
      }.freeze
      # The colors the bolt of the spinner flickers through: the shades of Thor and a flash (Ice on a dark
      # background, Aether Deep on a light one).
      FLICKER = {
        dark: %w[CC7705 B45305 9E4904 B45305 CC7705 F4F5FF],
        light: %w[9E4904 B45305 CC7705 B45305 9E4904 6943E0],
      }.freeze
      # The six levels of each channel in the 6x6x6 cube of the 256-color palette.
      CUBE_LEVELS = [0, 95, 135, 175, 215, 255].freeze

      class << self
        # @param hex [String] +RRGGBB+
        # @return [Array<Integer>]
        def rgb(hex)
          hex.scan(/\h\h/).map { |pair| Integer(pair, 16) }
        end

        # @param rgb [Array<Integer>]
        # @return [Integer] the index of the nearest color of the cube or of the gray ramp (232-255)
        def index(rgb)
          levels = rgb.map { |value| nearest_level(value) }
          gray = gray_level(rgb)
          gray_nearer?(rgb, gray, levels) ? 232 + gray : 16 + (36 * levels[0]) + (6 * levels[1]) + levels[2]
        end

        private

        def gray_nearer?(rgb, gray, levels)
          distance(rgb, [8 + (10 * gray)] * 3) < distance(rgb, levels.map { |level| CUBE_LEVELS.fetch(level) })
        end

        def nearest_level(value)
          CUBE_LEVELS.each_index.min_by { |level| (CUBE_LEVELS.fetch(level) - value).abs }
        end

        def gray_level(rgb)
          ((rgb.sum / 3.0) - 8).fdiv(10).round.clamp(0, 23)
        end

        def distance(one, other)
          one.zip(other).sum { |mine, theirs| (mine - theirs)**2 }
        end
      end

      # @param theme [Symbol] +:dark+ or +:light+
      # @param truecolor [Boolean] whether the terminal shows 24-bit color
      def initialize(theme:, truecolor:)
        @theme = THEMES.fetch(theme)
        @flicker = FLICKER.fetch(theme)
        @truecolor = truecolor
      end

      # @param role [Symbol] one of {ROLES}
      # @return [String, nil] its foreground escape code, nil for the terminal's own foreground
      def escape(role)
        hex = @theme.fetch(role)
        hex && code(self.class.rgb(hex))
      end

      # @return [Array<String>] the escape codes of the bolt's flicker, in order ({FLICKER})
      def flicker
        @flicker.map { |hex| code(self.class.rgb(hex)) }
      end

      private

      def code(rgb)
        @truecolor ? "\e[38;2;#{rgb.join(";")}m" : "\e[38;5;#{self.class.index(rgb)}m"
      end
    end
  end
end
