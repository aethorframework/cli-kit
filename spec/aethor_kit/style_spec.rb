# frozen_string_literal: true

require "aethor_kit/style"

RSpec.describe AethorKit::Style do
  let(:tty) { true }

  before do
    described_class.use_palette(described_class::Palette.new(theme: :dark, truecolor: false))
    allow($stdout).to receive(:tty?).and_return(tty)
  end

  after do
    described_class.use_palette(nil)
  end

  it "names ok green, which the CLI shell shows in mint" do
    expect(described_class.status(:ok)).to eq(:green)
  end

  it "names a warning yellow, which the CLI shell shows in amber" do
    expect(described_class.status(:warning)).to eq(:yellow)
  end

  it "names an error red, which the CLI shell shows in coral" do
    expect(described_class.status(:error)).to eq(:red)
  end

  it "maps a Thor color name to the palette" do
    expect(described_class.thor_color(:green)).to eq("\e[38;5;79m")
  end

  it "takes true for bold, as Thor's old color, bold form does" do
    expect(described_class.thor_color(true)).to eq(:bold)
  end

  it "leaves a color it does not map as it is" do
    expect(described_class.thor_color(:bold)).to eq(:bold)
  end

  it "styles text for a shell" do
    expect(described_class.on(Thor::Shell::Basic.new)).to be_a(described_class::Ink)
  end

  it "paints text for a terminal" do
    expect(described_class.paint("x", :warning)).to eq("\e[38;5;172mx\e[0m")
  end

  it "makes a painter of a role" do
    expect(described_class.painter(:accent).call("x")).to eq("\e[38;5;105mx\e[0m")
  end

  it "paints nothing with NO_COLOR" do
    EnvScope.new.with("NO_COLOR" => "1") do
      expect(described_class.paint("x", :warning)).to eq("x")
    end
  end

  it "measures styled text as it shows" do
    expect(described_class.width("\e[1maethor sync\e[0m  ")).to eq(13)
  end

  context "with output into a pipe" do
    let(:tty) { false }

    it "paints nothing" do
      expect(described_class.paint("x", :warning)).to eq("x")
    end
  end
end
