initial_board = [
  [1, 2, 3, 4],
  [3, 4, 1, 2],
  [2, 1, 4, 3],
  [4, 3, 2, 1]
]

positions = (0..15).to_a.shuffle

positions.first(8).each do |pos|
  row = pos / 4
  col = pos % 4
  initial_board[row][col] = 0
end

board = []

initial_board.each do |row|
  board << row.dup
end

def show_board(board)
  puts
  puts "    1 2   3 4"
  puts "  +-----+-----+"

  board.each_with_index do |row, i|
    print "#{i + 1} | "

    row.each_with_index do |number, j|
      if number == 0
        print ". "
      else
        print "#{number} "
      end

      if j == 1
        print "| "
      end
    end

    puts "|"

    if i == 1
      puts "  +-----+-----+"
    end
  end

  puts "  +-----+-----+"
  puts
end

def valid_move?(board, row, col, number)

  4.times do |i|
    if i != col && board[row][i] == number
      return false
    end
  end

  4.times do |i|
    if i != row && board[i][col] == number
      return false
    end
  end

  start_row = (row / 2) * 2
  start_col = (col / 2) * 2

  2.times do |i|
    2.times do |j|
      r = start_row + i
      c = start_col + j

      next if r == row && c == col

      if board[r][c] == number
        return false
      end
    end
  end

  return true
end

def game_won?(board)
  board.each do |row|
    row.each do |number|
      if number == 0
        return false
      end
    end
  end

  return true
end

def read_number(message, min, max)
  loop do
    print message
    input = gets

    if input.nil?
      return nil
    end

    input = input.chomp

    if (min..max).map(&:to_s).include?(input)
      return input.to_i
    end

    puts "Помилка! Введіть число від #{min} до #{max}."
  end
end

puts
puts "       ГРА СУДОКУ 4x4"
puts
puts "Введіть 0 замість номера рядка, щоб вийти."

loop do
  show_board(board)

  row = read_number("Номер рядка (1-4, 0 - вихід): ", 0, 4)

  if row.nil? || row == 0
    puts "Гру завершено."
    break
  end

  col = read_number("Номер стовпця (1-4): ", 1, 4)

  if col.nil?
    puts "Гру завершено."
    break
  end

  number = read_number("Число (1-4): ", 1, 4)

  if number.nil?
    puts "Гру завершено."
    break
  end

  row = row - 1
  col = col - 1

  if initial_board[row][col] != 0
    puts "Помилка! Початкове число змінювати не можна."

  elsif valid_move?(board, row, col, number)
    board[row][col] = number
    puts "Хід виконано!"

  else
    puts "Помилка! Таке число вже є в рядку, стовпці або блоці 2x2."
  end

  if game_won?(board)
    show_board(board)
    puts "Вітаємо! Ви перемогли!"
    break
  end
end