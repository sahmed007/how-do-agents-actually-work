require "ruby_llm/tool"
require_relative "../plan"

module Tools
  class MakePlan < RubyLLM::Tool
    description "Create a step-by-step plan for achieving a goal. Break the goal into small, actionable steps."
    param :goal, desc: "The overall goal to achieve"
    param :steps, type: "array", desc: "An array of step descriptions in order of execution"

    def execute(goal:, steps:)
      plan = Plan.new(goal: goal)
      steps.each { |description| plan.add_step(description) }
      plan.to_h
    end
  end
end
