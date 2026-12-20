# frozen_string_literal: true

module AethorKit
  module Cli
    # Writes Docker-style detail help (usage, description, examples, option tables) to a Thor shell. Where the
    # shell shows color, the titles (+Usage:+, +Examples:+, +Options:+) are in the violet of the brand, the
    # examples and the options in bold and the option descriptions in grey; elsewhere it is plain text.
    class HelpRenderer
      # One Thor option on its help row: the flag as it is typed (`-v, --verbose`, `--profile NAME`, and
      # `--no-follow` for a switch that is on by default), then what it does, with its default when it takes a
      # value and the values it accepts.
      class OptionRow
        # @param option [Thor::Option]
        def initialize(option)
          @option = option
        end

        # @param lead [String] what goes before the flag when the option has no short alias: four spaces when
        #   another option of the table has one, so the flags line up
        # @return [String]
        def label(lead)
          "#{aliased? ? "#{@option.aliases.first}, " : lead}#{flag}"
        end

        # @return [String]
        def description
          [@option.description.to_s, default_note, enum_note].reject(&:empty?).join(" ")
        end

        # @return [Boolean] whether the row shows a short alias; a switch on by default shows its --no- form,
        #   which the alias does not stand for
        def aliased?
          @option.aliases.any? && !on_by_default?
        end

        private

        def flag
          name = @option.switch_name
          return name.sub(/\A--/, "--no-") if on_by_default?

          @option.boolean? ? name : "#{name} #{value_name}"
        end

        def value_name
          banner = @option.banner.to_s
          banner.empty? ? @option.human_name.upcase : banner
        end

        def on_by_default?
          @option.boolean? && @option.default == true
        end

        def default_note
          default = @option.default.to_s
          return "" if @option.boolean? || default.empty?

          Text.lookup("help.default", value: default)
        end

        def enum_note
          enum = @option.enum
          enum ? Text.lookup("help.possible_values", values: enum.join(", ")) : ""
        end
      end
      private_constant :OptionRow

      # Heading plus label/description rows for the visible options of one group.
      class OptionTable
        # @param options [Array<Thor::Option>]
        # @param group_name [String, nil]
        def initialize(options, group_name)
          @visible = options.reject(&:hide).map { |option| OptionRow.new(option) }
          @group_name = group_name
        end

        # @return [Boolean]
        def empty?
          @visible.empty?
        end

        # @return [String]
        def heading
          return Text.lookup("help.options") unless @group_name

          Text.lookup("help.group_options", group: @group_name)
        end

        # @return [Array<Array(String, String)>]
        def rows
          lead = @visible.any?(&:aliased?) ? "    " : ""
          @visible.map { |row| [row.label(lead), row.description] }
        end
      end
      private_constant :OptionTable

      EXAMPLE_INDENT = "  "

      class << self
        # @param text [String] what the verb does
        # @param examples [Array<String>] one command line each
        # @return [String] +text+, then the +Examples:+ block, which {#header} prints as it is
        def long_help(text, examples)
          return text if examples.empty?

          block = [examples_heading, *examples.map { |example| "#{EXAMPLE_INDENT}#{example}" }]
          "#{text}\n\n#{block.join("\n")}"
        end

        # @return [String]
        def examples_heading
          Text.lookup("help.examples")
        end
      end

      # @param shell [Thor::Shell]
      # @param owner [Class] {Command} class whose +banner+ supplies the usage line
      def initialize(shell, owner)
        @shell = shell
        @owner = owner
        @ink = Style.on(shell)
      end

      # Usage line + unlabeled description paragraph.
      #
      # @param command [Thor::Command]
      # @return [void]
      def header(command)
        formatted = @owner.banner(command).split("\n").join("\n         ")
        @shell.say Text.lookup("help.usage", usage: formatted).sub(/\A\S+:/) { |title| titled(title) }
        @shell.say
        description(command)
      end

      # @param options [Array<Thor::Option>]
      # @param group_name [String, nil]
      # @return [void]
      def options(options, group_name = nil)
        table = OptionTable.new(options, group_name)
        return if table.empty?

        @shell.say(titled(table.heading))
        say_rows(table.rows)
        @shell.say ""
      end

      private

      def description(command)
        long = command.long_description
        return long_description(command, long) if long

        short_description(command.description)
      end

      def short_description(short)
        return unless short

        @shell.say short
        @shell.say
      end

      # The prose is wrapped to the terminal; the +Examples:+ block keeps one example per line.
      def long_description(command, text)
        prose, examples = text.split(/\n\n(?=#{Regexp.escape(self.class.examples_heading)}\n)/, 2)
        command.wrap_long_description ? @shell.print_wrapped(prose, indent: 0) : @shell.say(prose)
        @shell.say
        say_examples(examples) if examples
      end

      def say_examples(examples)
        heading, *lines = examples.lines(chomp: true)
        @shell.say(titled(heading))
        lines.each { |line| @shell.say("#{line[/\A\s*/]}#{@ink.strong(line.strip)}") }
        @shell.say
      end

      # @param title [String] a heading with its colon (+Options:+)
      # @return [String] the heading in the accent color, the colon aside
      def titled(title)
        "#{@ink.accent(title.delete_suffix(":"))}:"
      end

      # The rows of an option table: the option in bold, then its description in grey, aligned.
      def say_rows(rows)
        widths = rows.map { |label, _| Style.width(label) }
        rows.zip(widths).each do |(label, description), size|
          padding = " " * (widths.max - size)
          @shell.say("  #{@ink.strong(label)}#{padding}  #{@ink.muted(description)}".rstrip)
        end
      end
    end
  end
end
