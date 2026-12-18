name_rule = lambda do |value|
  if !value.is_a?(String) || !value.length.between?(3, 30)
    "Ім'я повинно містити від 3 до 30 символів"
  end
end

age_rule = lambda do |value|
  if !value.is_a?(Integer) || !value.between?(18, 100)
    "Вік повинен бути від 18 до 100"
  end
end

email_rule = lambda do |value|
  if !value.is_a?(String) || !value.match?(/\A[^@\s]+@[^@\s]+\.[^@\s]+\z/)
    "Некоректний email"
  end
end

def create_min_length_validator(length)
  lambda do |value|
    if !value.is_a?(String) || value.length < length
      "Мінімальна довжина: #{length} символів"
    end
  end
end

password_length = create_min_length_validator(8)

password_digit = lambda do |value|
  if !value.is_a?(String) || !value.match?(/[0-9]/)
    "Пароль повинен містити хоча б одну цифру"
  end
end

password_uppercase = lambda do |value|
  if !value.is_a?(String) || !value.match?(/[A-ZА-ЯІЇЄҐ]/)
    "Пароль повинен містити хоча б одну велику літеру"
  end
end

def validate(value, rules)
  errors = []

  rules.each do |rule|
    error = rule.call(value)

    if error != nil
      errors << error
    end
  end

  errors
end

def validate_user(user, validators)
  errors = {}

  validators.each do |field, rules|
    errors[field] = validate(user[field], rules)
  end

  errors
end

parent_email_rule = Proc.new do |user, errors|
  if user[:age].is_a?(Integer) && user[:age] < 21
    if user[:parent_email].nil? || user[:parent_email] == ""
      errors[:parent_email] = ["Необхідно вказати email батьків"]
    end
  end
end

def process_users(users)
  users.each do |user|
    yield(user)
  end
end

validators = {
  name: [name_rule],
  age: [age_rule],
  email: [email_rule],
  password: [
    password_length,
    password_digit,
    password_uppercase
  ]
}

users = [
  {
    name: "Alona",
    age: 22,
    email: "alona@example.com",
    password: "Ejdus12345"
  },
  {
    name: "Max",
    age: 17,
    email: "maxmail",
    password: "abc"
  },
  {
    name: "Dasha",
    age: 19,
    email: "dasha@example.com",
    password: "jsdhc9Dwwnj7",
    parent_email: "parent@example.com"
  },
  {
    name: "Sofia",
    age: 20,
    email: "sofia@example.com",
    password: "Hjan8sh2hd7"
  }
]

process_users(users) do |user|
  puts "\nКористувач: #{user[:name]}"

  errors = validate_user(user, validators)

  parent_email_rule.call(user, errors)

  if errors.values.all? { |messages| messages.empty? }
    puts "Усі дані коректні!"
  else
    errors.each do |field, messages|
      messages.each do |message|
        puts "#{field}: #{message}"
      end
    end
  end
end
