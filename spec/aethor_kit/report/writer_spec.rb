# frozen_string_literal: true

require "aethor_kit/report/writer"

RSpec.describe AethorKit::Report::Writer do
  subject(:writer) { described_class.new(shell, width: 40) }

  let(:shell) { RecordingShell.new }

  describe "#status" do
    it "wraps a long message under itself, not under the status word" do
      writer.status(:warn, "one two three four five six seven eight nine ten", :yellow)
      expect(shell.lines).to eq(["        warn  one two three four five\n              six seven eight nine ten"])
    end

    it "keeps the line breaks of the message" do
      writer.status(:warn, "one\ntwo", :yellow)
      expect(shell.lines).to eq(["        warn  one\n              two"])
    end

    it "colors the status word with any color, not only the ones Thor names" do
      color_shell = Thor::Shell::Color.new
      allow(color_shell).to receive_messages(can_display_colors?: true, say: nil)
      described_class.new(color_shell).status(:ok, "Workspace", "\e[38;5;141m")
      expect(color_shell).to have_received(:say).with("\e[38;5;141m\e[1m          ok\e[0m  Workspace\n")
    end
  end

  describe "#status without a width" do
    subject(:writer) { described_class.new(shell) }

    let(:shell) { RecordingShell.new }

    it "does not wrap into a pipe or a file, but lines up its own line breaks" do
      writer.status(:warn, "#{'word  ' * 30}end\n  - item", :yellow)
      expect(shell.lines).to eq(["        warn  #{'word  ' * 30}end\n                - item"])
    end
  end

  describe "#item" do
    it "writes the lead at the message column of say_status" do
      writer.item("short", lead: "- ")
      expect(shell.lines).to eq(["#{' ' * 14}- short"])
    end

    it "takes a terminal that reports 0 columns for one of the default width" do
      allow(IO).to receive(:console).and_return(instance_double(IO, winsize: [24, 0]))
      described_class.new(shell).item("word " * 20, lead: "- ")
      expect(shell.lines.first.size).to be > 40
    end

    it "styles each wrapped line on its own" do
      writer.item("one two three four five six seven", lead: "- ") { |line| "<#{line}>" }
      expect(shell.lines).to eq(["#{" " * 14}- <one two three four five>", "#{" " * 16}<six seven>"])
    end

    it "wraps the text to the terminal and lines up what wraps after the lead" do
      writer.item("one two three four five six seven", lead: "- ")
      expect(shell.lines).to eq(["#{" " * 14}- one two three four five", "#{" " * 16}six seven"])
    end
  end
end
