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
