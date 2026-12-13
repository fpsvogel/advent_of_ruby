module Arb
  module Puzzle
    class Runner
      private attr_reader :year, :day, :part, :solutions, :input, :correct_answer

      def initialize(year:, day:, part:, solutions:, input:, correct_answer:)
        @year = year
        @day = day
        @part = part
        @solutions = solutions
        @input = input
        @correct_answer = correct_answer
      end

      def run
        answers = []

        solutions.each do |solution|
          answer = nil
          run_time = Benchmark.realtime do
            answer = solution.call(input)
          end
          solution_suffix = solution.name.to_s.delete_prefix("part_#{part}").delete_prefix("_")
          solution_suffix_note = " `#{PASTEL.blue.bold(solution_suffix)}`" unless solution_suffix.empty?

          part_name = "#{year}##{day.to_s.rjust(2, "0")}.#{part}#{solution_suffix_note}"

          if answer
            puts "Result for #{part_name}:"

            if correct_answer
              if answer.to_s == correct_answer
                puts PASTEL.green.bold("✅ #{answer}")
              else
                puts PASTEL.red.bold("❌ #{answer} -- should be #{correct_answer}")
              end
            else
              puts PASTEL.bright_white.bold(answer)
            end

            if solutions.count > 1
              puts "(obtained in #{PASTEL.cyan("%.6f" % run_time)} seconds)"
            else
              puts "(obtained in #{"%.6f" % run_time} seconds)"
            end
          else
            puts "❌ No result for #{part_name}"
          end

          answers << answer
          puts
        end

        answers
      end
    end
  end
end
