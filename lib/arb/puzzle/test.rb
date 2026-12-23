module Arb
  module Puzzle
    class Test
      private attr_reader :year, :day, :solutions_1, :solutions_2, :test_input, :test_output_1, :test_output_2, :on_any_fail, :on_each_pass

      def initialize(year:, day:, solutions_1:, solutions_2:, test_input:, test_output_1:, test_output_2:, on_any_fail:, on_each_pass:)
        @year = year
        @day = day
        @solutions_1 = solutions_1
        @solutions_2 = solutions_2
        @test_input = test_input
        @test_output_1 = test_output_1
        @test_output_2 = test_output_2
        @on_any_fail = on_any_fail
        @on_each_pass = on_each_pass
      end

      def test
        [solutions_1, solutions_2].each_with_index do |solutions, i|
          next if solutions.empty?
          part = i + 1
          test_output = i.zero? ? test_output_1 : test_output_2
          if test_input.nil? || test_input.empty?
            on_any_fail.call(part:, results: [])
            break
          end
          if test_output.nil?
            puts PASTEL.red.bold("Oops, you forgot to add test output for Part #{i.zero? ? "One" : "Two"} in #{year}##{day.to_s.rjust(2, "0")}!")
            return
          end
          test_input_for_part =
            if test_input.is_a? Array
              test_input[i]
            else
              test_input
            end
          failures = solutions
            .sort_by(&:name)
            .filter_map { |solution|
              if test_input_for_part.is_a? Array
                unless test_output.is_a?(Array) && test_output.length == test_input_for_part.length
                  puts PASTEL.red.bold("Oops, the number of test inputs doesn't match the number of test outputs for Part #{i.zero? ? "One" : "Two"} in #{year}##{day.to_s.rjust(2, "0")}!")
                  return
                end
                results = test_input_for_part
                  .map { |single_test_input|
                    solution.call(single_test_input)
                  }
                  .zip(test_output)
                  .filter { |result, single_test_output|
                    result != single_test_output
                  }
                  .map(&:first)
                [solution, results] unless results.empty?
              else
                result = solution.call(test_input_for_part)
                [solution, [result]] if result != test_output
              end
            }.to_h

          failed_results = failures.flat_map { |solution, results|
            next results if (%i[skip help solutions] & results).any?
            message = "Failed test #{year}##{day}.#{part}"
            message += ": #{solution.name}" if solutions.count > 1 && solution.name.length > 6
            message = PASTEL.red.bold("#{message}.")
            puts "\n" if ENV["TEST"]
            print message
            if results.count > 1
              print " Expected/got:"
              results.zip(Array(test_output)).each do |single_result, single_test_output|
                print " #{single_test_output.inspect}/#{single_result.inspect}."
              end
            else
              results.zip(Array(test_output)).each do |single_result, single_test_output|
                print " Expected #{single_test_output.inspect}, got #{single_result.inspect}."
              end
            end
            results
          }
          unless failed_results.reject { it == :skip }.empty?
            on_any_fail.call(part:, results: failed_results)
            break
          end

          print PASTEL.green(".") if ENV["MINIMAL_OUTPUT"] && ENV["TEST"]

          submitted = on_each_pass.call(part:, solutions:)
          break if submitted
        end
      end
    end
  end
end
