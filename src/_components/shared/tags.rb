class Shared::Tags < Bridgetown::Component
  def initialize(categories:)
    @categories = Array(categories)
  end

  def render?
    @categories.any?
  end

  def tags
    @categories.map { |category| Shared::PostList.tag_for(category) }
  end
end
