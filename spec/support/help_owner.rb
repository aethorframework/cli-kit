# frozen_string_literal: true

# The command class a help renderer asks for the usage line.
class HelpOwner
  class << self
    # @param command [Thor::Command]
    # @return [String]
    def banner(command)
      "aethor #{command.usage}"
    end
  end
end
