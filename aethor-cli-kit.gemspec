# frozen_string_literal: true

require_relative "lib/aethor_kit/version"

Gem::Specification.new do |spec|
  spec.name = "aethor-cli-kit"
  spec.version = AethorKit::VERSION
  spec.authors = ["Aethor Framework"]
  spec.email = ["dev@aethorframework.org"]

  spec.summary = "The terminal identity of the Aethor tools: palette, logo, status column and spinners."
  spec.description = <<~DESC.tr("\n", " ").strip
    Shared terminal styling and behavior for the Aethor command line tools: the color palette, the logo drawn
    with half blocks, the status-column report writer, the bolt spinners and the help layout for Thor.
  DESC
  spec.homepage = "https://aethorframework.org/"
  spec.license = "Apache-2.0"
  spec.required_ruby_version = ">= 4.0"

  spec.files = Dir["lib/**/*"] + %w[CHANGELOG.md LICENSE.txt NOTICE README.md TRADEMARKS.md]
  spec.require_paths = ["lib"]

  spec.add_dependency("tty-spinner", "~> 0.9")

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/aethorframework/cli-kit"
  spec.metadata["changelog_uri"] = "https://github.com/aethorframework/cli-kit/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "https://github.com/aethorframework/cli-kit/issues"
  spec.metadata["rubygems_mfa_required"] = "true"
end
