# frozen_string_literal: true

require "aethor_kit/style"

RSpec.describe AethorKit::Style::Ink do
  subject(:ink) { described_class.new(shell:) }

  let(:shell) { instance_double(Thor::Shell::Color) }

  before do
    AethorKit::Style.use_palette(AethorKit::Style::Palette.new(theme: :dark, truecolor: false))
    allow(shell).to receive(:set_color) { |text, *colors| [text, *colors] }
  end

  after do
    AethorKit::Style.use_palette(nil)
  end

  it "accents a title in the violet of the brand, bold" do
    expect(ink.accent("Next steps:")).to eq(["Next steps:", "\e[38;5;105m", :bold])
  end

  it "shows a command in Ice, bold" do
    expect(ink.strong("aethor up")).to eq(["aethor up", "\e[38;5;231m", :bold])
  end

  it "shows secondary text in Fog" do
    expect(ink.muted("starts it")).to eq(["starts it", "\e[38;5;146m"])
  end

  it "writes bold text" do
    expect(ink.bold("x")).to eq(["x", :bold])
  end

  context "with the palette of a light background" do
    before do
      AethorKit::Style.use_palette(AethorKit::Style::Palette.new(theme: :light, truecolor: false))
    end

    it "leaves secondary text as it is" do
      expect(ink.muted("starts it")).to eq("starts it")
    end

    it "shows a command bold in the terminal's own color" do
      expect(ink.strong("aethor up")).to eq(["aethor up", :bold])
    end
  end
end
