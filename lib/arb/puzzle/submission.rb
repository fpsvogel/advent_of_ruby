module Arb
  module Puzzle
    class Submission
      OutOfDateInstructionsError = Class.new(StandardError)

      private attr_reader :year, :day, :part, :answer

      def initialize(year:, day:, part:, answer:)
        @year = year
        @day = day
        @part = part
        @answer = answer
      end

      def submit
        puts "Submit solution? (Y/n)"
        print PASTEL.green("> ")
        submit = $stdin.gets.strip.downcase
        puts

        if submit == "y" || submit == ""
          response = Aoc.new(cookie: ENV["AOC_COOKIE"]).submit(year:, day:, part:, answer:)
          message = response.match(/(?<=<article>).+(?=<\/article>)/m).to_s.strip
          markdown_message = ReverseMarkdown.convert(message)
          short_message = markdown_message
            .sub(/\n\n.+/m, "")
            .sub(/ \[\[.+/, "")

          if short_message.start_with?("That's the right answer!")
            puts short_message

            if part == 1
              instructions_path = Instructions.new(year:, day:).overwrite
              puts "Downloaded instructions for Part Two."
              Arb.open_in_editor instructions_path
            else
              instructions_path = Instructions.new(year:, day:).path
              unless (contents = File.read(instructions_path)).include?("Both parts of this puzzle are complete!")
                File.write(
                  instructions_path,
                  "#{contents}\nYour puzzle answer was `#{answer}`.\n\nBoth parts of this puzzle are complete! They provide two gold stars: \\*\\*\n"
                )
              end
            end
          elsif short_message.start_with?("You don't seem to be solving the right level.")
            Instructions.new(year:, day:).overwrite
            puts "The instructions file was out of date. Re-downloaded.\n"
            raise OutOfDateInstructionsError
          elsif response.include?("<title>500 Internal Server Error</title>")
            puts PASTEL.red.bold("500 error. Delete your .env and try again.")
          else
            puts PASTEL.red.bold(short_message)
          end
        end
      end
    end
  end
end
