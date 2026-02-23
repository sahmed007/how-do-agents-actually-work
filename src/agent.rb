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

class Agent
  def initialize
    @memory = Memory.new
    @chat = RubyLLM.chat
    @chat.with_tools(
      Tools::ReadFile, Tools::ListFiles, Tools::EditFile, Tools::RunShellCommand,
      Tools::Remember.new(@memory), Tools::Recall.new(@memory),
      Tools::MakePlan, Tools::ViewPlan, Tools::UpdateStep
    )
    @chat.with_instructions <<~PROMPT
      You are a coding agent. Follow this workflow:

      1. Before starting any task, use Recall to check what you already know.
      2. For complex tasks, use MakePlan to break them into small steps.
      3. Work through each step one at a time. After each step, use UpdateStep to mark it complete or failed.
      4. After completing a task, use Remember to store what you learned.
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
