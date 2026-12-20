# frozen_string_literal: true

RSpec.describe AethorKit::Cli::HelpRenderer do
  subject(:renderer) { described_class.new(shell, HelpOwner) }

  let(:stream) { StringIO.new }
  let(:shell) { AethorKit::Cli::Shell.new }
  let(:accent) { AethorKit::Style.escape(:accent) }
  let(:verbose) { Thor::Option.new(:verbose, type: :boolean, desc: "Show detail", default: false, aliases: "-v") }

  before do
    allow(stream).to receive(:tty?).and_return(true)
    allow(shell).to receive(:stdout).and_return(stream)
  end

  def header
    long = described_class.long_help("Does it.", ["aethor logs cart"])
    renderer.header(Thor::Command.new("logs", "Short", long, true, "logs [SERVICE]", nil))
    stream.string
  end

  it "writes the Usage title in the accent color" do
    expect(header).to start_with(accent)
  end

  it "writes the Examples title in the accent color" do
    expect(header).to include("#{accent}\e[1mExamples")
  end

  it "writes each example in bold" do
    expect(header.lines.find { |line| line.include?("aethor logs cart") }).to include("\e[1m")
  end

  it "writes the Options title in the accent color" do
    renderer.options([verbose])
    expect(stream.string).to include("#{accent}\e[1mOptions")
  end

  it "writes the option in bold and its description in grey" do
    renderer.options([verbose])
    row = stream.string.lines.find { |line| line.include?("--verbose") }
    expect([row.include?("\e[1m"), row.include?(AethorKit::Style.escape(:muted))]).to eq([true, true])
  end

  it "lines the descriptions up whatever the escape codes" do
    renderer.options([verbose, Thor::Option.new(:format, type: :string, desc: "Output format")])
    plain = stream.string.gsub(AethorKit::Style::ESCAPES, "").lines.grep(/--/)
    columns = plain.map { |line| line.index(/(Show|Output)/) }
    expect(columns.uniq.size).to eq(1)
  end
end
