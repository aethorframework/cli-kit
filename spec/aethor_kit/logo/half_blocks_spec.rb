# frozen_string_literal: true

require "aethor_kit/logo"

RSpec.describe AethorKit::Logo::HalfBlocks do
  let(:violet) { [140, 119, 255, 255] }
  let(:amber) { [255, 176, 0, 255] }
  let(:clear) { [0, 0, 0, 0] }

  # One column, four pixel rows: violet over amber, then amber over nothing.
  let(:raster) do
    AethorKit::Logo::Raster.new(
      width: 1,
      height: 4,
      bytes: [violet, amber, amber, clear].flatten.pack("C*"),
    )
  end

  def lines(cell_ratio: 2.0, palette: described_class::Cube)
    described_class.new(raster, columns: 1, cell_ratio:, palette:).lines
  end

  it "draws two pixels per cell: the upper one as the color, the lower one as the background" do
    expect(lines.first).to eq("\e[38;5;141m\e[48;5;214m▀\e[0m")
  end

  it "draws a cell with only its upper pixel as an upper half block" do
    expect(lines.last).to eq("\e[38;5;214m▀\e[0m")
  end

  it "draws in 24-bit color when asked" do
    expect(lines(palette: described_class::Truecolor).first).to eq("\e[38;2;140;119;255m\e[48;2;255;176;0m▀\e[0m")
  end

  it "draws the top of the mark, when only its lower pixel shows, as three quarters of the cell" do
    raster = AethorKit::Logo::Raster
               .new(width: 1, height: 4, bytes: [clear, violet, amber, amber].flatten.pack("C*"))
    expect(described_class.new(raster, columns: 1, cell_ratio: 2.0, palette: described_class::Cube).lines.first)
      .to eq("\e[38;5;141m▆\e[0m")
  end

  it "keeps the proportions of the logo for a taller cell, with fewer rows" do
    expect(lines(cell_ratio: 4.0).size).to eq(1)
  end
end
