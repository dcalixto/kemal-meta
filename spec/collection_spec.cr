require "./spec_helper"

describe Kemal::Meta::Collection do
  describe "#initialize" do
    it "sets default values" do
      collection = Kemal::Meta::Collection.new

      collection.charset.should eq("utf-8")
      collection.noindex.should be_false
      collection.nofollow.should be_false
      collection.alternate.should be_empty
      collection.hreflang.should be_empty
      collection.og.should be_empty
      collection.twitter.should be_empty
      collection.geo_tags.should be_empty
      collection.schema.should be_empty
      collection.custom.should be_empty
      collection.created_at.should_not be_nil
    end
  end

  describe "#set_meta_tags" do
    it "sets basic meta tags" do
      collection = Kemal::Meta::Collection.new

      collection.set_meta_tags({
        title:       "Test Title",
        description: "Test Description",
        keywords:    ["test", "meta"],
        charset:     "utf-8",
      })

      collection.title.should eq("Test Title")
      collection.description.should eq("Test Description")
      collection.keywords.should eq(["test", "meta"])
      collection.charset.should eq("utf-8")
      collection.updated_at.should_not be_nil
    end

    it "sets SEO directives" do
      collection = Kemal::Meta::Collection.new

      collection.set_meta_tags({
        noindex:   true,
        nofollow:  "nofollow",
        canonical: "https://example.com/page",
      })

      collection.noindex.should be_true
      collection.nofollow.should eq("nofollow")
      collection.canonical.should eq("https://example.com/page")
    end

    it "sets alternate and hreflang URLs" do
      collection = Kemal::Meta::Collection.new

      collection.set_meta_tags({
        alternate: {"en" => "https://example.com/en", "es" => "https://example.com/es"},
        hreflang:  {"pt-BR" => "https://example.com/br"},
      })

      collection.alternate["en"].should eq("https://example.com/en")
      collection.alternate["es"].should eq("https://example.com/es")
      collection.hreflang["pt-BR"].should eq("https://example.com/br")
    end

    it "sets OpenGraph tags" do
      collection = Kemal::Meta::Collection.new

      collection.set_meta_tags({
        og: {
          "title" => "OG Title",
          "type"  => "website",
          "image" => "https://example.com/image.jpg",
        },
      })

      collection.og["title"].should eq("OG Title")
      collection.og["type"].should eq("website")
      collection.og["image"].should eq("https://example.com/image.jpg")
    end

    it "sets Twitter tags" do
      collection = Kemal::Meta::Collection.new

      collection.set_meta_tags({
        twitter: {
          "card" => "summary_large_image",
          "site" => "@example",
        },
      })

      collection.twitter["card"].should eq("summary_large_image")
      collection.twitter["site"].should eq("@example")
    end

    it "sets geo location from GeoLocation object" do
      geo = Kemal::Meta::GeoLocation.new(
        country: "BR",
        region: "SP",
        city: "São Paulo"
      )

      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({geo_location: geo})

      collection.geo_location.should eq(geo)
      collection.geo_tags["geo.country"].should eq("BR")
      collection.geo_tags["geo.region"].should eq("SP")
      collection.geo_tags["geo.placename"].should eq("São Paulo")
    end

    it "sets schema.org data" do
      collection = Kemal::Meta::Collection.new

      collection.set_meta_tags({
        schema: {
          "@type"    => "Article",
          "headline" => "Test Article",
        },
      })

      collection.schema["@type"].should eq("Article")
      collection.schema["headline"].should eq("Test Article")
    end

    it "sets custom meta tags" do
      collection = Kemal::Meta::Collection.new

      collection.set_meta_tags({
        "custom-tag"  => "custom value",
        "another-tag" => "another value",
      })

      collection.custom["custom-tag"].should eq("custom value")
      collection.custom["another-tag"].should eq("another value")
    end

    it "handles keywords as string" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({keywords: "single keyword"})

      collection.keywords.should eq(["single keyword"])
    end

    it "handles keywords as array" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({keywords: ["key1", "key2", "key3"]})

      collection.keywords.should eq(["key1", "key2", "key3"])
    end
  end

  describe "#merge!" do
    it "merges two collections" do
      collection1 = Kemal::Meta::Collection.new
      collection1.set_meta_tags({title: "Title 1", description: "Desc 1"})

      collection2 = Kemal::Meta::Collection.new
      collection2.set_meta_tags({title: "Title 2", keywords: ["test"]})

      collection1.merge!(collection2)

      collection1.title.should eq("Title 2")      # Overwritten
      collection1.description.should eq("Desc 1") # Preserved
      collection1.keywords.should eq(["test"])    # Added
    end

    it "merges hash properties" do
      collection1 = Kemal::Meta::Collection.new
      collection1.set_meta_tags({og: {"title" => "OG 1", "type" => "website"}})

      collection2 = Kemal::Meta::Collection.new
      collection2.set_meta_tags({og: {"title" => "OG 2", "image" => "image.jpg"}})

      collection1.merge!(collection2)

      collection1.og["title"].should eq("OG 2")      # Overwritten
      collection1.og["type"].should eq("website")    # Preserved
      collection1.og["image"].should eq("image.jpg") # Added
    end
  end

  describe "#empty?" do
    it "returns true for empty collection" do
      collection = Kemal::Meta::Collection.new
      collection.empty?.should be_true
    end

    it "returns false when has title" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({title: "Test"})
      collection.empty?.should be_false
    end

    it "returns false when has og tags" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({og: {"title" => "Test"}})
      collection.empty?.should be_false
    end
  end

  describe "#all_alternates" do
    it "merges alternate and hreflang URLs" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        alternate: {"en" => "https://example.com/en"},
        hreflang:  {"pt-BR" => "https://example.com/br"},
      })

      all = collection.all_alternates
      all["en"].should eq("https://example.com/en")
      all["pt-BR"].should eq("https://example.com/br")
    end
  end

  describe "#validate!" do
    it "validates title is not empty" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({title: ""})

      expect_raises(Exception, "Title cannot be empty") do
        collection.validate!
      end
    end

    it "validates canonical URL is absolute" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({canonical: "/relative-url"})

      expect_raises(Exception, "Canonical URL must be absolute") do
        collection.validate!
      end
    end

    it "validates alternate URLs are absolute" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({alternate: {"en" => "/relative-url"}})

      expect_raises(Exception, "Alternate URL for 'en' must be absolute") do
        collection.validate!
      end
    end
  end
end
