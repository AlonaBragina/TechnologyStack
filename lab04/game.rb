require_relative 'board'
require_relative 'errors'

class Game
  def initialize
    @player = Board.new
    @computer = Board.new
    @positions = []

    10.times do |row|
      10.times do |col|
        @positions << [row, col]
      end
    end

    @positions.shuffle!
  end

  def play
    loop do
      puts "\nВаше поле:"
      @player.show

      puts "\nПоле комп'ютера:"
      @computer.show(true)

      begin
        print 'Введіть рядок і стовпець (1-10) або 0 для виходу: '

        input = gets

        return 'exit' if input.nil?

        input = input.strip

        return 'exit' if input == '0'

        parts = input.split
        allowed = (1..10).map(&:to_s)

        unless parts.size == 2 && parts.all? { |p| allowed.include?(p) }
          raise Battle::GameError, 'Введіть два числа від 1 до 10!'
        end

        row, col = parts.map(&:to_i)

        puts @computer.shoot(row - 1, col - 1)

      rescue Battle::GameError => e
        puts "Помилка: #{e.message}"
        next
      end

      if @computer.lost?
        puts 'Ви перемогли!'
        return 'win'
      end

      row, col = @positions.pop

      puts "Комп'ютер стріляє: #{row + 1} #{col + 1}"
      puts @player.shoot(row, col)

      if @player.lost?
        @player.show
        puts 'Ви програли!'
        return 'loss'
      end
    end
  end
end