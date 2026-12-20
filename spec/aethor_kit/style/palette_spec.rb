# frozen_string_literal: true

require "aethor_kit/style/palette"

RSpec.describe AethorKit::Style::Palette do
  def dark = described_class.new(theme: :dark, truecolor: true)

  def light = described_class.new(theme: :light, truecolor: true)

  def dark_cube = described_class.new(theme: :dark, truecolor: false)

  it "shows the accent in Aether Light on a dark background" do
    expect(dark.escape(:accent)).to eq("\e[38;2;142;119;255m")
  end

  it "shows ok in mint" do
    expect(dark.escape(:ok)).to eq("\e[38;2;79;209;165m")
  end

  it "shows a warning in Thor Light" do
    expect(dark.escape(:warning)).to eq("\e[38;2;204;119;5m")
  end

  it "shows an error in coral" do
    expect(dark.escape(:error)).to eq("\e[38;2;255;107;122m")
  end

  it "shows secondary text in Fog" do
    expect(dark.escape(:muted)).to eq("\e[38;2;169;172;203m")
  end

  it "shows commands in Ice" do
    expect(dark.escape(:strong)).to eq("\e[38;2;244;245;255m")
  end

  it "uses the deep shades on a light background" do
    expect(light.escape(:accent)).to eq("\e[38;2;105;67;224m")
  end

  it "keeps the terminal's own foreground for Fog and Ice on a light background" do
    expect([light.escape(:muted), light.escape(:strong)]).to eq([nil, nil])
  end

  it "takes the nearest of the 256 colors without truecolor" do
    expect(dark_cube.escape(:accent)).to eq("\e[38;5;105m")
  end

  it "takes the nearest amber of the cube" do
    expect(dark_cube.escape(:warning)).to eq("\e[38;5;172m")
  end

  it "takes the gray ramp when it is nearer than the cube" do
    expect(described_class.index([0x2A, 0x2A, 0x2A])).to eq(235)
  end

  it "reads a hex color" do
    expect(described_class.rgb("8E77FF")).to eq([142, 119, 255])
  end
end
