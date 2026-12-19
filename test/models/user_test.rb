require "test_helper"

class UserTest < ActiveSupport::TestCase
  def build_user(**attrs)
    User.new({ first_name: "Ada", last_name: "Lovelace", email: "ada@example.com", password: "secret123" }.merge(attrs))
  end

  test "valid user" do
    assert build_user.valid?
  end

  test "requires a well formed email" do
    assert_not build_user(email: "not-an-email").valid?
  end

  test "requires a last name" do
    assert_not build_user(last_name: "").valid?
  end

  test "confirm authenticates by email and password" do
    user = build_user
    user.save!
    assert_equal user, User.confirm(email: "ada@example.com", password: "secret123")
    assert_not User.confirm(email: "ada@example.com", password: "nope")
  end

  test "avatar_image falls back to the placeholder" do
    assert_equal "placeholder.jpg", build_user(avatar: "").avatar_image
    assert_equal "placeholder.jpg", build_user(avatar: "/assets/placeholder.jpg").avatar_image
    assert_equal "https://example.com/me.jpg", build_user(avatar: "https://example.com/me.jpg").avatar_image
  end
end
