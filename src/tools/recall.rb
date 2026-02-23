require "ruby_llm/tool"

module Tools
  class Recall < RubyLLM::Tool
    description "Retrieve information previously saved to memory. Call with a key to get a specific memory, or without a key to list all available memory keys."
    param :key, desc: "The key of the memory to recall. If omitted, lists all available keys.", required: false

    def initialize(memory)
      @memory = memory
    end

    def execute(key: nil)
      if key
        value = @memory.recall(key)
        value || "No memory found for '#{key}'"
      else
        keys = @memory.list_keys
        keys.empty? ? "No memories stored yet" : "Available memories: #{keys.join(', ')}"
      end
    end
  end
end
