# frozen_string_literal: true

require "cgi"
require "json"
require "set"

module ContentIdentity
  MANAGED_ROOTS = %w[content resume apps code].freeze
  UUID_V4 = /\A[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\z/
  RESERVED_PREFIX = "/pages/"

  class AliasRedirect < Jekyll::PageWithoutAFile
    def initialize(site, alias_path, canonical_path)
      super(site, site.source, "", "content-identity-redirect.html")

      canonical_url = "#{site.config["url"]}#{site.baseurl}#{canonical_path}"
      escaped_url = CGI.escapeHTML(canonical_url)
      javascript_url = JSON.generate(canonical_path)

      @data = {
        "layout" => nil,
        "permalink" => alias_path,
        "sitemap" => false
      }
      @content = <<~HTML
        <!doctype html>
        <html lang="en">
          <head>
            <meta charset="utf-8">
            <meta name="robots" content="noindex">
            <link rel="canonical" href="#{escaped_url}">
            <meta http-equiv="refresh" content="0; url=#{escaped_url}">
            <title>Redirecting…</title>
          </head>
          <body>
            <p>This page has moved to <a href="#{escaped_url}">#{escaped_url}</a>.</p>
            <script>window.location.replace(#{javascript_url});</script>
          </body>
        </html>
      HTML
    end
  end

  class Generator < Jekyll::Generator
    safe true
    priority :highest

    def generate(site)
      discard_unpublished_code_assets(site)

      pages = site.pages.select { |page| managed_page?(page) }
      validate_and_route(site, pages)
    end

    private

    def discard_unpublished_code_assets(site)
      site.static_files.reject! do |file|
        file.relative_path.start_with?("/code/")
      end
    end

    def managed_page?(page)
      root = page.relative_path.sub(%r{\A/}, "").split("/", 2).first
      MANAGED_ROOTS.include?(root)
    end

    def validate_and_route(site, pages)
      ids = Set.new
      aliases = Set.new
      outputs = existing_outputs(site, pages)
      redirects = []

      pages.each do |page|
        source = page.relative_path
        content_id = page.data["content_id"]
        page_aliases = page.data["aliases"]

        unless content_id.is_a?(String) && UUID_V4.match?(content_id)
          raise Jekyll::Errors::FatalException,
                "#{source}: content_id must be a lowercase UUIDv4"
        end
        unless ids.add?(content_id)
          raise Jekyll::Errors::FatalException,
                "#{source}: duplicate content_id #{content_id}"
        end
        unless page_aliases.is_a?(Array) && !page_aliases.empty?
          raise Jekyll::Errors::FatalException,
                "#{source}: aliases must be a non-empty list"
        end

        canonical_path = "#{RESERVED_PREFIX}#{content_id}/"
        register_output!(outputs, canonical_path, source)
        page.data["permalink"] = canonical_path

        page_aliases.each do |alias_path|
          validate_alias!(source, alias_path)
          unless aliases.add?(alias_path)
            raise Jekyll::Errors::FatalException,
                  "#{source}: duplicate alias #{alias_path}"
          end

          register_output!(outputs, alias_path, source)
          redirects << AliasRedirect.new(site, alias_path, canonical_path)
        end
      end

      site.pages.concat(redirects)
    end

    def existing_outputs(site, managed_pages)
      managed = managed_pages.to_set
      outputs = {}

      site.pages.reject { |page| managed.include?(page) }.each do |page|
        outputs[relative_destination(site, page)] = page.relative_path
      end
      site.static_files.each do |file|
        outputs[relative_destination(site, file)] = file.relative_path
      end

      outputs
    end

    def relative_destination(site, item)
      item.destination(site.dest).delete_prefix("#{site.dest}/")
    end

    def register_output!(outputs, route, source)
      output = route_output(route)
      owner = outputs[output]
      if owner
        raise Jekyll::Errors::FatalException,
              "#{source}: route #{route} collides with #{owner} at #{output}"
      end

      outputs[output] = source
    end

    def route_output(route)
      path = route.delete_prefix("/")
      return "index.html" if path.empty?
      return "#{path}index.html" if path.end_with?("/")
      return path unless File.extname(path).empty?

      "#{path}.html"
    end

    def validate_alias!(source, alias_path)
      valid = alias_path.is_a?(String) &&
              alias_path.start_with?("/") &&
              !alias_path.start_with?("//") &&
              !alias_path.include?("..") &&
              !alias_path.include?("?") &&
              !alias_path.include?("#") &&
              !alias_path.start_with?(RESERVED_PREFIX)
      return if valid

      raise Jekyll::Errors::FatalException,
            "#{source}: invalid or reserved alias #{alias_path.inspect}"
    end
  end
end
