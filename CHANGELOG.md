### Unreleased

* Fix new post and thread notifications raising an error on Rails 7.2+. The Slack URL is now read from `simple_discussion_slack_url` in your credentials there, because Rails removed secrets
* Fix the stylesheet for Font Awesome 6.1+, which is now required. If your app pins `font-awesome-sass` to 5.x, update it, and remove `@import "font-awesome-sprockets"` from your own stylesheets
* Destroy a thread's posts and subscriptions along with it, instead of raising a foreign key error

### 1.3.0

* Drop gravatar dependency
* Test against Rails 5.2, 6.0, 6.1, and Rails master
* Fix nested layout rendering
* Add dummy app for testing
* Relax Font Awesome dependency

### 1.2.0

* Update to require Font Awesome 5.x+
