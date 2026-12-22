module Arb
  module Puzzle
    class Aoc
      private attr_reader :headers

      def initialize(cookie:)
        @headers = {
          Cookie: "session=#{cookie}",
          "User-Agent": "github.com/fpsvogel/advent_of_ruby by fps.vogel@gmail.com"
        }
      end

      def input(year:, day:)
        logged_in do
          Net::HTTP.get(URI("https://adventofcode.com/#{year}/day/#{day}/input"), headers)
        end
      end

      def instructions(year:, day:)
        logged_in do
          Net::HTTP.get(URI("https://adventofcode.com/#{year}/day/#{day}"), headers)
        end
      end

      def submit(year:, day:, part:, answer:)
        logged_in do
          uri = URI("https://adventofcode.com/#{year}/day/#{day}/answer")
          request = Net::HTTP::Post.new(uri, headers)
          request.set_form_data(level: part, answer:)
          Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }.body
        end
      end

      private

      LOGGED_OUT_RESPONSE = "Please log in"

      def logged_in(&block)
        while (response = block.call).include?(LOGGED_OUT_RESPONSE)
          Dotenv.refresh_aoc_cookie!
          initialize(cookie: ENV["AOC_COOKIE"])
        end

        response
      rescue Socket::ResolutionError
        puts PASTEL.red.bold("Connection error. Try again.")
        exit
      end
    end
  end
end
