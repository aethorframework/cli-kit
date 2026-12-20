# frozen_string_literal: true

RSpec.describe AethorKit do
  describe ".configure" do
    it "hands the settings to the block and returns them" do
      result = described_class.configure { |settings| settings.program_version = "1.2.3" }

      expect(result.program_version).to eq("1.2.3")
    end

    it "starts with the default logo variable" do
      expect(described_class::SETTINGS.logo_env).to eq("AETHOR_LOGO")
    end
  end
end
