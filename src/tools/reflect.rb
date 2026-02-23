require "ruby_llm/tool"
require "json"

module Tools
  class Reflect < RubyLLM::Tool
    MAX_RETRIES = 2

    description <<~DESCRIPTION
      Evaluate the result of an action after deterministic validation.
      Use this after every step to log what happened and decide the next move.
      The 'success' field must be based on objective validation (e.g., file exists, content matches), not your opinion.
    DESCRIPTION

    param :step_id, type: "integer", desc: "The ID of the plan step this reflection is for"
    param :action_taken, desc: "Description of what was done"
    param :expected_result, desc: "What should have happened"
    param :actual_result, desc: "What actually happened, based on objective verification (e.g., reading the file back)"
    param :success, type: "boolean", desc: "Result of deterministic validation. Did the action objectively succeed?"
    param :analysis, desc: "Your reasoning about why it succeeded or failed"
    param :next_action, desc: "What to do next based on the result"

    def execute(step_id:, action_taken:, expected_result:, actual_result:, success:, analysis:, next_action:)
      reflections = load_reflections
      retry_count = count_retries(reflections, action_taken)

      if !success && retry_count >= MAX_RETRIES
        next_action = "ESCALATE: Max retries (#{MAX_RETRIES}) reached for this action. Move on or ask the user for help."
      end

      reflection = {
        timestamp: Time.now.iso8601,
        step_id: step_id.to_i,
        action_taken: action_taken,
        expected_result: expected_result,
        actual_result: actual_result,
        success: success,
        analysis: analysis,
        next_action: next_action,
        retry_count: success ? 0 : retry_count + 1
      }

      reflections << reflection
      save_reflections(reflections)

      reflection
    end

    private

    def load_reflections
      return [] unless File.exist?("reflections.json")

      JSON.parse(File.read("reflections.json"), symbolize_names: true)
    rescue JSON::ParserError
      []
    end

    def save_reflections(reflections)
      File.write("reflections.json", JSON.pretty_generate(reflections))
    end

    def count_retries(reflections, action_taken)
      reflections.count { |r| r[:action_taken] == action_taken && !r[:success] }
    end
  end
end
