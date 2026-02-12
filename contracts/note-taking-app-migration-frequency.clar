;; note-taking-app-migration-frequency
;; Tracks how many times you've rebuilt your "second brain" from scratch
;; A humorous blockchain-based accountability system for productivity tool hoppers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-unauthorized (err u103))

;; Data Variables
(define-data-var total-migrations uint u0)
(define-data-var most-migrations-user principal tx-sender)
(define-data-var highest-migration-count uint u0)

;; Data Maps

;; Stores the migration count for each user
(define-map user-migration-count
  principal
  uint
)

;; Stores individual migration records
(define-map migration-records
  { user: principal, migration-id: uint }
  {
    from-tool: (string-ascii 50),
    to-tool: (string-ascii 50),
    regret-level: uint,
    justification: (string-ascii 200),
    block-height: uint
  }
)

;; Stores the latest migration ID for each user
(define-map user-latest-migration-id
  principal
  uint
)

;; Stores migration velocity (migrations per 100 blocks)
(define-map user-migration-velocity
  principal
  {
    first-migration-block: uint,
    last-migration-block: uint,
    velocity: uint
  }
)

;; Stores tool popularity (how many times each tool was migrated TO)
(define-map tool-popularity
  (string-ascii 50)
  uint
)

;; Stores abandonment count (how many times each tool was migrated FROM)
(define-map tool-abandonment
  (string-ascii 50)
  uint
)

;; Private Functions

;; Calculate migration velocity for a user
(define-private (calculate-velocity (user principal) (current-block uint))
  (let
    (
      (count (default-to u0 (map-get? user-migration-count user)))
      (velocity-data (map-get? user-migration-velocity user))
    )
    (if (is-some velocity-data)
      (let
        (
          (data (unwrap-panic velocity-data))
          (first-block (get first-migration-block data))
          (block-diff (- current-block first-block))
        )
        (if (> block-diff u0)
          (/ (* count u100) block-diff)
          u0
        )
      )
      u0
    )
  )
)

;; Update tool statistics
(define-private (update-tool-stats (from-tool (string-ascii 50)) (to-tool (string-ascii 50)))
  (begin
    ;; Update popularity for destination tool
    (map-set tool-popularity
      to-tool
      (+ (default-to u0 (map-get? tool-popularity to-tool)) u1)
    )
    ;; Update abandonment for source tool
    (map-set tool-abandonment
      from-tool
      (+ (default-to u0 (map-get? tool-abandonment from-tool)) u1)
    )
    true
  )
)

;; Public Functions

;; Record a new migration event
(define-public (record-migration 
    (from-tool (string-ascii 50))
    (to-tool (string-ascii 50))
    (regret-level uint)
    (justification (string-ascii 200))
  )
  (let
    (
      (user tx-sender)
      (current-count (default-to u0 (map-get? user-migration-count user)))
      (new-count (+ current-count u1))
      (migration-id new-count)
      (current-block stacks-block-height)
    )
    ;; Validate inputs
    (asserts! (<= regret-level u10) err-invalid-input)
    (asserts! (> (len from-tool) u0) err-invalid-input)
    (asserts! (> (len to-tool) u0) err-invalid-input)
    
    ;; Update migration count
    (map-set user-migration-count user new-count)
    
    ;; Store migration record
    (map-set migration-records
      { user: user, migration-id: migration-id }
      {
        from-tool: from-tool,
        to-tool: to-tool,
        regret-level: regret-level,
        justification: justification,
        block-height: current-block
      }
    )
    
    ;; Update latest migration ID
    (map-set user-latest-migration-id user migration-id)
    
    ;; Update or initialize velocity data
    (match (map-get? user-migration-velocity user)
      velocity-data
      (map-set user-migration-velocity
        user
        {
          first-migration-block: (get first-migration-block velocity-data),
          last-migration-block: current-block,
          velocity: (calculate-velocity user current-block)
        }
      )
      (map-set user-migration-velocity
        user
        {
          first-migration-block: current-block,
          last-migration-block: current-block,
          velocity: u0
        }
      )
    )
    
    ;; Update tool statistics
    (update-tool-stats from-tool to-tool)
    
    ;; Update global statistics
    (var-set total-migrations (+ (var-get total-migrations) u1))
    (if (> new-count (var-get highest-migration-count))
      (begin
        (var-set highest-migration-count new-count)
        (var-set most-migrations-user user)
      )
      true
    )
    
    (ok migration-id)
  )
)

;; Read-only Functions

;; Get migration count for a user
(define-read-only (get-migration-count (user principal))
  (ok (default-to u0 (map-get? user-migration-count user)))
)

;; Get a specific migration record
(define-read-only (get-migration-record (user principal) (migration-id uint))
  (ok (map-get? migration-records { user: user, migration-id: migration-id }))
)

;; Get latest migration for a user
(define-read-only (get-latest-migration (user principal))
  (match (map-get? user-latest-migration-id user)
    latest-id
    (ok (map-get? migration-records { user: user, migration-id: latest-id }))
    (ok none)
  )
)

;; Get migration velocity for a user
(define-read-only (get-migration-velocity (user principal))
  (ok (map-get? user-migration-velocity user))
)

;; Get tool popularity score
(define-read-only (get-tool-popularity (tool (string-ascii 50)))
  (ok (default-to u0 (map-get? tool-popularity tool)))
)

;; Get tool abandonment score
(define-read-only (get-tool-abandonment (tool (string-ascii 50)))
  (ok (default-to u0 (map-get? tool-abandonment tool)))
)

;; Get tool net score (popularity - abandonment)
(define-read-only (get-tool-net-score (tool (string-ascii 50)))
  (let
    (
      (popularity (default-to u0 (map-get? tool-popularity tool)))
      (abandonment (default-to u0 (map-get? tool-abandonment tool)))
    )
    (ok (if (>= popularity abandonment)
      (- popularity abandonment)
      u0
    ))
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-migrations: (var-get total-migrations),
    most-migrations-user: (var-get most-migrations-user),
    highest-migration-count: (var-get highest-migration-count)
  })
)

;; Calculate shame index (higher is more shameful)
(define-read-only (calculate-shame-index (user principal))
  (let
    (
      (count (default-to u0 (map-get? user-migration-count user)))
      (velocity-data (map-get? user-migration-velocity user))
    )
    (ok (if (is-some velocity-data)
      (let
        (
          (velocity (get velocity (unwrap-panic velocity-data)))
        )
        (* count velocity)
      )
      u0
    ))
  )
)

;; title: note-taking-app-migration-frequency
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

