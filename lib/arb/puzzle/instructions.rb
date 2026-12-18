module Arb
  module Puzzle
    class Instructions
      private attr_reader :year, :day

      def initialize(year:, day:)
        @year = year
        @day = day
      end

      def path = get(path: true, overwrite: false)
      def contents = get(path: false, overwrite: false)
      def overwrite = get(path: true, overwrite: true)

      private

      def get(path:, overwrite:)
        filename = "#{year}/#{day.to_s.rjust(2, "0")}.md"
        if File.exist?(filename) && !overwrite
          return path ? filename : File.read(filename)
        end

        url = "https://adventofcode.com/#{year}/day/#{day}"

        response = Aoc.new(cookie: ENV["AOC_COOKIE"]).instructions(year:, day:)
        instructions = response.match(/(?<=<main>).+(?=<\/main>)/m).to_s
        markdown_instructions = ReverseMarkdown.convert(instructions).strip
        markdown_instructions = markdown_instructions
          .sub(/\nTo play, please identify yourself via one of these services:.+/m, "")
          .sub(/\nTo begin, \[get your puzzle input\].+/m, "")
          .sub(/\n<form method="post".+/m, "")
          .sub(/\nAt this point, you should \[return to your Advent calendar\].+/m, "")
          .concat("\n#{url}\n")

        File.write(filename, markdown_instructions)
        path ? filename : markdown_instructions
      end
    end
  end
end
