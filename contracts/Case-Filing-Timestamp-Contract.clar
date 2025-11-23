(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_CASE_NOT_FOUND (err u101))
(define-constant ERR_CASE_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_STATUS (err u103))
(define-constant ERR_ACCESS_DENIED (err u104))
(define-constant ERR_INVALID_PRIORITY (err u105))
(define-constant ERR_INVALID_DOC_INDEX (err u106))
(define-constant ERR_INVALID_EVENT_TYPE (err u107))
(define-constant ERR_EVENT_NOT_FOUND (err u108))
(define-constant ERR_INVALID_EVENT_TIME (err u109))
(define-constant ERR_EVENT_ALREADY_EXISTS (err u110))
(define-constant ERR_APPEAL_NOT_FOUND (err u111))
(define-constant ERR_INVALID_APPEAL_STATUS (err u112))
(define-constant ERR_CASE_NOT_CLOSED (err u113))
(define-constant ERR_APPEAL_DEADLINE_PASSED (err u114))
(define-constant ERR_INVALID_APPEAL_GROUND (err u115))
(define-constant ERR_APPEAL_ALREADY_REVIEWED (err u116))
(define-constant ERR_UNAUTHORIZED_APPELLANT (err u117))

;; Appeal Management Constants
(define-constant APPEAL_DEADLINE_BLOCKS u90)
(define-constant MAX_APPEALS_PER_PAGE u50)

(define-data-var contract-admin principal CONTRACT_OWNER)
(define-data-var case-counter uint u0)
(define-data-var total-cases uint u0)
(define-data-var active-cases uint u0)
(define-data-var total-documents uint u0)
(define-data-var event-counter uint u0)

(define-map cases
  { case-id: uint }
  {
    case-number: (string-ascii 50),
    filing-timestamp: uint,
    filing-block: uint,
    case-type: (string-ascii 30),
    status: (string-ascii 20),
    priority: (string-ascii 10),
    plaintiff: principal,
    defendant: (optional principal),
    court: (string-ascii 50),
    description: (string-ascii 500),
    last-updated: uint,
    documents-count: uint,
    assigned-judge: (optional principal),
  }
)

(define-map case-documents
  {
    case-id: uint,
    doc-index: uint,
  }
  {
    doc-hash: (buff 32),
    doc-name: (string-ascii 100),
    uploaded-by: principal,
    upload-timestamp: uint,
    doc-type: (string-ascii 20),
    verified: bool,
    file-size: uint,
  }
)

(define-map case-history
  {
    case-id: uint,
    history-index: uint,
  }
  {
    action: (string-ascii 50),
    actor: principal,
    timestamp: uint,
    block-height: uint,
    details: (string-ascii 200),
  }
)

(define-map authorized-clerks
  principal
  bool
)
(define-map authorized-judges
  principal
  bool
)
(define-map case-access
  {
    case-id: uint,
    user: principal,
  }
  { access-level: (string-ascii 20) }
)
(define-map case-numbers
  (string-ascii 50)
  uint
)
(define-map case-metadata
  { case-id: uint }
  {
    tags: (list 5 (string-ascii 20)),
    complexity-score: uint,
  }
)

(define-map case-events
  {
    case-id: uint,
    event-id: uint,
  }
  {
    event-type: (string-ascii 20),
    event-title: (string-ascii 100),
    scheduled-timestamp: uint,
    location: (string-ascii 100),
    description: (string-ascii 300),
    status: (string-ascii 20),
    created-by: principal,
    created-at: uint,
    attendees: (list 5 principal),
    completed: bool,
  }
)

;; Appeal Management Data Structures
(define-data-var appeal-counter uint u0)

(define-map appeals
  {
    case-id: uint,
    appeal-id: uint,
  }
  {
    case-id: uint,
    appeal-id: uint,
    appellant: principal,
    appeal-ground: (string-ascii 30),
    description: (string-ascii 500),
    filed-timestamp: uint,
    filed-block: uint,
    status: (string-ascii 20),
    case-number: (string-ascii 50),
    original-case-status: (string-ascii 20),
  }
)

(define-map appeal-reviews
  {
    case-id: uint,
    appeal-id: uint,
  }
  {
    reviewed-by: principal,
    reviewed-at: uint,
    decision: (string-ascii 20),
    decision-details: (string-ascii 500),
    review-block: uint,
  }
)

(define-map appeal-grounds
  { ground: (string-ascii 30) }
  { enabled: bool }
)

(define-map case-appeal-count
  { case-id: uint }
  { count: uint }
)

(define-map case-appeal-ids
  {
    case-id: uint,
    index: uint,
  }
  { appeal-id: uint }
)

(define-map appellant-appeal-count
  { appellant: principal }
  { count: uint }
)

(define-map appellant-appeal-keys
  {
    appellant: principal,
    index: uint,
  }
  {
    case-id: uint,
    appeal-id: uint,
  }
)

(define-map status-appeal-count
  { status: (string-ascii 20) }
  { count: uint }
)

(define-map status-appeal-keys
  {
    status: (string-ascii 20),
    index: uint,
  }
  {
    case-id: uint,
    appeal-id: uint,
  }
)

(define-map ground-count
  { ground: (string-ascii 30) }
  { count: uint }
)

(define-read-only (get-case (case-id uint))
  (map-get? cases { case-id: case-id })
)

(define-read-only (get-case-by-number (case-number (string-ascii 50)))
  (match (map-get? case-numbers case-number)
    case-id (map-get? cases { case-id: case-id })
    none
  )
)

(define-read-only (get-case-id-by-number (case-number (string-ascii 50)))
  (map-get? case-numbers case-number)
)

(define-read-only (get-case-document
    (case-id uint)
    (doc-index uint)
  )
  (map-get? case-documents {
    case-id: case-id,
    doc-index: doc-index,
  })
)

(define-read-only (get-case-history
    (case-id uint)
    (history-index uint)
  )
  (map-get? case-history {
    case-id: case-id,
    history-index: history-index,
  })
)

(define-read-only (get-total-cases)
  (var-get total-cases)
)

(define-read-only (get-active-cases)
  (var-get active-cases)
)

(define-read-only (is-authorized-clerk (user principal))
  (default-to false (map-get? authorized-clerks user))
)

(define-read-only (is-authorized-judge (user principal))
  (default-to false (map-get? authorized-judges user))
)

(define-read-only (has-case-access
    (case-id uint)
    (user principal)
  )
  (map-get? case-access {
    case-id: case-id,
    user: user,
  })
)

(define-read-only (get-contract-admin)
  (var-get contract-admin)
)

(define-read-only (get-total-documents)
  (var-get total-documents)
)

(define-read-only (get-case-event
    (case-id uint)
    (event-id uint)
  )
  (map-get? case-events {
    case-id: case-id,
    event-id: event-id,
  })
)

(define-public (file-case
    (case-number (string-ascii 50))
    (case-type (string-ascii 30))
    (priority (string-ascii 10))
    (defendant (optional principal))
    (court (string-ascii 50))
    (description (string-ascii 500))
  )
  (let (
      (case-id (+ (var-get case-counter) u1))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
      )
      ERR_UNAUTHORIZED
    )
    (asserts!
      (or
        (is-eq priority "high")
        (is-eq priority "medium")
        (is-eq priority "low")
      )
      ERR_INVALID_PRIORITY
    )
    (asserts! (is-none (map-get? case-numbers case-number))
      ERR_CASE_ALREADY_EXISTS
    )

    (map-set cases { case-id: case-id } {
      case-number: case-number,
      filing-timestamp: current-timestamp,
      filing-block: current-timestamp,
      case-type: case-type,
      status: "filed",
      priority: priority,
      plaintiff: tx-sender,
      defendant: defendant,
      court: court,
      description: description,
      last-updated: current-timestamp,
      documents-count: u0,
      assigned-judge: none,
    })

    (map-set case-numbers case-number case-id)

    (map-set case-access {
      case-id: case-id,
      user: tx-sender,
    } { access-level: "owner" }
    )

    (map-set case-history {
      case-id: case-id,
      history-index: u0,
    } {
      action: "case-filed",
      actor: tx-sender,
      timestamp: current-timestamp,
      block-height: current-timestamp,
      details: "Initial case filing",
    })

    (var-set case-counter case-id)
    (var-set total-cases (+ (var-get total-cases) u1))
    (var-set active-cases (+ (var-get active-cases) u1))

    (ok case-id)
  )
)

(define-public (update-case-status
    (case-id uint)
    (new-status (string-ascii 20))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
        (is-authorized-judge tx-sender)
      )
      ERR_UNAUTHORIZED
    )
    (asserts!
      (or
        (is-eq new-status "filed")
        (is-eq new-status "pending")
        (is-eq new-status "active")
        (is-eq new-status "closed")
        (is-eq new-status "dismissed")
      )
      ERR_INVALID_STATUS
    )

    (map-set cases { case-id: case-id }
      (merge case-data {
        status: new-status,
        last-updated: current-timestamp,
      })
    )

    (if (is-eq new-status "closed")
      (begin
        (var-set active-cases (- (var-get active-cases) u1))
        true
      )
      true
    )

    (ok true)
  )
)

(define-public (assign-judge
    (case-id uint)
    (judge principal)
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
      )
      ERR_UNAUTHORIZED
    )
    (asserts! (is-authorized-judge judge) ERR_ACCESS_DENIED)

    (map-set cases { case-id: case-id }
      (merge case-data {
        assigned-judge: (some judge),
        last-updated: current-timestamp,
      })
    )

    (map-set case-access {
      case-id: case-id,
      user: judge,
    } { access-level: "judge" }
    )

    (ok true)
  )
)

(define-public (upload-document
    (case-id uint)
    (doc-hash (buff 32))
    (doc-name (string-ascii 100))
    (doc-type (string-ascii 20))
    (file-size uint)
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
      (doc-count (get documents-count case-data))
    )
    (asserts! (has-access case-id tx-sender) ERR_ACCESS_DENIED)

    (map-set case-documents {
      case-id: case-id,
      doc-index: doc-count,
    } {
      doc-hash: doc-hash,
      doc-name: doc-name,
      uploaded-by: tx-sender,
      upload-timestamp: current-timestamp,
      doc-type: doc-type,
      verified: false,
      file-size: file-size,
    })

    (map-set cases { case-id: case-id }
      (merge case-data {
        documents-count: (+ doc-count u1),
        last-updated: current-timestamp,
      })
    )

    (var-set total-documents (+ (var-get total-documents) u1))

    (ok doc-count)
  )
)

(define-public (verify-document
    (case-id uint)
    (doc-index uint)
  )
  (let (
      (doc-data (unwrap!
        (map-get? case-documents {
          case-id: case-id,
          doc-index: doc-index,
        })
        ERR_CASE_NOT_FOUND
      ))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
        (is-authorized-judge tx-sender)
      )
      ERR_UNAUTHORIZED
    )

    (map-set case-documents {
      case-id: case-id,
      doc-index: doc-index,
    }
      (merge doc-data { verified: true })
    )

    (ok true)
  )
)

(define-public (grant-case-access
    (case-id uint)
    (user principal)
    (access-level (string-ascii 20))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
        (is-case-owner case-id tx-sender)
      )
      ERR_UNAUTHORIZED
    )

    (map-set case-access {
      case-id: case-id,
      user: user,
    } { access-level: access-level }
    )

    (ok true)
  )
)

(define-public (revoke-case-access
    (case-id uint)
    (user principal)
  )
  (let ((case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND)))
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
        (is-case-owner case-id tx-sender)
      )
      ERR_UNAUTHORIZED
    )

    (map-delete case-access {
      case-id: case-id,
      user: user,
    })

    (ok true)
  )
)

(define-public (add-authorized-clerk (clerk principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_UNAUTHORIZED)
    (map-set authorized-clerks clerk true)
    (ok true)
  )
)

(define-public (remove-authorized-clerk (clerk principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_UNAUTHORIZED)
    (map-delete authorized-clerks clerk)
    (ok true)
  )
)

(define-public (add-authorized-judge (judge principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_UNAUTHORIZED)
    (map-set authorized-judges judge true)
    (ok true)
  )
)

(define-public (remove-authorized-judge (judge principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_UNAUTHORIZED)
    (map-delete authorized-judges judge)
    (ok true)
  )
)

(define-public (transfer-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_UNAUTHORIZED)
    (var-set contract-admin new-admin)
    (ok true)
  )
)

(define-public (update-case-priority
    (case-id uint)
    (new-priority (string-ascii 10))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
        (is-case-owner case-id tx-sender)
      )
      ERR_UNAUTHORIZED
    )
    (asserts!
      (or
        (is-eq new-priority "high")
        (is-eq new-priority "medium")
        (is-eq new-priority "low")
      )
      ERR_INVALID_PRIORITY
    )

    (map-set cases { case-id: case-id }
      (merge case-data {
        priority: new-priority,
        last-updated: current-timestamp,
      })
    )

    (ok true)
  )
)

(define-public (close-case
    (case-id uint)
    (closure-reason (string-ascii 200))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
      (history-index (+ (get documents-count case-data) u1))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-judge tx-sender)
        (is-case-owner case-id tx-sender)
      )
      ERR_UNAUTHORIZED
    )

    (map-set cases { case-id: case-id }
      (merge case-data {
        status: "closed",
        last-updated: current-timestamp,
      })
    )

    (map-set case-history {
      case-id: case-id,
      history-index: history-index,
    } {
      action: "case-closed",
      actor: tx-sender,
      timestamp: current-timestamp,
      block-height: current-timestamp,
      details: closure-reason,
    })

    (var-set active-cases (- (var-get active-cases) u1))

    (ok true)
  )
)

(define-public (add-case-note
    (case-id uint)
    (note (string-ascii 200))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
      (history-index (+ (get documents-count case-data) u2))
    )
    (asserts! (has-access case-id tx-sender) ERR_ACCESS_DENIED)

    (map-set case-history {
      case-id: case-id,
      history-index: history-index,
    } {
      action: "note-added",
      actor: tx-sender,
      timestamp: current-timestamp,
      block-height: current-timestamp,
      details: note,
    })

    (map-set cases { case-id: case-id }
      (merge case-data { last-updated: current-timestamp })
    )

    (ok true)
  )
)

(define-public (update-case-description
    (case-id uint)
    (new-description (string-ascii 500))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-case-owner case-id tx-sender)
      )
      ERR_UNAUTHORIZED
    )

    (map-set cases { case-id: case-id }
      (merge case-data {
        description: new-description,
        last-updated: current-timestamp,
      })
    )

    (ok true)
  )
)

(define-public (set-case-metadata
    (case-id uint)
    (tags (list 5 (string-ascii 20)))
    (complexity uint)
  )
  (let ((case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND)))
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
      )
      ERR_UNAUTHORIZED
    )

    (map-set case-metadata { case-id: case-id } {
      tags: tags,
      complexity-score: complexity,
    })

    (ok true)
  )
)

(define-public (remove-document
    (case-id uint)
    (doc-index uint)
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (doc-data (unwrap!
        (map-get? case-documents {
          case-id: case-id,
          doc-index: doc-index,
        })
        ERR_INVALID_DOC_INDEX
      ))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-eq tx-sender (get uploaded-by doc-data))
        (is-authorized-clerk tx-sender)
      )
      ERR_UNAUTHORIZED
    )

    (map-delete case-documents {
      case-id: case-id,
      doc-index: doc-index,
    })
    (var-set total-documents (- (var-get total-documents) u1))

    (ok true)
  )
)

(define-public (schedule-case-event
    (case-id uint)
    (event-type (string-ascii 20))
    (event-title (string-ascii 100))
    (scheduled-timestamp uint)
    (location (string-ascii 100))
    (description (string-ascii 300))
    (attendees (list 5 principal))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (event-id (+ (var-get event-counter) u1))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
        (is-authorized-judge tx-sender)
      )
      ERR_UNAUTHORIZED
    )
    (asserts! (> scheduled-timestamp current-timestamp) ERR_INVALID_EVENT_TIME)
    (asserts!
      (or
        (is-eq event-type "hearing")
        (is-eq event-type "deadline")
        (is-eq event-type "conference")
        (is-eq event-type "trial")
      )
      ERR_INVALID_EVENT_TYPE
    )

    (map-set case-events {
      case-id: case-id,
      event-id: event-id,
    } {
      event-type: event-type,
      event-title: event-title,
      scheduled-timestamp: scheduled-timestamp,
      location: location,
      description: description,
      status: "scheduled",
      created-by: tx-sender,
      created-at: current-timestamp,
      attendees: attendees,
      completed: false,
    })

    (var-set event-counter event-id)

    (ok event-id)
  )
)

(define-public (update-event-status
    (case-id uint)
    (event-id uint)
    (new-status (string-ascii 20))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (event-data (unwrap!
        (map-get? case-events {
          case-id: case-id,
          event-id: event-id,
        })
        ERR_EVENT_NOT_FOUND
      ))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-clerk tx-sender)
        (is-authorized-judge tx-sender)
      )
      ERR_UNAUTHORIZED
    )
    (asserts!
      (or
        (is-eq new-status "scheduled")
        (is-eq new-status "postponed")
        (is-eq new-status "cancelled")
        (is-eq new-status "completed")
      )
      ERR_INVALID_STATUS
    )

    (map-set case-events {
      case-id: case-id,
      event-id: event-id,
    }
      (merge event-data { status: new-status })
    )

    (ok true)
  )
)

(define-public (complete-event
    (case-id uint)
    (event-id uint)
    (outcome (string-ascii 200))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (event-data (unwrap!
        (map-get? case-events {
          case-id: case-id,
          event-id: event-id,
        })
        ERR_EVENT_NOT_FOUND
      ))
      (current-timestamp (+ u1000000 case-id))
      (history-index (+ (get documents-count case-data) u3))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-judge tx-sender)
        (is-authorized-clerk tx-sender)
      )
      ERR_UNAUTHORIZED
    )

    (map-set case-events {
      case-id: case-id,
      event-id: event-id,
    }
      (merge event-data {
        status: "completed",
        completed: true,
      })
    )

    (map-set case-history {
      case-id: case-id,
      history-index: history-index,
    } {
      action: "event-complete",
      actor: tx-sender,
      timestamp: current-timestamp,
      block-height: current-timestamp,
      details: outcome,
    })

    (ok true)
  )
)

(define-private (has-access
    (case-id uint)
    (user principal)
  )
  (or
    (is-eq user (var-get contract-admin))
    (is-case-owner case-id user)
    (is-some (map-get? case-access {
      case-id: case-id,
      user: user,
    }))
    (is-authorized-clerk user)
    (is-authorized-judge user)
  )
)

(define-private (is-case-owner
    (case-id uint)
    (user principal)
  )
  (match (map-get? cases { case-id: case-id })
    case-data (is-eq (get plaintiff case-data) user)
    false
  )
)

(define-read-only (check-case-status
    (case-id uint)
    (target-status (string-ascii 20))
  )
  (match (map-get? cases { case-id: case-id })
    case-data (is-eq (get status case-data) target-status)
    false
  )
)

(define-read-only (check-case-court
    (case-id uint)
    (target-court (string-ascii 50))
  )
  (match (map-get? cases { case-id: case-id })
    case-data (is-eq (get court case-data) target-court)
    false
  )
)

(define-read-only (get-timestamp-proof (case-id uint))
  (match (map-get? cases { case-id: case-id })
    case-data (some {
      case-id: case-id,
      case-number: (get case-number case-data),
      filing-timestamp: (get filing-timestamp case-data),
      filing-block: (get filing-block case-data),
      verification: (sha256 (concat (unwrap-panic (to-consensus-buff? case-id))
        (concat
          (unwrap-panic (to-consensus-buff? (get filing-timestamp case-data)))
          (unwrap-panic (to-consensus-buff? (get filing-block case-data)))
        ))),
    })
    none
  )
)

(define-read-only (get-case-statistics)
  {
    total-cases: (var-get total-cases),
    active-cases: (var-get active-cases),
    closed-cases: (- (var-get total-cases) (var-get active-cases)),
    total-documents: (var-get total-documents),
    current-timestamp: (+ u1000000 (var-get case-counter)),
  }
)

(define-read-only (verify-case-integrity (case-id uint))
  (match (map-get? cases { case-id: case-id })
    case-data (let ((expected-hash (sha256 (concat (unwrap-panic (to-consensus-buff? case-id))
        (concat
          (unwrap-panic (to-consensus-buff? (get filing-timestamp case-data)))
          (unwrap-panic (to-consensus-buff? (get filing-block case-data)))
        )))))
      (some {
        case-id: case-id,
        integrity-verified: true,
        verification-hash: expected-hash,
        filing-block: (get filing-block case-data),
        filing-timestamp: (get filing-timestamp case-data),
      })
    )
    none
  )
)

(define-read-only (get-case-age (case-id uint))
  (match (map-get? cases { case-id: case-id })
    case-data (- (+ u1000000 (var-get case-counter)) (get filing-block case-data))
    u0
  )
)

(define-read-only (is-case-expired
    (case-id uint)
    (expiry-blocks uint)
  )
  (> (get-case-age case-id) expiry-blocks)
)

(define-read-only (get-document-hash
    (case-id uint)
    (doc-index uint)
  )
  (match (map-get? case-documents {
    case-id: case-id,
    doc-index: doc-index,
  })
    doc-data (get doc-hash doc-data)
    0x00
  )
)

(define-read-only (verify-document-hash
    (case-id uint)
    (doc-index uint)
    (provided-hash (buff 32))
  )
  (is-eq (get-document-hash case-id doc-index) provided-hash)
)

(define-read-only (is-case-owner-check
    (case-id uint)
    (check-user principal)
  )
  (match (map-get? cases { case-id: case-id })
    case-data (is-eq (get plaintiff case-data) check-user)
    false
  )
)

(define-read-only (get-case-summary (case-id uint))
  (match (map-get? cases { case-id: case-id })
    case-data (some {
      case-id: case-id,
      case-number: (get case-number case-data),
      status: (get status case-data),
      priority: (get priority case-data),
      court: (get court case-data),
      filing-block: (get filing-block case-data),
      documents-count: (get documents-count case-data),
      age-in-blocks: (- (+ u1000000 (var-get case-counter)) (get filing-block case-data)),
    })
    none
  )
)

(define-read-only (get-document-summary
    (case-id uint)
    (doc-index uint)
  )
  (match (map-get? case-documents {
    case-id: case-id,
    doc-index: doc-index,
  })
    doc-data (some {
      doc-name: (get doc-name doc-data),
      doc-type: (get doc-type doc-data),
      uploaded-by: (get uploaded-by doc-data),
      upload-timestamp: (get upload-timestamp doc-data),
      verified: (get verified doc-data),
      file-size: (get file-size doc-data),
    })
    none
  )
)

(define-read-only (get-case-metadata (case-id uint))
  (map-get? case-metadata { case-id: case-id })
)

(define-read-only (validate-case-number (case-number (string-ascii 50)))
  (and
    (> (len case-number) u0)
    (< (len case-number) u51)
  )
)

(define-read-only (get-filing-fee-estimate (case-type (string-ascii 30)))
  (if (is-eq case-type "civil")
    u500
    (if (is-eq case-type "criminal")
      u1000
      (if (is-eq case-type "family")
        u300
        u400
      )
    )
  )
)

(define-read-only (is-document-verified
    (case-id uint)
    (doc-index uint)
  )
  (match (map-get? case-documents {
    case-id: case-id,
    doc-index: doc-index,
  })
    doc-data (get verified doc-data)
    false
  )
)

(define-read-only (count-verified-documents (case-id uint))
  (let (
      (case-data (default-to { documents-count: u0 } (map-get? cases { case-id: case-id })))
      (total-docs (get documents-count case-data))
    )
    (fold count-verified-docs-fold (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9) {
      case-id: case-id,
      verified-count: u0,
      max-index: total-docs,
    })
  )
)

(define-private (count-verified-docs-fold
    (doc-index uint)
    (data {
      case-id: uint,
      verified-count: uint,
      max-index: uint,
    })
  )
  (if (< doc-index (get max-index data))
    (if (is-document-verified (get case-id data) doc-index)
      (merge data { verified-count: (+ (get verified-count data) u1) })
      data
    )
    data
  )
)

(define-read-only (get-case-progress (case-id uint))
  (let (
      (case-data (default-to {
        status: "unknown",
        documents-count: u0,
      }
        (map-get? cases { case-id: case-id })
      ))
      (verified-count (get verified-count (count-verified-documents case-id)))
    )
    {
      status: (get status case-data),
      total-documents: (get documents-count case-data),
      verified-documents: verified-count,
      completion-percentage: (if (> (get documents-count case-data) u0)
        (* (/ verified-count (get documents-count case-data)) u100)
        u0
      ),
    }
  )
)

(define-read-only (get-event-summary
    (case-id uint)
    (event-id uint)
  )
  (match (map-get? case-events {
    case-id: case-id,
    event-id: event-id,
  })
    event-data (some {
      event-id: event-id,
      event-type: (get event-type event-data),
      event-title: (get event-title event-data),
      scheduled-timestamp: (get scheduled-timestamp event-data),
      location: (get location event-data),
      status: (get status event-data),
      completed: (get completed event-data),
      created-by: (get created-by event-data),
    })
    none
  )
)

(define-read-only (is-event-upcoming
    (case-id uint)
    (event-id uint)
  )
  (match (map-get? case-events {
    case-id: case-id,
    event-id: event-id,
  })
    event-data (and
      (> (get scheduled-timestamp event-data) (+ u1000000 (var-get case-counter)))
      (is-eq (get status event-data) "scheduled")
    )
    false
  )
)

(define-read-only (is-event-overdue
    (case-id uint)
    (event-id uint)
  )
  (match (map-get? case-events {
    case-id: case-id,
    event-id: event-id,
  })
    event-data (and
      (< (get scheduled-timestamp event-data) (+ u1000000 (var-get case-counter)))
      (not (get completed event-data))
      (not (is-eq (get status event-data) "cancelled"))
    )
    false
  )
)

(define-read-only (get-event-type-count
    (case-id uint)
    (target-type (string-ascii 20))
  )
  (let ((counter (var-get event-counter)))
    (fold count-events-by-type (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) {
      case-id: case-id,
      target-type: target-type,
      count: u0,
      max-events: counter,
    })
  )
)

(define-private (count-events-by-type
    (event-id uint)
    (data {
      case-id: uint,
      target-type: (string-ascii 20),
      count: uint,
      max-events: uint,
    })
  )
  (if (<= event-id (get max-events data))
    (match (map-get? case-events {
      case-id: (get case-id data),
      event-id: event-id,
    })
      event-data (if (is-eq (get event-type event-data) (get target-type data))
        (merge data { count: (+ (get count data) u1) })
        data
      )
      data
    )
    data
  )
)

;; Appeal Management Private Helpers
(define-private (is-closed-or-dismissed (status (string-ascii 20)))
  (or
    (is-eq status "closed")
    (is-eq status "dismissed")
  )
)

(define-private (get-case-closure-block (case-id uint))
  (match (map-get? cases { case-id: case-id })
    case-data (if (is-closed-or-dismissed (get status case-data))
      (some (get last-updated case-data))
      none
    )
    none
  )
)

(define-private (is-appeal-eligible-internal (case-id uint))
  (match (get-case-closure-block case-id)
    closure-block (let ((current-block (+ u1000000 (var-get case-counter))))
      (and
        (<= (- current-block closure-block) APPEAL_DEADLINE_BLOCKS)
        (> current-block closure-block)
      )
    )
    false
  )
)

(define-private (next-case-appeal-id (case-id uint))
  (let (
      (current-count (default-to u0
        (get count (map-get? case-appeal-count { case-id: case-id }))
      ))
      (next-id (+ current-count u1))
    )
    (map-set case-appeal-count { case-id: case-id } { count: next-id })
    next-id
  )
)

(define-private (index-appeal-by-case
    (case-id uint)
    (appeal-id uint)
  )
  (let ((count (default-to u0 (get count (map-get? case-appeal-count { case-id: case-id })))))
    (map-set case-appeal-ids {
      case-id: case-id,
      index: (- count u1),
    } { appeal-id: appeal-id }
    )
  )
)

(define-private (index-appeal-by-appellant
    (appellant principal)
    (case-id uint)
    (appeal-id uint)
  )
  (let ((count (default-to u0
      (get count (map-get? appellant-appeal-count { appellant: appellant }))
    )))
    (map-set appellant-appeal-keys {
      appellant: appellant,
      index: count,
    } {
      case-id: case-id,
      appeal-id: appeal-id,
    })
    (map-set appellant-appeal-count { appellant: appellant } { count: (+ count u1) })
  )
)

(define-private (index-appeal-by-status
    (status (string-ascii 20))
    (case-id uint)
    (appeal-id uint)
  )
  (let ((count (default-to u0 (get count (map-get? status-appeal-count { status: status })))))
    (map-set status-appeal-keys {
      status: status,
      index: count,
    } {
      case-id: case-id,
      appeal-id: appeal-id,
    })
    (map-set status-appeal-count { status: status } { count: (+ count u1) })
  )
)

(define-private (increment-ground-count (ground (string-ascii 30)))
  (let ((count (default-to u0 (get count (map-get? ground-count { ground: ground })))))
    (map-set ground-count { ground: ground } { count: (+ count u1) })
  )
)

(define-private (is-valid-ground (ground (string-ascii 30)))
  (default-to false (get enabled (map-get? appeal-grounds { ground: ground })))
)

(define-private (is-case-participant-appeal
    (case-id uint)
    (user principal)
  )
  (or
    (is-case-owner case-id user)
    (match (map-get? cases { case-id: case-id })
      case-data (match (get defendant case-data)
        defendant-prin (is-eq user defendant-prin)
        false
      )
      false
    )
  )
)

(define-private (is-valid-appeal-status-transition
    (old-status (string-ascii 20))
    (new-status (string-ascii 20))
  )
  (or
    (and (is-eq old-status "filed") (is-eq new-status "under-review"))
    (and (is-eq old-status "under-review") (or (is-eq new-status "granted") (is-eq new-status "rejected")))
    (and (or (is-eq old-status "filed") (is-eq old-status "under-review")) (is-eq new-status "withdrawn"))
  )
)

;; Appeal Management Public Functions
(define-public (bootstrap-appeal-grounds)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_UNAUTHORIZED)
    (map-set appeal-grounds { ground: "legal-error" } { enabled: true })
    (map-set appeal-grounds { ground: "new-evidence" } { enabled: true })
    (map-set appeal-grounds { ground: "procedural-violation" } { enabled: true })
    (map-set appeal-grounds { ground: "abuse-discretion" } { enabled: true })
    (ok true)
  )
)

(define-public (initiate-appeal
    (case-id uint)
    (appeal-ground (string-ascii 30))
    (case-number (string-ascii 50))
    (description (string-ascii 500))
  )
  (let (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) ERR_CASE_NOT_FOUND))
      (current-timestamp (+ u1000000 case-id))
      (appeal-id (next-case-appeal-id case-id))
    )
    (asserts! (is-case-participant-appeal case-id tx-sender)
      ERR_UNAUTHORIZED_APPELLANT
    )
    (asserts! (is-valid-ground appeal-ground) ERR_INVALID_APPEAL_GROUND)
    (asserts! (is-closed-or-dismissed (get status case-data)) ERR_CASE_NOT_CLOSED)
    (asserts! (is-appeal-eligible-internal case-id) ERR_APPEAL_DEADLINE_PASSED)

    (map-set appeals {
      case-id: case-id,
      appeal-id: appeal-id,
    } {
      case-id: case-id,
      appeal-id: appeal-id,
      appellant: tx-sender,
      appeal-ground: appeal-ground,
      description: description,
      filed-timestamp: current-timestamp,
      filed-block: current-timestamp,
      status: "filed",
      case-number: case-number,
      original-case-status: (get status case-data),
    })

    (index-appeal-by-case case-id appeal-id)
    (index-appeal-by-appellant tx-sender case-id appeal-id)
    (index-appeal-by-status "filed" case-id appeal-id)
    (increment-ground-count appeal-ground)
    (var-set appeal-counter (+ (var-get appeal-counter) u1))

    (print {
      event: "appeal-filed",
      case-id: case-id,
      appeal-id: appeal-id,
      appellant: tx-sender,
      ground: appeal-ground,
    })

    (ok {
      case-id: case-id,
      appeal-id: appeal-id,
    })
  )
)

(define-public (update-appeal-status
    (case-id uint)
    (appeal-id uint)
    (new-status (string-ascii 20))
  )
  (let (
      (appeal-data (unwrap!
        (map-get? appeals {
          case-id: case-id,
          appeal-id: appeal-id,
        })
        ERR_APPEAL_NOT_FOUND
      ))
      (old-status (get status appeal-data))
    )
    (asserts!
      (or
        (is-eq tx-sender (var-get contract-admin))
        (is-authorized-judge tx-sender)
      )
      ERR_UNAUTHORIZED
    )
    (asserts! (is-valid-appeal-status-transition old-status new-status)
      ERR_INVALID_APPEAL_STATUS
    )

    (map-set appeals {
      case-id: case-id,
      appeal-id: appeal-id,
    }
      (merge appeal-data { status: new-status })
    )

    (index-appeal-by-status new-status case-id appeal-id)

    (print {
      event: "appeal-status-updated",
      case-id: case-id,
      appeal-id: appeal-id,
      from-status: old-status,
      to-status: new-status,
      by: tx-sender,
    })

    (ok true)
  )
)

(define-public (withdraw-appeal
    (case-id uint)
    (appeal-id uint)
  )
  (let (
      (appeal-data (unwrap!
        (map-get? appeals {
          case-id: case-id,
          appeal-id: appeal-id,
        })
        ERR_APPEAL_NOT_FOUND
      ))
      (current-status (get status appeal-data))
    )
    (asserts! (is-eq tx-sender (get appellant appeal-data))
      ERR_UNAUTHORIZED_APPELLANT
    )
    (asserts!
      (or
        (is-eq current-status "filed")
        (is-eq current-status "under-review")
      )
      ERR_INVALID_APPEAL_STATUS
    )

    (map-set appeals {
      case-id: case-id,
      appeal-id: appeal-id,
    }
      (merge appeal-data { status: "withdrawn" })
    )

    (index-appeal-by-status "withdrawn" case-id appeal-id)

    (print {
      event: "appeal-withdrawn",
      case-id: case-id,
      appeal-id: appeal-id,
      by: tx-sender,
    })

    (ok true)
  )
)

(define-public (review-appeal
    (case-id uint)
    (appeal-id uint)
    (decision (string-ascii 20))
    (decision-details (string-ascii 500))
  )
  (let (
      (appeal-data (unwrap!
        (map-get? appeals {
          case-id: case-id,
          appeal-id: appeal-id,
        })
        ERR_APPEAL_NOT_FOUND
      ))
      (current-status (get status appeal-data))
      (current-timestamp (+ u1000000 case-id))
    )
    (asserts! (is-authorized-judge tx-sender) ERR_UNAUTHORIZED)
    (asserts!
      (or
        (is-eq current-status "filed")
        (is-eq current-status "under-review")
      )
      ERR_INVALID_APPEAL_STATUS
    )
    (asserts!
      (is-none (map-get? appeal-reviews {
        case-id: case-id,
        appeal-id: appeal-id,
      }))
      ERR_APPEAL_ALREADY_REVIEWED
    )
    (asserts!
      (or
        (is-eq decision "granted")
        (is-eq decision "rejected")
      )
      ERR_INVALID_APPEAL_STATUS
    )

    (map-set appeal-reviews {
      case-id: case-id,
      appeal-id: appeal-id,
    } {
      reviewed-by: tx-sender,
      reviewed-at: current-timestamp,
      decision: decision,
      decision-details: decision-details,
      review-block: current-timestamp,
    })

    (map-set appeals {
      case-id: case-id,
      appeal-id: appeal-id,
    }
      (merge appeal-data { status: decision })
    )

    (index-appeal-by-status decision case-id appeal-id)

    (print {
      event: "appeal-reviewed",
      case-id: case-id,
      appeal-id: appeal-id,
      decision: decision,
      reviewed-by: tx-sender,
    })

    (ok true)
  )
)

;; Appeal Management Read-Only Functions
(define-read-only (get-appeal
    (case-id uint)
    (appeal-id uint)
  )
  (map-get? appeals {
    case-id: case-id,
    appeal-id: appeal-id,
  })
)

(define-read-only (get-appeal-status
    (case-id uint)
    (appeal-id uint)
  )
  (match (map-get? appeals {
    case-id: case-id,
    appeal-id: appeal-id,
  })
    appeal-data (some (get status appeal-data))
    none
  )
)

(define-read-only (get-appeal-review
    (case-id uint)
    (appeal-id uint)
  )
  (map-get? appeal-reviews {
    case-id: case-id,
    appeal-id: appeal-id,
  })
)

(define-read-only (is-appeal-eligible (case-id uint))
  (if (is-appeal-eligible-internal case-id)
    (ok true)
    (err ERR_APPEAL_DEADLINE_PASSED)
  )
)

(define-read-only (get-total-appeals)
  (var-get appeal-counter)
)

(define-read-only (get-case-appeal-count (case-id uint))
  (default-to u0 (get count (map-get? case-appeal-count { case-id: case-id })))
)

(define-read-only (count-appeals-by-ground)
  {
    legal-error: (default-to u0 (get count (map-get? ground-count { ground: "legal-error" }))),
    new-evidence: (default-to u0 (get count (map-get? ground-count { ground: "new-evidence" }))),
    procedural-violation: (default-to u0
      (get count (map-get? ground-count { ground: "procedural-violation" }))
    ),
    abuse-discretion: (default-to u0
      (get count (map-get? ground-count { ground: "abuse-discretion" }))
    ),
  }
)

(define-read-only (get-status-appeal-count (status (string-ascii 20)))
  (default-to u0 (get count (map-get? status-appeal-count { status: status })))
)

(define-read-only (get-appellant-appeal-count (appellant principal))
  (default-to u0
    (get count (map-get? appellant-appeal-count { appellant: appellant }))
  )
)

(define-constant POE_CONTRACT_VERSION "1.0.0")

(define-data-var poe-proof-counter uint u0)

(define-map poe-proof-store
  { hash: (buff 32) }
  {
    sender: principal,
    sequence: uint,
    ref: (optional (string-utf8 128)),
  }
)

(define-map poe-sender-index
  {
    sender: principal,
    index: uint,
  }
  { hash: (buff 32) }
)

(define-map poe-next-index
  { sender: principal }
  { next: uint }
)

(define-read-only (poe-version)
  POE_CONTRACT_VERSION
)

(define-read-only (poe-has-proof (hash (buff 32)))
  (is-some (map-get? poe-proof-store { hash: hash }))
)

(define-read-only (poe-get-proof (hash (buff 32)))
  (map-get? poe-proof-store { hash: hash })
)

(define-read-only (poe-get-sender-proof-count (sender principal))
  (get next
    (default-to { next: u0 } (map-get? poe-next-index { sender: sender }))
  )
)

(define-read-only (poe-get-proof-by-sender-and-index
    (sender principal)
    (index uint)
  )
  (match (map-get? poe-sender-index {
    sender: sender,
    index: index,
  })
    entry (map-get? poe-proof-store { hash: (get hash entry) })
    none
  )
)

(define-public (poe-register-proof
    (hash (buff 32))
    (ref (optional (string-utf8 128)))
  )
  (if (is-some (map-get? poe-proof-store { hash: hash }))
    (ok false)
    (let (
        (sender tx-sender)
        (current-index (default-to { next: u0 } (map-get? poe-next-index { sender: sender })))
        (next-sequence (+ (var-get poe-proof-counter) u1))
        (count (get next current-index))
      )
      (begin
        (map-set poe-proof-store { hash: hash } {
          sender: sender,
          sequence: next-sequence,
          ref: ref,
        })
        (map-set poe-sender-index {
          sender: sender,
          index: count,
        } { hash: hash }
        )
        (map-set poe-next-index { sender: sender } { next: (+ count u1) })
        (var-set poe-proof-counter next-sequence)
        (ok true)
      )
    )
  )
)
