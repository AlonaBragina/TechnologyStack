
def cut_cake(cake)
  rows = cake.split
  height = rows.length
  width = rows[0].length

  raisins = 0

  rows.each do |row|
    raisins += row.count("o")
  end

  area = height * width
  piece_area = area / raisins

  pieces = []

  (1..width).each do |w|
    if piece_area % w == 0
      h = piece_area / w

      if h <= height
        pieces << [h, w]
      end
    end
  end

  pieces.sort_by! { |piece| -piece[1] }

  used = Array.new(height) { Array.new(width, false) }
  result = []

  solve = lambda do
    y = -1
    x = -1

    (0...height).each do |i|
      (0...width).each do |j|
        if !used[i][j]
          y = i
          x = j
          break
        end
      end

      break if y != -1
    end

    return true if y == -1

    pieces.each do |piece|
      ph = piece[0]
      pw = piece[1]

      next if y + ph > height
      next if x + pw > width

      count = 0
      free = true

      (y...(y + ph)).each do |i|
        (x...(x + pw)).each do |j|
          free = false if used[i][j]
          count += 1 if rows[i][j] == "o"
        end
      end

      next if !free || count != 1

      (y...(y + ph)).each do |i|
        (x...(x + pw)).each do |j|
          used[i][j] = true
        end
      end

      piece_rows = []

      (y...(y + ph)).each do |i|
        piece_rows << rows[i][x, pw]
      end

      result << piece_rows

      return true if solve.call

      result.pop

      (y...(y + ph)).each do |i|
        (x...(x + pw)).each do |j|
          used[i][j] = false
        end
      end
    end

    false
  end

  return [] if area % raisins != 0
  return [] unless solve.call

  result
end

cake = ".o......
......o.
....o...
..o....."

answer = cut_cake(cake)

answer.each_with_index do |piece, i|
  puts "Шматочок #{i + 1}:"

  piece.each do |row|
    puts row
  end

  puts
end