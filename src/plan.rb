require "json"

class Plan
  Step = Struct.new(:id, :description, :status, :output, :error, keyword_init: true)

  attr_reader :goal, :steps

  def initialize(goal:, path: "plan.json")
    @goal = goal
    @path = path
    @steps = []
  end

  def add_step(description)
    step = Step.new(id: @steps.length + 1, description: description, status: "pending")
    @steps << step
    save!
    step
  end

  def next_pending_step
    @steps.find { |s| s.status == "pending" }
  end

  def mark_complete(id, output: nil)
    step = find_step(id)
    step.status = "complete"
    step.output = output
    save!
  end

  def mark_failed(id, error: nil)
    step = find_step(id)
    step.status = "failed"
    step.error = error
    save!
  end

  def complete?
    @steps.any? && @steps.all? { |s| s.status == "complete" }
  end

  def to_h
    {
      goal: @goal,
      complete: complete?,
      steps: @steps.map { |s|
        h = { id: s.id, description: s.description, status: s.status }
        h[:output] = s.output if s.output
        h[:error] = s.error if s.error
        h
      }
    }
  end

  def save!
    File.write(@path, JSON.pretty_generate(to_h))
  end

  def self.load(path = "plan.json")
    return nil unless File.exist?(path)

    data = JSON.parse(File.read(path))
    plan = new(goal: data["goal"], path: path)
    data["steps"].each do |s|
      step = plan.add_step(s["description"])
      step.status = s["status"]
      step.output = s["output"]
      step.error = s["error"]
    end
    plan.save!
    plan
  rescue JSON::ParserError
    nil
  end

  private

  def find_step(id)
    @steps.find { |s| s.id == id } || raise("Step #{id} not found")
  end
end
