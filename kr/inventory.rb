require "json"

module Inventory
  class Error < StandardError
  end

  class ReadError < Error
  end

  class DataError < Error
  end

  def self.load(path)
    begin
      content = File.read(path)
    rescue Errno::ENOENT => e
      raise ReadError, "Не вдалося прочитати файл: #{e.message}"
    end

    begin
      products = JSON.parse(content)
    rescue JSON::ParserError => e
      raise DataError, "Помилка формату JSON: #{e.message}"
    end

    unless products.is_a?(Array)
      raise DataError, "Корінь JSON повинен бути масивом"
    end

    products.each_with_index do |product, index|
      number = index + 1

      unless product.is_a?(Hash)
        raise DataError, "Запис №#{number}: очікується об'єкт"
      end

      unless product["name"].is_a?(String) &&
             !product["name"].strip.empty?
        raise DataError, "Запис №#{number}: назва має бути непорожнім рядком"
      end

      unless product["price_in_kopecks"].is_a?(Integer) &&
             product["price_in_kopecks"] >= 0
        raise DataError, "Запис №#{number}: ціна має бути невід'ємним цілим числом"
      end

      unless product["quantity"].is_a?(Integer) &&
             product["quantity"] >= 0
        raise DataError, "Запис №#{number}: кількість має бути невід'ємним цілим числом"
      end
    end

    products
  end

  def self.total(products)
    products.sum do |product|
      product["price_in_kopecks"] * product["quantity"]
    end
  end
end