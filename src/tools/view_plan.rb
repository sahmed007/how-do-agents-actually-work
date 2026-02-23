require "ruby_llm/tool"
require_relative "../plan"

module Tools
  class ViewPlan < RubyLLM::Tool
    description "View the current plan and its progress. Shows all steps with their status and the next pending step."

    def execute
      plan = Plan.load
      return "No plan exists yet. Use MakePlan to create one." unless plan

      plan.to_h
    end
  end
end
