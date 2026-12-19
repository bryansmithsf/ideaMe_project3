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

    delete logout_path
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

  test "links to missing ideas and users go home instead of crashing" do
    log_in(@user)
    [ idea_path(0), edit_idea_path(0), user_path(0), user_edit_path(0) ].each do |path|
      get path
      assert_redirected_to root_path, "expected #{path} to redirect home"
    end
    delete delete_idea_path(0)
    assert_redirected_to root_path
    follow_redirect!
    assert_select ".alert-danger", /couldn't find/
  end

  test "visitors are sent to login for owner-only idea actions" do
    get edit_idea_path(@idea)
    assert_redirected_to login_path
    assert_no_difference "Idea.count" do
      delete delete_idea_path(@idea)
    end
    assert_redirected_to login_path
  end

  test "logging out requires DELETE so other sites cannot log users out" do
    log_in(@user)
    get "/logout"
    assert_response :not_found
    get user_path(@user)
    assert_select "h4", "Welcome, Ada"
  end

  test "logging in starts a fresh session" do
    get root_path
    old_session_id = session.id
    log_in(@user)
    assert_not_equal old_session_id, session.id
  end

  test "profile can be edited without re-entering the password" do
    log_in(@user)
    get user_edit_path(@user)
    assert_response :success
    assert_select "input[name='user[password]'][required]", 0

    patch user_path(@user), params: { user: { first_name: "Augusta", last_name: "Lovelace", email: @user.email,
                                              password: "", password_confirmation: "", avatar: "" } }
    assert_redirected_to user_path(@user)
    @user.reload
    assert_equal "Augusta", @user.first_name
    assert @user.authenticate("secret123"), "password should be unchanged"
  end

  test "changing email or password requires the current password" do
    log_in(@user)

    patch user_path(@user), params: { user: { email: "new@example.com" } }
    assert_redirected_to user_edit_path(@user)
    assert_equal "ada@example.com", @user.reload.email

    patch user_path(@user), params: { user: { password: "newsecret1", password_confirmation: "newsecret1",
                                              current_password: "wrong" } }
    assert_redirected_to user_edit_path(@user)
    assert @user.reload.authenticate("secret123")

    patch user_path(@user), params: { user: { email: "new@example.com", password: "newsecret1",
                                              password_confirmation: "newsecret1", current_password: "secret123" } }
    assert_redirected_to user_path(@user)
    @user.reload
    assert_equal "new@example.com", @user.email
    assert @user.authenticate("newsecret1")
  end

  test "new passwords must be at least 6 characters" do
    log_in(@user)
    patch user_path(@user), params: { user: { password: "abc", password_confirmation: "abc", current_password: "secret123" } }
    assert_redirected_to user_edit_path(@user)
    assert @user.reload.authenticate("secret123")
  end

  test "deleting your profile logs you out" do
    log_in(@user)
    delete destroy_user_path(@user)
    assert_nil session[:user_id]
  end

  test "ideas are listed newest first, ten per page" do
    Idea.delete_all
    ideas = 12.times.map do |n|
      @user.ideas.create!(idea: "Numbered idea #{n.to_s.rjust(2, '0')} for paging", created_at: n.hours.ago)
    end

    get root_path
    assert_select ".idea-panel", 10
    assert_select ".idea-panel h4", ideas.first.idea
    assert_select "a[href=?]", ideas_path(page: 2), "Older ideas »"

    get ideas_path(page: 2)
    assert_select ".idea-panel", 2
    assert_select ".idea-panel h4", ideas.last.idea
    assert_select "a", "« Newer ideas"
  end

  test "vote counts come from the cached columns" do
    log_in(@other)
    put like_idea_path(@idea)
    assert_equal 1, @idea.reload.cached_votes_up
    get root_path
    assert_select "a.vote-link", /Upvote\s+1/
  end
end
