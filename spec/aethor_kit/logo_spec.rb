# frozen_string_literal: true

require "aethor_kit/logo"

RSpec.describe AethorKit::Logo do
  let(:defaults) { { art: true, truecolor: false, columns: 100, cell_ratio: 2.0 } }

  let(:lines) do
    described_class.lines(terminal, env: {}, side: ["https://apps.localhost"]).join("\n").gsub(/\e\[[0-9;]*m/, "")
  end

  let(:beside) do
    described_class.lines(terminal, env: {}, side: %w[usage options]).map { |line| line.gsub(/\e\[[0-9;]*m/, "") }
  end

  let(:fits) do
    [
      described_class.fits?(terminal(columns: 40), ["x" * 19]),
      described_class.fits?(terminal(columns: 40), ["x" * 20]),
    ]
  end

  def terminal(**overrides)
    described_class::Terminal.new(**defaults, **overrides)
  end

  it "draws nothing where the terminal cannot show it" do
    expect(described_class.lines(terminal(art: false), env: {})).to eq([])
  end

  it "draws the logo in 256 colors by default" do
    expect(described_class.lines(terminal, env: {}).join).to include("\e[38;5;")
  end

  it "draws no 24-bit color by default" do
    expect(described_class.lines(terminal, env: {}).join).not_to include("\e[38;2;")
  end

  it "draws it 16 columns wide by default" do
    allow(described_class::HalfBlocks).to receive(:new).and_call_original
    described_class.lines(terminal, env: {})
    expect(described_class::HalfBlocks).to have_received(:new).with(anything, hash_including(columns: 16))
  end

  it "draws the wide logo in 24-bit color with AETHOR_LOGO=truecolor" do
    expect(described_class.lines(terminal, env: { "AETHOR_LOGO" => "truecolor" }).join).to include("\e[38;2;")
  end

  it "puts the wordmark and the version in one line beside the top of the logo" do
    first = described_class.lines(terminal, env: {}).first.gsub(/\e\[[0-9;]*m/, "")
    expect(first).to end_with("A E T H O R · 9.9.9")
  end

  it "writes the pointer to the site on the last row of the mark" do
    rows = described_class.lines(terminal, env: {}).map { |line| line.gsub(/\e\[[0-9;]*m/, "") }
    expect(rows[-2]).to end_with("   More at https://aethorframework.org/")
  end

  it "leaves the pointer out when the terminal is too narrow for it beside the mark" do
    rows = described_class.lines(terminal(columns: 50), env: {})
    expect(rows.join).not_to include("More at")
  end

  it "leaves the pointer out when the lines beside the mark reach its last row" do
    rows = described_class.lines(terminal, env: {}, side: Array.new(30) { "x" })
    expect(rows.join).not_to include("More at")
  end

  it "writes a note under the title, after a blank line" do
    expect(lines).to match(%r{9\.9\.9\n.*\n(?:.*\n)?.*   https://apps\.localhost})
  end

  describe ".with_footer" do
    it "puts the footer on the last row of the logo" do
      expect(described_class.with_footer(%w[1 2], 5, "f")).to eq(["1", "2", nil, nil, "f"])
    end

    it "leaves the footer out when the text reaches the last row of the logo" do
      expect(described_class.with_footer(%w[1 2 3], 3, "f")).to eq(%w[1 2 3])
    end

    it "leaves the text as it is without a footer" do
      expect(described_class.with_footer(%w[1 2], 5, nil)).to eq(%w[1 2])
    end
  end

  describe ".compose" do
    def rows(art, side) = described_class.compose(art, side, 1).map { |row| row.split.drop(1).join }

    it "starts the text on the top row of the logo" do
      expect(rows(%w[a b c d e f g h i], %w[1 2 3 4 5 6 7])).to eq(["1", "2", "3", "4", "5", "6", "7", "", ""])
    end

    it "adds no blank line to the text, whatever the height of the logo" do
      expect(rows(%w[a b c d e f g h], %w[1 2 3 4 5 6 7])).to eq(["1", "2", "3", "4", "5", "6", "7", ""])
    end

    it "starts on the first row that draws something" do
      expect(described_class.compose(["x", "y", " "], ["1"], 1).map(&:strip)).to eq(["x   1", "y"])
    end
  end

  it "draws 12 columns, in truecolor when the terminal has it, when it is too narrow for 16" do
    lines = described_class.lines(terminal(truecolor: true, columns: 30), env: {})
    expect(lines.join).to include("\e[38;2;")
  end

  # Thor's say adds no newline after text that ends with a space.
  it "ends no line with a space, so Thor's say breaks every line" do
    expect(described_class.lines(terminal, env: {})).to all(satisfy { |line| !line.end_with?(" ") })
  end

  it "writes more lines beside the logo, after a blank one under the title" do
    version = beside.index { |line| line.include?("9.9.9") }
    expect([beside[version + 2], beside[version + 3]]).to all(match(/   (usage|options)\z/))
  end

  it "says whether lines fit beside the logo" do
    expect(fits).to eq([true, false])
  end

  it "fits any line beside it when the terminal does not say its width" do
    expect(described_class.fits?(terminal(columns: nil), ["x" * 500])).to be(true)
  end

  it "ends with a blank line" do
    expect(described_class.lines(terminal, env: {}).last).to eq("")
  end
end
