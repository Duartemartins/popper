require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    sign_in @user
  end

  test "should show the profile" do
    get profile_url
    assert_response :success
  end

  test "should show the profile of a user with a released bounty" do
    refutation = refutations(:alice_refutation)
    refutation.update_columns(accepted: true)
    Bounty.create!(conjecture: refutation.conjecture, user: users(:bob), amount: 1, paid: true, released_at: Time.current)

    get profile_url
    assert_response :success
    assert_select "p", /sent to your wallet address/
  end

  test "should show the edit page" do
    get edit_profile_url
    assert_response :success
  end

  test "should update the profile" do
    patch profile_url, params: { user: { username: "alice_updated" } }
    assert_redirected_to profile_url
    assert_equal "alice_updated", @user.reload.username
  end
end
