require "test_helper"

class ForumTest < ActionDispatch::IntegrationTest
  include ActionView::RecordIdentifier
  include SimpleDiscussion::Engine.routes.url_helpers

  setup do
    sign_in users(:one)
  end

  test "threads index" do
    get "/"
    assert_response :success
    assert_match "Community", response.body
  end

  test "categories" do
    get forum_category_forum_threads_path(forum_categories(:general))
    assert_response :success
  end

  test "show forum thread" do
    get forum_thread_path(forum_threads(:hello))
    assert_response :success
  end

  test "create a forum thread" do
    assert_difference "ForumThread.count" do
      assert_difference "ForumPost.count" do
        post forum_threads_path, params: {
          forum_thread: {
            forum_category_id: forum_categories(:general).id,
            title: "Test Thread",
            forum_posts_attributes: [{
              body: "Hello test thread"
            }]
          }
        }
      end
    end

    assert_redirected_to forum_thread_path(ForumThread.last)
  end

  test "reply to a forum thread" do
    assert_difference "ForumPost.count" do
      post forum_thread_forum_posts_path(forum_threads(:hello)), params: {
        forum_post: {
          body: "Reply"
        }
      }
    end

    assert_redirected_to forum_thread_path(forum_threads(:hello), anchor: dom_id(ForumPost.last))
  end

  test "notifies about new threads and posts with the default settings" do
    assert_nothing_raised do
      SimpleDiscussion::ForumThreadNotificationJob.perform_now(forum_threads(:hello))
      SimpleDiscussion::ForumPostNotificationJob.perform_now(forum_posts(:hello))
    end
  end

  test "destroying a thread destroys its posts and subscriptions" do
    thread = forum_threads(:hello)
    thread.toggle_subscription(users(:one))

    assert_difference "ForumPost.count", -2 do
      assert_difference "ForumSubscription.count", -1 do
        thread.destroy!
      end
    end
  end
end
