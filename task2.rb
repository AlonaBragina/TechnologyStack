def play_game
  number = rand(1..100)
  attempts = 0

  puts "Я загадав число від 1 до 100."

  loop do
    print "Введіть ваше число: "
    guess = gets.to_i

    attempts = attempts + 1

    if guess < number
      puts "Більше!"
    elsif guess > number
      puts "Менше!"
    else
      puts "Вгадано!"
      puts "Кількість спроб: #{attempts}"
      break
    end
  end
end

play_game