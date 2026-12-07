# Adds native lazy loading to every <img> in rendered pages that doesn't
# already set it, so long posts with screenshots don't load all images up front.
class Builders::LazyImages < SiteBuilder
  def build
    hook :resources, :post_render do |resource|
      next unless resource.output_ext == ".html"

      resource.output = resource.output.gsub(/<img(?![^>]*\bloading=)/, '<img loading="lazy" decoding="async"')
    end
  end
end
