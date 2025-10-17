# frozen_string_literal: true

require_relative 'lib/yt_music'

puts 'hello'

client = YouTubeMusic::Client.new(cookies: cookies)

results = client.search('Bohemian Rhapsody', limit: 5)

puts results.inspect
