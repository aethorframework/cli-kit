# frozen_string_literal: true

require_relative "lib/aethor_kit/version"

Gem::Specification.new do |spec|
  spec.name = "aethor-cli-kit"
  spec.version = AethorKit::VERSION
  spec.authors = ["Aethor Framework"]
  spec.email = ["dev@aethorframework.org"]

  spec.summary = "Terminal identity of the Aethor command line tools."
  spec.description = <<~DESC.tr("\n", " ").strip
    Palette, logo, status lines, spinners and help layout shared by the Aethor command line tools.
  DESC
  spec.homepage = "https://aethorframework.org/"
  spec.license = "Apache-2.0"
  spec.required_ruby_version = ">= 4.0"

  # What ships: the code, and the documents Apache-2.0 asks to distribute.
  spec.files = Dir["lib/**/*"] + %w[CHANGELOG.md LICENSE.txt NOTICE README.md TRADEMARKS.md]
  spec.require_paths = ["lib"]

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/aethorframework/cli-kit"
  spec.metadata["changelog_uri"] = "https://github.com/aethorframework/cli-kit/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "https://github.com/aethorframework/cli-kit/issues"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Runtime dependencies: the spinners. Thor is optional (`require "aethor_kit/thor"`).
  spec.add_dependency "tty-spinner", "~> 0.9"
end
