require "ruby_llm/tool"

module Tools
  class Remember < RubyLLM::Tool
    description "Save a piece of information to memory for later recall. Use this to store structured findings, plans, or any data you want to persist."
    param :key, desc: "A descriptive, specific key for the memory (e.g., 'project_structure_src_directory', 'bug_fix_plan_login_timeout', 'user_preference_test_framework'). Use snake_case and include enough context to be meaningful later."
    param :value, desc: "The information to remember"

    def initialize(memory)
      @memory = memory
    end

    def execute(key:, value:)
      @memory.save(key, value)
      "Remembered '#{key}'"
    end
  end
end
