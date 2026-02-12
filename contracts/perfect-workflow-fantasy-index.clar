;; perfect-workflow-fantasy-index
;; Measures hours spent watching productivity YouTube vs. actually producing anything
;; Calculates the fantasy index: optimization time divided by productive output time

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-division-by-zero (err u104))

;; Fantasy Index Thresholds
(define-constant fantasy-level-grounded u100)     ;; < 1.0 ratio - actually productive!
(define-constant fantasy-level-mild u200)         ;; 1.0-2.0 ratio - slight delusion
(define-constant fantasy-level-moderate u500)     ;; 2.0-5.0 ratio - living in fantasy
(define-constant fantasy-level-severe u1000)      ;; 5.0-10.0 ratio - complete delusion
;; > 10.0 ratio - transcendent fantasy realm

;; Data Variables
(define-data-var total-optimization-minutes uint u0)
(define-data-var total-productive-minutes uint u0)
(define-data-var total-users uint u0)
(define-data-var highest-fantasy-index uint u0)
(define-data-var most-delusional-user principal tx-sender)

;; Data Maps

;; Stores user productivity statistics
(define-map user-productivity-stats
  principal
  {
    total-optimization-time: uint,
    total-productive-time: uint,
    fantasy-index: uint,
    last-updated: uint,
    reality-check-count: uint
  }
)

;; Stores individual optimization sessions
(define-map optimization-sessions
  { user: principal, session-id: uint }
  {
    duration-minutes: uint,
    activity-type: (string-ascii 100),
    category: (string-ascii 50),
    block-height: uint
  }
)

;; Stores individual productive sessions
(define-map productive-sessions
  { user: principal, session-id: uint }
  {
    duration-minutes: uint,
    output-description: (string-ascii 100),
    category: (string-ascii 50),
    block-height: uint
  }
)

;; Stores session counters for each user
(define-map user-session-counters
  principal
  {
    optimization-count: uint,
    productive-count: uint
  }
)

;; Stores video watching statistics
(define-map user-video-stats
  principal
  {
    total-videos-watched: uint,
    total-watch-time-minutes: uint,
    favorite-channel: (string-ascii 50)
  }
)

;; Stores tool customization hours
(define-map user-customization-stats
  principal
  {
    total-tools-customized: uint,
    total-customization-hours: uint,
    most-customized-tool: (string-ascii 50)
  }
)

;; Private Functions

;; Calculate fantasy index (optimization time / productive time * 100)
(define-private (compute-fantasy-index (optimization-time uint) (productive-time uint))
  (if (is-eq productive-time u0)
    u999999  ;; Maximum fantasy if no productive time
    (/ (* optimization-time u100) productive-time)
  )
)

;; Update global statistics
(define-private (update-global-stats (user principal) (fantasy-index uint))
  (begin
    (if (> fantasy-index (var-get highest-fantasy-index))
      (begin
        (var-set highest-fantasy-index fantasy-index)
        (var-set most-delusional-user user)
      )
      true
    )
    true
  )
)

;; Get reality check message based on fantasy index
(define-private (get-reality-check-level (fantasy-index uint))
  (if (< fantasy-index fantasy-level-grounded)
    "Grounded - You're actually productive!"
    (if (< fantasy-index fantasy-level-mild)
      "Mild Fantasy - Slightly more planning than doing"
      (if (< fantasy-index fantasy-level-moderate)
        "Moderate Fantasy - Living in optimization land"
        (if (< fantasy-index fantasy-level-severe)
          "Severe Fantasy - Complete productivity delusion"
          "Transcendent Fantasy - You've achieved peak procrastination"
        )
      )
    )
  )
)

;; Public Functions

;; Log optimization time (watching videos, configuring tools, etc.)
(define-public (log-optimization-time
    (duration-minutes uint)
    (activity-type (string-ascii 100))
    (category (string-ascii 50))
  )
  (let
    (
      (user tx-sender)
      (stats (default-to 
        { total-optimization-time: u0, total-productive-time: u0, fantasy-index: u0, last-updated: u0, reality-check-count: u0 }
        (map-get? user-productivity-stats user)
      ))
      (counters (default-to 
        { optimization-count: u0, productive-count: u0 }
        (map-get? user-session-counters user)
      ))
      (new-opt-time (+ (get total-optimization-time stats) duration-minutes))
      (prod-time (get total-productive-time stats))
      (new-fantasy-index (compute-fantasy-index new-opt-time prod-time))
      (session-id (+ (get optimization-count counters) u1))
    )
    ;; Validate input
    (asserts! (> duration-minutes u0) err-invalid-input)
    (asserts! (> (len activity-type) u0) err-invalid-input)
    
    ;; Update user stats
    (map-set user-productivity-stats
      user
      {
        total-optimization-time: new-opt-time,
        total-productive-time: prod-time,
        fantasy-index: new-fantasy-index,
        last-updated: stacks-block-height,
        reality-check-count: (get reality-check-count stats)
      }
    )
    
    ;; Store optimization session
    (map-set optimization-sessions
      { user: user, session-id: session-id }
      {
        duration-minutes: duration-minutes,
        activity-type: activity-type,
        category: category,
        block-height: stacks-block-height
      }
    )
    
    ;; Update session counter
    (map-set user-session-counters
      user
      {
        optimization-count: session-id,
        productive-count: (get productive-count counters)
      }
    )
    
    ;; Update global stats
    (var-set total-optimization-minutes (+ (var-get total-optimization-minutes) duration-minutes))
    (update-global-stats user new-fantasy-index)
    
    (ok new-fantasy-index)
  )
)

;; Log productive time (actual work output)
(define-public (log-productive-time
    (duration-minutes uint)
    (output-description (string-ascii 100))
    (category (string-ascii 50))
  )
  (let
    (
      (user tx-sender)
      (stats (default-to 
        { total-optimization-time: u0, total-productive-time: u0, fantasy-index: u0, last-updated: u0, reality-check-count: u0 }
        (map-get? user-productivity-stats user)
      ))
      (counters (default-to 
        { optimization-count: u0, productive-count: u0 }
        (map-get? user-session-counters user)
      ))
      (opt-time (get total-optimization-time stats))
      (new-prod-time (+ (get total-productive-time stats) duration-minutes))
      (new-fantasy-index (compute-fantasy-index opt-time new-prod-time))
      (session-id (+ (get productive-count counters) u1))
    )
    ;; Validate input
    (asserts! (> duration-minutes u0) err-invalid-input)
    (asserts! (> (len output-description) u0) err-invalid-input)
    
    ;; Update user stats
    (map-set user-productivity-stats
      user
      {
        total-optimization-time: opt-time,
        total-productive-time: new-prod-time,
        fantasy-index: new-fantasy-index,
        last-updated: stacks-block-height,
        reality-check-count: (get reality-check-count stats)
      }
    )
    
    ;; Store productive session
    (map-set productive-sessions
      { user: user, session-id: session-id }
      {
        duration-minutes: duration-minutes,
        output-description: output-description,
        category: category,
        block-height: stacks-block-height
      }
    )
    
    ;; Update session counter
    (map-set user-session-counters
      user
      {
        optimization-count: (get optimization-count counters),
        productive-count: session-id
      }
    )
    
    ;; Update global stats
    (var-set total-productive-minutes (+ (var-get total-productive-minutes) duration-minutes))
    (update-global-stats user new-fantasy-index)
    
    (ok new-fantasy-index)
  )
)

;; Record video watching session
(define-public (record-video-watching
    (duration-minutes uint)
    (channel-name (string-ascii 50))
  )
  (let
    (
      (user tx-sender)
      (video-stats (default-to 
        { total-videos-watched: u0, total-watch-time-minutes: u0, favorite-channel: "" }
        (map-get? user-video-stats user)
      ))
    )
    ;; Validate input
    (asserts! (> duration-minutes u0) err-invalid-input)
    
    ;; Update video stats
    (map-set user-video-stats
      user
      {
        total-videos-watched: (+ (get total-videos-watched video-stats) u1),
        total-watch-time-minutes: (+ (get total-watch-time-minutes video-stats) duration-minutes),
        favorite-channel: channel-name
      }
    )
    
    ;; Also log as optimization time
    (log-optimization-time duration-minutes "Watching productivity videos" "video-consumption")
  )
)

;; Read-only Functions

;; Get user productivity statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-productivity-stats user))
)

;; Calculate fantasy index for a user
(define-read-only (calculate-fantasy-index (user principal))
  (match (map-get? user-productivity-stats user)
    stats (ok (get fantasy-index stats))
    (ok u0)
  )
)

;; Get optimization session details
(define-read-only (get-optimization-session (user principal) (session-id uint))
  (ok (map-get? optimization-sessions { user: user, session-id: session-id }))
)

;; Get productive session details
(define-read-only (get-productive-session (user principal) (session-id uint))
  (ok (map-get? productive-sessions { user: user, session-id: session-id }))
)

;; Get session counters
(define-read-only (get-session-counters (user principal))
  (ok (map-get? user-session-counters user))
)

;; Get video watching statistics
(define-read-only (get-video-stats (user principal))
  (ok (map-get? user-video-stats user))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-optimization-minutes: (var-get total-optimization-minutes),
    total-productive-minutes: (var-get total-productive-minutes),
    highest-fantasy-index: (var-get highest-fantasy-index),
    most-delusional-user: (var-get most-delusional-user),
    global-fantasy-index: (compute-fantasy-index 
      (var-get total-optimization-minutes) 
      (var-get total-productive-minutes)
    )
  })
)

;; Get reality check score (lower is better)
(define-read-only (get-reality-check-score (user principal))
  (match (map-get? user-productivity-stats user)
    stats
    (let
      (
        (fantasy-index (get fantasy-index stats))
      )
      (ok {
        fantasy-index: fantasy-index,
        level: (get-reality-check-level fantasy-index),
        needs-intervention: (>= fantasy-index fantasy-level-severe)
      })
    )
    (ok { fantasy-index: u0, level: "No data yet", needs-intervention: false })
  )
)

;; Calculate productivity ratio (productive time / total time)
(define-read-only (get-productivity-ratio (user principal))
  (match (map-get? user-productivity-stats user)
    stats
    (let
      (
        (opt-time (get total-optimization-time stats))
        (prod-time (get total-productive-time stats))
        (total-time (+ opt-time prod-time))
      )
      (ok (if (> total-time u0)
        (/ (* prod-time u100) total-time)
        u0
      ))
    )
    (ok u0)
  )
)

;; title: perfect-workflow-fantasy-index
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

