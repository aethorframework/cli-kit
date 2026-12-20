# frozen_string_literal: true

require "stringio"

RSpec.describe AethorKit::Spinner do
  describe AethorKit::Spinner::Session do
    subject(:session) { described_class.new(spinner, shell, label: "Initializing app...") }

    let(:spinner) { AethorKit::Spinner.build("Initializing app...", output: StringIO.new) }
    let(:shell) { instance_double(Thor::Shell::Basic, say_status: nil) }
    let(:indent) { AethorKit::FailureOutput::INDENT }

    it "keeps failure output from breaking the spinner line" do
      session
      expect { AethorKit::FailureOutput.report("boom") }.not_to output.to_stderr
    ensure
      AethorKit::FailureOutput.release(session, io: StringIO.new)
    end

    it "prints failure output under the outcome" do
      session
      AethorKit::FailureOutput.report("boom")
      expect { session.error("failed.") }.to output("#{indent}boom\n").to_stderr
    end

    context "when the spinner runs on a terminal" do
      let(:terminal) { TerminalOutput.new(tty: true) }
      let(:spinner) { AethorKit::Spinner.build("Initializing app...", output: terminal) }

      before do
        session.success("done.")
      end

      it "ends as a status line" do
        expect(shell).to have_received(:say_status).with(:ok, "Initializing app... done.", :green)
      end

      it "leaves no spinner mark on the terminal" do
        expect(terminal.string).not_to include("done.")
      end
    end
  end

  describe ".build" do
    let(:output) { TerminalOutput.new(tty: true) }

    def drawn
      described_class.build("Cloning acme/cart...", output:).spin
      output.string
    end

    before do
      AethorKit::Style.use_palette(AethorKit::Style::Palette.new(theme: :dark, truecolor: true))
    end

    after do
      AethorKit::Style.use_palette(nil)
    end

    it "draws the bolt in the status column, before the title" do
      expect(drawn.gsub(/\e\[[0-9;?]*[a-zA-Z]/, "")).to include("#{" " * 11}ϟ  Cloning acme/cart...")
    end

    it "colors the bolt for the stream it draws on, a terminal" do
      expect(drawn).to include("\e[38;2;204;119;5mϟ")
    end

    context "when it draws on a stream that is not a terminal, whatever stdout is" do
      let(:output) { TerminalOutput.new(tty: false) }

      before do
        allow($stdout).to receive(:tty?).and_return(true)
      end

      it "asks for the frames of that stream" do
        allow(described_class::Bolt).to receive(:frames).and_call_original
        described_class.build("x", output:)
        expect(described_class::Bolt).to have_received(:frames).with(output)
      end
    end
  end
end
