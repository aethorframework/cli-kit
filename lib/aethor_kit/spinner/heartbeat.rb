# frozen_string_literal: true

require_relative "bolt_bar"

module AethorKit
  module Spinner
    # Drives an indeterminate {BoltBar} (the bolt bouncing across a bar) while opaque work blocks.
    #
    # On a live spinner session: pause → bar (`label [:bar] :elapsed`) →
    # clear bar → resume session. Non-TTY sessions are a no-op wrapper.
    #
    # Inject a {Pace} and +bar_factory+ so specs drive ticks without a TTY.
    class Heartbeat
      DEFAULT_INTERVAL = 0.1
      BAR_WIDTH = 20

      DEFAULT_BAR_FACTORY = lambda do |label, output:|
        BoltBar.new(label, output: output, width: BAR_WIDTH)
      end

      # Session label + bar constructor for one heartbeat.
      Binding = Data.define(:session, :base_label, :bar_factory) do
        # @return [Boolean]
        def active?
          session.active?
        end

        # @return [void]
        def pause_spinner
          session.pause
        end

        # @return [Object] ProgressBar-like
        def build_bar
          bar_factory.call(base_label, output: session.output)
        end

        # @return [void]
        def restore_spinner
          return unless active?

          session.resume
          session.update(base_label)
        end
      end

      # Timing / concurrency knobs for the advance loop.
      Pace = Data.define(:interval, :sleeper, :executor) do
        class << self
          # @return [Pace]
          def default
            new(interval: DEFAULT_INTERVAL, sleeper: Kernel, executor: Thread)
          end
        end
      end

      # Background advance loop for one {Heartbeat}.
      class Worker
        def initialize(pace)
          @pace = pace
          @life = { mutex: Monitor.new, thread: nil, stopped: true }
        end

        # @yield pulse callback invoked on each tick
        # @return [void]
        def start(&pulse)
          @life[:mutex].synchronize { launch_locked(&pulse) }
        end

        # @return [void]
        def stop
          thread = take_thread
          thread.join unless [nil, Thread.current].include?(thread)
        end

        private

        def launch_locked(&pulse)
          return unless @life[:stopped]

          @life[:stopped] = false
          @life[:thread] = @pace.executor.new { run_loop(&pulse) }
        end

        def take_thread
          @life[:mutex].synchronize { detach_thread }
        end

        def detach_thread
          return if @life[:stopped]

          @life[:stopped] = true
          thread = @life[:thread]
          @life[:thread] = nil
          thread
        end

        def run_loop
          until stopped?
            yield
            @pace.sleeper.sleep(@pace.interval)
          end
        rescue StopIteration
          nil
        end

        def stopped?
          @life[:mutex].synchronize { @life[:stopped] }
        end
      end

      # @param session [Session]
      # @param base_label [String]
      # @param pace [Pace]
      # @param bar_factory [#call] +(label, output:)+ → ProgressBar-like
      def initialize(session, base_label, pace: Pace.default, bar_factory: DEFAULT_BAR_FACTORY)
        @binding = Binding.new(session, base_label, bar_factory)
        @worker = Worker.new(pace)
        @bar = nil
      end

      # Starts the bar when the session is an active TTY spinner.
      #
      # @return [self]
      def start
        return self unless @binding.active?
        return self if @bar

        open_bar
        self
      end

      # Stops the advance loop, clears the bar, and resumes the spinner.
      #
      # @return [self]
      def stop
        @worker.stop
        finish_bar
        @binding.restore_spinner
        self
      end

      # Advances the indeterminate bar one step.
      #
      # @return [void]
      def pulse
        @bar&.advance
      end

      class << self
        # Starts a heartbeat around +block+, always stopping afterward.
        #
        # @param session [Session]
        # @param base_label [String]
        # @param options [Hash] +:pace+, +:bar_factory+, or Pace fields
        # @yield [Heartbeat]
        # @return [Object] block result
        def around(session, base_label, **options)
          heartbeat = new(session, base_label, **construction_options(options))
          heartbeat.start
          yield heartbeat
        ensure
          heartbeat&.stop
        end

        private

        def construction_options(options)
          {
            pace: pace_from(options),
            bar_factory: options.fetch(:bar_factory, DEFAULT_BAR_FACTORY),
          }
        end

        def pace_from(options)
          return options[:pace] if options.key?(:pace)

          Pace.default.with(**options.slice(:interval, :sleeper, :executor))
        end
      end

      private

      def open_bar
        @binding.pause_spinner
        @bar = @binding.build_bar
        @bar.start
        @worker.start { pulse }
      end

      def finish_bar
        @bar&.finish
        @bar = nil
      end
    end
  end
end
