# Show me da code

Source of my blog at <https://sortega.github.io>, built with
[Jekyll](https://jekyllrb.com/) and a customized copy of the
[Pixyll](https://github.com/johnotander/pixyll) theme.

## Writing

    rake 'post[My new post]'    # creates _posts/YYYY-MM-DD-my-new-post.md
    rake 'draft[My new draft]'  # creates _drafts/my-new-draft.md

## Previewing locally

Requires the Ruby version in `.ruby-version`.

    bundle install
    rake preview                # bundle exec jekyll serve --drafts --livereload

## Deploying

Pushing to `master` runs `.github/workflows/pages.yml`, which builds the site
with the versions pinned in `Gemfile.lock` and publishes it to GitHub Pages.
