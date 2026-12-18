require 'json'
require 'date'
require 'tempfile'

class ExpenseError < StandardError
end

class Expense
  CATEGORIES = ['food', 'transport', 'study',
                'entertainment', 'other']

  attr_reader :id, :date, :amount_in_kopecks,
              :category, :description

  def initialize(id, date, amount, category, description)
    @id = id
    @date = date
    @amount_in_kopecks = amount
    @category = category
    @description = description

    validate
    @description = @description.strip
  end

  def self.valid_date?(date)
    return false unless date.is_a?(String)
    return false unless date.match?(/\A\d{4}-\d{2}-\d{2}\z/)

    Date.iso8601(date)
    true

  rescue ArgumentError
    false
  end

  def validate
    unless @id.is_a?(Integer) && @id > 0
      raise ExpenseError, 'Некоректний ID!'
    end

    unless Expense.valid_date?(@date)
      raise ExpenseError, 'Некоректна дата!'
    end

    unless @amount_in_kopecks.is_a?(Integer) &&
           @amount_in_kopecks > 0
      raise ExpenseError, 'Сума повинна бути додатним цілим числом!'
    end

    unless CATEGORIES.include?(@category)
      raise ExpenseError, 'Некоректна категорія!'
    end

    unless @description.is_a?(String) &&
           @description.strip.length.between?(1, 200)
      raise ExpenseError, 'Опис повинен містити від 1 до 200 символів!'
    end
  end

  def to_hash
    {
      'id' => @id,
      'date' => @date,
      'amount_in_kopecks' => @amount_in_kopecks,
      'category' => @category,
      'description' => @description
    }
  end
end

class ExpenseTracker
  def initialize
    @filename = File.join(__dir__, 'expenses.json')
    @expenses = []

    if File.exist?(@filename)
      @expenses = read_file(@filename)
    end
  end

  def read_file(filename)
    data = JSON.parse(File.read(filename))

    unless data.is_a?(Array)
      raise ExpenseError, 'JSON повинен містити масив записів!'
    end

    expenses = []
    ids = []

    data.each do |item|
      unless item.is_a?(Hash)
        raise ExpenseError, 'Некоректна структура запису!'
      end

      expense = Expense.new(
        item['id'],
        item['date'],
        item['amount_in_kopecks'],
        item['category'],
        item['description']
      )

      if ids.include?(expense.id)
        raise ExpenseError, 'Знайдено повторюваний ID!'
      end

      ids << expense.id
      expenses << expense
    end

    expenses

  rescue JSON::ParserError
    raise ExpenseError, 'Файл порожній або містить некоректний JSON!'

  rescue SystemCallError => e
    raise ExpenseError, "Не вдалося прочитати файл: #{e.message}"
  end

  def save(new_expenses)
    data = new_expenses.map do |expense|
      expense.to_hash
    end

    Tempfile.create(['expenses', '.json'], __dir__) do |file|
      file.write(JSON.pretty_generate(data))
      file.flush
      file.close

      File.rename(file.path, @filename)
    end

    @expenses = new_expenses

  rescue SystemCallError, IOError, JSON::GeneratorError => e
    raise ExpenseError, "Не вдалося зберегти дані: #{e.message}"
  end

  def read_input(message)
    print message
    input = gets

    raise EOFError if input.nil?

    input.strip
  end

  def read_positive_number(message)
    input = read_input(message)

    unless input.match?(/\A\d+\z/) && input.to_i > 0
      raise ExpenseError, 'Введіть додатне ціле число!'
    end

    input.to_i
  end

  def read_date(message)
    date = read_input(message)

    unless Expense.valid_date?(date)
      raise ExpenseError, 'Введіть реальну дату у форматі YYYY-MM-DD!'
    end

    date
  end

  def read_period
    start_date = read_date('Початкова дата: ')
    end_date = read_date('Кінцева дата: ')

    if start_date > end_date
      raise ExpenseError, 'Початкова дата пізніша за кінцеву!'
    end

    return start_date, end_date
  end

  def money(amount)
    hryvnias = amount / 100
    kopecks = amount % 100

    "#{hryvnias}.#{kopecks.to_s.rjust(2, '0')} грн"
  end

  def next_id
    max_id = 0

    @expenses.each do |expense|
      if expense.id > max_id
        max_id = expense.id
      end
    end

    max_id + 1
  end

  def add_expense
    date = read_date('Дата (YYYY-MM-DD): ')

    amount = read_positive_number('Сума в копійках: ')

    puts "Категорії: #{Expense::CATEGORIES.join(', ')}"
    category = read_input('Категорія: ')

    description = read_input('Опис: ')

    expense = Expense.new(
      next_id,
      date,
      amount,
      category,
      description
    )

    new_expenses = @expenses.dup
    new_expenses << expense

    save(new_expenses)

    puts 'Витрату успішно додано!'
  end

  def show_expenses(expenses = @expenses)
    if expenses.empty?
      puts 'Витрати відсутні.'
      puts 'Загальна сума: 0.00 грн'
      return
    end

    sorted = expenses.sort_by do |expense|
      [expense.date, expense.id]
    end

    puts '-' * 85
    puts format('%-5s %-12s %-15s %-15s %s',
                'ID', 'Дата', 'Сума', 'Категорія', 'Опис')
    puts '-' * 85

    total = 0

    sorted.each do |expense|
      puts format(
        '%-5s %-12s %-15s %-15s %s',
        expense.id,
        expense.date,
        money(expense.amount_in_kopecks),
        expense.category,
        expense.description
      )

      total += expense.amount_in_kopecks
    end

    puts '-' * 15
    puts "Загальна сума: #{money(total)}"
  end

  def filter_expenses
    puts '1 - За категорією'
    puts '2 - За періодом'
    puts '3 - За категорією та періодом'
    puts '0 - Назад'

    choice = read_input('Ваш вибір: ')

    filtered = @expenses

    case choice
    when '1', '3'
      puts Expense::CATEGORIES.join(', ')
      category = read_input('Категорія: ')

      unless Expense::CATEGORIES.include?(category)
        raise ExpenseError, 'Некоректна категорія!'
      end

      filtered = filtered.select do |expense|
        expense.category == category
      end

    when '2'

    when '0'
      return

    else
      raise ExpenseError, 'Некоректний пункт меню!'
    end

    if choice == '2' || choice == '3'
      start_date, end_date = read_period

      filtered = filtered.select do |expense|
        expense.date >= start_date &&
          expense.date <= end_date
      end
    end

    show_expenses(filtered)
  end

  def delete_expense
    id = read_positive_number('Введіть ID витрати: ')

    expense = @expenses.find do |item|
      item.id == id
    end

    if expense.nil?
      raise ExpenseError, 'Витрату не знайдено!'
    end

    show_expenses([expense])

    answer = read_input('Видалити витрату? (y/n): ')

    if answer == 'y'
      new_expenses = @expenses.reject do |item|
        item.id == id
      end

      save(new_expenses)

      puts 'Витрату видалено!'

    elsif answer == 'n'
      puts 'Видалення скасовано.'

    else
      raise ExpenseError, 'Введіть y або n!'
    end
  end

  def show_statistics
    total = 0

    @expenses.each do |expense|
      total += expense.amount_in_kopecks
    end

    puts "\nЗагальна сума: #{money(total)}"

    puts "\nСуми за категоріями:"

    categories = {}

    Expense::CATEGORIES.each do |category|
      categories[category] = 0
    end

    @expenses.each do |expense|
      categories[expense.category] += expense.amount_in_kopecks
    end

    categories.each do |category, amount|
      puts "#{category}: #{money(amount)}"
    end

    if @expenses.empty?
      puts "\nНайбільша витрата відсутня."
      return
    end

    maximum = @expenses.max_by do |expense|
      expense.amount_in_kopecks
    end

    largest = @expenses.select do |expense|
      expense.amount_in_kopecks == maximum.amount_in_kopecks
    end

    puts "\nНайбільші витрати:"
    show_expenses(largest)
  end

  def period_statistics
    start_date, end_date = read_period

    filtered = @expenses.select do |expense|
      expense.date >= start_date &&
        expense.date <= end_date
    end

    show_expenses(filtered)
  end

  def import_expenses
    filename = read_input('Шлях до JSON-файла: ')

    imported = read_file(filename)

    if imported.empty?
      puts 'Файл не містить витрат.'
      return
    end

    ids = @expenses.map do |expense|
      expense.id
    end

    imported.each do |expense|
      if ids.include?(expense.id)
        raise ExpenseError, "Конфлікт ID: #{expense.id}. Імпорт скасовано!"
      end
    end

    new_expenses = @expenses + imported

    save(new_expenses)

    puts "Імпортовано записів: #{imported.length}"
  end

  def run
    loop do
      puts "\n--- EXPENSE TRACKER ---"
      puts '1 - Додати витрату'
      puts '2 - Переглянути всі витрати'
      puts '3 - Фільтрація витрат'
      puts '4 - Видалити витрату'
      puts '5 - Загальна статистика'
      puts '6 - Статистика за періодом'
      puts '7 - Імпорт із JSON'
      puts '0 - Вихід'

      begin
        choice = read_input('Ваш вибір: ')

        case choice
        when '1'
          add_expense
        when '2'
          show_expenses
        when '3'
          filter_expenses
        when '4'
          delete_expense
        when '5'
          show_statistics
        when '6'
          period_statistics
        when '7'
          import_expenses
        when '0'
          puts 'До побачення!'
          break
        else
          raise ExpenseError, 'Некоректний пункт меню!'
        end

      rescue ExpenseError => e
        puts "Помилка: #{e.message}"

      rescue EOFError
        puts "\nРоботу завершено."
        break
      end
    end
  end
end

begin
  tracker = ExpenseTracker.new
  tracker.run

rescue ExpenseError => e
  puts "Помилка запуску: #{e.message}"
  puts 'Роботу завершено. Наявний файл не перезаписано.'
end
