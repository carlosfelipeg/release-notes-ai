require "test_helper"

class ReleaseNoteExamplesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get release_note_examples_index_url
    assert_response :success
  end

  test "should get new" do
    get release_note_examples_new_url
    assert_response :success
  end

  test "should get edit" do
    get release_note_examples_edit_url
    assert_response :success
  end
end
