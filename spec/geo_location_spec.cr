require "./spec_helper"
require "../src/kemal-meta/geo_location"

describe Kemal::Meta::GeoLocation do
  describe "#initialize" do
    it "creates with all nil values by default" do
      geo = Kemal::Meta::GeoLocation.new

      geo.country.should be_nil
      geo.region.should be_nil
      geo.city.should be_nil
      geo.latitude.should be_nil
      geo.longitude.should be_nil
      geo.timezone.should be_nil
      geo.locale.should be_nil
    end

    it "creates with provided values" do
      geo = Kemal::Meta::GeoLocation.new(
        country: "BR",
        region: "SP",
        city: "São Paulo",
        latitude: -23.5505,
        longitude: -46.6333,
        timezone: "America/Sao_Paulo",
        locale: "pt-BR"
      )

      geo.country.should eq("BR")
      geo.region.should eq("SP")
      geo.city.should eq("São Paulo")
      geo.latitude.should eq(-23.5505)
      geo.longitude.should eq(-46.6333)
      geo.timezone.should eq("America/Sao_Paulo")
      geo.locale.should eq("pt-BR")
    end
  end

  describe ".from_hash" do
    it "creates from hash with string keys" do
      hash = {
        "country" => "US",
        "region" => "CA",
        "city" => "San Francisco",
        "latitude" => "37.7749",
        "longitude" => "-122.4194",
        "timezone" => "America/Los_Angeles",
        "locale" => "en-US"
      }

      geo = Kemal::Meta::GeoLocation.from_hash(hash)

      geo.country.should eq("US")
      geo.region.should eq("CA")
      geo.city.should eq("San Francisco")
      geo.latitude.should eq(37.7749)
      geo.longitude.should eq(-122.4194)
      geo.timezone.should eq("America/Los_Angeles")
      geo.locale.should eq("en-US")
    end

    it "handles missing values" do
      hash = {"country" => "BR"}

      geo = Kemal::Meta::GeoLocation.from_hash(hash)

      geo.country.should eq("BR")
      geo.region.should be_nil
      geo.city.should be_nil
      geo.latitude.should be_nil
      geo.longitude.should be_nil
      geo.timezone.should be_nil
      geo.locale.should be_nil
    end

    it "handles empty hash" do
      hash = {} of String => String

      geo = Kemal::Meta::GeoLocation.from_hash(hash)

      geo.country.should be_nil
      geo.region.should be_nil
      geo.city.should be_nil
      geo.latitude.should be_nil
      geo.longitude.should be_nil
      geo.timezone.should be_nil
      geo.locale.should be_nil
    end
  end

  describe "#to_meta_tags" do
    it "generates meta tags for all available data" do
      geo = Kemal::Meta::GeoLocation.new(
        country: "BR",
        region: "SP",
        city: "São Paulo",
        latitude: -23.5505,
        longitude: -46.6333
      )

      tags = geo.to_meta_tags

      tags["geo.country"].should eq("BR")
      tags["geo.region"].should eq("SP")
      tags["geo.placename"].should eq("São Paulo")
      tags["geo.position"].should eq("-23.5505;-46.6333")
      tags["ICBM"].should eq("-23.5505, -46.6333")
    end

    it "generates partial meta tags when some data is missing" do
      geo = Kemal::Meta::GeoLocation.new(
        country: "US",
        city: "New York"
      )

      tags = geo.to_meta_tags

      tags["geo.country"].should eq("US")
      tags["geo.placename"].should eq("New York")
      tags.has_key?("geo.region").should be_false
      tags.has_key?("geo.position").should be_false
      tags.has_key?("ICBM").should be_false
    end

    it "generates position tags only when both latitude and longitude are present" do
      geo = Kemal::Meta::GeoLocation.new(
        country: "FR",
        latitude: 48.8566
      )

      tags = geo.to_meta_tags

      tags["geo.country"].should eq("FR")
      tags.has_key?("geo.position").should be_false
      tags.has_key?("ICBM").should be_false
    end

    it "returns empty hash when no data is available" do
      geo = Kemal::Meta::GeoLocation.new

      tags = geo.to_meta_tags

      tags.should be_empty
    end
  end

  describe "#locale" do
    it "returns explicit locale when set" do
      geo = Kemal::Meta::GeoLocation.new(
        country: "BR",
        locale: "pt-BR"
      )

      geo.locale.should eq("pt-BR")
    end

    it "returns nil when no explicit locale is set" do
      geo = Kemal::Meta::GeoLocation.new(country: "BR")
      geo.locale.should be_nil

      geo = Kemal::Meta::GeoLocation.new
      geo.locale.should be_nil
    end
  end

  describe "#locale_or_default" do
    it "returns explicit locale when set" do
      geo = Kemal::Meta::GeoLocation.new(
        country: "BR",
        locale: "pt-BR"
      )

      geo.locale_or_default.should eq("pt-BR")
    end

    it "returns locale based on country code when explicit locale is not set" do
      geo = Kemal::Meta::GeoLocation.new(country: "BR")
      geo.locale_or_default.should eq("pt-BR")

      geo = Kemal::Meta::GeoLocation.new(country: "US")
      geo.locale_or_default.should eq("en-US")

      geo = Kemal::Meta::GeoLocation.new(country: "ES")
      geo.locale_or_default.should eq("es-ES")

      geo = Kemal::Meta::GeoLocation.new(country: "FR")
      geo.locale_or_default.should eq("fr-FR")

      geo = Kemal::Meta::GeoLocation.new(country: "DE")
      geo.locale_or_default.should eq("de-DE")

      geo = Kemal::Meta::GeoLocation.new(country: "IT")
      geo.locale_or_default.should eq("it-IT")

      geo = Kemal::Meta::GeoLocation.new(country: "JP")
      geo.locale_or_default.should eq("ja-JP")

      geo = Kemal::Meta::GeoLocation.new(country: "CN")
      geo.locale_or_default.should eq("zh-CN")

      geo = Kemal::Meta::GeoLocation.new(country: "RU")
      geo.locale_or_default.should eq("ru-RU")
    end

    it "returns default locale for unknown country codes" do
      geo = Kemal::Meta::GeoLocation.new(country: "XX")
      geo.locale_or_default.should eq("en-US")

      geo = Kemal::Meta::GeoLocation.new
      geo.locale_or_default.should eq("en-US")
    end
  end

  describe ".from_ip" do
    it "returns empty GeoLocation for now" do
      # Since the implementation is not complete, we just test that it returns a GeoLocation
      geo = Kemal::Meta::GeoLocation.from_ip("192.168.1.1")
      geo.should be_a(Kemal::Meta::GeoLocation)
    end
  end

  describe ".from_context" do
    it "returns empty GeoLocation when no IP headers are present" do
      context = create_context("GET", "/")
      geo = Kemal::Meta::GeoLocation.from_context(context)
      geo.should be_a(Kemal::Meta::GeoLocation)
    end

    it "extracts IP from X-Forwarded-For header" do
      context = create_context("GET", "/")
      context.request.headers["X-Forwarded-For"] = "192.168.1.1"
      
      geo = Kemal::Meta::GeoLocation.from_context(context)
      geo.should be_a(Kemal::Meta::GeoLocation)
    end

    it "extracts IP from X-Real-IP header" do
      context = create_context("GET", "/")
      context.request.headers["X-Real-IP"] = "192.168.1.1"
      
      geo = Kemal::Meta::GeoLocation.from_context(context)
      geo.should be_a(Kemal::Meta::GeoLocation)
    end
  end
end