class EventBus
  def initialize
    @subscribers = Hash.new { |hash, key| hash[key] = {} }
    @filters = Hash.new { |hash, key| hash[key] = [] }
    @middlewares = []
    @next_id = 0
    @error_handler = nil
    @history = []
  end

  def subscribe(event, &block)
    @next_id += 1
    @subscribers[event][@next_id] = block
    @next_id
  end

  def unsubscribe(event, id)
    @subscribers[event].delete(id)
  end

  def use(middleware)
    @middlewares << middleware
  end

  def add_filter(event, predicate)
    @filters[event] << predicate
  end

  def on_error(&block)
    @error_handler = block
  end

  def publish(event, payload)
    @history << :published

    unless @filters[event].all? { |filter| filter.call(payload) }
      @history << :rejected
      return
    end

    processed = false

    handler = lambda do |data|
      processed = true

      @subscribers[event].each do |id, subscriber|
        begin
          subscriber.call(data)
          @history << :success
        rescue StandardError => error
          @history << :error
          @error_handler.call(event, error, id) if @error_handler
        end
      end
    end

    chain = @middlewares.reverse.reduce(handler) do |next_handler, middleware|
      lambda do |data|
        middleware.call(data, next_handler)
      end
    end

    chain.call(payload)

    @history << :rejected unless processed
  end

  def stats
    {
      published: @history.count(:published),
      successful: @history.count(:success),
      errors: @history.count(:error),
      rejected: @history.count(:rejected)
    }
  end
end

def create_rate_limiter(limit)
  count = 0

  lambda do |_payload|
    if count < limit
      count += 1
      true
    else
      false
    end
  end
end

bus = EventBus.new

bus.on_error do |event, error, id|
  puts "Помилка: #{event}, підписник #{id}: #{error.message}"
end

bus.use(proc do |payload, next_handler|
  puts "Middleware 1: отримано повідомлення"
  next_handler.call(payload.strip)
end)

bus.use(lambda do |payload, next_handler|
  puts "Middleware 2: перевірка повідомлення"

  if payload != "STOP"
    next_handler.call(payload.upcase)
  end
end)

bus.add_filter(:message, ->(payload) { !payload.strip.empty? })

bus.add_filter(:message, create_rate_limiter(3))

id1 = bus.subscribe(:message) do |payload|
  puts "Підписник 1: #{payload}"
end

id2 = bus.subscribe(:message) do |_payload|
  raise "Помилка обробки повідомлення"
end

bus.subscribe(:message) do |payload|
  puts "Підписник 3: #{payload}"
end

puts "\n--- Публікація 1 ---"
bus.publish(:message, "  Привіт  ")

puts "\n--- Публікація 2 ---"
bus.publish(:message, "")

puts "\n--- Публікація 3 ---"
bus.publish(:message, "STOP")

puts "\n--- Видалення підписника 2 ---"
bus.unsubscribe(:message, id2)

puts "\n--- Публікація 4 ---"
bus.publish(:message, "Повідомлення")

puts "\n--- Публікація 5 ---"
bus.publish(:message, "Тест")

puts "\n--- Статистика ---"
bus.stats.each do |key, value|
  puts "#{key}: #{value}"
end
