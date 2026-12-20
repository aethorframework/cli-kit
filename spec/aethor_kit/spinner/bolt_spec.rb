# frozen_string_literal: true

require "aethor_kit/spinner/bolt"

RSpec.describe AethorKit::Spinner::Bolt do
  let(:tty) { true }

  before do
    AethorKit::Style.use_palette(AethorKit::Style::Palette.new(theme: :dark, truecolor: true))
    allow($stdout).to receive(:tty?).and_return(tty)
  end

  after do
    AethorKit::Style.use_palette(nil)
  end

  it "decides the color by the stream it is given, not by stdout" do
    expect(described_class.frames(TerminalOutput.new(tty: false))).to eq(described_class::PLAIN)
  end

  it "flickers through the shades of Thor, then flashes in Ice" do
    expect(described_class.frames.map { |frame| frame[/38;2;([\d;]+)m/, 1] })
      .to eq(%w[204;119;5 180;83;5 158;73;4 180;83;5 204;119;5 244;245;255])
  end

  it "draws the bolt in every frame" do
    expect(described_class.frames).to all(include("ϟ"))
  end

  it "puts the bolt at the end of the status column" do
    expect(described_class.template).to eq("#{" " * 11}:spinner  :title")
  end

  context "without color" do
    let(:tty) { false }

    it "blinks the plain bolt" do
      expect(described_class.frames).to eq(["ϟ", "ϟ", "ϟ", " "])
    end
  end
end
