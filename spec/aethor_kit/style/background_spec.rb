# frozen_string_literal: true

require "aethor_kit/style/background"

RSpec.describe AethorKit::Style::Background do
  let(:pipe) { instance_double(IO, tty?: false) }

  def detect(env) = described_class.detect(env, [pipe, pipe])

  it "takes AETHOR_THEME first" do
    expect(detect("AETHOR_THEME" => "light", "COLORFGBG" => "15;0")).to eq(:light)
  end

  it "ignores an AETHOR_THEME it does not know" do
    expect(detect("AETHOR_THEME" => "sepia", "COLORFGBG" => "0;15")).to eq(:light)
  end

  it "reads a light background from COLORFGBG" do
    expect(detect("COLORFGBG" => "0;15")).to eq(:light)
  end

  it "reads a dark background from COLORFGBG" do
    expect(detect("COLORFGBG" => "15;default;0")).to eq(:dark)
  end

  it "is dark when nothing says otherwise and nothing can be asked" do
    expect(detect({})).to eq(:dark)
  end

  it "reads a light answer to OSC 11" do
    expect(described_class.theme_of(%w[ffff ffff ffff])).to eq(:light)
  end

  it "reads a dark answer to OSC 11" do
    expect(described_class.theme_of(%w[0707 0808 1818])).to eq(:dark)
  end

  it "reads answers of two hex digits" do
    expect(described_class.theme_of(%w[f4 f5 ff])).to eq(:light)
  end

  describe ".ask" do
    let(:pipe_ends) { IO.pipe }
    let(:out) { StringIO.new }

    before do
      allow(pipe_ends.first).to receive(:raw).and_yield
    end

    it "reads the background the terminal answers" do
      pipe_ends.last.write("\e]11;rgb:ffff/ffff/ffff\e\\")
      expect(described_class.ask(out, pipe_ends.first)).to eq(:light)
    end

    it "takes an answer that ends with BEL" do
      pipe_ends.last.write("\e]11;rgb:0000/0000/0000\a")
      expect(described_class.ask(out, pipe_ends.first)).to eq(:dark)
    end

    it "writes the OSC 11 query" do
      pipe_ends.last.write("\a")
      described_class.ask(out, pipe_ends.first)
      expect(out.string).to eq("\e]11;?\e\\")
    end

    it "gives up when the terminal does not answer" do
      stub_const("#{described_class}::TIMEOUT", 0.01)
      expect(described_class.ask(out, pipe_ends.first)).to be_nil
    end
  end
end
