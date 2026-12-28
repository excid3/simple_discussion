class SimpleDiscussion::UserMailer < ApplicationMailer
  # You can set the default `from` address in ApplicationMailer

  helper SimpleDiscussion::ForumPostsHelper
  helper SimpleDiscussion::Engine.routes.url_helpers

  def new_thread(forum_thread, recipient)
    @forum_thread = forum_thread
    @forum_post = forum_thread.forum_posts.first
    @recipient = recipient

    mail(
      to: email_address_with_name(@recipient.email, @recipient.name),
      subject: @forum_thread.title
    )
  end

  def new_post(forum_post, recipient)
    @forum_post = forum_post
    @forum_thread = forum_post.forum_thread
    @recipient = recipient

    mail(
      to: email_address_with_name(@recipient.email, @recipient.name),
      subject: "New post in #{@forum_thread.title}"
    )
  end
end
