require 'set'

class Ship
  attr_reader :cells

  def initialize(cells)
    @cells = cells
    @hits = Set.new
  end

  def hit(row, col)
    @hits.add([row, col])
  end

  def destroyed?
    @hits.size == @cells.size
  end
end