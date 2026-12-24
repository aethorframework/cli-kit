# frozen_string_literal: true

module AethorKit
  # Word-wraps text to a maximum line width for terminal output.
  module TextWrap
    # The narrowest a message is wrapped to, whatever the terminal says.
    MIN_ROOM = 20
    # What a paragraph starts with: its indentation, and the mark of a list item.
    LEAD = /\A\s*(?:(?:[-*]|\d+[.)])\s+)?/

    class << self
      # The lines of +text+ wrapped to +width+ columns counting +indent+, joined so that each one after the
      # first starts under the first: a status line whose message is longer than the terminal stays in the
      # message column.
      #
      # @param text [String] its own line breaks stay
      # @param width [Integer] the terminal width
      # @param indent [String] what the first line starts after, and the others start with
      # @return [String]
      def hanging(text, width:, indent:)
        room = [width - indent.size, MIN_ROOM].max
        source = text.to_s
        body = source.chomp
        paragraphs(body, room).join("\n#{indent}") + source[body.size..]
      end

      # @param body [String]
      # @param room [Integer]
      # @return [Array<String>] the lines of each paragraph of +body+ (its own line breaks stay)
      def paragraphs(body, room)
        lines = body.split("\n", -1)
        return lines if room.infinite?

        lines.flat_map { |paragraph| indented(paragraph, room) }
      end

      # A paragraph keeps the indentation it starts with, and a list item (`- `, `* `, `1. `) wraps under its
      # text, not under its mark.
      #
      # @param paragraph [String]
      # @param room [Integer]
      # @return [Array<String>]
      def indented(paragraph, room)
        lead = paragraph[LEAD].to_s
        pad = lead.gsub(/\S/, " ")
        first, *rest = words(paragraph.delete_prefix(lead), width: [room - pad.size, 1].max)
        [lead + first, *rest.map { |line| pad + line }]
      end

      # @param text [String]
      # @param width [Integer]
      # @return [Array<String>]
      def words(text, width:)
        source = text.to_s
        return [source] if source.length <= width

        tokens = source.split(/\s+/)
        return [source] if tokens.empty?

        LineBuffer.new(width).append_all(tokens).lines
      end
    end

    # Accumulates wrapped lines while consuming whitespace-separated tokens.
    class LineBuffer
      attr_reader :lines

      # @param width [Integer]
      def initialize(width)
        @width = width
        @lines = []
        @current = +""
      end

      # @param tokens [Array<String>]
      # @return [self]
      def append_all(tokens)
        tokens.each { |token| append_token(token) }
        flush_current
        self
      end

      private

      def append_token(token)
        chunks_for(token).each { |chunk| append_chunk(chunk) }
      end

      def chunks_for(token)
        return [token] if token.length <= @width

        token.scan(/.{1,#{@width}}/)
      end

      def append_chunk(chunk)
        candidate = @current.empty? ? chunk : "#{@current} #{chunk}"
        return @current = candidate if candidate.length <= @width

        flush_current
        @current = chunk
      end

      def flush_current
        return if @current.empty?

        @lines << @current
        @current = +""
      end
    end
    private_constant :LineBuffer
  end
end
