require 'csv'
require 'tempfile'
require_relative 'errors'

module Students

  def self.validate(name, subject, grade)
    if name.strip.empty? || subject.strip.empty?
      raise DataError, "Ім'я та предмет не можуть бути порожніми!"
    end

    begin
      grade = Integer(grade, 10)
    rescue ArgumentError, TypeError
      raise DataError, "Оцінка повинна бути цілим числом!"
    end

    unless grade.between?(0, 100)
      raise DataError, "Оцінка повинна бути від 0 до 100!"
    end

    {
      name: name.strip,
      subject: subject.strip,
      grade: grade
    }
  end

  def self.read_file(path)
    table = CSV.read(path, headers: true)

    if table.headers.nil? || table.headers.empty?
      raise DataError, "CSV-файл порожній!"
    end

    unless table.headers == ["name", "subject", "grade"]
      raise DataError, "Неправильна структура CSV-файла!"
    end

    records = []

    table.each do |row|
      if row.fields.length != 3 || row.fields.include?(nil)
        raise DataError, "Некоректний запис у файлі!"
      end

      record = validate(
        row["name"],
        row["subject"],
        row["grade"]
      )

      records << record
    end

    records

  rescue Errno::ENOENT
    raise ReadError, "CSV-файл не знайдено!"

  rescue SystemCallError, IOError
    raise ReadError, "Не вдалося прочитати файл!"

  rescue CSV::MalformedCSVError, ArgumentError
    raise DataError, "Некоректний формат CSV!"
  end

  def self.save_file(path, records)
    data = CSV.generate do |csv|
      csv << ["name", "subject", "grade"]

      records.each do |record|
        csv << [
          record[:name],
          record[:subject],
          record[:grade]
        ]
      end
    end

    Tempfile.create(["students", ".csv"], File.dirname(path)) do |file|
      file.write(data)
      file.close
      File.rename(file.path, path)
    end

  rescue SystemCallError, IOError
    raise Error, "Не вдалося зберегти дані!"
  end

  def self.show_records(records)
    return "Записи відсутні." if records.empty?

    lines = []

    records.each_with_index do |record, i|
      lines << "#{i + 1}. #{record[:name]} | #{record[:subject]} | #{record[:grade]}"
    end

    lines.join("\n")
  end

  def self.average(records)
    return 0.0 if records.empty?

    total = 0

    records.each do |record|
      total += record[:grade]
    end

    total.to_f / records.length
  end

  def self.averages(records, key)
    groups = records.group_by do |record|
      record[key]
    end

    result = {}

    groups.each do |name, items|
      result[name] = average(items)
    end

    result
  end

  def self.show_averages(result)
    return "Записи відсутні." if result.empty?

    lines = []

    result.each do |name, grade|
      lines << "#{name}: #{format('%.2f', grade)}"
    end

    lines.join("\n")
  end

  def self.best_and_worst(records)
    result = averages(records, :name)

    return "Записи відсутні." if result.empty?

    maximum = result.values.max
    minimum = result.values.min

    best = result.select do |name, grade|
      grade == maximum
    end

    worst = result.select do |name, grade|
      grade == minimum
    end

    "Найвищий середній бал:\n#{show_averages(best)}\n" +
    "Найнижчий середній бал:\n#{show_averages(worst)}"
  end

  def self.search(records, name)
    records.select do |record|
      record[:name].downcase == name.downcase
    end
  end

  def self.create_report(records)
    lines = []

    lines << "ЗВІТ ПРО УСПІШНІСТЬ СТУДЕНТІВ"
    lines << ""
    lines << "Усі оцінки:"
    lines << show_records(records)
    lines << ""
    lines << "Середні бали студентів:"
    lines << show_averages(averages(records, :name))
    lines << ""
    lines << best_and_worst(records)
    lines << ""
    lines << "Середні бали за предметами:"
    lines << show_averages(averages(records, :subject))

    lines.join("\n")
  end

  def self.save_report(path, records)
    File.write(path, create_report(records))

  rescue SystemCallError, IOError
    raise Error, "Не вдалося зберегти звіт!"
  end
end