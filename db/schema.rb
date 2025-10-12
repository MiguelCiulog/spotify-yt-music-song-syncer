# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_10_12_062417) do
  create_table "playlist_tracks", force: :cascade do |t|
    t.integer "playlist_id", null: false
    t.integer "track_id", null: false
    t.integer "position"
    t.datetime "added_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["playlist_id", "position"], name: "index_playlist_tracks_on_playlist_id_and_position"
    t.index ["playlist_id", "track_id"], name: "index_playlist_tracks_on_playlist_id_and_track_id", unique: true
    t.index ["playlist_id"], name: "index_playlist_tracks_on_playlist_id"
    t.index ["track_id"], name: "index_playlist_tracks_on_track_id"
  end

  create_table "playlists", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name"
    t.text "description"
    t.string "platform"
    t.string "platform_id"
    t.string "sync_pair_id"
    t.boolean "is_liked_songs", default: false
    t.integer "track_count", default: 0
    t.datetime "last_synced_at"
    t.json "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["platform"], name: "index_playlists_on_platform"
    t.index ["sync_pair_id"], name: "index_playlists_on_sync_pair_id"
    t.index ["user_id", "platform", "platform_id"], name: "index_playlists_on_user_id_and_platform_and_platform_id", unique: true
    t.index ["user_id"], name: "index_playlists_on_user_id"
  end

  create_table "sync_jobs", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "sync_type"
    t.string "status"
    t.string "direction"
    t.datetime "started_at"
    t.datetime "completed_at"
    t.integer "tracks_synced", default: 0
    t.integer "tracks_failed", default: 0
    t.integer "playlists_synced", default: 0
    t.json "error_details", default: []
    t.json "stats", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_sync_jobs_on_created_at"
    t.index ["user_id", "status"], name: "index_sync_jobs_on_user_id_and_status"
    t.index ["user_id"], name: "index_sync_jobs_on_user_id"
  end

  create_table "sync_logs", force: :cascade do |t|
    t.integer "sync_job_id", null: false
    t.integer "playlist_id"
    t.integer "track_id"
    t.string "action"
    t.string "platform"
    t.text "message"
    t.json "details", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_sync_logs_on_created_at"
    t.index ["playlist_id"], name: "index_sync_logs_on_playlist_id"
    t.index ["sync_job_id", "action"], name: "index_sync_logs_on_sync_job_id_and_action"
    t.index ["sync_job_id"], name: "index_sync_logs_on_sync_job_id"
    t.index ["track_id"], name: "index_sync_logs_on_track_id"
  end

  create_table "track_matches", force: :cascade do |t|
    t.string "spotify_id"
    t.string "youtube_music_id"
    t.float "match_confidence"
    t.string "match_method"
    t.boolean "verified", default: false
    t.json "match_details", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["match_confidence"], name: "index_track_matches_on_match_confidence"
    t.index ["spotify_id", "youtube_music_id"], name: "index_track_matches_on_spotify_id_and_youtube_music_id", unique: true
    t.index ["verified"], name: "index_track_matches_on_verified"
  end

  create_table "tracks", force: :cascade do |t|
    t.string "title"
    t.string "artist"
    t.string "album"
    t.integer "duration_ms"
    t.string "isrc"
    t.string "spotify_id"
    t.string "youtube_music_id"
    t.json "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["artist", "title"], name: "index_tracks_on_artist_and_title"
    t.index ["isrc"], name: "index_tracks_on_isrc", where: "isrc IS NOT NULL"
    t.index ["spotify_id"], name: "index_tracks_on_spotify_id", unique: true, where: "spotify_id IS NOT NULL"
    t.index ["youtube_music_id"], name: "index_tracks_on_youtube_music_id", unique: true, where: "youtube_music_id IS NOT NULL"
  end

  create_table "users", force: :cascade do |t|
    t.string "email"
    t.string "name"
    t.string "spotify_access_token"
    t.string "spotify_refresh_token"
    t.datetime "spotify_token_expires_at"
    t.string "youtube_access_token"
    t.string "youtube_refresh_token"
    t.datetime "youtube_token_expires_at"
    t.string "conflict_resolution_strategy", default: "most_recent"
    t.boolean "auto_sync_enabled", default: true
    t.integer "sync_interval_hours", default: 6
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "playlist_tracks", "playlists"
  add_foreign_key "playlist_tracks", "tracks"
  add_foreign_key "playlists", "users"
  add_foreign_key "sync_jobs", "users"
  add_foreign_key "sync_logs", "playlists"
  add_foreign_key "sync_logs", "sync_jobs"
  add_foreign_key "sync_logs", "tracks"
end
