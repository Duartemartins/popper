require "test_helper"

class DocsControllerTest < ActionDispatch::IntegrationTest
  test "says that bounties are off when there is no wallet" do
    get docs_url
    assert_response :success
    assert_select "strong", "Bounties are switched off at the moment."
  end
end
