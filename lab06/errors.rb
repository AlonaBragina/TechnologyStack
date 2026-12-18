module Students
  class Error < StandardError
  end

  class ReadError < Error
  end

  class DataError < Error
  end
end