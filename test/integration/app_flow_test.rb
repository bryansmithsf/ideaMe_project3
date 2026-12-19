require "test_helper"

class AppFlowTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(first_name: "Ada", last_name: "Lovelace", email: "ada@example.com",
                         password: "secret123", password_confirmation: "secret123")
    @other = User.create!(first_name: "Alan", last_name: "Turing", email: "alan@example.com",
                          password: "secret123", password_confirmation: "secret123")
    @idea = @user.ideas.create!(idea: "A community garden on every rooftop downtown.")
  end

  def log_in(user)
    post sessions_path, params: { user: { email: user.email, password: "secret123" } }
    assert_redirected_to user_path(user)
  end

  test "home page lists ideas for visitors" do
    get root_path
    assert_response :success
    assert_select "h1", "Needing some inspiration?"
    assert_select ".idea-panel", 1
    assert_select "a[href=?]", "https://www.facebook.com/sharer/sharer.php?u=#{CGI.escape(idea_url(@idea))}"
  end

  test "visitors must log in to view an idea" do
    get idea_path(@idea)
    assert_redirected_to ideas_path
  end

  test "sign up creates a user and logs them in" do
    assert_difference "User.count", 1 do
      post users_path, params: { user: { first_name: "Grace", last_name: "Hopper", email: "grace@example.com",
                                         password: "secret123", password_confirmation: "secret123", avatar: "" } }
    end
    user = User.find_by!(email: "grace@example.com")
    assert_redirected_to user_path(user)
    follow_redirect!
    assert_select "h4", "Welcome, Grace"
    assert_select "img[src*='placeholder']"
  end

  test "bad login shows an error" do
    post sessions_path, params: { user: { email: @user.email, password: "wrong" } }
    assert_redirected_to login_path
    follow_redirect!
    assert_select ".alert-danger", /Incorrect email or password/
  end

  test "logged in user can create, edit and delete an idea" do
    log_in(@user)

    assert_difference "Idea.count", 1 do
      post ideas_path, params: { idea: { idea: "Solar powered bike lanes for the city." } }
    end
    idea = Idea.order(:id).last
    assert_redirected_to idea_path(idea)

    patch idea_path(idea), params: { idea: { idea: "Solar powered bike lanes for every city." } }
    assert_equal "Solar powered bike lanes for every city.", idea.reload.idea

    assert_difference "Idea.count", -1 do
      delete delete_idea_path(idea)
    end
    assert_redirected_to ideas_path
  end

  test "users cannot edit someone else's idea" do
    log_in(@other)
    patch idea_path(@idea), params: { idea: { idea: "Hijacked idea text that is long enough." } }
    assert_redirected_to idea_path(@idea)
    assert_equal "A community garden on every rooftop downtown.", @idea.reload.idea
  end

  test "voting on an idea" do
    log_in(@other)
    put like_idea_path(@idea), headers: { "HTTP_REFERER" => ideas_url }
    assert_redirected_to ideas_url
    assert_equal 1, @idea.reload.get_upvotes.size

    put dislike_idea_path(@idea)
    assert_equal 0, @idea.reload.get_upvotes.size
    assert_equal 1, @idea.get_downvotes.size
  end

  test "visitors cannot vote" do
    put like_idea_path(@idea)
    assert_redirected_to login_path
    assert_equal 0, @idea.reload.get_upvotes.size
  end

  test "commenting and replying on an idea" do
    log_in(@other)
    get idea_path(@idea)
    assert_response :success
    assert_select "h4", /no\s+comments/

    post comments_path, params: { comment: { body: "Love this!", commentable_id: @idea.id, commentable_type: "Idea" } }
    comment = Comment.last
    assert_redirected_to idea_path(@idea)

    post comments_path, params: { comment: { body: "Me too!", commentable_id: @idea.id, commentable_type: "Idea",
                                             comment_id: comment.id } }
    assert_equal [ "Me too!" ], comment.reload.children.map(&:body)

    get idea_path(@idea)
    assert_select "h4", /2\s+comments/
    assert_select ".comment p", /Me too!/
  end

  test "comments reject unknown commentable types" do
    log_in(@other)
    post comments_path, params: { comment: { body: "x", commentable_id: @user.id, commentable_type: "User" } }
    assert_response :bad_request
  end

  test "profile page and logout" do
    log_in(@user)
    get user_path(@user)
    assert_response :success
    assert_select "li", "Email: ada@example.com"

    get user_path(@other)
    assert_select "li", { text: "Email: alan@example.com", count: 0 }

    get logout_path
    assert_redirected_to root_path
    follow_redirect!
    assert_select "a", "Log In"
  end

  test "deleting your profile removes your ideas" do
    log_in(@user)
    assert_difference [ "User.count", "Idea.count" ], -1 do
      delete destroy_user_path(@user)
    end
    assert_redirected_to root_path
  end
end
