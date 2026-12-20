# frozen_string_literal: true

module AethorKit
  module Spinner
    # Tracks active {Session} instances so interactive subprocesses can pause them.
    module Registry
      @mutex = Mutex.new
      @sessions = [].freeze

      module_function

      # @param session [Session]
      # @return [void]
      def register(session)
        @mutex.synchronize do
          next if @sessions.include?(session)

          @sessions = (@sessions + [session]).freeze
        end
      end

      # @param session [Session]
      # @return [void]
      def unregister(session)
        @mutex.synchronize { @sessions = @sessions.reject { |entry| entry.equal?(session) }.freeze }
      end

      # @return [void]
      def pause_all
        @mutex.synchronize { @sessions.each(&:pause) }
      end

      # @return [void]
      def resume_all
        @mutex.synchronize { @sessions.each(&:resume) }
      end
    end
  end
end
