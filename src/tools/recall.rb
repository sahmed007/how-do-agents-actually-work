require "ruby_llm/tool"

module Tools
  class Recall < RubyLLM::Tool
    description "Retrieve information previously saved to memory. Use key 'list' to see all available memory keys, or pass a specific key to get that memory."
    param :key, desc: "The key of the memory to recall. Use 'list' to see all available keys."

    def initialize(memory)
      @memory = memory
    end

    def execute(key:)
      if key == "list"
        keys = @memory.list_keys
        keys.empty? ? "No memories stored yet" : "Available memories: #{keys.join(', ')}"
      else
        value = @memory.recall(key)
        value || "No memory found for '#{key}'"
      end
    end
  end
end
