;; Accessibility Compliance Tracker Contract
;; Manages ADA compliance monitoring, assessments, and remediation tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-ASSESSMENT-NOT-FOUND (err u301))
(define-constant ERR-VIOLATION-NOT-FOUND (err u302))
(define-constant ERR-INVALID-STATUS (err u303))
(define-constant ERR-INVALID-INPUT (err u304))
(define-constant ERR-FACILITY-NOT-FOUND (err u305))
(define-constant ERR-INITIATIVE-NOT-FOUND (err u306))

;; Compliance status constants
(define-constant COMPLIANCE-COMPLIANT u1)
(define-constant COMPLIANCE-NON-COMPLIANT u2)
(define-constant COMPLIANCE-PARTIAL u3)
(define-constant COMPLIANCE-PENDING-REVIEW u4)
(define-constant COMPLIANCE-UNDER-REMEDIATION u5)

;; Violation severity levels
(define-constant SEVERITY-LOW u1)
(define-constant SEVERITY-MEDIUM u2)
(define-constant SEVERITY-HIGH u3)
(define-constant SEVERITY-CRITICAL u4)

;; Assessment types
(define-constant ASSESSMENT-INITIAL u1)
(define-constant ASSESSMENT-PERIODIC u2)
(define-constant ASSESSMENT-COMPLAINT-DRIVEN u3)
(define-constant ASSESSMENT-POST-REMEDIATION u4)

;; Initiative status
(define-constant INITIATIVE-PLANNED u1)
(define-constant INITIATIVE-IN-PROGRESS u2)
(define-constant INITIATIVE-COMPLETED u3)
(define-constant INITIATIVE-CANCELLED u4)

;; Data Variables
(define-data-var next-assessment-id uint u1)
(define-data-var next-violation-id uint u1)
(define-data-var next-facility-id uint u1)
(define-data-var next-initiative-id uint u1)
(define-data-var contract-active bool true)

;; Data Maps
(define-map facilities
  { facility-id: uint }
  {
    name: (string-ascii 200),
    address: (string-ascii 300),
    facility-type: (string-ascii 100),
    description: (string-ascii 500),
    ada-requirements: (string-ascii 500),
    current-compliance-status: uint,
    last-assessment-date: (optional uint),
    next-assessment-due: (optional uint),
    created-at: uint,
    updated-at: uint
  }
)

(define-map compliance-assessments
  { assessment-id: uint }
  {
    facility-id: uint,
    assessment-type: uint,
    assessor-id: uint,
    assessment-date: uint,
    compliance-areas: (list 20 (string-ascii 100)),
    overall-status: uint,
    score: uint,
    findings: (string-ascii 1000),
    recommendations: (string-ascii 1000),
    next-review-date: uint,
    created-at: uint
  }
)

(define-map compliance-violations
  { violation-id: uint }
  {
    facility-id: uint,
    assessment-id: uint,
    violation-type: (string-ascii 100),
    description: (string-ascii 500),
    severity: uint,
    ada-section: (string-ascii 50),
    identified-date: uint,
    required-fix-date: uint,
    actual-fix-date: (optional uint),
    status: uint,
    remediation-plan: (optional (string-ascii 1000)),
    remediation-cost: (optional uint),
    responsible-party: (optional uint),
    created-at: uint,
    updated-at: uint
  }
)

(define-map improvement-initiatives
  { initiative-id: uint }
  {
    facility-id: uint,
    title: (string-ascii 200),
    description: (string-ascii 1000),
    initiative-type: (string-ascii 100),
    priority: uint,
    estimated-cost: uint,
    actual-cost: (optional uint),
    start-date: uint,
    target-completion: uint,
    actual-completion: (optional uint),
    status: uint,
    responsible-party: uint,
    progress-notes: (optional (string-ascii 1000)),
    created-by: uint,
    created-at: uint,
    updated-at: uint
  }
)

(define-map compliance-reports
  { facility-id: uint, report-date: uint }
  {
    total-assessments: uint,
    compliant-areas: uint,
    non-compliant-areas: uint,
    violations-count: uint,
    critical-violations: uint,
    remediated-violations: uint,
    overall-compliance-score: uint,
    improvement-initiatives: uint,
    generated-by: uint,
    generated-at: uint
  }
)

(define-map audit-trail
  { facility-id: uint, timestamp: uint }
  {
    action: (string-ascii 100),
    performed-by: uint,
    details: (string-ascii 500),
    previous-status: (optional uint),
    new-status: (optional uint)
  }
)

;; Read-only functions

(define-read-only (get-facility (facility-id uint))
  (map-get? facilities { facility-id: facility-id })
)

(define-read-only (get-compliance-assessment (assessment-id uint))
  (map-get? compliance-assessments { assessment-id: assessment-id })
)

(define-read-only (get-compliance-violation (violation-id uint))
  (map-get? compliance-violations { violation-id: violation-id })
)

(define-read-only (get-improvement-initiative (initiative-id uint))
  (map-get? improvement-initiatives { initiative-id: initiative-id })
)

(define-read-only (get-compliance-report (facility-id uint) (report-date uint))
  (map-get? compliance-reports { facility-id: facility-id, report-date: report-date })
)

(define-read-only (get-facility-compliance-status (facility-id uint))
  (match (get-facility facility-id)
    facility-data (get current-compliance-status facility-data)
    u0
  )
)

(define-read-only (is-facility-compliant (facility-id uint))
  (is-eq (get-facility-compliance-status facility-id) COMPLIANCE-COMPLIANT)
)

(define-read-only (get-overdue-assessments (current-date uint))
  ;; This would typically return a list of facilities with overdue assessments
  ;; For simplicity, we'll return the next facility ID as a placeholder
  (var-get next-facility-id)
)

(define-read-only (get-critical-violations (facility-id uint))
  ;; This would typically return a list of critical violations for the facility
  ;; For simplicity, we'll return the next violation ID as a placeholder
  (var-get next-violation-id)
)

;; Private functions

(define-private (is-valid-compliance-status (status uint))
  (or
    (is-eq status COMPLIANCE-COMPLIANT)
    (or
      (is-eq status COMPLIANCE-NON-COMPLIANT)
      (or
        (is-eq status COMPLIANCE-PARTIAL)
        (or
          (is-eq status COMPLIANCE-PENDING-REVIEW)
          (is-eq status COMPLIANCE-UNDER-REMEDIATION)
        )
      )
    )
  )
)

(define-private (is-valid-severity (severity uint))
  (or
    (is-eq severity SEVERITY-LOW)
    (or
      (is-eq severity SEVERITY-MEDIUM)
      (or
        (is-eq severity SEVERITY-HIGH)
        (is-eq severity SEVERITY-CRITICAL)
      )
    )
  )
)

(define-private (is-valid-assessment-type (assessment-type uint))
  (or
    (is-eq assessment-type ASSESSMENT-INITIAL)
    (or
      (is-eq assessment-type ASSESSMENT-PERIODIC)
      (or
        (is-eq assessment-type ASSESSMENT-COMPLAINT-DRIVEN)
        (is-eq assessment-type ASSESSMENT-POST-REMEDIATION)
      )
    )
  )
)

(define-private (log-audit-trail
  (facility-id uint)
  (action (string-ascii 100))
  (performed-by uint)
  (details (string-ascii 500))
  (previous-status (optional uint))
  (new-status (optional uint))
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (map-set audit-trail
      { facility-id: facility-id, timestamp: current-time }
      {
        action: action,
        performed-by: performed-by,
        details: details,
        previous-status: previous-status,
        new-status: new-status
      }
    )
    true
  )
)

;; Public functions

(define-public (register-facility
  (name (string-ascii 200))
  (address (string-ascii 300))
  (facility-type (string-ascii 100))
  (description (string-ascii 500))
  (ada-requirements (string-ascii 500))
)
  (let
    (
      (facility-id (var-get next-facility-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len address) u0) ERR-INVALID-INPUT)

    (map-set facilities
      { facility-id: facility-id }
      {
        name: name,
        address: address,
        facility-type: facility-type,
        description: description,
        ada-requirements: ada-requirements,
        current-compliance-status: COMPLIANCE-PENDING-REVIEW,
        last-assessment-date: none,
        next-assessment-due: none,
        created-at: current-time,
        updated-at: current-time
      }
    )

    (log-audit-trail facility-id "FACILITY_REGISTERED" u1 "New facility registered" none (some COMPLIANCE-PENDING-REVIEW))
    (var-set next-facility-id (+ facility-id u1))
    (ok facility-id)
  )
)

(define-public (conduct-compliance-assessment
  (facility-id uint)
  (assessment-type uint)
  (assessor-id uint)
  (compliance-areas (list 20 (string-ascii 100)))
  (overall-status uint)
  (score uint)
  (findings (string-ascii 1000))
  (recommendations (string-ascii 1000))
  (next-review-days uint)
)
  (let
    (
      (assessment-id (var-get next-assessment-id))
      (facility (unwrap! (get-facility facility-id) ERR-FACILITY-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (next-review-date (+ current-time (* next-review-days u86400))) ;; Convert days to seconds
      (previous-status (get current-compliance-status facility))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-assessment-type assessment-type) ERR-INVALID-INPUT)
    (asserts! (is-valid-compliance-status overall-status) ERR-INVALID-STATUS)
    (asserts! (<= score u100) ERR-INVALID-INPUT)

    ;; Create assessment record
    (map-set compliance-assessments
      { assessment-id: assessment-id }
      {
        facility-id: facility-id,
        assessment-type: assessment-type,
        assessor-id: assessor-id,
        assessment-date: current-time,
        compliance-areas: compliance-areas,
        overall-status: overall-status,
        score: score,
        findings: findings,
        recommendations: recommendations,
        next-review-date: next-review-date,
        created-at: current-time
      }
    )

    ;; Update facility compliance status
    (map-set facilities
      { facility-id: facility-id }
      (merge facility {
        current-compliance-status: overall-status,
        last-assessment-date: (some current-time),
        next-assessment-due: (some next-review-date),
        updated-at: current-time
      })
    )

    (log-audit-trail facility-id "ASSESSMENT_CONDUCTED" assessor-id "Compliance assessment completed" (some previous-status) (some overall-status))
    (var-set next-assessment-id (+ assessment-id u1))
    (ok assessment-id)
  )
)

(define-public (record-compliance-violation
  (facility-id uint)
  (assessment-id uint)
  (violation-type (string-ascii 100))
  (description (string-ascii 500))
  (severity uint)
  (ada-section (string-ascii 50))
  (required-fix-days uint)
)
  (let
    (
      (violation-id (var-get next-violation-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (required-fix-date (+ current-time (* required-fix-days u86400)))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (get-facility facility-id)) ERR-FACILITY-NOT-FOUND)
    (asserts! (is-some (get-compliance-assessment assessment-id)) ERR-ASSESSMENT-NOT-FOUND)
    (asserts! (is-valid-severity severity) ERR-INVALID-INPUT)
    (asserts! (> (len violation-type) u0) ERR-INVALID-INPUT)

    (map-set compliance-violations
      { violation-id: violation-id }
      {
        facility-id: facility-id,
        assessment-id: assessment-id,
        violation-type: violation-type,
        description: description,
        severity: severity,
        ada-section: ada-section,
        identified-date: current-time,
        required-fix-date: required-fix-date,
        actual-fix-date: none,
        status: COMPLIANCE-NON-COMPLIANT,
        remediation-plan: none,
        remediation-cost: none,
        responsible-party: none,
        created-at: current-time,
        updated-at: current-time
      }
    )

    (log-audit-trail facility-id "VIOLATION_RECORDED" u1 violation-type none (some COMPLIANCE-NON-COMPLIANT))
    (var-set next-violation-id (+ violation-id u1))
    (ok violation-id)
  )
)

(define-public (update-violation-remediation
  (violation-id uint)
  (remediation-plan (string-ascii 1000))
  (estimated-cost uint)
  (responsible-party uint)
)
  (let
    (
      (violation (unwrap! (get-compliance-violation violation-id) ERR-VIOLATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (> (len remediation-plan) u0) ERR-INVALID-INPUT)

    (map-set compliance-violations
      { violation-id: violation-id }
      (merge violation {
        remediation-plan: (some remediation-plan),
        remediation-cost: (some estimated-cost),
        responsible-party: (some responsible-party),
        status: COMPLIANCE-UNDER-REMEDIATION,
        updated-at: current-time
      })
    )

    (log-audit-trail (get facility-id violation) "REMEDIATION_PLANNED" responsible-party "Remediation plan created" (some (get status violation)) (some COMPLIANCE-UNDER-REMEDIATION))
    (ok true)
  )
)

(define-public (mark-violation-resolved (violation-id uint))
  (let
    (
      (violation (unwrap! (get-compliance-violation violation-id) ERR-VIOLATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status violation) COMPLIANCE-UNDER-REMEDIATION) ERR-INVALID-STATUS)

    (map-set compliance-violations
      { violation-id: violation-id }
      (merge violation {
        actual-fix-date: (some current-time),
        status: COMPLIANCE-COMPLIANT,
        updated-at: current-time
      })
    )

    (log-audit-trail (get facility-id violation) "VIOLATION_RESOLVED" u1 "Violation successfully remediated" (some COMPLIANCE-UNDER-REMEDIATION) (some COMPLIANCE-COMPLIANT))
    (ok true)
  )
)

(define-public (create-improvement-initiative
  (facility-id uint)
  (title (string-ascii 200))
  (description (string-ascii 1000))
  (initiative-type (string-ascii 100))
  (priority uint)
  (estimated-cost uint)
  (target-completion-days uint)
  (responsible-party uint)
)
  (let
    (
      (initiative-id (var-get next-initiative-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (target-completion (+ current-time (* target-completion-days u86400)))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (get-facility facility-id)) ERR-FACILITY-NOT-FOUND)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> priority u0) ERR-INVALID-INPUT)
    (asserts! (<= priority u5) ERR-INVALID-INPUT)

    (map-set improvement-initiatives
      { initiative-id: initiative-id }
      {
        facility-id: facility-id,
        title: title,
        description: description,
        initiative-type: initiative-type,
        priority: priority,
        estimated-cost: estimated-cost,
        actual-cost: none,
        start-date: current-time,
        target-completion: target-completion,
        actual-completion: none,
        status: INITIATIVE-PLANNED,
        responsible-party: responsible-party,
        progress-notes: none,
        created-by: u1,
        created-at: current-time,
        updated-at: current-time
      }
    )

    (log-audit-trail facility-id "INITIATIVE_CREATED" responsible-party title none (some INITIATIVE-PLANNED))
    (var-set next-initiative-id (+ initiative-id u1))
    (ok initiative-id)
  )
)

(define-public (update-initiative-status
  (initiative-id uint)
  (new-status uint)
  (progress-notes (optional (string-ascii 1000)))
  (actual-cost (optional uint))
)
  (let
    (
      (initiative (unwrap! (get-improvement-initiative initiative-id) ERR-INITIATIVE-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (previous-status (get status initiative))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-eq new-status INITIATIVE-PLANNED)
                  (or (is-eq new-status INITIATIVE-IN-PROGRESS)
                      (or (is-eq new-status INITIATIVE-COMPLETED)
                          (is-eq new-status INITIATIVE-CANCELLED)))) ERR-INVALID-STATUS)

    (map-set improvement-initiatives
      { initiative-id: initiative-id }
      (merge initiative {
        status: new-status,
        progress-notes: progress-notes,
        actual-cost: actual-cost,
        actual-completion: (if (is-eq new-status INITIATIVE-COMPLETED) (some current-time) (get actual-completion initiative)),
        updated-at: current-time
      })
    )

    (log-audit-trail (get facility-id initiative) "INITIATIVE_UPDATED" (get responsible-party initiative) "Initiative status updated" (some previous-status) (some new-status))
    (ok true)
  )
)

(define-public (generate-compliance-report (facility-id uint))
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (facility (unwrap! (get-facility facility-id) ERR-FACILITY-NOT-FOUND))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)

    ;; This is a simplified report generation
    ;; In a real implementation, this would aggregate data from assessments and violations
    (map-set compliance-reports
      { facility-id: facility-id, report-date: current-time }
      {
        total-assessments: u1,
        compliant-areas: u8,
        non-compliant-areas: u2,
        violations-count: u3,
        critical-violations: u1,
        remediated-violations: u2,
        overall-compliance-score: u75,
        improvement-initiatives: u2,
        generated-by: u1,
        generated-at: current-time
      }
    )

    (log-audit-trail facility-id "REPORT_GENERATED" u1 "Compliance report generated" none none)
    (ok current-time)
  )
)

;; Admin functions

(define-public (set-contract-status (active bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-active active)
    (ok true)
  )
)
