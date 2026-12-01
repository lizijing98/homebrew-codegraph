#!/usr/bin/env ruby
# frozen_string_literal: true

# Sync Formula/codegraph.rb with the latest upstream CodeGraph release.
#
# Usage:
#   ruby scripts/bump-formula.rb            # latest release
#   ruby scripts/bump-formula.rb v1.2.3     # specific tag
#   TAG=v1.2.3 ruby scripts/bump-formula.rb
#
# The tag is read from GitHub's /releases/latest redirect (no API rate limit),
# and checksums come from the SHA256SUMS asset published with that release.

require "net/http"
require "uri"

REPO = "colbymchenry/codegraph"
ROOT = File.expand_path("..", __dir__)
FORMULA = File.join(ROOT, "Formula", "codegraph.rb")
TARGETS = %w[darwin-arm64 darwin-x64 linux-arm64 linux-x64].freeze

def follow(url, limit = 5)
  raise "too many redirects: #{url}" if limit.zero?

  uri = URI(url)
  response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
    http.get(uri.request_uri)
  end

  case response
  when Net::HTTPRedirection
    follow(response["location"], limit - 1)
  when Net::HTTPSuccess
    response.body
  else
    raise "request failed (#{response.code}): #{url}"
  end
end

def latest_tag
  uri = URI("https://github.com/#{REPO}/releases/latest")
  response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.head(uri) }
  location = response["location"]
  raise "no redirect from /releases/latest" unless location

  tag = location[%r{/releases/tag/([^/?#]+)}, 1]
  raise "cannot parse tag from #{location}" unless tag

  tag
end

tag = (ARGV[0] || ENV["TAG"]).to_s.strip
tag = latest_tag if tag.empty?
version = tag.delete_prefix("v")

sums = follow("https://github.com/#{REPO}/releases/download/#{tag}/SHA256SUMS")
hashes = {}
sums.each_line do |line|
  sha, name = line.strip.split(/\s+/, 2)
  next if sha.nil? || name.nil?

  target = TARGETS.find { |candidate| name == "codegraph-#{candidate}.tar.gz" }
  hashes[target] = sha if target
end

missing = TARGETS - hashes.keys
raise "SHA256SUMS is missing: #{missing.join(", ")}" unless missing.empty?

original = File.read(FORMULA)
updated = original.dup

version_pattern = /^(  version ")[^"]+(" # CODEGRAPH_VERSION\s*)$/
raise "version marker not found in #{FORMULA}" unless updated.match?(version_pattern)

updated = updated.sub(version_pattern, "\\1#{version}\\2")

TARGETS.each do |target|
  marker = "CODEGRAPH_SHA_#{target.tr('-', '_')}"
  pattern = /^(      sha256 ")[^"]+(" # #{Regexp.escape(marker)}\s*)$/
  raise "marker not found: #{marker}" unless updated.match?(pattern)

  updated = updated.sub(pattern, "\\1#{hashes[target]}\\2")
end

if updated == original
  puts "Formula is already at #{version}"
else
  File.write(FORMULA, updated)
  puts "Updated Formula/codegraph.rb to #{version}"
end
