require "benchmark"
require "date"
require "dotenv" # TODO hand-roll
require "faraday" # TODO hand-roll
require "pastel"
require "reverse_markdown"
require "yaml"

Dir[File.join(__dir__, "**", "*.rb")].each do |file|
  require file
end
