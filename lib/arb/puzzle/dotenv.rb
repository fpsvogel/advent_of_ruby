module Arb
  module Dotenv
    ENV_KEYS = ["EDITOR_COMMAND", "AOC_COOKIE"]
    DEFAULT_EDITOR_COMMAND = "code"

    # Creates or completes a .env and loads it into ENV
    def self.load
      existing_dotenv = parse_dotenv
      existing_dotenv.slice(*ENV_KEYS).each do |k, v|
        ENV[k] = v
      end
      return if ENV_KEYS.all? { existing_dotenv.has_key?(it) }

      puts "Welcome to Advent of Code in Ruby! 🎄\n"
      puts "Let's start with some configuration.\n"

      unless existing_dotenv.has_key?("EDITOR_COMMAND")
        puts "What's the shell command to start your editor? (default: #{DEFAULT_EDITOR_COMMAND})"
        print PASTEL.green("> ")
        editor_command = $stdin.gets.strip
        editor_command = DEFAULT_EDITOR_COMMAND if editor_command.empty?
        ENV["EDITOR_COMMAND"] = editor_command
      end

      puts("\n")

      unless existing_dotenv.has_key?("AOC_COOKIE")
        ENV["AOC_COOKIE"] = input_aoc_cookie
      end

      write_dotenv
    end

    def self.write_dotenv
      dotenv_contents =
        ENV.slice(*ENV_KEYS).map { |k, v|
          "#{k}=#{v}"
        }.join("\n") + "\n"

      File.write(".env", dotenv_contents)
    end

    def self.refresh_aoc_cookie!
      print "Uh oh, your Advent of Code session cookie has expired or was " \
        "incorrectly entered. "
      ENV["AOC_COOKIE"] = input_aoc_cookie
      write_dotenv
    end

    private_class_method def self.input_aoc_cookie
      aoc_cookie = nil

      loop do
        puts "What's your Advent of Code session cookie?"
        puts PASTEL.dark.white("To find it, log in to [Advent of Code](https://adventofcode.com/) and then:")
        puts PASTEL.dark.white("  Firefox: Developer Tools ⇨ Storage tab ⇨ Cookies")
        puts PASTEL.dark.white("  Chrome: Developer Tools ⇨ Application tab ⇨ Cookies")
        print PASTEL.green("> ")

        aoc_cookie = $stdin.gets.strip

        puts("\n")

        break unless aoc_cookie.strip.empty?
      end

      aoc_cookie
    end

    private_class_method def self.parse_dotenv
      return {} unless File.exist?(".env")

      File.read(".env")
        .lines
        .map { it.chomp.split("=") }
        .to_h
    end
  end
end
