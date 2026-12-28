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

  test "sends notification emails only to the recipient, even with a comma in their name" do
    users(:two).update!(name: "other@example.com, Bob")

    [
      SimpleDiscussion::UserMailer.new_thread(forum_threads(:hello), users(:two)),
      SimpleDiscussion::UserMailer.new_post(forum_posts(:hello), users(:two))
    ].each do |mail|
      assert_equal ["second@example.com"], mail.to
    end
  end

  test "escapes and encodes user text in Slack notifications" do
    users(:one).update!(name: "<!channel>")
    forum_threads(:hello).update!(title: "<https://example.com|Click> R&D 1+1 100%22")

    [
      -> { SimpleDiscussion::ForumThreadNotificationJob.perform_now(forum_threads(:hello)) },
      -> { SimpleDiscussion::ForumPostNotificationJob.perform_now(forum_posts(:hello)) }
    ].each do |job|
      payload = capture_slack_payload(&job)

      assert_includes payload["pretext"], "|&lt;https://example.com|Click&gt; R&amp;D 1+1 100%22>"
      assert_equal ["&lt;https://example.com|Click&gt; R&amp;D 1+1 100%22", "&lt;!channel&gt;"], payload["fields"].pluck("value")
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

  private

  # Runs the block with the Slack webhook pointed at a local server, and returns the payload Slack would read
  def capture_slack_payload
    server = TCPServer.new("127.0.0.1", 0)
    request = Thread.new do
      client = server.accept
      length = client.gets("\r\n\r\n")[/content-length: (\d+)/i, 1].to_i
      body = client.read(length)
      client.write "HTTP/1.1 200 OK\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
      client.close
      body
    end

    original = SimpleDiscussion::Slack.method(:webhook_url)
    SimpleDiscussion::Slack.define_singleton_method(:webhook_url) { "http://127.0.0.1:#{server.addr[1]}" }
    yield
    server.close # Raises in the thread instead of waiting forever if nothing was posted
    JSON.parse(URI.decode_www_form(request.value).to_h["payload"])
  ensure
    SimpleDiscussion::Slack.define_singleton_method(:webhook_url, original)
  end
end
