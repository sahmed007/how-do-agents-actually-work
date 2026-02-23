require "ruby_llm"
require_relative "memory"
require_relative "tools/read_file"
require_relative "tools/list_files"
require_relative "tools/edit_file"
require_relative "tools/run_shell_command"
require_relative "tools/remember"
require_relative "tools/recall"

class Agent
  def initialize
    @memory = Memory.new
    @chat = RubyLLM.chat
    @chat.with_tools(
      Tools::ReadFile, Tools::ListFiles, Tools::EditFile, Tools::RunShellCommand,
      Tools::Remember.new(@memory), Tools::Recall.new(@memory)
    )
    @chat.with_instructions <<~PROMPT
      Before starting any task, use Recall to check what you already know.
      After completing a task, use Remember to store what you learned.
    PROMPT
  end

  def run
    puts "Chat with the agent. Type 'exit' to close session."
    loop do
      print "> "
      user_input = gets.chomp
      break if user_input == "exit"

      response = @chat.ask user_input do |chunk|
        print chunk.content
      end
      puts ""
    end
  end
end
