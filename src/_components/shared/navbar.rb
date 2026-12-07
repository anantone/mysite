class Shared::Navbar < Bridgetown::Component
  def initialize(metadata:, resource:)
    @metadata, @resource = metadata, resource
  end

  def links
    {
      "Pet Projects" => "/projects",
      "Ruby Tools" => "/ruby-tools",
      "Documentation" => "/documentation",
    }
  end

  # Highlight the section page itself, and the section a post belongs to
  def current?(path)
    return false unless @resource

    url = @resource.relative_url.chomp("/")
    category = Shared::PostList::CATEGORIES.find { |_, c| c[:path] == path }&.first
    url == path || (category && Array(@resource.data.categories).include?(category))
  end
end
