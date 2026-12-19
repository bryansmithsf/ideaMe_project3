require "test_helper"

class IdeaTest < ActiveSupport::TestCase
  test "idea text must be between 15 and 2000 characters" do
    user = User.create!(first_name: "Ada", last_name: "Lovelace", email: "ada@example.com", password: "secret123")
    assert_not user.ideas.build(idea: "too short").valid?
    assert_not user.ideas.build(idea: "x" * 2001).valid?
    assert user.ideas.build(idea: "Long enough idea text").valid?
  end
end
