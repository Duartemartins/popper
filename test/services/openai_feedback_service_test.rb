require "test_helper"

class OpenaiFeedbackServiceTest < ActiveSupport::TestCase
  setup { @original_key = ENV["OPENAI_API_KEY"] }
  teardown { ENV["OPENAI_API_KEY"] = @original_key }

  test "is unavailable without a key" do
    ENV["OPENAI_API_KEY"] = nil
    assert_not OpenaiFeedbackService.available?
  end

  test "stops at the daily limit and starts again the next day" do
    ENV["OPENAI_API_KEY"] = "test"
    assert OpenaiFeedbackService.available?

    row = conjectures(:active_conjecture).attributes.except("id").merge("ai_feedback_generated_at" => Time.current)
    Conjecture.insert_all(Array.new(OpenaiFeedbackService::DAILY_LIMIT) { row })
    assert_not OpenaiFeedbackService.available?

    travel 25.hours do
      assert OpenaiFeedbackService.available?
    end
  end

  test "the jobs do not call OpenAI once the limit is reached" do
    ENV["OPENAI_API_KEY"] = nil
    conjecture = conjectures(:active_conjecture)
    AiFeedbackJob.perform_now(conjecture.id)
    OpenaiFeedbackJob.perform_now(conjecture.id)
    assert_nil conjecture.reload.ai_feedback
  end
end
