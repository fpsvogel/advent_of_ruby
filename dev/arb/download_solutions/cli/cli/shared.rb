module Arb
  module DownloadSolutions
    module Cli
      private_class_method def self.output_initial_message(source:, year:, day:, force:, detail:)
        force_description = PASTEL.red("FORCE ") if force
        year_description = year.nil? ? "all years" : year.to_s
        day_description = day.nil? ? "" : "##{day.to_s.rjust(2, "0")}"
        time_description = PASTEL.blue("#{year_description}#{day_description}")

        puts "#{force_description}Downloading #{source} solutions from #{time_description} #{detail}..."
        puts
      end

      private_class_method def self.years_and_max_days(year: nil)
        if @years_and_max_days
          return (year ? @years_and_max_days.slice(year) : @years_and_max_days)
        end

        max_year =
          if Date.today.month == 12
            Date.today.year
          else
            Date.today.year - 1
          end

        @years_and_max_days = (2015..max_year).map { |current_year|
          max_day = (current_year.to_i >= 2025) ? 12 : 25 # only 12 days starting in 2025

          if current_year == Date.today.year
            [current_year, Date.today.day.clamp(0..max_day)]
          else
            [current_year, max_day]
          end
        }.to_h

        if year
          @years_and_max_days = @years_and_max_days.slice(year)
        end

        @years_and_max_days
      end

      private_class_method def self.validate_year_and_day(year:, day:)
        if year < years_and_max_days.keys.first
          raise InputError, "Year must be at least 2015, when Advent of Code started."
        end
        if year > years_and_max_days.keys.last
          raise InputError, "Advent of Code #{year} is still in the future."
        end
        if Date.new(year, 12, day) > Date.today
          raise InputError, "Day must be <= today."
        end
        if !day.between?(1, years_and_max_days[year])
          raise InputError, "For #{year}, day must be between 1 and #{years_and_max_days[year]}."
        end
      end
    end
  end
end
