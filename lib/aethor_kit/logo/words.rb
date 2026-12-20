# frozen_string_literal: true

module AethorKit
  class Logo
    # The words beside the mark: the title (the wordmark and the version in one line) and the pointer to the
    # site on the last row of the mark.
    module Words
      module_function

      # @return [String] the wordmark, spaced and bold, then the version in grey
      def title
        "#{wordmark}#{muted(" · #{Text.lookup("logo.edition", version: SETTINGS.program_version)}")}"
      end

      # @return [String] the pointer to the site, in grey
      def more
        muted(Text.lookup("logo.more"))
      end

      # @return [String]
      def wordmark
        "#{Style.escape(:strong)}#{Style::BOLD}#{Text.lookup("logo.wordmark")}#{Style::RESET}"
      end

      # @return [String] +text+ in grey where the terminal shows color
      def muted(text)
        color = Style.escape(:muted)
        color ? "#{color}#{text}#{Style::RESET}" : text
      end
    end
  end
end
