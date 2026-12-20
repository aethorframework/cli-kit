# frozen_string_literal: true

require "aethor_kit/logo"

RSpec.describe AethorKit::Logo::Raster do
  subject(:raster) { described_class.new(width: 2, height: 1, bytes: [255, 0, 0, 255, 0, 0, 0, 0].pack("C*")) }

  let(:whole) { AethorKit::Logo::Box.new(left: 0, top: 0, right: 2, bottom: 1) }
  let(:right_half) { AethorKit::Logo::Box.new(left: 1, top: 0, right: 2, bottom: 1) }

  it "loads the raster the gem ships" do
    expect(described_class.load).to have_attributes(width: 108, height: 151)
  end

  it "averages the opaque pixels of a box and says how much of it is opaque" do
    expect(raster.sample(whole)).to eq([[255, 0, 0], 0.5])
  end

  it "has no color for a transparent box" do
    expect(raster.sample(right_half)).to eq([nil, 0.0])
  end
end
