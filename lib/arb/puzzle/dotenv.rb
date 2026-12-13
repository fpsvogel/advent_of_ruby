module Arb
  module Dotenv
    ENV_KEYS = ["EDITOR_COMMAND", "AOC_COOKIE"]
    DEFAULT_EDITOR_COMMAND = "code"

    def self.load
      create_if_nonexistent!
      ::Dotenv.load
      ::Dotenv.require_keys(*ENV_KEYS)
    end

    def self.generate_dotenv(new_dotenv)
      new_dotenv.slice(*ENV_KEYS).map { |k, v|
        "#{k}=#{v}"
      }.join("\n") + "\n"
    end

    def self.refresh_aoc_cookie!
      print "Uh oh, your Advent of Code session cookie has expired or was " \
        "incorrectly entered. "
      ENV["AOC_COOKIE"] = input_aoc_cookie
      new_dotenv = ::Dotenv.parse(".env").dup
      new_dotenv["AOC_COOKIE"] = ENV["AOC_COOKIE"]
      File.write(".env", generate_dotenv(new_dotenv))
    end

    private_class_method def self.create_if_nonexistent!
      existing_dotenv = ::Dotenv.parse(".env")
      return if ENV_KEYS.all? { existing_dotenv.has_key?(it) }

      new_dotenv = existing_dotenv.dup

      puts "🎄 Welcome to Advent of Code in Ruby! 🎄"
      puts
      puts "Let's start with some configuration."
      puts

      unless existing_dotenv.has_key?("EDITOR_COMMAND")
        puts "What's the shell command to start your editor? (default: #{DEFAULT_EDITOR_COMMAND})"
        print PASTEL.green("> ")
        editor_command = $stdin.gets.strip
        editor_command = DEFAULT_EDITOR_COMMAND if editor_command.empty?
        new_dotenv["EDITOR_COMMAND"] = editor_command
      end

      puts
      puts

      unless existing_dotenv.has_key?("AOC_COOKIE")
        new_dotenv["AOC_COOKIE"] = input_aoc_cookie
      end

      File.write(".env", generate_dotenv(new_dotenv))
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

        puts
        puts

        break unless aoc_cookie.strip.empty?
      end

      aoc_cookie
    end
  end
end
