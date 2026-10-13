def word_stats(text)
  words = text.split

  word_count = words.length
  longest_word = words.max_by { |word| word.length }
  unique_words = words.map(&:downcase).uniq.length

  puts "Кількість слів: #{word_count}"
  puts "Найдовше слово: #{longest_word}"
  puts "Кількість унікальних слів: #{unique_words}"
end

print "Введіть текст: "
text = gets.chomp

word_stats(text)