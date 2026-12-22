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
            puts PASTEL.red.bold("Oops, you forgot to add test output for Part #{i.zero? ? "One" : "Two"}!")
            break
          end
          test_input_array = Array(test_input)
          test_input_for_part = test_input_array[i] || test_input_array.first
          failures = solutions
            .sort_by(&:name)
            .map { [it, it.call(test_input_for_part)] }
            .select { |solution, result| result != test_output }

          failed_results = failures.map do |solution, result|
            next result if %i[skip help solutions].include?(result)
            message = "Failed test #{year}##{day}.#{part}"
            message += ": #{solution.name}" if solutions.count > 1 && solution.name.length > 6
            message = PASTEL.red.bold("#{message}.")
            puts "\n" if ENV["TEST"]
            puts "#{message} Expected #{test_output.inspect}, got #{result.inspect}."
            result
          end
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
