# frozen_string_literal: true

RSpec.describe ForbiddenTerms do
  subject(:scanner) { described_class.new(repository_root) }

  let(:repository_root) { File.expand_path("../..", __dir__) }

  it "contains no forbidden term in its public files" do
    expect(scanner.hits.map(&:to_s)).to eq([])
  end

  it "scans the packaged files, the gemspec and the specs" do
    expect(scanner.files).to include("lib/aethor_kit.rb", "aethor-cli-kit.gemspec", "spec/spec_helper.rb")
  end

  it "does not scan the gate's own files" do
    expect(scanner.files).not_to include(*described_class::Scope::GATE_FILES)
  end

  it "scans the documentation files" do
    expect(scanner.files).to include("README.md", "CHANGELOG.md", "AGENTS.md", "docs/architecture.md")
  end

  it "allows the bare word in documentation files" do
    expect(scanner.patterns_for("README.md")).not_to include(described_class::Patterns::BARE_WORD)
  end

  it "checks the bare word in other files" do
    expect(scanner.patterns_for("lib/aethor_kit.rb")).to include(described_class::Patterns::BARE_WORD)
  end
end
