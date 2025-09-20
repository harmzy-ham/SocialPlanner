
;; title: SocialPlanner
;; version: 1.0.0
;; summary: A collaborative voting platform for community event organization and venue selection
;; description: This contract allows users to create events, propose venues, and vote on their preferred options

;; Error constants
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-ALREADY-EXISTS (err u409))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-VOTING-CLOSED (err u403))
(define-constant ERR-ALREADY-VOTED (err u402))

;; Data variables
(define-data-var event-id-counter uint u0)
(define-data-var venue-id-counter uint u0)

;; Data maps
(define-map events
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    organizer: principal,
    voting-deadline: uint,
    is-active: bool,
    created-at: uint
  }
)

(define-map venues
  uint
  {
    event-id: uint,
    name: (string-ascii 100),
    description: (string-ascii 300),
    location: (string-ascii 200),
    proposer: principal,
    vote-count: uint,
    created-at: uint
  }
)

(define-map event-votes
  {event-id: uint, voter: principal, venue-id: uint}
  bool
)

(define-map user-votes
  {event-id: uint, voter: principal}
  uint
)

;; Public functions

;; Create a new event
(define-public (create-event (title (string-ascii 100)) (description (string-ascii 500)) (voting-deadline uint))
  (let ((event-id (+ (var-get event-id-counter) u1)))
    (begin
      (asserts! (> (len title) u0) ERR-INVALID-INPUT)
      (asserts! (> voting-deadline block-height) ERR-INVALID-INPUT)

      (map-set events event-id {
        title: title,
        description: description,
        organizer: tx-sender,
        voting-deadline: voting-deadline,
        is-active: true,
        created-at: block-height
      })

      (var-set event-id-counter event-id)
      (ok event-id)
    )
  )
)

;; Propose a venue for an event
(define-public (propose-venue (event-id uint) (name (string-ascii 100)) (description (string-ascii 300)) (location (string-ascii 200)))
  (let ((venue-id (+ (var-get venue-id-counter) u1))
        (event-data (unwrap! (map-get? events event-id) ERR-NOT-FOUND)))
    (begin
      (asserts! (> (len name) u0) ERR-INVALID-INPUT)
      (asserts! (> (len location) u0) ERR-INVALID-INPUT)
      (asserts! (get is-active event-data) ERR-VOTING-CLOSED)
      (asserts! (< block-height (get voting-deadline event-data)) ERR-VOTING-CLOSED)

      (map-set venues venue-id {
        event-id: event-id,
        name: name,
        description: description,
        location: location,
        proposer: tx-sender,
        vote-count: u0,
        created-at: block-height
      })

      (var-set venue-id-counter venue-id)
      (ok venue-id)
    )
  )
)

;; Vote for a venue
(define-public (vote-for-venue (event-id uint) (venue-id uint))
  (let ((event-data (unwrap! (map-get? events event-id) ERR-NOT-FOUND))
        (venue-data (unwrap! (map-get? venues venue-id) ERR-NOT-FOUND))
        (existing-vote (map-get? user-votes {event-id: event-id, voter: tx-sender})))
    (begin
      ;; Validate event and venue
      (asserts! (get is-active event-data) ERR-VOTING-CLOSED)
      (asserts! (< block-height (get voting-deadline event-data)) ERR-VOTING-CLOSED)
      (asserts! (is-eq (get event-id venue-data) event-id) ERR-INVALID-INPUT)

      ;; Check if user already voted
      (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)

      ;; Record the vote
      (map-set event-votes {event-id: event-id, voter: tx-sender, venue-id: venue-id} true)
      (map-set user-votes {event-id: event-id, voter: tx-sender} venue-id)

      ;; Update venue vote count
      (map-set venues venue-id
        (merge venue-data {vote-count: (+ (get vote-count venue-data) u1)})
      )

      (ok true)
    )
  )
)

;; Change vote (allows users to change their vote before deadline)
(define-public (change-vote (event-id uint) (new-venue-id uint))
  (let ((event-data (unwrap! (map-get? events event-id) ERR-NOT-FOUND))
        (new-venue-data (unwrap! (map-get? venues new-venue-id) ERR-NOT-FOUND))
        (old-venue-id (unwrap! (map-get? user-votes {event-id: event-id, voter: tx-sender}) ERR-NOT-FOUND))
        (old-venue-data (unwrap! (map-get? venues old-venue-id) ERR-NOT-FOUND)))
    (begin
      ;; Validate event and venue
      (asserts! (get is-active event-data) ERR-VOTING-CLOSED)
      (asserts! (< block-height (get voting-deadline event-data)) ERR-VOTING-CLOSED)
      (asserts! (is-eq (get event-id new-venue-data) event-id) ERR-INVALID-INPUT)
      (asserts! (not (is-eq old-venue-id new-venue-id)) ERR-INVALID-INPUT)

      ;; Remove old vote
      (map-delete event-votes {event-id: event-id, voter: tx-sender, venue-id: old-venue-id})
      (map-set venues old-venue-id
        (merge old-venue-data {vote-count: (- (get vote-count old-venue-data) u1)})
      )

      ;; Add new vote
      (map-set event-votes {event-id: event-id, voter: tx-sender, venue-id: new-venue-id} true)
      (map-set user-votes {event-id: event-id, voter: tx-sender} new-venue-id)
      (map-set venues new-venue-id
        (merge new-venue-data {vote-count: (+ (get vote-count new-venue-data) u1)})
      )

      (ok true)
    )
  )
)

;; Close event (only organizer can close)
(define-public (close-event (event-id uint))
  (let ((event-data (unwrap! (map-get? events event-id) ERR-NOT-FOUND)))
    (begin
      (asserts! (is-eq tx-sender (get organizer event-data)) ERR-UNAUTHORIZED)
      (asserts! (get is-active event-data) ERR-VOTING-CLOSED)

      (map-set events event-id
        (merge event-data {is-active: false})
      )

      (ok true)
    )
  )
)

;; Read-only functions

;; Get event details
(define-read-only (get-event (event-id uint))
  (map-get? events event-id)
)

;; Get venue details
(define-read-only (get-venue (venue-id uint))
  (map-get? venues venue-id)
)

;; Get user's vote for an event
(define-read-only (get-user-vote (event-id uint) (voter principal))
  (map-get? user-votes {event-id: event-id, voter: voter})
)

;; Check if user has voted for a specific venue
(define-read-only (has-voted-for-venue (event-id uint) (voter principal) (venue-id uint))
  (is-some (map-get? event-votes {event-id: event-id, voter: voter, venue-id: venue-id}))
)

;; Get current event ID counter
(define-read-only (get-event-counter)
  (var-get event-id-counter)
)

;; Get current venue ID counter
(define-read-only (get-venue-counter)
  (var-get venue-id-counter)
)

;; Check if voting is still open for an event
(define-read-only (is-voting-open (event-id uint))
  (match (map-get? events event-id)
    event-data (and (get is-active event-data) (< block-height (get voting-deadline event-data)))
    false
  )
)
