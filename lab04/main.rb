require_relative 'game'

wins = 0
losses = 0

loop do
  puts "\nМОРСЬКИЙ БІЙ"
  puts '1 - Нова гра'
  puts '2 - Правила'
  puts '3 - Статистика'
  puts '0 - Вихід'

  print 'Ваш вибір: '
  input = gets

  break if input.nil?

  case input.strip
  when '1'
    result = Game.new.play

    wins += 1 if result == 'win'
    losses += 1 if result == 'loss'

  when '2'
    puts 'Вводьте рядок і стовпець від 1 до 10 через пробіл.'
    puts 'S - корабель, X - влучання, o - промах, . - невідома або порожня клітинка.'
    puts 'Гравець і комп’ютер ходять по черзі.'
    puts 'Перемагає той, хто першим знищить усі кораблі суперника.'

  when '3'
    puts "Перемоги: #{wins}"
    puts "Поразки: #{losses}"

  when '0'
    puts 'До побачення!'
    break

  else
    puts 'Некоректний вибір!'
  end
end