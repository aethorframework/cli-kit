# frozen_string_literal: true

require_relative "settings"

module AethorKit
  # The words the kit prints. Each one has an English default; a program that translates them sets
  # {Settings#translator}, a callable that gets the key and the values and returns the text, or nil to keep the
  # default.
  module Text
    DEFAULTS = {
      "logo.wordmark" => "A E T H O R",
      "logo.edition" => "%<version>s",
      "logo.more" => "More at https://aethorframework.org/",
      "help.usage" => "Usage:  %<usage>s",
      "help.options" => "Options:",
      "help.group_options" => "%<group>s options:",
      "help.default" => "(default: %<value>s)",
      "help.examples" => "Examples:",
      "help.possible_values" => "(one of: %<values>s)",
      "failure_output.hidden" => {
        one: "... %<count>d line hidden (run with -v to see the full output)",
        other: "... %<count>d lines hidden (run with -v to see the full output)",
      },
    }.freeze

    class << self
      # @param key [String] a key of {DEFAULTS}
      # @param values [Hash] what the text interpolates
      # @return [String] the translation when the program gives one, the English default otherwise
      def lookup(key, **values)
        SETTINGS.translator&.call(key, **values) || default(key, values)
      end

      private

      def default(key, values)
        template = DEFAULTS.fetch(key)
        template = template.fetch(values[:count] == 1 ? :one : :other) if template.is_a?(Hash)
        format(template, **values)
      end
    end
  end
end
