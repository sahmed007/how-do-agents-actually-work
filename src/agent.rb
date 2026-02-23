require "ruby_llm"
require "rainbow"
require_relative "memory"
require_relative "tools/read_file"
require_relative "tools/list_files"
require_relative "tools/edit_file"
require_relative "tools/run_shell_command"
require_relative "tools/remember"
require_relative "tools/recall"
require_relative "tools/make_plan"
require_relative "tools/view_plan"
require_relative "tools/update_step"
require_relative "tools/reflect"

class Agent
  def initialize
    @memory = Memory.new
    @chat = RubyLLM.chat
    @chat.with_tools(
      Tools::ReadFile, Tools::ListFiles, Tools::EditFile, Tools::RunShellCommand,
      Tools::Remember.new(@memory), Tools::Recall.new(@memory),
      Tools::MakePlan, Tools::ViewPlan, Tools::UpdateStep,
      Tools::Reflect
    )
    @chat.with_instructions <<~PROMPT
      You are a coding agent. Follow this workflow:

      1. Before starting any task, use Recall to check what you already know.
      2. For complex tasks, use MakePlan to break them into small steps.
      3. Execute each step one at a time.
      4. After each action, verify the result deterministically (e.g., read the file back, check if it exists). Then call Reflect with the objective success/failure.
      5. If Reflect shows success, use UpdateStep to mark it complete. If failed, follow the next_action suggestion or revise the plan.
      6. After completing all steps, use Remember to store what you learned.
    PROMPT
  end

  def run
    puts "Chat with the agent. Type 'exit' to close session."
    loop do
      print "> "
      user_input = gets.chomp
      break if user_input == "exit"

      response = @chat.ask user_input do |chunk|
        print Rainbow(chunk.content).italic
      end
      puts ""
    end
  end
end
