# frozen_string_literal: true

require "stringio"
require_relative "../../dev/sandbox"

# Records the commands a {Dev::Sandbox} runs instead of running them.
class FakeSandboxRunner
  attr_reader :commands

  def initialize(failing: [])
    @failing = failing
    @commands = []
  end

  def capture(*argv, chdir:, env: {})
    @commands << [argv, chdir, env]
    Dev::SandboxResult.new(success: @failing.none? { |part| argv.include?(part) }, output: "boom")
  end

  def stream(*argv, chdir:, env: {})
    @commands << [argv, chdir, env]
    true
  end

  def ran?(part)
    @commands.any? { |argv, _chdir, _env| argv.include?(part) }
  end
end

RSpec.describe Dev::Sandbox do
  include TmpRoot

  subject(:sandbox) { described_class.new(root: root, home: home, io: io, runner: runner) }

  let(:home) { File.join(root, "sandbox") }
  let(:io) { StringIO.new }
  let(:runner) { FakeSandboxRunner.new }
  let(:package) { File.join(home, "aethor-cli-kit-#{AethorKit::VERSION}.gem") }

  def install_gem
    FileUtils.mkdir_p(File.join(home, "gems", "gems", "aethor-cli-kit-#{AethorKit::VERSION}"))
  end

  describe "#build" do
    it "builds the gem into the sandbox" do
      sandbox.build
      expect(runner.commands.first).to eq(
        [[RbConfig.ruby, "-S", "gem", "build", "aethor-cli-kit.gemspec", "--silent", "--output", package], root, {}],
      )
    end

    it "installs the gem in the sandbox gems" do
      sandbox.build
      expect(runner.commands.last).to eq(
        [[RbConfig.ruby, "-S", "gem", "install", package, "--no-document", "--silent"], root, sandbox.env],
      )
    end

    it "says the gem is installed" do
      sandbox.build
      expect(io.string).to include("ok     aethor-cli-kit #{AethorKit::VERSION} installed")
    end

    it "fails when the gem cannot be built" do
      failing = FakeSandboxRunner.new(failing: ["build"])
      expect { described_class.new(root:, home:, io:, runner: failing).build }
        .to raise_error(described_class::Error, /gem build failed\nboom/)
    end
  end

  describe "#rebuild" do
    it "removes the installed gems first" do
      install_gem
      sandbox.rebuild
      expect(Dir.glob(File.join(home, "gems", "gems", "*"))).to be_empty
    end
  end

  describe "#env" do
    it "installs gems in the sandbox" do
      expect(sandbox.env).to include("GEM_HOME" => File.join(home, "gems"))
    end

    it "still finds the gems of the machine" do
      expect(sandbox.env.fetch("GEM_PATH").split(File::PATH_SEPARATOR)).to include(File.join(home, "gems"), *Gem.path)
    end

    it "puts the sandbox executables first" do
      expect(sandbox.env.fetch("PATH")).to start_with(File.join(home, "gems", "bin"))
    end
  end

  describe "#shell" do
    it "needs the gem installed" do
      expect { sandbox.shell }.to raise_error(described_class::Error, /run bin\/sandbox build/)
    end

    it "opens in the workspace with the sandbox environment" do
      install_gem
      expect(sandbox.shell).to eq(
        [File.join(home, "workspace"), sandbox.env.merge("AETHOR_KIT_SANDBOX_SHELL" => File.join(home, "workspace"))],
      )
    end
  end

  describe "#demo" do
    it "needs the gem installed" do
      expect { sandbox.demo }.to raise_error(described_class::Error, /run bin\/sandbox build/)
    end

    it "runs the demo script in the workspace with the sandbox gems" do
      install_gem
      sandbox.demo
      expect(runner.commands.last)
        .to eq([[RbConfig.ruby, described_class::DEMO], File.join(home, "workspace"), sandbox.env])
    end
  end

  describe "#reset" do
    it "removes the workspace and keeps the installed gems" do
      install_gem
      FileUtils.mkdir_p(File.join(home, "workspace"))
      sandbox.reset
      expect([File.exist?(File.join(home, "workspace")), File.exist?(File.join(home, "gems"))]).to eq([false, true])
    end
  end

  describe "#clean" do
    it "removes the whole sandbox" do
      install_gem
      sandbox.clean
      expect(File.exist?(home)).to be(false)
    end
  end

  describe ".default_home" do
    it "is AETHOR_KIT_SANDBOX when it is set" do
      EnvScope.new.with("AETHOR_KIT_SANDBOX" => "/elsewhere") do
        expect(described_class.default_home).to eq("/elsewhere")
      end
    end

    it "is the aethor-cli-kit sandbox in the user cache directory" do
      EnvScope.new.with("AETHOR_KIT_SANDBOX" => nil, "XDG_CACHE_HOME" => "/cache") do
        expect(described_class.default_home).to eq("/cache/aethor-cli-kit/sandbox")
      end
    end
  end
end
