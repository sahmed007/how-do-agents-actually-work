require "json"

class Memory
  def initialize(path = "memory.json")
    @path = path
    @store = load
  end

  def save(key, value)
    @store[key] = value
    persist
  end

  def recall(key)
    @store[key]
  end

  def list_keys
    @store.keys
  end

  def clear(key = nil)
    if key
      @store.delete(key)
    else
      @store.clear
    end
    persist
  end

  def all
    @store.dup
  end

  private

  def load
    return {} unless File.exist?(@path)

    JSON.parse(File.read(@path))
  rescue JSON::ParserError
    {}
  end

  def persist
    File.write(@path, JSON.pretty_generate(@store))
  end
end
