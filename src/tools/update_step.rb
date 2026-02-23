require "ruby_llm/tool"
require "json"
require_relative "../plan"

module Tools
  class UpdateStep < RubyLLM::Tool
    description "Update the status of a step in the current plan. Mark it as 'complete' or 'failed'. You MUST call Reflect for this step before calling UpdateStep."
    param :step_id, type: "integer", desc: "The ID of the step to update"
    param :status, desc: "The new status: 'complete' or 'failed'"
    param :output, desc: "Result or output from completing the step", required: false
    param :error, desc: "Error message if the step failed", required: false

    def execute(step_id:, status:, output: nil, error: nil)
      plan = Plan.load
      return "No plan exists yet." unless plan

      return { error: "You must call Reflect for step #{step_id} before updating it." } unless reflected?(step_id.to_i)

      case status
      when "complete"
        plan.mark_complete(step_id.to_i, output: output)
      when "failed"
        plan.mark_failed(step_id.to_i, error: error)
      else
        return { error: "Status must be 'complete' or 'failed'" }
      end

      plan.to_h
    rescue => e
      { error: e.message }
    end

    private

    def reflected?(step_id)
      return false unless File.exist?("reflections.json")

      reflections = JSON.parse(File.read("reflections.json"), symbolize_names: true)
      reflections.any? { |r| r[:step_id] == step_id }
    rescue JSON::ParserError
      false
    end
  end
end
