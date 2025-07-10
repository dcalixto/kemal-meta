module Kemal::Meta
  class Renderer
    def initialize(@collection : Collection, @config : Config)
    end

    def render
      html = String.build do |str|
        # Basic meta tags
        render_basic_meta_tags(str)

        # SEO tags
        render_seo_tags(str)

        # OpenGraph tags
        render_og_tags(str)

        # Twitter Card tags
        render_twitter_tags(str)

        # Article tags
        render_article_tags(str)

        # Geo location tags
        render_geo_tags(str)

        # Schema.org tags
        render_schema_tags(str)

        # Custom tags
        render_custom_tags(str)
      end
      html
    end

    private def render_basic_meta_tags(str)
      # Charset
      if charset = @collection.charset
        str << %(<meta charset="#{escape_html(charset)}">\n)
      end

      # Viewport
      str << %(<meta name="viewport" content="width=device-width, initial-scale=1.0">\n)

      # Title
      if title = build_title
        str << %(<title>#{escape_html(title)}</title>\n)
      end

      # Description
      if description = @collection.description
        description = apply_description_limit(description)
        str << %(<meta name="description" content="#{escape_html(description)}">\n)
      end

      # Keywords
      if keywords = @collection.keywords
        keywords_str = apply_keywords_limit(keywords)
        str << %(<meta name="keywords" content="#{escape_html(keywords_str)}">\n)
      end
    end

    private def render_seo_tags(str)
      # Robots directive
      if robots = @collection.robots_directive
        str << %(<meta name="robots" content="#{escape_html(robots)}">\n)
      end

      # Canonical URL
      if canonical = @collection.canonical
        str << %(<link rel="canonical" href="#{escape_html(canonical)}">\n)
      end

      # Alternate URLs
      @collection.all_alternates.each do |lang, url|
        str << %(<link rel="alternate" hreflang="#{escape_html(lang)}" href="#{escape_html(url)}">\n)
      end

      # Pagination
      if prev = @collection.prev
        str << %(<link rel="prev" href="#{escape_html(prev)}">\n)
      end

      if next_url = @collection.next
        str << %(<link rel="next" href="#{escape_html(next_url)}">\n)
      end

      # Favicon
      if favicon = @collection.favicon
        str << %(<link rel="icon" href="#{escape_html(favicon)}">\n)
      end

      # Image src
      if image_src = @collection.image_src
        str << %(<link rel="image_src" href="#{escape_html(image_src)}">\n)
      end
    end

    private def render_og_tags(str)
      # Add site_name if configured
      if site_name = @config.site
        str << %(<meta property="og:site_name" content="#{escape_html(site_name)}">\n)
      end

      # Render OpenGraph tags
      @collection.og.each do |property, value|
        # 🔍 DEBUG: Adicione esta linha
        puts "🔍 Rendering OG: #{property} = #{value}"

        case value
        when String
          str << %(<meta property="og:#{escape_html(property)}" content="#{escape_html(value)}">\n)
        when Array(String)
          value.each do |v|
            str << %(<meta property="og:#{escape_html(property)}" content="#{escape_html(v)}">\n)
          end
        end
      end
    end

    private def render_twitter_tags(str)
      @collection.twitter.each do |name, content|
        str << %(<meta name="twitter:#{escape_html(name)}" content="#{escape_html(content)}">\n)
      end
    end

    private def render_article_tags(str)
      @collection.custom.each do |name, value|
        if name.starts_with?("article:")
          case value
          when String
            str << %(<meta property="#{escape_html(name)}" content="#{escape_html(value)}">\n)
          when Array(String)
            value.each do |v|
              str << %(<meta property="#{escape_html(name)}" content="#{escape_html(v)}">\n)
            end
          end
          # ADICIONE esta condição para lidar com "article" como hash
        elsif name == "article"
          case value
          when Hash
            value.each do |prop, val|
              case val
              when String
                str << %(<meta property="article:#{escape_html(prop)}" content="#{escape_html(val)}">\n)
              when Array(String)
                val.each do |v|
                  str << %(<meta property="article:#{escape_html(prop)}" content="#{escape_html(v)}">\n)
                end
              else
                str << %(<meta property="article:#{escape_html(prop)}" content="#{escape_html(val.to_s)}">\n)
              end
            end
          when String
            # Se for uma string, tenta fazer parse como JSON ou trata como string simples
            str << %(<meta property="article" content="#{escape_html(value)}">\n)
          end
        end
      end
    end

    private def render_geo_tags(str)
      if geo = @collection.geo_location
        @collection.geo_tags.each do |name, content|
          str << %(<meta name="#{escape_html(name)}" content="#{escape_html(content)}">\n)
        end
      end
    end

    private def render_schema_tags(str)
      @collection.schema.each do |property, value|
        case value
        when String
          str << %(<meta itemprop="#{escape_html(property)}" content="#{escape_html(value)}">\n)
        when Array(String)
          value.each do |v|
            str << %(<meta itemprop="#{escape_html(property)}" content="#{escape_html(v)}">\n)
          end
        end
      end
    end

    private def render_custom_tags(str)
      @collection.custom.each do |name, value|
        # Skip article tags as they're handled separately
        next if name.starts_with?("article:")

        case value
        when String
          str << %(<meta name="#{escape_html(name)}" content="#{escape_html(value)}">\n)
        when Array(String)
          value.each do |v|
            str << %(<meta name="#{escape_html(name)}" content="#{escape_html(v)}">\n)
          end
        end
      end
    end

    private def build_title
      return @config.site unless @collection.title

      title = @collection.title.not_nil!

      # Apply title limit
      if limit = @config.title_limit
        title = title[0...limit] if title.size > limit
      end

      # Add site name if configured
      if site = @config.site
        separator = @config.separator || " - "
        if @config.reverse
          "#{site}#{separator}#{title}"
        else
          "#{title}#{separator}#{site}"
        end
      else
        title
      end
    end

    private def apply_description_limit(description : String)
      if limit = @config.description_limit
        description.size > limit ? description[0...limit] : description
      else
        description
      end
    end

    private def apply_keywords_limit(keywords : Array(String))
      keywords_str = keywords.join(", ")
      if limit = @config.keywords_limit
        keywords_str.size > limit ? keywords_str[0...limit] : keywords_str
      else
        keywords_str
      end
    end

    private def escape_html(text : String)
      text.gsub("&", "&amp;")
        .gsub("<", "&lt;")
        .gsub(">", "&gt;")
        .gsub("\"", "&quot;")
        .gsub("'", "&#39;")
    end
  end
end
