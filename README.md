# Spotify ↔ YouTube Music Song/Playlist Syncer

## Project Overview

A Ruby on Rails application that bidirectionally syncs playlists, liked songs,
and albums between Spotify and YouTube Music.

- Using background processing (Sidekiq) for handling large-scale data operations
- API integrations with rate limiting, error handling, and retries
- Data synchronization logic similar to their property data ingestion
- Service-oriented architecture that's clean, testable, and maintainable
- SQLite & Redis for persistence and job queuing
- Efficient batch processing for handling thousands of songs/playlists

## Core Features

1. OAuth Authentication

    - Spotify OAuth 2.0 integration
    - YouTube Music OAuth 2.0 integration
    - Token refresh handling
    - Multi-account support

2. Sync Operations (Bidirectional)

    - Playlists: Create, update, delete playlists on both platforms
    - Liked Songs: Sync liked/favorited tracks
    - Playlist Contents: Match songs across platforms using fuzzy matching
    - Conflict Resolution: Configurable merge strategies
    (source of truth, most recent, manual)

3. Background Processing

    - Scheduled syncs (every X hours)
    - Manual trigger via Rake task
    - Incremental syncs (only changes since last sync)
    - Full resync option

4. Intelligent Song Matching

    - ISRC song code (if available)
    - Exact match: "artist - title"
    - Fuzzy match with 85% similarity
    - shazam-like algorithm
    - Cache match results to avoid repeated API calls
    - Handle songs unavailable on one platform by adding them to a log file

5. Monitoring & Logging

    - Sync status tracking
    - Error reporting and retry logic
    - Metrics: songs synced, API calls made, time taken
    - Database for audit trail
