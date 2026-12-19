module Arb
  def self.puzzle(test_input = nil, test_output_1 = nil, test_output_2 = nil)
    Arb::Dotenv.load

    solution_file_path = caller_locations(1, 1)[0].path
    day = File.basename(solution_file_path).delete_suffix(".rb").to_i
    sep_index = solution_file_path.rindex("/")
    year = solution_file_path[sep_index - 4..sep_index - 1].to_i

    solutions = Object.private_instance_methods(false)
      .select { it.start_with?("part_") }
      .map { method(it) }
      .select { it.source_location.first == solution_file_path }
    solutions_1 = solutions.select { it.name.start_with?("part_1") }
    solutions_2 = solutions.select { it.name.start_with?("part_2") }

    if solutions_1.empty?
      Puzzle::Input.new(year:, day:).path # download input but don't open it
      Arb.open_in_editor Puzzle::Instructions.new(year:, day:).path
      puts "Now add #{File.basename(solution_file_path)}#part_1."
    end

    on_any_fail = lambda do |part:, results:|
      if results.include?(nil) || results.include?(:todo)
        if part == 1 && test_output_1.nil?
          Puzzle::Input.new(year:, day:).path # download input but don't open it
          Arb.open_in_editor Puzzle::Instructions.new(year:, day:).path
        end
      end
      if results.include?(:help) || results.include?(:solutions)
        Arb.open_in_editor Puzzle::OtherSolutions.new(year:, day:, part: 1).path
        Arb.open_in_editor Puzzle::OtherSolutions.new(year:, day:, part: 2).path
      end
    end
    on_each_pass = lambda do |part:, solutions:|
      return if ENV["TEST"]

      instructions = Puzzle::Instructions.new(year:, day:).contents
      correct_answer = instructions.scan(/Your puzzle answer was `([^`]+)`./).flatten[part - 1]
      input = Puzzle::Input.new(year:, day:).contents
      answers = Puzzle::Runner.new(year:, day:, part:, solutions:, input:, correct_answer:).run

      if correct_answer
        puts "🙌 You've already submitted the answers to both parts.\n" if part == 2
        return
      end

      Puzzle::Submission.new(year:, day:, part:, answer: answers.first).submit
    end

    tries = 0
    begin
      Puzzle::Test.new(year:, day:, solutions_1:, solutions_2:, test_input:, test_output_1:, test_output_2:, on_any_fail:, on_each_pass:).test
    rescue Puzzle::Submission::OutOfDateInstructionsError
      tries += 1
      retry unless tries > 1
    end
  end
end
