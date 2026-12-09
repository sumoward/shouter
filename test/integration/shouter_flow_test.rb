require "test_helper"
require "base64"
require "tempfile"

class ShouterFlowTest < ActionDispatch::IntegrationTest
  PNG = Base64.strict_decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p2QAAAAASUVORK5CYII=")
  PASSWORD = "a test-only password"

  teardown do
    ActiveStorage::Blob.find_each(&:delete)
  end

  test "visitors cannot read timelines or write shouts and follows" do
    user = create_user("alice")
    get dashboard_path
    assert_redirected_to new_session_path

    assert_no_difference [ "Shout.count", "FollowingRelationship.count" ] do
      post text_shouts_path, params: { text_shout: { body: "Hello" } }
      assert_redirected_to new_session_path
      post photo_shouts_path, params: { photo_shout: { image: "not a file" } }
      assert_redirected_to new_session_path
      post user_follow_path(user)
      assert_redirected_to new_session_path
    end
  end

  test "signup and sign in normalize email and sign out ends the session" do
    get root_path
    assert_select "h1", "Shouter"
    get new_user_path
    assert_select "h1", "Sign up"

    assert_difference "User.count", 1 do
      post users_path, params: { user: { email: " Alice@Example.org ", username: "alice",
                                       password: PASSWORD, password_digest: "ignored" } }
    end
    assert_redirected_to dashboard_path
    assert User.find_by!(email: "alice@example.org").authenticate(PASSWORD)

    delete session_path
    assert_redirected_to root_path
    get dashboard_path
    assert_redirected_to new_session_path

    post session_path, params: { session: { email: "alice@example.org", password: "incorrect" } }
    assert_response :unprocessable_content
    assert_select "[role=alert]", "Email or password is incorrect."
    sign_in("ALICE@EXAMPLE.ORG")
    get dashboard_path
    assert_response :success
  end

  test "forgery protection rejects a signed-in request without a token" do
    create_user("alice")
    sign_in("alice@example.org")
    previous = ApplicationController.allow_forgery_protection
    ApplicationController.allow_forgery_protection = true

    assert_no_difference "Shout.count" do
      post text_shouts_path, params: { text_shout: { body: "Missing token" } }
      assert_response :unprocessable_content
    end
  ensure
    ApplicationController.allow_forgery_protection = previous
  end

  test "following is idempotent and changes the dashboard timeline" do
    alice = create_user("alice")
    bob = create_user("bob")
    other = create_user("other")
    sign_in("alice@example.org")
    post text_shouts_path, params: { text_shout: { body: "My shout", user_id: other.id } }
    own_shout = alice.shouts.last
    assert_equal "My shout", own_shout.content.body
    bob_shout = bob.shouts.create!(content: TextShout.new(body: "Bob's shout"))
    other_shout = other.shouts.create!(content: TextShout.new(body: "Not followed"))

    get user_path(bob)
    assert_select "form[action=?]", user_follow_path(bob)
    assert_difference "FollowingRelationship.count", 1 do
      2.times { post user_follow_path(bob) }
    end
    assert_no_difference "FollowingRelationship.count" do
      post user_follow_path(alice)
    end

    get dashboard_path
    assert_select "article[id=shout_#{bob_shout.id}]"
    assert_select "article[id=shout_#{own_shout.id}]"
    assert_select "article[id=shout_#{other_shout.id}]", count: 0

    delete user_unfollow_path(bob)
    assert_redirected_to user_path(bob)
    get dashboard_path
    assert_select "article[id=shout_#{bob_shout.id}]", count: 0
  end

  test "text is escaped, hashtags link to exact matches, and search treats percent literally" do
    alice = create_user("alice")
    sign_in("alice@example.org")
    post text_shouts_path, params: { text_shout: { body: "100% <b>plain</b> #Rails" } }
    shout = alice.shouts.last
    other = alice.shouts.create!(content: TextShout.new(body: "#RailsConf"))

    get shout_path(shout)
    assert_select "article b", count: 0
    assert_includes response.body, "&lt;b&gt;plain&lt;/b&gt;"
    assert_select "article a[href=?]", hashtag_path("Rails"), text: "#Rails"

    get hashtag_path("rails")
    assert_select "article[id=shout_#{shout.id}]"
    assert_select "article[id=shout_#{other.id}]", count: 0

    get search_path, params: { search: { q: "%" } }
    assert_select "article[id=shout_#{shout.id}]"
    assert_select "article[id=shout_#{other.id}]", count: 0

    assert_no_difference "Shout.count" do
      post text_shouts_path, params: { text_shout: { body: " " } }
    end
    follow_redirect!
    assert_select "[role=alert]", text: /can't be blank/
  end

  test "photo uploads are verified by content, displayed and served only to signed-in users" do
    alice = create_user("alice")
    sign_in("alice@example.org")

    assert_no_difference "PhotoShout.count" do
      with_upload("not an image") do |file|
        post photo_shouts_path, params: { photo_shout: { image: file } }
      end
    end
    follow_redirect!
    assert_select "[role=alert]", text: /must be a JPEG/

    assert_difference [ "PhotoShout.count", "Shout.count" ], 1 do
      with_upload(PNG) do |file|
        post photo_shouts_path, params: { photo_shout: { image: file } }
      end
    end
    shout = alice.shouts.last
    get shout_path(shout)
    assert_select "img[src=?]", photo_shout_path(shout)
    get photo_shout_path(shout)
    assert_response :success
    assert_equal "image/png", response.media_type
    assert_equal PNG, response.body.b
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]

    delete session_path
    get photo_shout_path(shout)
    assert_redirected_to new_session_path
  end

  private

  def create_user(username)
    User.create!(username: username, email: "#{username}@example.org", password: PASSWORD)
  end

  def sign_in(email)
    post session_path, params: { session: { email: email, password: PASSWORD } }
    assert_redirected_to dashboard_path
  end

  def with_upload(contents)
    Tempfile.create([ "photo", ".png" ], binmode: true) do |file|
      file.write(contents)
      file.flush
      yield Rack::Test::UploadedFile.new(file.path, "image/png")
    end
  end
end
