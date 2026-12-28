### Unreleased

### 1.4.0

* Require Rails 6.1+
* Fix new post and thread notifications raising an error on Rails 7.2+. The Slack URL is now read from `simple_discussion_slack_url` in your credentials there, because Rails removed secrets
* Ship the stylesheet as plain CSS, so it works with Propshaft as well as Sprockets. Sprockets apps need `sprockets-rails` 3.3+, and any `@import "simple_discussion.scss"` should drop the extension
* Require Font Awesome 6.7+. If your app pins `font-awesome-sass` to 5.x, update it. If your own stylesheets use Font Awesome's Sass, import `font-awesome` there and remove `font-awesome-sprockets`
* Escape thread titles and user names in Slack notifications, so they can't add links or mentions like `<!channel>`
* Fix Slack notifications for text with characters like `+` and `%`
* Fix notification emails raising an error since 1.3.0 because of the removed gravatar dependency
* Fix notification emails going to extra recipients when a user's name has a comma
* Use buttons instead of links for actions that change data, so they work without Rails UJS (#42)
* Destroy a thread's posts and subscriptions along with it, instead of raising a foreign key error

### 1.3.0

* Drop gravatar dependency
* Test against Rails 5.2, 6.0, 6.1, and Rails master
* Fix nested layout rendering
* Add dummy app for testing
* Relax Font Awesome dependency

### 1.2.0

* Update to require Font Awesome 5.x+
