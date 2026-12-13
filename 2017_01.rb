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
