# frozen_string_literal: true

require "fileutils"
require "open3"
require "rbconfig"
require_relative "../lib/aethor_kit/version"

# Maintainer tools of this checkout (`dev/`): not part of the gem.
module Dev
  # Where a {Sandbox} keeps the built gem, the installed gems and the workspace.
  SandboxLayout = Data.define(:home) do
    # @return [String]
    def package = File.join(home, "aethor-cli-kit-#{AethorKit::VERSION}.gem")

    # @return [String]
    def gems = File.join(home, "gems")

    # @return [String]
    def workspace = File.join(home, "workspace")

    # @return [Boolean] whether the gem is installed in the sandbox gems
    def installed? = Dir.glob(File.join(gems, "gems", "aethor-cli-kit-*")).any?
  end

  # Outcome of a captured command.
  SandboxResult = Data.define(:success, :output)

  # Runs commands outside the Bundler environment of the checkout.
  module SandboxRunner
    class << self
      # @return [SandboxResult]
      def capture(*argv, chdir:, env: {})
        unbundled do
          output, status = Open3.capture2e(env, *argv, chdir:)
          SandboxResult.new(success: status.success?, output:)
        end
      end

      # @return [Boolean] whether the command succeeded, with its output on the terminal
      def stream(*argv, chdir:, env: {})
        unbundled { system(env, *argv, chdir:) == true }
      end

      private

      def unbundled(&)
        defined?(Bundler) ? Bundler.with_unbundled_env(&) : yield
      end
    end
  end

  # Maintainer helper (`bin/sandbox`): builds the gem from the checkout and installs it in a sandbox outside
  # the checkout, apart from the gems of the machine, so a change can be tried the way a program gets it. The
  # kit has no executable: `demo` draws what it draws, and `shell` opens a shell where `require "aethor_kit"`
  # finds the sandbox install.
  class Sandbox
    # Raised when the gem cannot be built or installed.
    class Error < StandardError
    end

    GEMSPEC = "aethor-cli-kit.gemspec"
    DEMO = File.expand_path("demo.rb", __dir__)

    class << self
      # @return [String] `$AETHOR_KIT_SANDBOX`, or `aethor-cli-kit/sandbox` in the user cache directory
      def default_home
        ENV.fetch("AETHOR_KIT_SANDBOX") do
          File.join(ENV.fetch("XDG_CACHE_HOME") { File.join(Dir.home, ".cache") }, "aethor-cli-kit", "sandbox")
        end
      end
    end

    # @param root [String] the aethor-cli-kit checkout
    # @param home [String] the sandbox directory
    # @param io [IO]
    # @param runner [#capture, #stream]
    def initialize(root:, home: self.class.default_home, io: $stdout, runner: SandboxRunner)
      @root = File.expand_path(root)
      @layout = SandboxLayout.new(home: File.expand_path(home))
      @io = io
      @runner = runner
    end

    # Builds the gem from the checkout and installs it in the sandbox.
    #
    # @return [void]
    # @raise [Error] when the gem cannot be built or installed
    def build
      package = build_package
      say("run", "gem install (#{@layout.gems})")
      gem_command("install", package, "--no-document", "--silent", env:)
      say("ok", "aethor-cli-kit #{AethorKit::VERSION} installed: bin/sandbox demo or bin/sandbox shell to use it")
    end

    # {#build} after removing the installed gems, dependencies included (+build --reset+).
    #
    # @return [void]
    def rebuild
      remove(@layout.gems)
      build
    end

    # @return [Hash{String => String}] the variables that make the sandbox install the one that loads
    def env
      gems = @layout.gems
      {
        "GEM_HOME" => gems,
        "GEM_PATH" => [gems, *Gem.path].join(File::PATH_SEPARATOR),
        "PATH" => [File.join(gems, "bin"), ENV.fetch("PATH", "")].join(File::PATH_SEPARATOR),
      }
    end

    # @return [String] the sandbox workspace directory (created when missing)
    def workspace
      @layout.workspace.tap { |directory| FileUtils.mkdir_p(directory) }
    end

    # The directory and environment of a shell in the sandbox workspace.
    #
    # @return [Array(String, Hash{String => String})]
    # @raise [Error] when the gem is not installed in the sandbox yet
    def shell
      ensure_installed
      directory = workspace
      [directory, env.merge("AETHOR_KIT_SANDBOX_SHELL" => directory)]
    end

    # Draws the logo, the palette, a report and a spinner with the installed gem, as a program shows them.
    #
    # @return [Boolean] whether the demo ran
    def demo
      ensure_installed
      @runner.stream(RbConfig.ruby, DEMO, chdir: workspace, env:)
    end

    # Removes the workspace; the installed gems stay.
    #
    # @return [void]
    def reset
      remove(@layout.workspace)
    end

    # Removes the whole sandbox, installed gems included.
    #
    # @return [void]
    def clean
      remove(@layout.home)
    end

    private

    def build_package
      package = @layout.package
      FileUtils.mkdir_p(File.dirname(package))
      say("run", "gem build #{File.basename(package)}")
      gem_command("build", GEMSPEC, "--silent", "--output", package)
      package
    end

    def ensure_installed
      return if @layout.installed?

      raise Error, "aethor-cli-kit is not installed in the sandbox: run bin/sandbox build"
    end

    def remove(*paths)
      paths.each do |path|
        FileUtils.rm_rf(path)
        say("remove", path)
      end
    end

    # @raise [Error] when the gem command fails
    def gem_command(*args, env: {})
      result = @runner.capture(RbConfig.ruby, "-S", "gem", *args, chdir: @root, env:)
      raise Error, "gem #{args.first} failed\n#{result.output}" unless result.success
    end

    def say(status, message)
      @io.puts(format("%<status>-6s %<message>s", status:, message:))
    end
  end
end
