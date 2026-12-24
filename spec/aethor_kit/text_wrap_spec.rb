# frozen_string_literal: true

require "aethor_kit/text_wrap"

RSpec.describe AethorKit::TextWrap do
  describe ".hanging" do
    let(:indent) { " " * 4 }

    def hang(text, width: 24)
      described_class.hanging(text, width:, indent:)
    end

    it "starts each line after the first under the first" do
      expect(hang("one two three four five six")).to eq("one two three four\n    five six")
    end

    it "keeps the spacing of a line that fits" do
      expect(hang("Workspace     4 images", width: 40)).to eq("Workspace     4 images")
    end

    it "keeps the indentation a paragraph starts with" do
      expect(hang("intro\n  - one")).to eq("intro\n      - one")
    end

    it "wraps a list item under its text, not under its mark" do
      expect(hang("- one two three four five six seven")).to eq("- one two three four\n      five six seven")
    end

    it "wraps a numbered item the same way" do
      expect(hang("1. one two three four five six seven"))
        .to eq("1. one two three\n       four five six\n       seven")
    end

    it "keeps a list item, mark included, within the room of the message" do
      lines = hang("- aaaa bbbb cccc dddd eeee ffff").split("\n#{indent}")
      expect(lines.map(&:size)).to all(be <= 20)
    end

    it "leaves the text as it is when there is no width to wrap to" do
      text = "one   two\tthree  \n  - four   five  "
      expect(hang(text, width: Float::INFINITY)).to eq("one   two\tthree  \n      - four   five  ")
    end

    it "keeps the line break the text ends with" do
      expect(hang("one\n")).to eq("one\n")
    end
  end
end
