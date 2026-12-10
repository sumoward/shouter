require "test_helper"

class ShouterFeaturesTest < ActionDispatch::IntegrationTest
  test "auth rate limits ignore client-supplied forwarded addresses" do
    11.times do |index|
      headers = { "REMOTE_ADDR" => "127.0.0.2", "X-Forwarded-For" => "192.0.2.#{index + 1}" }
      expected_status = index < 10 ? :success : :too_many_requests

      post session_path, params: { session: { email: "absent@example.org", password: "wrong" } }, headers: headers
      assert_response expected_status
      post users_path, params: { user: { username: "", email: "", password: "" } }, headers: headers
      assert_response expected_status
    end
  end

  test "private reads and writes require login" do
    [ dashboard_path, users_path, search_path, shout_path(shouts(:one)) ].each do |path|
      get path
      assert_redirected_to new_session_path
    end

    assert_no_difference [ "Shout.count", "FollowingRelationship.count" ] do
      post text_shouts_path, params: { text_shout: { body: "Anonymous shout" } }
      assert_redirected_to new_session_path
      post photo_shouts_path, params: { photo_shout: { image: "not an upload" } }
      assert_redirected_to new_session_path
      post user_follow_path(users(:alice))
      assert_redirected_to new_session_path
    end
  end

  test "a signed-in write still requires a CSRF token" do
    sign_in_as users(:alice)
    original = ApplicationController.allow_forgery_protection
    ApplicationController.allow_forgery_protection = true

    assert_no_difference "Shout.count" do
      post text_shouts_path, params: { text_shout: { body: "Missing token" } }
      assert_response :unprocessable_content
    end
  ensure
    ApplicationController.allow_forgery_protection = original
  end

  test "following is idempotent and changes the dashboard timeline" do
    alice = users(:alice)
    bob = users(:bob)
    sign_in_as bob
    get dashboard_path
    assert_select "#shout_#{shouts(:one).id}", count: 0

    assert_difference "FollowingRelationship.count", 1 do
      2.times { post user_follow_path(alice) }
    end
    assert_no_difference "FollowingRelationship.count" do
      post user_follow_path(bob)
    end
    get dashboard_path
    assert_select ".timeline #shout_#{shouts(:one).id}"

    delete user_unfollow_path(alice)
    assert_redirected_to user_path(alice)
    get dashboard_path
    assert_select "#shout_#{shouts(:one).id}", count: 0
  end

  test "hashtags match exact tags and search treats SQL wildcards literally" do
    alice = users(:alice)
    sign_in_as alice
    exact = alice.shouts.create!(content: TextShout.new(body: "100% #Rails"))
    longer = alice.shouts.create!(content: TextShout.new(body: "#RailsConf"))

    get hashtag_path("rails")
    assert_select "#shout_#{exact.id}"
    assert_select "#shout_#{longer.id}", count: 0

    get search_path, params: { search: { q: "%" } }
    assert_select "#shout_#{exact.id}"
    assert_select "#shout_#{longer.id}", count: 0
  end

  test "shout and search fields accept emoji up to the server character limit" do
    sign_in_as users(:alice)
    body = "🎉" * TextShout::MAX_LENGTH

    get dashboard_path
    assert_select 'input[name="text_shout[body]"]:not([maxlength])'
    assert_select 'input[name="search[q]"]:not([maxlength])'
    assert_difference "Shout.count", 1 do
      post text_shouts_path, params: { text_shout: { body: body } }
    end

    get search_path, params: { search: { q: body } }
    assert_select ".shout", text: /#{body}/
  end

  test "an overlong shout keeps the draft and shows what to fix" do
    sign_in_as users(:alice)
    draft = "🎉" * (TextShout::MAX_LENGTH + 1)

    assert_no_difference "Shout.count" do
      post text_shouts_path, params: { text_shout: { body: draft } }
    end

    assert_response :unprocessable_content
    assert_select ".alert", text: /maximum is #{TextShout::MAX_LENGTH} characters/
    assert_select 'input[name="text_shout[body]"]' do |fields|
      assert_equal draft, fields.first["value"]
    end
  end

  test "a photo with a mismatched file type or oversized file is rejected" do
    sign_in_as users(:alice)

    assert_no_difference [ "PhotoShout.count", "Shout.count" ] do
      with_photo_upload("not an image") do |upload|
        post photo_shouts_path, params: { photo_shout: { image: upload } }
      end
      assert_redirected_to dashboard_path

      jpeg = File.binread(file_fixture("photo.jpg"))
      with_photo_upload(jpeg, size: PhotoShout::MAX_IMAGE_BYTES + 1) do |upload|
        post photo_shouts_path, params: { photo_shout: { image: upload } }
      end
      assert_redirected_to dashboard_path
    end
  end

  private

  def sign_in_as(user)
    post session_path, params: { session: { email: user.email, password: "password" } }
    assert_redirected_to root_path
  end

  def with_photo_upload(contents, size: contents.bytesize)
    Tempfile.create([ "photo", ".jpg" ], binmode: true) do |file|
      file.write(contents)
      file.flush
      file.truncate(size)
      yield Rack::Test::UploadedFile.new(file.path, "image/jpeg")
    end
  end
end
