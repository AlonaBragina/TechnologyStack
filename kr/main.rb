require_relative "inventory"

begin
  products = Inventory.load("data/products1.json")

  total = Inventory.total(products)

  hryvnias = total / 100
  kopecks = total % 100

  puts format("%d.%02d грн", hryvnias, kopecks)

rescue Inventory::ReadError => e
  $stderr.puts "Помилка читання: #{e.message}"
  exit 3

rescue Inventory::DataError => e
  $stderr.puts "Помилка даних: #{e.message}"
  exit 2
end