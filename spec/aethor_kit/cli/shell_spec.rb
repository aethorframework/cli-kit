# frozen_string_literal: true

require "aethor_kit/cli/shell"

RSpec.describe AethorKit::Cli::Shell do
  let(:colors) { true }

  let(:shell) do
    shows = colors
    Class.new(described_class) do
      define_method(:can_display_colors?) { shows }
      define_method(:stdout) { @stdout ||= StringIO.new }
    end.new
  end

  before do
    AethorKit::Style.use_palette(AethorKit::Style::Palette.new(theme: :dark, truecolor: true))
  end

  after do
    AethorKit::Style.use_palette(nil)
  end

  it "shows green in mint" do
    expect(shell.set_color("ok", :green)).to eq("\e[38;2;79;209;165mok\e[0m")
  end

  it "shows yellow in amber and cyan in violet" do
    expect([shell.set_color("x", :yellow), shell.set_color("x", :cyan)])
      .to eq(["\e[38;2;204;119;5mx\e[0m", "\e[38;2;142;119;255mx\e[0m"])
  end

  it "takes the old color, bold form" do
    expect(shell.set_color("x", :red, true)).to eq("\e[38;2;255;107;122m\e[1mx\e[0m")
  end

  it "takes an escape code as it is" do
    expect(shell.set_color("x", "\e[38;5;99m")).to eq("\e[38;5;99mx\e[0m")
  end

  it "writes say_status in the palette" do
    shell.say_status(:ok, "cart cloned", :green)
    expect(shell.stdout.string).to eq("\e[38;2;79;209;165m\e[1m          ok\e[0m  cart cloned\n")
  end

  context "without color" do
    let(:colors) { false }

    it "leaves the text alone" do
      expect(shell.set_color("x", :red)).to eq("x")
    end
  end

  describe "#say_status" do
    let(:colors) { false }
    let(:message) { "one two three four five six seven eight nine ten" }
    let(:terminal) { true }

    before do
      allow(Thor::Shell::Terminal).to receive(:terminal_width).and_return(40)
      allow(shell.stdout).to receive(:tty?).and_return(terminal)
      shell.say_status(:warn, message, :yellow)
    end

    it "wraps a message longer than the terminal under itself, in the message column" do
      expect(shell.stdout.string)
        .to eq("        warn  one two three four five\n              six seven eight nine ten\n")
    end

    context "when it writes into a pipe or a file" do
      let(:terminal) { false }

      it "keeps the message whole" do
        expect(shell.stdout.string).to eq("        warn  #{message}\n")
      end
    end
  end
end
