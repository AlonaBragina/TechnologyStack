require_relative 'students'

DATA_FILE = File.expand_path("students.csv", __dir__)
REPORT_FILE = File.expand_path("report.txt", __dir__)

def read_input(message)
  print message
  input = gets

  raise EOFError if input.nil?

  input.strip
end

def read_record
  name = read_input("Ім'я студента: ")
  subject = read_input("Предмет: ")
  grade = read_input("Оцінка: ")

  Students.validate(name, subject, grade)
end

def read_index(records)
  if records.empty?
    raise Students::DataError, "Записи відсутні!"
  end

  puts Students.show_records(records)

  input = read_input("Номер запису: ")

  begin
    number = Integer(input, 10)
  rescue ArgumentError
    raise Students::DataError, "Введіть ціле число!"
  end

  unless number.between?(1, records.length)
    raise Students::DataError, "Некоректний номер запису!"
  end

  number - 1
end

begin
  records = Students.read_file(DATA_FILE)

rescue Students::ReadError => e
  warn "Помилка читання: #{e.message}"
  exit 3

rescue Students::DataError => e
  warn "Помилка даних: #{e.message}"
  exit 2
end

loop do
  puts "\n--- УСПІШНІСТЬ СТУДЕНТІВ ---"
  puts "1 - Переглянути всі оцінки"
  puts "2 - Середній бал кожного студента"
  puts "3 - Найкращі та найгірші результати"
  puts "4 - Середній бал за предметами"
  puts "5 - Пошук студента"
  puts "6 - Створити звіт"
  puts "7 - Додати оцінку"
  puts "8 - Редагувати оцінку"
  puts "9 - Видалити оцінку"
  puts "0 - Вихід"

  begin
    choice = read_input("Ваш вибір: ")

    case choice

    when "1"
      puts Students.show_records(records)

    when "2"
      result = Students.averages(records, :name)
      puts Students.show_averages(result)

    when "3"
      puts Students.best_and_worst(records)

    when "4"
      result = Students.averages(records, :subject)
      puts Students.show_averages(result)

    when "5"
      name = read_input("Введіть ім'я студента: ")
      found = Students.search(records, name)

      if found.empty?
        puts "Студента не знайдено!"
      else
        puts Students.show_records(found)
        puts "Середній бал: #{format('%.2f', Students.average(found))}"
      end

    when "6"
      Students.save_report(REPORT_FILE, records)
      puts "Звіт збережено у report.txt!"

    when "7"
      record = read_record

      new_records = records.dup
      new_records << record

      Students.save_file(DATA_FILE, new_records)
      records = new_records

      puts "Оцінку додано!"

    when "8"
      index = read_index(records)
      record = read_record

      new_records = records.dup
      new_records[index] = record

      Students.save_file(DATA_FILE, new_records)
      records = new_records

      puts "Запис відредаговано!"

    when "9"
      index = read_index(records)

      answer = read_input("Видалити запис? (y/n): ")

      if answer == "y"
        new_records = records.dup
        new_records.delete_at(index)

        Students.save_file(DATA_FILE, new_records)
        records = new_records

        puts "Запис видалено!"

      elsif answer == "n"
        puts "Видалення скасовано."

      else
        raise Students::DataError, "Введіть y або n!"
      end

    when "0"
      puts "До побачення!"
      break

    else
      raise Students::DataError, "Некоректний пункт меню!"
    end

  rescue Students::Error => e
    warn "Помилка: #{e.message}"

  rescue EOFError
    puts "\nРоботу завершено."
    break
  end
end