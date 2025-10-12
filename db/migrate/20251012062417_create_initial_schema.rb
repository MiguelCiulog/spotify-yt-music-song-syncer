class CreateInitialSchema < ActiveRecord::Migration[8.0]
  def change
    # Users table - stores OAuth tokens
    create_table :users do |t|
      t.string :email
      t.string :name

      # Spotify OAuth
      t.string :spotify_access_token
      t.string :spotify_refresh_token
      t.datetime :spotify_token_expires_at

      # YouTube Music OAuth
      t.string :youtube_access_token
      t.string :youtube_refresh_token
      t.datetime :youtube_token_expires_at

      # Sync preferences
      t.string :conflict_resolution_strategy, default: 'most_recent' # most_recent, spotify_priority, youtube_priority
      t.boolean :auto_sync_enabled, default: true
      t.integer :sync_interval_hours, default: 6

      t.timestamps
    end

    add_index :users, :email, unique: true

    # Playlists table
    create_table :playlists do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.string :platform # 'spotify' or 'youtube_music'
      t.string :platform_id # External ID from platform
      t.string :sync_pair_id # UUID to link matching playlists across platforms
      t.boolean :is_liked_songs, default: false
      t.integer :track_count, default: 0
      t.datetime :last_synced_at
      t.json :metadata, default: {} # Store additional platform-specific data

      t.timestamps
    end

    add_index :playlists, [ :user_id, :platform, :platform_id ], unique: true
    add_index :playlists, :sync_pair_id
    add_index :playlists, :platform

    # Tracks table - normalized representation
    create_table :tracks do |t|
      t.string :title
      t.string :artist
      t.string :album
      t.integer :duration_ms
      t.string :isrc # International Standard Recording Code
      t.string :spotify_id
      t.string :youtube_music_id
      t.json :metadata, default: {}

      t.timestamps
    end

    add_index :tracks, :spotify_id, unique: true, where: "spotify_id IS NOT NULL"
    add_index :tracks, :youtube_music_id, unique: true, where: "youtube_music_id IS NOT NULL"
    add_index :tracks, :isrc, where: "isrc IS NOT NULL"
    add_index :tracks, [ :artist, :title ]

    # Join table for playlists and tracks
    create_table :playlist_tracks do |t|
      t.references :playlist, null: false, foreign_key: true
      t.references :track, null: false, foreign_key: true
      t.integer :position # Track order in playlist
      t.datetime :added_at

      t.timestamps
    end

    add_index :playlist_tracks, [ :playlist_id, :track_id ], unique: true
    add_index :playlist_tracks, [ :playlist_id, :position ]

    # Sync jobs - tracks sync operations
    create_table :sync_jobs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :sync_type # 'full', 'incremental', 'playlist'
      t.string :status # 'pending', 'running', 'completed', 'failed'
      t.string :direction # 'spotify_to_youtube', 'youtube_to_spotify', 'bidirectional'
      t.datetime :started_at
      t.datetime :completed_at
      t.integer :tracks_synced, default: 0
      t.integer :tracks_failed, default: 0
      t.integer :playlists_synced, default: 0
      t.json :error_details, default: []
      t.json :stats, default: {}

      t.timestamps
    end

    add_index :sync_jobs, [ :user_id, :status ]
    add_index :sync_jobs, :created_at

    # Sync logs - detailed audit trail
    create_table :sync_logs do |t|
      t.references :sync_job, null: false, foreign_key: true
      t.references :playlist, foreign_key: true
      t.references :track, foreign_key: true
      t.string :action # 'created', 'updated', 'deleted', 'matched', 'failed'
      t.string :platform
      t.text :message
      t.json :details, default: {}

      t.timestamps
    end

    add_index :sync_logs, [ :sync_job_id, :action ]
    add_index :sync_logs, :created_at

    # Track matches - cache song matches between platforms
    create_table :track_matches do |t|
      t.string :spotify_id
      t.string :youtube_music_id
      t.float :match_confidence # 0.0 to 1.0
      t.string :match_method # 'isrc', 'algorithm', 'fuzzy'
      t.boolean :verified, default: false # User confirmed match
      t.json :match_details, default: {}

      t.timestamps
    end

    add_index :track_matches, [ :spotify_id, :youtube_music_id ], unique: true
    add_index :track_matches, :match_confidence
    add_index :track_matches, :verified
  end
end
