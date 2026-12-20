# frozen_string_literal: true

RSpec.describe AethorKit::Text do
  describe ".lookup" do
    it "interpolates the English default" do
      expect(described_class.lookup("help.usage", usage: "aethor up")).to eq("Usage:  aethor up")
    end

    it "picks the singular for a count of one" do
      expect(described_class.lookup("failure_output.hidden", count: 1)).to start_with("... 1 line hidden")
    end

    it "picks the plural for any other count" do
      expect(described_class.lookup("failure_output.hidden", count: 4)).to start_with("... 4 lines hidden")
    end

    it "uses the translation the program gives" do
      AethorKit.configure { |settings| settings.translator = ->(key, **) { "t:#{key}" } }

      expect(described_class.lookup("help.options")).to eq("t:help.options")
    end

    it "keeps the default when the translator answers nil" do
      AethorKit.configure { |settings| settings.translator = ->(*, **) {} }

      expect(described_class.lookup("help.options")).to eq("Options:")
    end
  end
end
