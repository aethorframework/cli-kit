# frozen_string_literal: true

require_relative "aethor_kit/version"
require_relative "aethor_kit/settings"
require_relative "aethor_kit/text"
require_relative "aethor_kit/text_wrap"
require_relative "aethor_kit/style"
require_relative "aethor_kit/logo"
require_relative "aethor_kit/failure_output"
require_relative "aethor_kit/spinner"
require_relative "aethor_kit/report/writer"

# The terminal identity of the Aethor tools: palette, logo, status column and spinners. Thor-aware pieces
# load with +require "aethor_kit/thor"+. A program sets its version and words with {AethorKit.configure}.
module AethorKit
end
