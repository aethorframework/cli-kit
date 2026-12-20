# frozen_string_literal: true

module AethorKit
  # Word-wraps text to a maximum line width for terminal output.
  module TextWrap
    class << self
      # @param text [String]
      # @param width [Integer]
      # @return [Array<String>]
      def words(text, width:)
        source = text.to_s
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
