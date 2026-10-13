def play_game
  user_wins = 0
  computer_wins = 0
  draws = 0
  rounds = 0

  loop do
    puts "Оберіть:"
    puts "1 - камінь"
    puts "2 - ножиці"
    puts "3 - папір"

    user = gets.to_i

    computer = rand(1..3)

    puts "Комп'ютер вибрав: #{computer}"

    if user == computer
      puts "Нічия!"
      draws = draws + 1
    elsif user == 1 && computer == 2
      puts "Ви перемогли!"
      user_wins = user_wins + 1
    elsif user == 2 && computer == 3
      puts "Ви перемогли!"
      user_wins = user_wins + 1
    elsif user == 3 && computer == 1
      puts "Ви перемогли!"
      user_wins = user_wins + 1
    else
      puts "Комп'ютер переміг!"
      computer_wins = computer_wins + 1
    end

    rounds = rounds + 1

    puts "Перемоги користувача: #{user_wins}"
    puts "Перемоги комп'ютера: #{computer_wins}"
    puts "Нічиї: #{draws}"
    puts "Всього раундів: #{rounds}"
    puts
  end
end

play_game