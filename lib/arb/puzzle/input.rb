module Arb
  module Puzzle
    class Input
      private attr_reader :year, :day

      def initialize(year:, day:)
        @year = year
        @day = day
      end

      def path = get(path: true)
      def contents = get(path: false)

      private

      def get(path:)
        filename = "#{year}/#{day.to_s.rjust(2, "0")}.txt"
        if File.exist?(filename)
          return path ? filename : File.read(filename)
        end

        input = Aoc.new(cookie: ENV["AOC_COOKIE"]).input(year:, day:).chomp
        File.write(filename, input)
        path ? filename : input
      end
    end
  end
end
