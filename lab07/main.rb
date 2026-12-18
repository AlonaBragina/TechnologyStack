orders = [
  { id: 1, customer: "Alona", amount: 1500,
    status: "paid", category: "clothing" },

  { id: 2, customer: "Dasha", amount: 800,
    status: "paid", category: "books" },

  { id: 3, customer: "Anna", amount: 2500,
    status: "pending", category: "electronics" },

  { id: 4, customer: "Rusya", amount: 500,
    status: "cancelled", category: "books" },

  { id: 5, customer: "Sofia", amount: 2000,
    status: "paid", category: "electronics" }
]

def filter_orders(orders)
  orders.select do |order|
    yield(order)
  end
end

discount_10 = lambda do |order|
  if order[:amount] > 1000
    order[:amount] * 0.90
  else
    order[:amount]
  end
end

discount_books = lambda do |order|
  if order[:category] == "books"
    order[:amount] * 0.95
  else
    order[:amount]
  end
end

discount_electronics = lambda do |order|
  if order[:category] == "electronics"
    order[:amount] * 0.85
  else
    order[:amount]
  end
end

def apply_discount(order, rule)
  new_order = order.dup
  new_order[:amount] = rule.call(order).round(2)

  new_order
end

def process_orders(orders, operation)
  orders.each do |order|
    operation.call(order)
  end
end

show_order = Proc.new do |order|
  puts "ID: #{order[:id]} | " +
       "Клієнт: #{order[:customer]} | " +
       "Сума: #{order[:amount]} грн | " +
       "Статус: #{order[:status]} | " +
       "Категорія: #{order[:category]}"
end

def show_statistics(orders)
  paid_orders = orders.select do |order|
    order[:status] == "paid"
  end

  amounts = paid_orders.map do |order|
    order[:amount]
  end

  total = amounts.reduce(0) do |sum, amount|
    sum + amount
  end

  average = 0

  if paid_orders.length > 0
    average = total.to_f / paid_orders.length
  end

  puts "Усього замовлень: #{orders.length}"
  puts "Оплачених замовлень: #{paid_orders.length}"
  puts "Загальна сума оплачених: #{total} грн"
  puts "Середня сума: #{average.round(2)} грн"
end

puts "\n--- УСІ ЗАМОВЛЕННЯ ---"
process_orders(orders, show_order)

puts "\n--- ОПЛАЧЕНІ ЗАМОВЛЕННЯ ---"

paid = filter_orders(orders) do |order|
  order[:status] == "paid"
end

process_orders(paid, show_order)

puts "\n--- ЗАМОВЛЕННЯ ПОНАД 1000 ГРН ---"

expensive = filter_orders(orders) do |order|
  order[:amount] > 1000
end

process_orders(expensive, show_order)

puts "\n--- ЗНИЖКА 10% ---"

discounted = orders.map do |order|
  apply_discount(order, discount_10)
end

process_orders(discounted, show_order)

puts "\n--- ЗНИЖКА 5% НА КНИГИ ---"

books = orders.map do |order|
  apply_discount(order, discount_books)
end

process_orders(books, show_order)

puts "\n--- ЗНИЖКА 15% НА ЕЛЕКТРОНІКУ ---"

electronics = orders.map do |order|
  apply_discount(order, discount_electronics)
end

process_orders(electronics, show_order)

puts "\n--- СТАТИСТИКА ---"
show_statistics(orders)

puts "\n--- ПОЧАТКОВІ ДАНІ ПІСЛЯ ЗНИЖОК ---"
process_orders(orders, show_order)
