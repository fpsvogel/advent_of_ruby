module Arb
  module Puzzle
    class Runner
      private attr_reader :year, :day, :part, :solutions, :input, :answer

      def initialize(year:, day:, part:, solutions:, input:, answer:)
        @year = year
        @day = day
        @part = part
        @solutions = solutions
        @input = input
        @answer = answer
      end

      def run
        results = []

        solutions.each do |solution|
          result = nil
          run_time = Benchmark.realtime do
            result = solution.call(input)
          end
          results << result

          solution_suffix = solution.name.to_s.delete_prefix("part_#{part}").delete_prefix("_")
          solution_suffix_note = " `#{PASTEL.blue.bold(solution_suffix)}`" unless solution_suffix.empty?

          part_name = "#{year}##{day.to_s.rjust(2, "0")}.#{part}#{solution_suffix_note}"

          if ENV["MINIMAL_OUTPUT"]
            next unless answer

            if result.to_s == answer
              print PASTEL.green(".")
            else
              puts
              puts PASTEL.red.bold("#{year}/#{day.to_s.rjust(2, "0")}.rb") + "#{result.inspect}. Incorrect! The answer is #{answer}"
            end
          else
            puts "Result for #{part_name}:"

            if answer
              if result.to_s == answer
                puts PASTEL.green.bold(result.inspect)
              else
                puts PASTEL.red.bold(result.inspect) + ". Incorrect! The answer is #{answer}"
              end
            else
              puts PASTEL.bright_white.bold(result.inspect)
            end

            if solutions.count > 1
              puts "(obtained in #{PASTEL.cyan("%.6f" % run_time)} seconds)"
            else
              puts "(obtained in #{"%.6f" % run_time} seconds)"
            end
            puts
          end
        end

        results
      end
    end
  end
end
