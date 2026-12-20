# frozen_string_literal: true

require "aethor_kit/spinner/bolt_bar"

RSpec.describe AethorKit::Spinner::BoltBar do
  subject(:bar) { described_class.new("Starting", output:, width: 4, clock: -> { time[:now] }) }

  let(:output) { TerminalOutput.new(tty:) }
  let(:tty) { false }
  let(:time) { { now: 0 } }

  before do
    AethorKit::Style.use_palette(AethorKit::Style::Palette.new(theme: :dark, truecolor: true))
  end

  after do
    AethorKit::Style.use_palette(nil)
  end

  def cells
    bar.line[/\[(.*)\]/, 1]
  end

  it "starts with the bolt in the first cell" do
    bar.start
    expect(cells).to eq("ϟ   ")
  end

  it "bounces the bolt to the last cell and back" do
    bar.start
    path = Array.new(6) { bar.advance && cells.index("ϟ") }
    expect(path).to eq([1, 2, 3, 2, 1, 0])
  end

  it "shows the elapsed time in minutes and seconds" do
    bar.start
    time[:now] = 5
    expect(bar.line).to end_with("] 5s")
  end

  it "shows a minute and a half as 1m12s" do
    bar.start
    time[:now] = 72
    expect(bar.line).to end_with("] 1m12s")
  end

  it "draws the label first" do
    bar.start
    expect(output.string).to include("Starting [ϟ   ]")
  end

  it "clears the line and shows the cursor when it finishes" do
    bar.start
    bar.finish
    expect(output.string).to end_with("\r\e[2K\e[?25h")
  end

  context "with color" do
    let(:tty) { true }

    it "changes the color of the bolt at each step" do
      bar.start
      colors = Array.new(2) { bar.line[/38;2;([\d;]+)m/, 1].tap { bar.advance } }
      expect(colors).to eq(%w[204;119;5 180;83;5])
    end
  end
end
