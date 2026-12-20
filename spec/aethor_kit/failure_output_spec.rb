# frozen_string_literal: true

require "stringio"

RSpec.describe AethorKit::FailureOutput do
  let(:io) { StringIO.new }
  let(:holder) { Object.new }
  let(:indent) { described_class::INDENT }

  after do
    described_class.release(holder, io: StringIO.new)
  end

  describe ".format" do
    let(:lines) do
      [
        *(1..3).map { |number| "line #{number}" },
        a_string_starting_with("... 2 lines hidden"),
        *(6..12).map { |number| "line #{number}" },
      ]
    end

    it "indents each line to the message column" do
      expect(described_class.format("first\n\nsecond\n")).to eq("#{indent}first\n#{indent}second")
    end

    it "keeps the first and last lines of a long output, with a hint between them" do
      text = (1..12).map { |number| "line #{number}" }.join("\n")
      expect(described_class.format(text).lines.map(&:strip)).to match(lines)
    end
  end

  describe ".report" do
    it "prints at once when nothing holds the output" do
      described_class.report("boom", io:)
      expect(io.string).to eq("#{indent}boom\n")
    end

    it "prints nothing for blank output" do
      described_class.report(" \n", io:)
      expect(io.string).to be_empty
    end

    it "waits while a spinner holds the output" do
      described_class.hold(holder)
      described_class.report("boom", io:)
      expect(io.string).to be_empty
    end

    it "prints the waiting output on release" do
      described_class.hold(holder)
      described_class.report("boom")
      described_class.release(holder, io:)
      expect(io.string).to eq("#{indent}boom\n")
    end

    it "waits for every holder" do
      [holder, :other].each { |entry| described_class.hold(entry) }
      described_class.report("boom")
      described_class.release(:other, io:)
      expect(io.string).to be_empty
    end
  end
end
