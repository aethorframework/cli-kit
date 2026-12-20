# frozen_string_literal: true

require "aethor_kit/logo"

RSpec.describe AethorKit::Logo::Terminal do
  let(:terminal_out) { instance_double(IO, tty?: true, winsize: [40, 100]) }
  let(:pipe_out) { instance_double(IO, tty?: false) }

  def detect(env, out = terminal_out)
    described_class.detect(env:, out:, input: instance_double(IO, tty?: false))
  end

  describe ".detect" do
    it "draws the logo on a terminal with 256 colors" do
      expect(detect({ "TERM" => "xterm-256color" }).art).to be(true)
    end

    it "draws the logo on a terminal that says it has truecolor" do
      expect(detect({ "TERM" => "xterm", "COLORTERM" => "truecolor" }))
        .to have_attributes(art: true, truecolor: true)
    end

    it "does not draw it on a terminal with fewer colors" do
      expect(detect({ "TERM" => "xterm" }).art).to be(false)
    end

    it "does not draw it into a pipe" do
      expect(detect({ "TERM" => "xterm-256color" }, pipe_out).art).to be(false)
    end

    it "does not draw it with NO_COLOR, even when color is forced" do
      expect(detect({ "TERM" => "xterm-256color", "NO_COLOR" => "1", "FORCE_COLOR" => "1" }).art).to be(false)
    end

    it "does not draw it with TERM=dumb" do
      expect(detect({ "TERM" => "dumb", "COLORTERM" => "truecolor" }).art).to be(false)
    end

    it "draws it into a pipe when color is forced" do
      expect(detect({ "FORCE_COLOR" => "1" }, pipe_out).art).to be(true)
    end

    it "takes the width of the terminal" do
      expect(detect({}).columns).to eq(100)
    end

    it "takes a cell twice as high as wide when it cannot ask the terminal" do
      expect(detect({}).cell_ratio).to eq(2.0)
    end
  end

  describe AethorKit::Logo::CellRatio do
    it "reads the cell size the terminal answers" do
      reader, writer = IO.pipe
      writer.write("\e[6;44;16t")
      allow(reader).to receive(:raw).and_yield
      expect(described_class.ask(StringIO.new, reader)).to eq(2.75)
    end

    it "gives up when the terminal does not answer" do
      reader, = IO.pipe
      allow(reader).to receive(:raw).and_yield
      stub_const("#{described_class}::TIMEOUT", 0.01)
      expect(described_class.ask(StringIO.new, reader)).to be_nil
    end
  end
end
