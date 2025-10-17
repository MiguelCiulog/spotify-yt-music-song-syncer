# frozen_string_literal: true

require 'httparty'
require 'json'
require 'dotenv/load'

module YouTubeMusic
  class Error < StandardError; end
  class AuthenticationError < Error; end
  class NotFoundError < Error; end

  class Client
    include HTTParty
    base_uri 'https://music.youtube.com/youtubei/v1'

    def initialize(cookies: nil)
      @cookies = cookies || load_cookies_from_env
      @headers = {
        'Content-Type' => 'application/json',
        'User-Agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        'X-Goog-AuthUser' => '0',
        'x-origin' => 'https://music.youtube.com'
      }
      @context = build_context
    end

    # Search for songs on YouTube Music
    def search(query, limit: 20)
      raise ArgumentError, 'Query cannot be empty' if query.nil? || query.empty?

      payload = {
        context: @context,
        query: query,
        params: 'EgWKAQIIAWoKEAoQAxAEEAkQBQ%3D%3D' # Filter for songs
      }

      response = self.class.post(
        '/search',
        headers: @headers,
        cookies: @cookies,
        body: payload.to_json,
        query: { key: 'AIzaSyC9XL3ZjWddXya6X74dJoCTL-WEYFDNX30' }
      )

      puts response.request.inspect

      handle_response(response)
      parse_search_results(response, limit)
    end

    # Find user's playlists
    def find_playlists
      raise AuthenticationError, 'Authentication required' unless authenticated?

      payload = {
        context: @context
      }

      response = self.class.post(
        '/browse',
        headers: @headers,
        cookies: @cookies,
        body: payload.to_json,
        query: {
          key: 'AIzaSyC9XL3ZjWddXya6X74dJoCTL-WEYFDNX30',
          browseId: 'FEmusic_liked_playlists'
        }
      )

      handle_response(response)
      parse_playlists(response)
    end

    private

    def load_cookies_from_env
      cookies = {}
      cookies['__Secure-1PSID'] = ENV['YT_MUSIC_PSID'] if ENV['YT_MUSIC_PSID']
      cookies['__Secure-1PAPISID'] = ENV['YT_MUSIC_PAPISID'] if ENV['YT_MUSIC_PAPISID']
      cookies['__Secure-3PSID'] = ENV['YT_MUSIC_3PSID'] if ENV['YT_MUSIC_3PSID']
      cookies['__Secure-3PAPISID'] = ENV['YT_MUSIC_3PAPISID'] if ENV['YT_MUSIC_3PAPISID']
      cookies.empty? ? nil : cookies
    end

    def authenticated?
      !@cookies.nil? && !@cookies.empty?
    end

    def build_context
      {
        client: {
          clientName: 'WEB_REMIX',
          clientVersion: '1.20231101.01.00',
          hl: 'en'
        }
      }
    end

    def handle_response(response)
      case response.code
      when 200..299
        response
      when 401
        raise AuthenticationError, 'Authentication failed'
      when 404
        raise NotFoundError, 'Resource not found'
      else
        raise Error, "Request failed: #{response.code} - #{response.message}"
      end
    end

    def parse_search_results(response, limit)
      results = []
      data = JSON.parse(response.body)

      contents = data.dig('contents', 'tabbedSearchResultsRenderer', 'tabs', 0,
                          'tabRenderer', 'content', 'sectionListRenderer', 'contents')

      return results unless contents

      contents.each do |section|
        items = section.dig('musicShelfRenderer', 'contents')
        next unless items

        items.each do |item|
          break if results.size >= limit

          song = parse_song_item(item)
          results << song if song
        end
      end

      results
    end

    def parse_song_item(item)
      renderer = item['musicResponsiveListItemRenderer']
      return nil unless renderer

      video_id = renderer.dig('playlistItemData', 'videoId')
      return nil unless video_id

      columns = renderer['flexColumns'] || []
      title = extract_text(columns[0])
      artist = extract_text(columns[1])

      {
        video_id: video_id,
        title: title,
        artist: artist,
        duration: extract_duration(renderer)
      }
    end

    def extract_text(column)
      column.dig('musicResponsiveListItemFlexColumnRenderer', 'text', 'runs', 0, 'text')
    end

    def extract_duration(renderer)
      fixed_columns = renderer['fixedColumns'] || []
      fixed_columns.first&.dig('musicResponsiveListItemFixedColumnRenderer', 'text', 'runs', 0, 'text')
    end
  end
end
