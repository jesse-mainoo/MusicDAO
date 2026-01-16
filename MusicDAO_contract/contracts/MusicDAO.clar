;; title: MusicDAO
;; version: 1.0.0
;; summary: Fan-driven music governance protocol
;; description: Enables collaborative playlist creation and token-weighted song ranking
;;              with automated reward distribution to creators.

;; ============================================
;; TRAITS
;; ============================================

;; ============================================
;; TOKEN DEFINITIONS
;; ============================================

;; Governance token for voting and rewards
(define-fungible-token music-token)

;; ============================================
;; CONSTANTS
;; ============================================

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-SONG-NOT-FOUND (err u101))
(define-constant ERR-PLAYLIST-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-INSUFFICIENT-TOKENS (err u104))
(define-constant ERR-INVALID-AMOUNT (err u105))
(define-constant ERR-SONG-ALREADY-IN-PLAYLIST (err u106))
(define-constant ERR-CREATOR-NOT-FOUND (err u107))
(define-constant ERR-PLAYLIST-FULL (err u108))
(define-constant ERR-INVALID-SONG-ID (err u109))
(define-constant ERR-INVALID-PLAYLIST-ID (err u110))

;; Protocol constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-PLAYLIST-SIZE u100)
(define-constant INITIAL-TOKEN-SUPPLY u1000000000000) ;; 1 trillion tokens
(define-constant REWARD-POOL-PERCENTAGE u10) ;; 10% of votes go to reward pool

;; ============================================
;; DATA VARIABLES
;; ============================================

;; Counter for song IDs
(define-data-var song-id-counter uint u0)

;; Counter for playlist IDs
(define-data-var playlist-id-counter uint u0)

;; Total reward pool available for distribution
(define-data-var reward-pool uint u0)

;; ============================================
;; DATA MAPS
;; ============================================

;; Song registry: song-id -> song details
(define-map songs
    uint
    {
        creator: principal,
        title: (string-utf8 100),
        artist: (string-utf8 100),
        uri: (string-utf8 256),
        total-votes: uint,
        created-at: uint,
        active: bool
    }
)

;; Playlist registry: playlist-id -> playlist details
(define-map playlists
    uint
    {
        owner: principal,
        name: (string-utf8 100),
        description: (string-utf8 256),
        song-count: uint,
        created-at: uint,
        active: bool
    }
)

;; Playlist songs: {playlist-id, position} -> song-id
(define-map playlist-songs
    { playlist-id: uint, position: uint }
    uint
)

;; Track if a song is in a playlist: {playlist-id, song-id} -> bool
(define-map song-in-playlist
    { playlist-id: uint, song-id: uint }
    bool
)

;; User votes per song: {voter, song-id} -> vote amount
(define-map user-votes
    { voter: principal, song-id: uint }
    uint
)

;; Creator profiles and accumulated rewards
(define-map creator-profiles
    principal
    {
        total-songs: uint,
        total-votes-received: uint,
        pending-rewards: uint,
        claimed-rewards: uint
    }
)

;; Token balances staked for governance
(define-map staked-balances
    principal
    uint
)

;; ============================================
;; PRIVATE FUNCTIONS
;; ============================================

;; Check if caller is contract owner
(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT-OWNER)
)

;; Get or create creator profile
(define-private (get-or-create-creator-profile (creator principal))
    (default-to
        {
            total-songs: u0,
            total-votes-received: u0,
            pending-rewards: u0,
            claimed-rewards: u0
        }
        (map-get? creator-profiles creator)
    )
)

;; Calculate reward amount from votes
(define-private (calculate-reward (vote-amount uint))
    (/ (* vote-amount REWARD-POOL-PERCENTAGE) u100)
)

;; ============================================
;; PUBLIC FUNCTIONS
;; ============================================

;; Mint initial tokens (only contract owner)
(define-public (mint-tokens (recipient principal) (amount uint))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (ft-mint? music-token amount recipient)
    )
)

;; Transfer tokens
(define-public (transfer-tokens (amount uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (ft-transfer? music-token amount sender recipient)
    )
)

;; Stake tokens for governance voting power
(define-public (stake-tokens (amount uint))
    (let
        (
            (current-stake (default-to u0 (map-get? staked-balances tx-sender)))
        )
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (try! (ft-transfer? music-token amount tx-sender (as-contract tx-sender)))
        (map-set staked-balances tx-sender (+ current-stake amount))
        (ok true)
    )
)

;; Unstake tokens
(define-public (unstake-tokens (amount uint))
    (let
        (
            (current-stake (default-to u0 (map-get? staked-balances tx-sender)))
        )
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (asserts! (>= current-stake amount) ERR-INSUFFICIENT-TOKENS)
        (try! (as-contract (ft-transfer? music-token amount tx-sender tx-sender)))
        (map-set staked-balances tx-sender (- current-stake amount))
        (ok true)
    )
)

;; Register a new song
(define-public (register-song (title (string-utf8 100)) (artist (string-utf8 100)) (uri (string-utf8 256)))
    (let
        (
            (new-song-id (+ (var-get song-id-counter) u1))
            (creator-profile (get-or-create-creator-profile tx-sender))
        )
        ;; Create the song
        (map-set songs new-song-id
            {
                creator: tx-sender,
                title: title,
                artist: artist,
                uri: uri,
                total-votes: u0,
                created-at: stacks-block-height,
                active: true
            }
        )
        ;; Update creator profile
        (map-set creator-profiles tx-sender
            (merge creator-profile { total-songs: (+ (get total-songs creator-profile) u1) })
        )
        ;; Increment counter
        (var-set song-id-counter new-song-id)
        (ok new-song-id)
    )
)

;; Create a new playlist
(define-public (create-playlist (name (string-utf8 100)) (description (string-utf8 256)))
    (let
        (
            (new-playlist-id (+ (var-get playlist-id-counter) u1))
        )
        (map-set playlists new-playlist-id
            {
                owner: tx-sender,
                name: name,
                description: description,
                song-count: u0,
                created-at: stacks-block-height,
                active: true
            }
        )
        (var-set playlist-id-counter new-playlist-id)
        (ok new-playlist-id)
    )
)

;; Add song to playlist
(define-public (add-song-to-playlist (playlist-id uint) (song-id uint))
    (let
        (
            (playlist (unwrap! (map-get? playlists playlist-id) ERR-PLAYLIST-NOT-FOUND))
            (song (unwrap! (map-get? songs song-id) ERR-SONG-NOT-FOUND))
            (current-count (get song-count playlist))
            (already-in-playlist (default-to false (map-get? song-in-playlist { playlist-id: playlist-id, song-id: song-id })))
        )
        ;; Verify ownership
        (asserts! (is-eq (get owner playlist) tx-sender) ERR-NOT-AUTHORIZED)
        ;; Check playlist capacity
        (asserts! (< current-count MAX-PLAYLIST-SIZE) ERR-PLAYLIST-FULL)
        ;; Check song not already in playlist
        (asserts! (not already-in-playlist) ERR-SONG-ALREADY-IN-PLAYLIST)
        ;; Add song to playlist
        (map-set playlist-songs { playlist-id: playlist-id, position: current-count } song-id)
        (map-set song-in-playlist { playlist-id: playlist-id, song-id: song-id } true)
        ;; Update playlist count
        (map-set playlists playlist-id
            (merge playlist { song-count: (+ current-count u1) })
        )
        (ok true)
    )
)

;; Vote for a song (token-weighted voting)
(define-public (vote-for-song (song-id uint) (vote-amount uint))
    (let
        (
            (song (unwrap! (map-get? songs song-id) ERR-SONG-NOT-FOUND))
            (voter-stake (default-to u0 (map-get? staked-balances tx-sender)))
            (existing-votes (default-to u0 (map-get? user-votes { voter: tx-sender, song-id: song-id })))
            (creator (get creator song))
            (creator-profile (get-or-create-creator-profile creator))
            (reward-amount (calculate-reward vote-amount))
        )
        ;; Verify user has enough staked tokens
        (asserts! (>= voter-stake vote-amount) ERR-INSUFFICIENT-TOKENS)
        (asserts! (> vote-amount u0) ERR-INVALID-AMOUNT)

        ;; Record vote
        (map-set user-votes { voter: tx-sender, song-id: song-id } (+ existing-votes vote-amount))

        ;; Update song total votes
        (map-set songs song-id
            (merge song { total-votes: (+ (get total-votes song) vote-amount) })
        )

        ;; Update creator rewards
        (map-set creator-profiles creator
            (merge creator-profile
                {
                    total-votes-received: (+ (get total-votes-received creator-profile) vote-amount),
                    pending-rewards: (+ (get pending-rewards creator-profile) reward-amount)
                }
            )
        )

        ;; Update reward pool
        (var-set reward-pool (+ (var-get reward-pool) reward-amount))

        (ok true)
    )
)

;; Claim creator rewards
(define-public (claim-rewards)
    (let
        (
            (creator-profile (unwrap! (map-get? creator-profiles tx-sender) ERR-CREATOR-NOT-FOUND))
            (pending (get pending-rewards creator-profile))
        )
        (asserts! (> pending u0) ERR-INVALID-AMOUNT)

        ;; Transfer rewards from contract
        (try! (as-contract (ft-transfer? music-token pending tx-sender tx-sender)))

        ;; Update creator profile
        (map-set creator-profiles tx-sender
            (merge creator-profile
                {
                    pending-rewards: u0,
                    claimed-rewards: (+ (get claimed-rewards creator-profile) pending)
                }
            )
        )

        ;; Update reward pool
        (var-set reward-pool (- (var-get reward-pool) pending))

        (ok pending)
    )
)

;; Deactivate a song (only creator)
(define-public (deactivate-song (song-id uint))
    (let
        (
            (song (unwrap! (map-get? songs song-id) ERR-SONG-NOT-FOUND))
        )
        (asserts! (is-eq (get creator song) tx-sender) ERR-NOT-AUTHORIZED)
        (map-set songs song-id (merge song { active: false }))
        (ok true)
    )
)

;; Deactivate a playlist (only owner)
(define-public (deactivate-playlist (playlist-id uint))
    (let
        (
            (playlist (unwrap! (map-get? playlists playlist-id) ERR-PLAYLIST-NOT-FOUND))
        )
        (asserts! (is-eq (get owner playlist) tx-sender) ERR-NOT-AUTHORIZED)
        (map-set playlists playlist-id (merge playlist { active: false }))
        (ok true)
    )
)

;; ============================================
;; READ-ONLY FUNCTIONS
;; ============================================

;; Get song details
(define-read-only (get-song (song-id uint))
    (map-get? songs song-id)
)

;; Get playlist details
(define-read-only (get-playlist (playlist-id uint))
    (map-get? playlists playlist-id)
)

;; Get song at playlist position
(define-read-only (get-playlist-song (playlist-id uint) (position uint))
    (map-get? playlist-songs { playlist-id: playlist-id, position: position })
)

;; Check if song is in playlist
(define-read-only (is-song-in-playlist (playlist-id uint) (song-id uint))
    (default-to false (map-get? song-in-playlist { playlist-id: playlist-id, song-id: song-id }))
)

;; Get user's vote for a song
(define-read-only (get-user-vote (voter principal) (song-id uint))
    (default-to u0 (map-get? user-votes { voter: voter, song-id: song-id }))
)

;; Get creator profile
(define-read-only (get-creator-profile (creator principal))
    (map-get? creator-profiles creator)
)

;; Get staked balance
(define-read-only (get-staked-balance (account principal))
    (default-to u0 (map-get? staked-balances account))
)

;; Get token balance
(define-read-only (get-token-balance (account principal))
    (ft-get-balance music-token account)
)

;; Get total song count
(define-read-only (get-total-songs)
    (var-get song-id-counter)
)

;; Get total playlist count
(define-read-only (get-total-playlists)
    (var-get playlist-id-counter)
)

;; Get reward pool balance
(define-read-only (get-reward-pool)
    (var-get reward-pool)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    CONTRACT-OWNER
)
