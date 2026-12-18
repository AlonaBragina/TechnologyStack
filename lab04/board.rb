require_relative 'ship'
require_relative 'errors'

class Board
  def initialize
    place_ships
  end

  def can_place?(cells)
    cells.each do |row, col|
      return false unless row.between?(0, 9) && col.between?(0, 9)

      (row - 1..row + 1).each do |r|
        (col - 1..col + 1).each do |c|
          if r.between?(0, 9) && c.between?(0, 9)
            return false if @grid[r][c] == 'S'
          end
        end
      end
    end

    true
  end

  def place_ships
    loop do
      @grid = Array.new(10) { Array.new(10, '.') }
      @ships = []

      [4, 3, 3, 2, 2, 2, 1, 1, 1, 1].each do |size|
        options = []

        10.times do |row|
          10.times do |col|
            horizontal = []
            vertical = []

            size.times do |i|
              horizontal << [row, col + i]
              vertical << [row + i, col]
            end

            options << horizontal if can_place?(horizontal)
            options << vertical if can_place?(vertical)
          end
        end

        break if options.empty?

        cells = options.sample
        @ships << Ship.new(cells)

        cells.each do |r, c|
          @grid[r][c] = 'S'
        end
      end

      break if @ships.size == 10
    end
  end

  def show(hidden = false)
    puts '   1 2 3 4 5 6 7 8 9 10'

    @grid.each_with_index do |row, i|
      print "#{(i + 1).to_s.rjust(2)} "

      row.each do |cell|
        if hidden && cell == 'S'
          print '. '
        else
          print "#{cell} "
        end
      end

      puts
    end
  end

  def shoot(row, col)
    unless row.between?(0, 9) && col.between?(0, 9)
      raise Battle::GameError, 'Координати поза полем!'
    end

    cell = @grid[row][col]

    if cell == 'X' || cell == 'o'
      raise Battle::GameError, 'Ви вже стріляли в цю клітинку!'
    end

    if cell == 'S'
      @grid[row][col] = 'X'

      ship = @ships.find { |s| s.cells.include?([row, col]) }

      ship.hit(row, col)

      return 'Корабель знищено!' if ship.destroyed?
      return 'Влучання!'
    end

    @grid[row][col] = 'o'

    'Промах!'
  end

  def lost?
    @ships.all? { |ship| ship.destroyed? }
  end
end