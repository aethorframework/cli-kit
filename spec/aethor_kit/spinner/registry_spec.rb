# frozen_string_literal: true

require "aethor_kit/spinner"

# The registry is observed through what it does: pause_all and resume_all reach registered sessions.
RSpec.describe AethorKit::Spinner::Registry do
  let(:session_class) { AethorKit::Spinner::Session }
  let(:first_session) { instance_double(session_class, pause: nil, resume: nil) }
  let(:second_session) { instance_double(session_class, pause: nil, resume: nil) }

  after do
    described_class.unregister(first_session)
    described_class.unregister(second_session)
  end

  it "registers a session once" do
    2.times { described_class.register(first_session) }
    described_class.pause_all
    expect(first_session).to have_received(:pause).once
  end

  context "when unregistering one of two sessions" do
    before do
      described_class.register(first_session)
      described_class.register(second_session)
      described_class.unregister(first_session)
      described_class.pause_all
    end

    it "keeps the other session" do
      expect(second_session).to have_received(:pause)
    end

    it "removes the given session" do
      expect(first_session).not_to have_received(:pause)
    end
  end

  context "when pausing and resuming every registered session" do
    let(:log) { [] }

    before do
      allow(first_session).to receive(:pause) { log << :pause }
      allow(first_session).to receive(:resume) { log << :resume }
      described_class.register(first_session)
      described_class.register(second_session)
      described_class.pause_all
      described_class.resume_all
    end

    it "pauses before resuming the first session" do
      expect(log).to eq(%i[pause resume])
    end

    it "pauses the second session" do
      expect(second_session).to have_received(:pause)
    end

    it "resumes the second session" do
      expect(second_session).to have_received(:resume)
    end
  end
end
