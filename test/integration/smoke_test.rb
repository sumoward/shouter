require "test_helper"

class SmokeTest < ActionDispatch::IntegrationTest
  test "home page renders for anonymous visitors" do
    get root_path
    assert_response :success
    assert_select "a[href=?]", new_session_path, text: "login"
    assert_select "a[href=?]", new_user_path, text: "signup"
  end

  test "invalid sign up re-renders the form with errors" do
    assert_no_difference "User.count" do
      post users_path, params: { user: { username: "", email: "", password: "" } }
    end
    assert_response :success
    assert_match "prevented your account from being created", response.body
  end

  test "sign up creates a user with a bcrypt password digest and signs them in" do
    assert_difference "User.count", 1 do
      post users_path, params: { user: { username: "carol", email: "Carol@Example.com", password: "secret" } }
    end
    assert_redirected_to root_path

    user = User.find_by!(username: "carol")
    assert_equal "carol@example.com", user.email
    assert BCrypt::Password.new(user.password_digest) == "secret"

    get root_path
    assert_redirected_to dashboard_path
  end

  test "sign in rejects a wrong password and accepts the right one, sign out ends the session" do
    post session_path, params: { session: { email: "alice@example.com", password: "wrong" } }
    assert_response :success

    sign_in_as users(:alice)
    get root_path
    assert_redirected_to dashboard_path

    delete session_path
    assert_redirected_to root_path
    get root_path
    assert_response :success
  end

  test "text shout is created and rendered with hashtag links and escaped tags" do
    sign_in_as users(:alice)

    assert_difference [ "Shout.count", "TextShout.count" ], 1 do
      post text_shouts_path, params: { text_shout: { body: "Hello #rails <b>bold</b>" } }
    end
    assert_redirected_to dashboard_path

    shout = Shout.first
    assert_equal users(:alice), shout.user
    get shout_path(shout)
    assert_response :success
    assert_select "div#shout_#{shout.id}.shout"
    assert_select "a[href=?]", hashtag_path("rails"), text: "#rails"
    assert_select "b", count: 0
    assert_includes response.body, "&lt;b&gt;bold&lt;/b&gt;"
  end

  test "photo shout upload stores the image and its thumbnail" do
    sign_in_as users(:alice)

    assert_difference [ "Shout.count", "PhotoShout.count" ], 1 do
      post photo_shouts_path, params: { photo_shout: { image: fixture_file_upload("photo.jpg", "image/jpeg") } }
    end
    assert_redirected_to dashboard_path

    photo = PhotoShout.last
    assert File.exist?(photo.image.path(:original))
    assert File.exist?(photo.image.path(:shout))

    get shout_path(Shout.first)
    assert_response :success
    assert_select "img[src=?]", photo.image.url(:shout)
  end

  test "users index and own profile render" do
    sign_in_as users(:alice)

    get users_path
    assert_response :success
    assert_select "li a", text: "alice"
    assert_select "li a", text: "bob"

    get user_path(users(:alice))
    assert_response :success
    assert_select "h1", "alice"
    assert_select "a[href=?]", hashtag_path("world"), text: "#world"
  end

  private

  def sign_in_as(user)
    post session_path, params: { session: { email: user.email, password: "password" } }
    assert_redirected_to root_path
  end
end
