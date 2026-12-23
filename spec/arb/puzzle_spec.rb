require "arb"
require "tmpdir"

describe Arb do
  describe ".puzzle" do
    let(:dotenv) do
      <<~END
        EDITOR_COMMAND=code
        AOC_COOKIE=stubbed_session_cookie
      END
    end

    def in_spec_dir
      in_empty_spec_dir do
        File.write(".env", dotenv)
        yield
      end
    end

    def in_empty_spec_dir
      Dir.mktmpdir("arb_test") do |dir|
        Dir.chdir(dir) do
          yield
        end
      end
    end

    # Chains a matcher on the given collection, using #and.
    def match_all(matcher_name, collection)
      if collection.empty?
        satisfy { true }
      else
        collection.reduce(send(matcher_name, collection.shift)) { |matcher, el|
          matcher.and(send(matcher_name, el))
        }
      end
    end

    context "when no other files exist" do
      it "asks initial config questions and creates instructions and input files, then runs the puzzle" do
        in_empty_spec_dir do
          expect($stdin).to receive(:gets).once.and_return("\n") # accept default editor
          expect($stdin).to receive(:gets).once.and_return("stubbed_session_cookie\n")
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_1_incorrect)

          outputs = [
            "What's the shell command to start your editor?",
            "What's your Advent of Code session cookie?",
            "Failed test 2017#1.1. Expected 16, got 999."
          ]

          expect {
            load "2017/01.rb"
          }.to output(
            match_all(:include_ignoring_colors_and_spacing, outputs)
          ).to_stdout

          expect(File.read(".env")).to eq dotenv
        end
      end
    end

    context "when there are no solution methods", vcr: "puzzle_2017_01_input_and_instructions" do
      it "downloads the input and instructions and opens the instructions" do
        in_spec_dir do
          expect(Arb).to receive(:open_in_editor).with("2017/01.md")
          Dir.mkdir("2017")
          File.write("2017/01.rb", completely_empty)

          load "2017/01.rb"

          expect(File).to exist("2017/01.md")
          expect(File).to exist("2017/01.txt")
        end
      end
    end

    context "when the result is nil or :todo", vcr: "puzzle_2017_01_input_and_instructions" do
      it "downloads the input and instructions and opens the instructions" do
        in_spec_dir do
          expect(Arb).to receive(:open_in_editor).with("2017/01.md")
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_1_empty)

          load "2017/01.rb"

          expect(File).to exist("2017/01.md")
          expect(File).to exist("2017/01.txt")
        end
      end
    end

    context "when the result is :solutions" do
      it "creates and shows solutions files" do
        in_spec_dir do
          expect(Arb).to receive(:open_in_editor).with("2017/01_1.md")
          expect(Arb).to receive(:open_in_editor).with("2017/01_2.md")
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_1_view_solutions)

          expect {
            load "2017/01.rb"
          }.to not_output(
            include_ignoring_colors_and_spacing("Failed test 2017#1.1. Expected 16, got :solutions.")
          ).to_stdout

          expect(File).to exist("2017/01_1.md")
          expect(File).to exist("2017/01_2.md")
        end
      end
    end

    context "when Part 1 has been solved" do
      it "runs Part 1, prompts to submit it, and opens updated instructions", vcr: "puzzle_2017_01_1_solved" do
        in_spec_dir do
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_1_solved)
          File.write("2017/01.md", "## Day 1\n\nSome instructions.\n")

          outputs = [
            "Result for 2017#01.1:\n1177",
            "Submit solution? (Y/n)",
            "That's the right answer! You are one gold star closer to debugging the printer.",
            "Downloaded instructions for Part Two."
          ]

          expect($stdin).to receive(:gets).once.and_return("\n") # default "Y" to submit
          expect(Arb).to receive(:open_in_editor).with("2017/01.md")

          expect {
            load "2017/01.rb"
          }.to output(
            match_all(:include_ignoring_colors_and_spacing, outputs)
          ).to_stdout

          expect(File.read("2017/01.md")).to include("## --- Part Two ---")
        end
      end
    end

    context "with the ARB_TEST env var" do
      it "runs tests only" do
        ENV["TEST"] = "true"

        in_spec_dir do
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_1_solved)
          File.write("2017/01.md", "## Day 1\n\nSome instructions.\n")

          expect {
            load "2017/01.rb"
          }.to not_output(
            include("Result for 2017#01.1")
          ).to_stdout
        end

        ENV.delete("TEST")
      end
    end

    context "when Part 2 has been solved" do
      it "runs Part 2 and prompts to submit it", vcr: "puzzle_2017_01_2_solved" do
        in_spec_dir do
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_2_solved)
          File.write("2017/01.md", "## Day 1\n\nSome instructions.\n\nYour puzzle answer was `1177`.\n\n## --- Part Two ---\n\nMore instructions.\n")

          outputs = [
            "Result for 2017#01.2:\n1060",
            "Submit solution? (Y/n)",
            "That's the right answer! You are one gold star closer to debugging the printer."
          ]

          expect($stdin).to receive(:gets).once.and_return("\n") # default "Y" to submit

          expect {
            load "2017/01.rb"
          }.to output(
            match_all(:include_ignoring_colors_and_spacing, outputs)
          ).to_stdout

          expect(File.read("2017/01.md")).to include("Both parts of this puzzle are complete!")
        end
      end
    end

    context "when Part 2 has been solved but the user hasn't added the Part 2 test output" do
      it "shows an error message", vcr: "puzzle_2017_01_2_solved" do
        in_spec_dir do
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_2_solved_missing_test_output)
          File.write("2017/01.md", "## Day 1\n\nSome instructions.\n\nYour puzzle answer was `1177`.\n")

          expect {
            load "2017/01.rb"
          }.to output(
            include("Oops, you forgot to add test output for Part Two in 2017#01!")
          ).to_stdout
        end
      end
    end

    context "when both parts have been solved" do
      it "runs both parts", vcr: "puzzle_2017_01_2_solved" do
        in_spec_dir do
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_2_solved)
          File.write(
            "2017/01.md",
            <<~END
              ## Day 1

              Some instructions.

              Your puzzle answer was `1177`.

              ## --- Part Two ---

              More instructions

              Your puzzle answer was `1060`.
            END
          )

          outputs = [
            <<~END,
              Result for 2017#01.1:
              1177
            END
            <<~END
              Result for 2017#01.2:
              1060
            END
          ]

          expect {
            load "2017/01.rb"
          }.to output(
            match_all(:include_ignoring_colors_and_spacing, outputs)
          ).to_stdout
        end
      end
    end

    context "with a variant solution" do
      it "runs the variant(s) alongside the main solution", vcr: "puzzle_2017_01_2_solved" do
        in_spec_dir do
          Dir.mkdir("2017")
          File.write("2017/01.rb", part_1_variant)
          File.write(
            "2017/01.md",
            <<~END
              ## Day 1

              Some instructions.

              Your puzzle answer was `1177`.

              ## --- Part Two ---

              More instructions

              Your puzzle answer was `1060`.
            END
          )

          outputs = [
            <<~END,
              Result for 2017#01.1:
              1177
            END
            <<~END,
              Result for 2017#01.1 `golf`:
              1177
            END
            <<~END
              Result for 2017#01.2:
              1060
            END
          ]

          expect {
            load "2017/01.rb"
          }.to output(
            match_all(:include_ignoring_colors_and_spacing, outputs)
          ).to_stdout
        end
      end
    end
  end

  let(:input_2017_01) {
    "61697637962276641366442297247367117738114719863473648131982449728688116728695866572989524473392982963976411147683588415878214189996163533584547175794158118148724298832798898333399786561459152644144669959887341481968319172987357989785791366732849932788343772112176614723858474959919713855398876956427631354172668133549845585632211935573662181331613137869866693259374322169811683635325321597242889358147123358117774914653787371368574784376721652181792371635288376729784967526824915192526744935187989571347746222113625577963476141923187534658445615596987614385911513939292257263723518774888174635963254624769684533531443745729344341973746469326838186248448483587477563285867499956446218775232374383433921835993136463383628861115573142854358943291148766299653633195582135934544964657663198387794442443531964615169655243652696782443394639169687847463721585527947839992182415393199964893658322757634675274422993237955354185194868638454891442893935694454324235968155913963282642649968153284626154111478389914316765783434365458352785868895582488312334931317935669453447478936938533669921165437373741448378477391812779971528975478298688754939216421429251727555596481943322266289527996672856387648674166997731342558986575258793261986817177487197512282162964167151259485744835854547513341322647732662443512251886771887651614177679229984271191292374755915457372775856178539965131319568278252326242615151412772254257847413799811417287481321745372879513766235745347872632946776538173667371228977212143996391617974367923439923774388523845589769341351167311398787797583543434725374343611724379399566197432154146881344528319826434554239373666962546271299717743591225567564655511353255197516515213963862383762258959957474789718564758843367325794589886852413314713698911855183778978722558742329429867239261464773646389484318446574375323674136638452173815176732385468675215264736786242866295648997365412637499692817747937982628518926381939279935993712418938567488289246779458432179335139731952167527521377546376518126276\n"
  }

  let(:part_1_incorrect) do
    <<~END
      def part_1(input)
        999
      end

      test = [
        "91122111112341212129",
        16
      ]

      Arb.puzzle(*test)
    END
  end

  let(:completely_empty) do
    <<~END
      Arb.puzzle
    END
  end

  let(:part_1_empty) do
    <<~END
      def part_1(input)
      end

      Arb.puzzle
    END
  end

  let(:part_1_view_solutions) do
    <<~END
      def part_1(input)
        :solutions
      end

      test = [
        "91122111112341212129",
        16
      ]

      Arb.puzzle(*test)
    END
  end

  let(:part_1_solved) do
    <<~END
      def part_1(input)
        captcha = input.chars.map(&:to_i)
        captcha << captcha.first # simulates a circular list

        captcha
          .chunk_while { _1 == _2 }
          .map { it.drop(1) }
          .flatten
          .sum
      end

      test = [
        "91122111112341212129",
        16, :todo
      ]

      Arb.puzzle(*test)
    END
  end

  let(:part_2_solved) do
    <<~END
      def part_1(input)
        captcha = input.chars.map(&:to_i)
        captcha << captcha.first # simulates a circular list

        captcha
          .chunk_while { _1 == _2 }
          .map { it.drop(1) }
          .flatten
          .sum
      end

      def part_2(input)
        captcha = input.chars.map(&:to_i)
        first_half, second_half = captcha.each_slice(captcha.size / 2).to_a

        first_half
          .zip(second_half)
          .filter { _1 == _2 }
          .flatten
          .sum
      end

      test = [
        "91122111112341212129",
        16, 8
      ]

      Arb.puzzle(*test)
    END
  end

  let(:part_2_solved_missing_test_output) do
    <<~END
      def part_1(input)
        captcha = input.chars.map(&:to_i)
        captcha << captcha.first # simulates a circular list

        captcha
          .chunk_while { _1 == _2 }
          .map { it.drop(1) }
          .flatten
          .sum
      end

      def part_2(input)
        captcha = input.chars.map(&:to_i)
        first_half, second_half = captcha.each_slice(captcha.size / 2).to_a

        first_half
          .zip(second_half)
          .filter { _1 == _2 }
          .flatten
          .sum
      end

      test = [
        "91122111112341212129",
        16
      ]

      Arb.puzzle(*test)
    END
  end

  let(:part_1_variant) do
    <<~END
      def part_1(input)
        captcha = input.chars.map(&:to_i)
        captcha << captcha.first # simulates a circular list

        captcha
          .chunk_while { _1 == _2 }
          .map { it.drop(1) }
          .flatten
          .sum
      end

      def part_1_golf(input)
        input.chars.map(&:to_i).tap { it << it.first }.each_cons(2).sum { _1 == _2 ? _1 : 0 }
      end

      def part_2(input)
        captcha = input.chars.map(&:to_i)
        first_half, second_half = captcha.each_slice(captcha.size / 2).to_a

        first_half
          .zip(second_half)
          .filter { _1 == _2 }
          .flatten
          .sum
      end

      test = [
        "91122111112341212129",
        16, 8
      ]

      Arb.puzzle(*test)
    END
  end
end
