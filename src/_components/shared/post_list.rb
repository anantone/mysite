# Renders a dated list of posts, optionally limited to one category.
#
#   <%= render Shared::PostList.new(posts: collections.posts.resources) %>
#   <%= render Shared::PostList.new(posts: collections.posts.resources, category: "docs") %>
class Shared::PostList < Bridgetown::Component
  CATEGORIES = {
    "projects" => { label: "Projects", path: "/projects" },
    "ruby-tools" => { label: "Ruby tools", path: "/ruby-tools" },
    "docs" => { label: "Docs", path: "/documentation" },
  }.freeze

  def self.tag_for(category)
    CATEGORIES.fetch(category) { { label: category, path: nil } }
  end

  def initialize(posts:, category: nil, show_tags: true)
    @posts = category ? posts.select { |post| Array(post.data.categories).include?(category) } : posts
    @show_tags = show_tags
  end
end
