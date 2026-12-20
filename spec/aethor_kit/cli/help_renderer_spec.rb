# frozen_string_literal: true

RSpec.describe AethorKit::Cli::HelpRenderer do
  subject(:renderer) { described_class.new(Thor::Shell::Basic.new, HelpOwner) }

  let(:hidden_option) { Thor::Option.new(:secret, type: :boolean, desc: "Hidden", hide: true) }
  let(:long_description) { nil }
  let(:command) { Thor::Command.new("logs", "Short summary", long_description, true, "logs [SERVICE]", nil) }

  let(:verbose_option) do
    Thor::Option.new(:verbose, type: :boolean, desc: "Show detail", default: false, aliases: "-v")
  end

  let(:format_option) do
    Thor::Option.new(:format, type: :string, desc: "Output format", enum: %w[json text], default: "text")
  end

  describe "#header" do
    it "prints the usage line and the short description" do
      expect { renderer.header(command) }
        .to output(/Usage:\s+aethor logs \[SERVICE\]\n\nShort summary\n/).to_stdout
    end

    context "with a long description" do
      let(:long_description) { "Long text about logs" }

      it "prefers the long description" do
        expect { renderer.header(command) }.to output(/Long text about logs/).to_stdout
      end

      it "omits the short description" do
        expect { renderer.header(command) }.not_to output(/Short summary/).to_stdout
      end
    end
  end

  describe ".long_help" do
    it "puts the examples under their heading, one per line, after a blank line" do
      expect(described_class.long_help("Does it.", ["aethor up", "aethor up cart"]))
        .to eq("Does it.\n\nExamples:\n  aethor up\n  aethor up cart")
    end

    it "is the text alone without examples" do
      expect(described_class.long_help("Does it.", [])).to eq("Does it.")
    end
  end

  # Thor wraps to the width of the terminal that runs the suite; 40 columns is narrower than the example, so
  # the example shows it is not wrapped, whatever that terminal is.
  describe "#header with examples" do
    let(:long_description) do
      described_class.long_help("word " * 30, ["aethor logs cart --no-follow --tail 100 --since 1h --timestamps x"])
    end

    around do |example|
      EnvScope.new.with("THOR_COLUMNS" => "40") { example.run }
    end

    it "wraps the description" do
      expect { renderer.header(command) }.to output(/\nword(?: word)+\nword/).to_stdout
    end

    it "keeps each example on its own line, indented, even when it is wider than the terminal" do
      expect { renderer.header(command) }
        .to output(/\n\nExamples:\n  aethor logs cart --no-follow --tail 100 --since 1h --timestamps x\n/).to_stdout
    end
  end

  describe "#options" do
    it "prints each option as it is typed, then what it does" do
      expect { renderer.options([verbose_option, format_option]) }.to output(<<~TEXT).to_stdout
        Options:
          -v, --verbose        Show detail
              --format FORMAT  Output format (default: text) (one of: json, text)

      TEXT
    end

    it "names a switch that is on by default by its --no- form" do
      follow = Thor::Option.new(:follow, type: :boolean, desc: "Print once", default: true, aliases: "-f")
      expect { renderer.options([follow]) }.to output(/^  --no-follow  Print once$/).to_stdout
    end

    it "takes the banner of an option as its value" do
      profile = Thor::Option.new(:profile, type: :string, desc: "Use it", banner: "NAME")
      expect { renderer.options([profile]) }.to output(/^  --profile NAME  Use it$/).to_stdout
    end

    it "uses the group heading when a group name is given" do
      expect { renderer.options([verbose_option], "Extra") }.to output(/Extra/).to_stdout
    end

    it "hides hidden options" do
      expect { renderer.options([verbose_option, hidden_option]) }.not_to output(/secret/).to_stdout
    end

    it "prints nothing when every option is hidden" do
      expect { renderer.options([hidden_option]) }.not_to output.to_stdout
    end
  end
end
