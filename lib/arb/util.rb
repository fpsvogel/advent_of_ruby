module Arb
  InputError = Class.new(StandardError)

  PASTEL =
    if ENV["NO_COLOR"]
      Object.new.tap do |no_op_pastel|
        Pastel::ANSI::ATTRIBUTES.keys.each do |pastel_method_name|
          no_op_pastel.define_singleton_method(pastel_method_name) do |*args|
            args.any? ? args.first : self
          end
        end
      end
    else
      Pastel.new
    end

  def self.open_in_editor(path)
    `#{ENV["EDITOR_COMMAND"]} #{path}`
  end

  def self.test?
    caller.none? { |line| line.include?("runner.rb") }
  end
end
