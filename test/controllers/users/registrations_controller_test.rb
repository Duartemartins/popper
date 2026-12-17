require "test_helper"

class Users::RegistrationsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup { @original = Rails.configuration.x.sign_up_open }
  teardown { Rails.configuration.x.sign_up_open = @original }

  NEW_ACCOUNT = { user: { email: "new@example.com", password: "long-enough", password_confirmation: "long-enough" } }.freeze

  test "nobody can sign up while sign-up is closed" do
    Rails.configuration.x.sign_up_open = false

    get new_user_registration_url
    assert_redirected_to new_user_session_url

    assert_no_difference("User.count") { post user_registration_url, params: NEW_ACCOUNT }
    assert_redirected_to new_user_session_url

    follow_redirect!
    assert_response :success
    assert_select "a[href=?]", new_user_registration_path, count: 0
  end

  test "existing accounts can still change their settings while sign-up is closed" do
    Rails.configuration.x.sign_up_open = false
    sign_in users(:alice)

    get edit_user_registration_url
    assert_response :success
  end

  test "people can sign up while sign-up is open" do
    Rails.configuration.x.sign_up_open = true

    get new_user_registration_url
    assert_response :success
    assert_difference("User.count") { post user_registration_url, params: NEW_ACCOUNT }
  end
end
