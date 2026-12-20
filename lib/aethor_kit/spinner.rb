# frozen_string_literal: true

require "tty-spinner"
require_relative "style"
require_relative "failure_output"
require_relative "spinner/bolt"
require_relative "spinner/registry"
require_relative "spinner/heartbeat"

module AethorKit
  # Builds {TTY::Spinner} instances for long-running interactor work: the {Bolt} in the status column,
  # then the title.
  module Spinner
    # +clear+: a stopped spinner leaves no line; the session writes the outcome as a status line.
    DEFAULT_OPTIONS = {
      hide_cursor: true,
      clear: true,
      interval: Bolt::INTERVAL,
      output: $stdout,
    }.freeze

    module_function

    # @param message [String] human label shown beside the spinner
    # @param options [Hash] forwarded to {TTY::Spinner#initialize}
    # @return [TTY::Spinner]
    def build(message, **options)
      settings = DEFAULT_OPTIONS.merge(options)
      settings = { frames: Bolt.frames(settings.fetch(:output)) }.merge(settings)
      TTY::Spinner.new(Bolt.template, **settings).tap do |spinner|
        spinner.update(title: message)
      end
    end

    # Joins a pending spinner label with an outcome suffix, for the status line it ends as.
    #
    # @param label [String, nil]
    # @param outcome [String, nil]
    # @return [String]
    def compose_status(label, outcome)
      [label, outcome].map { |part| part.to_s }.reject(&:empty?).join(" ")
    end

    # Drives a live TTY spinner for a {Session}.
    class TtyDriver
      def initialize(spinner, shell)
        @spinner = spinner
        @shell = shell
      end

      # @return [Boolean]
      def active?
        true
      end

      # @param session [Session] registered so heartbeats can pause it
      # @return [void]
      def start(session)
        @spinner.auto_spin
        Registry.register(session)
      end

      # @return [void]
      def pause
        @spinner.pause
        @spinner.clear_line
      end

      # @return [void]
      def resume
        @spinner.resume
      end

      # @param message [String]
      # @return [void]
      def update(message)
        @spinner.update(title: message)
      end

      # Clears the spinner line and writes the outcome as a status line, as {QuietDriver} does.
      #
      # @return [void]
      def finish(status, text, color)
        @spinner.stop
        @shell.say_status(status, text, color)
      end
    end

    # Stand-in for sessions without a running TTY spinner (non-TTY or finished).
    class QuietDriver
      def initialize(shell)
        @shell = shell
      end

      # @return [Boolean]
      def active?
        false
      end

      # @return [void]
      def start(_session); end

      # @return [void]
      def pause; end

      # @return [void]
      def resume; end

      # @return [void]
      def update(_message); end

      # Reports the outcome through the Thor shell.
      #
      # @return [void]
      def finish(status, text, color)
        @shell.say_status(status, text, color)
      end
    end

    # Adapts a spinner so callers can finish with success / warn / error.
    #
    # Either way it finishes with a Thor +say_status+ line, +label+ and outcome joined; on a TTY the spinner
    # animates until then. Outcome mapping helpers keep interactors from envying the session.
    class Session
      def initialize(spinner, shell, label: nil)
        @spinner, @shell, @label = spinner, shell, label
        @driver = spinner.output.tty? ? TtyDriver.new(spinner, shell) : QuietDriver.new(shell)
        FailureOutput.hold(self)
        @driver.start(self)
      end

      # @return [Boolean] true while a TTY spinner is running
      def active?
        @driver.active?
      end

      # @return [IO] spinner output stream (for companion progress UI)
      def output
        @spinner.output
      end

      # Temporarily hides the spinner so interactive subprocess output stays readable.
      #
      # @return [void]
      def pause
        @driver.pause
      end

      # Restores a paused spinner after interactive subprocess work completes.
      #
      # @return [void]
      def resume
        @driver.resume
      end

      # Updates the pending label (and TTY title token when spinning).
      # Non-TTY sessions only store +message+ for the eventual +say_status+ join.
      #
      # @param message [String]
      # @return [void]
      def update(message)
        @label = message
        @driver.update(message)
      end

      # @param message [String]
      # @return [void]
      def success(message)
        finish(:ok, message, :green)
      end

      # @param message [String]
      # @return [void]
      def warn(message)
        finish(:warn, message, :yellow)
      end

      # @param message [String]
      # @return [void]
      def error(message)
        finish(:error, message, :red)
      end

      # Ends with success when +ok+, otherwise +failure+ (:warn or :error).
      #
      # @param ok [Boolean]
      # @param message [String]
      # @param failure [Symbol] +:warn+ or +:error+
      # @return [void]
      def conclude(ok, message, failure: :warn)
        public_send({ false => failure, nil => failure }.fetch(ok, :success), message)
      end

      # Looks up +key+ in +mapping+ of +status => [channel, message]+.
      #
      # @param key [Object]
      # @param mapping [Hash{Object => Array(Symbol, String)}]
      # @param fallback [Array(Symbol, String)]
      # @return [void]
      def map_outcome(key, mapping, fallback:)
        channel, message = mapping.fetch(key, fallback)
        public_send(channel, message)
      end

      private

      def finish(status, message, color)
        driver = @driver
        @driver = QuietDriver.new(@shell)
        Registry.unregister(self)
        driver.finish(status, Spinner.compose_status(@label, message), color)
        FailureOutput.release(self)
      end
    end
  end
end
