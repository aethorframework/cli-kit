# frozen_string_literal: true

# The terminal identity of the Aethor tools.
module AethorKit
  # What the program that uses the kit tells it.
  #
  # - +program_version+: the version the logo shows beside the wordmark
  # - +logo_env+: the environment variable that picks the logo mode (+truecolor+)
  # - +translator+: a callable that gets a {Text} key and its values as keywords and returns the text, or nil
  #   to keep the English default
  Settings = Struct.new(:program_version, :logo_env, :translator)

  SETTINGS = Settings.new(nil, "AETHOR_LOGO", nil)

  class << self
    # @yieldparam settings [Settings]
    # @return [Settings]
    def configure
      yield SETTINGS
      SETTINGS
    end
  end
end
