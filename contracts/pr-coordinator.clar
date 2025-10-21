;; Government Public Relations Coordination Smart Contract

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-CAMPAIGN-NOT-FOUND (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-MEDIA-CONTACT-NOT-FOUND (err u104))
(define-constant ERR-CRISIS-NOT-FOUND (err u105))

;; Data variables
(define-data-var contract-owner principal tx-sender)
(define-data-var next-campaign-id uint u1)
(define-data-var next-media-contact-id uint u1)
(define-data-var next-crisis-id uint u1)

;; Campaign status constants
(define-constant STATUS-PLANNING "planning")
(define-constant STATUS-ACTIVE "active")
(define-constant STATUS-PAUSED "paused")
(define-constant STATUS-COMPLETED "completed")

;; Crisis severity levels
(define-constant SEVERITY-LOW "low")
(define-constant SEVERITY-MEDIUM "medium")
(define-constant SEVERITY-HIGH "high")
(define-constant SEVERITY-CRITICAL "critical")

;; Data structures
(define-map pr-campaigns
    { campaign-id: uint }
    {
        campaign-name: (string-ascii 200),
        government-agency: (string-ascii 200),
        campaign-manager: principal,
        objective: (string-ascii 500),
        target-audience: (string-ascii 300),
        start-date: uint,
        end-date: uint,
        budget: uint,
        status: (string-ascii 20),
        is-active: bool
    }
)

(define-map media-contacts
    { contact-id: uint }
    {
        contact-name: (string-ascii 100),
        organization: (string-ascii 150),
        contact-type: (string-ascii 50),
        email: (string-ascii 100),
        phone: (string-ascii 20),
        beat: (string-ascii 100),
        relationship-level: (string-ascii 20),
        is-verified: bool,
        last-contact-date: (optional uint)
    }
)

(define-map crisis-management
    { crisis-id: uint }
    {
        crisis-title: (string-ascii 200),
        description: (string-ascii 500),
        affected-agency: (string-ascii 200),
        severity-level: (string-ascii 20),
        response-coordinator: principal,
        detection-date: uint,
        resolution-date: (optional uint),
        is-resolved: bool,
        public-statement-issued: bool
    }
)

(define-map community-engagement
    { campaign-id: uint, engagement-type: (string-ascii 50) }
    {
        event-title: (string-ascii 200),
        event-description: (string-ascii 400),
        scheduled-date: uint,
        location: (string-ascii 200),
        expected-attendance: uint,
        actual-attendance: (optional uint),
        engagement-coordinator: principal,
        is-completed: bool
    }
)

(define-map reputation-monitoring
    { campaign-id: uint, monitoring-period: uint }
    {
        sentiment-score: uint,
        media-mentions: uint,
        positive-coverage: uint,
        negative-coverage: uint,
        neutral-coverage: uint,
        monitoring-date: uint,
        analyst: principal,
        notes: (string-ascii 400)
    }
)

(define-map crisis-responses
    { crisis-id: uint, response-sequence: uint }
    {
        response-type: (string-ascii 50),
        response-message: (string-ascii 800),
        response-channel: (string-ascii 100),
        issued-by: principal,
        issue-timestamp: uint,
        approval-status: (string-ascii 20)
    }
)

;; Public functions

;; Create new PR campaign
(define-public (create-campaign (campaign-name (string-ascii 200)) (government-agency (string-ascii 200))
                               (objective (string-ascii 500)) (target-audience (string-ascii 300))
                               (end-date uint) (budget uint))
    (let ((campaign-id (var-get next-campaign-id)))
        (begin
            (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
            (map-set pr-campaigns
                { campaign-id: campaign-id }
                {
                    campaign-name: campaign-name,
                    government-agency: government-agency,
                    campaign-manager: tx-sender,
                    objective: objective,
                    target-audience: target-audience,
                    start-date: stacks-block-height,
                    end-date: end-date,
                    budget: budget,
                    status: STATUS-PLANNING,
                    is-active: true
                }
            )
            (var-set next-campaign-id (+ campaign-id u1))
            (ok campaign-id)
        )
    )
)

;; Add media contact
(define-public (add-media-contact (contact-name (string-ascii 100)) (organization (string-ascii 150))
                                 (contact-type (string-ascii 50)) (email (string-ascii 100))
                                 (phone (string-ascii 20)) (beat (string-ascii 100))
                                 (relationship-level (string-ascii 20)))
    (let ((contact-id (var-get next-media-contact-id)))
        (begin
            (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
            (map-set media-contacts
                { contact-id: contact-id }
                {
                    contact-name: contact-name,
                    organization: organization,
                    contact-type: contact-type,
                    email: email,
                    phone: phone,
                    beat: beat,
                    relationship-level: relationship-level,
                    is-verified: true,
                    last-contact-date: none
                }
            )
            (var-set next-media-contact-id (+ contact-id u1))
            (ok contact-id)
        )
    )
)

;; Initiate crisis management
(define-public (initiate-crisis (crisis-title (string-ascii 200)) (description (string-ascii 500))
                               (affected-agency (string-ascii 200)) (severity-level (string-ascii 20)))
    (let ((crisis-id (var-get next-crisis-id)))
        (begin
            (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
            (map-set crisis-management
                { crisis-id: crisis-id }
                {
                    crisis-title: crisis-title,
                    description: description,
                    affected-agency: affected-agency,
                    severity-level: severity-level,
                    response-coordinator: tx-sender,
                    detection-date: stacks-block-height,
                    resolution-date: none,
                    is-resolved: false,
                    public-statement-issued: false
                }
            )
            (var-set next-crisis-id (+ crisis-id u1))
            (ok crisis-id)
        )
    )
)

;; Schedule community engagement
(define-public (schedule-engagement (campaign-id uint) (engagement-type (string-ascii 50))
                                  (event-title (string-ascii 200)) (event-description (string-ascii 400))
                                  (scheduled-date uint) (location (string-ascii 200))
                                  (expected-attendance uint))
    (let ((campaign-data (unwrap! (map-get? pr-campaigns { campaign-id: campaign-id }) ERR-CAMPAIGN-NOT-FOUND)))
        (begin
            (asserts! (is-eq tx-sender (get campaign-manager campaign-data)) ERR-NOT-AUTHORIZED)
            (map-set community-engagement
                { campaign-id: campaign-id, engagement-type: engagement-type }
                {
                    event-title: event-title,
                    event-description: event-description,
                    scheduled-date: scheduled-date,
                    location: location,
                    expected-attendance: expected-attendance,
                    actual-attendance: none,
                    engagement-coordinator: tx-sender,
                    is-completed: false
                }
            )
            (ok true)
        )
    )
)

;; Update reputation monitoring
(define-public (update-reputation-monitoring (campaign-id uint) (monitoring-period uint)
                                           (sentiment-score uint) (media-mentions uint)
                                           (positive-coverage uint) (negative-coverage uint)
                                           (neutral-coverage uint) (notes (string-ascii 400)))
    (let ((campaign-data (unwrap! (map-get? pr-campaigns { campaign-id: campaign-id }) ERR-CAMPAIGN-NOT-FOUND)))
        (begin
            (asserts! (or (is-eq tx-sender (get campaign-manager campaign-data))
                         (is-eq tx-sender (var-get contract-owner))) ERR-NOT-AUTHORIZED)
            (map-set reputation-monitoring
                { campaign-id: campaign-id, monitoring-period: monitoring-period }
                {
                    sentiment-score: sentiment-score,
                    media-mentions: media-mentions,
                    positive-coverage: positive-coverage,
                    negative-coverage: negative-coverage,
                    neutral-coverage: neutral-coverage,
                    monitoring-date: stacks-block-height,
                    analyst: tx-sender,
                    notes: notes
                }
            )
            (ok true)
        )
    )
)

;; Issue crisis response
(define-public (issue-crisis-response (crisis-id uint) (response-sequence uint)
                                    (response-type (string-ascii 50)) (response-message (string-ascii 800))
                                    (response-channel (string-ascii 100)))
    (let ((crisis-data (unwrap! (map-get? crisis-management { crisis-id: crisis-id }) ERR-CRISIS-NOT-FOUND)))
        (begin
            (asserts! (is-eq tx-sender (get response-coordinator crisis-data)) ERR-NOT-AUTHORIZED)
            (map-set crisis-responses
                { crisis-id: crisis-id, response-sequence: response-sequence }
                {
                    response-type: response-type,
                    response-message: response-message,
                    response-channel: response-channel,
                    issued-by: tx-sender,
                    issue-timestamp: stacks-block-height,
                    approval-status: "pending"
                }
            )
            (ok true)
        )
    )
)

;; Update campaign status
(define-public (update-campaign-status (campaign-id uint) (new-status (string-ascii 20)))
    (let ((campaign-data (unwrap! (map-get? pr-campaigns { campaign-id: campaign-id }) ERR-CAMPAIGN-NOT-FOUND)))
        (begin
            (asserts! (is-eq tx-sender (get campaign-manager campaign-data)) ERR-NOT-AUTHORIZED)
            (map-set pr-campaigns
                { campaign-id: campaign-id }
                (merge campaign-data { status: new-status })
            )
            (ok true)
        )
    )
)

;; Complete community engagement
(define-public (complete-engagement (campaign-id uint) (engagement-type (string-ascii 50))
                                   (actual-attendance uint))
    (let ((campaign-data (unwrap! (map-get? pr-campaigns { campaign-id: campaign-id }) ERR-CAMPAIGN-NOT-FOUND))
          (engagement-data (unwrap! (map-get? community-engagement { campaign-id: campaign-id, engagement-type: engagement-type }) ERR-CAMPAIGN-NOT-FOUND)))
        (begin
            (asserts! (is-eq tx-sender (get engagement-coordinator engagement-data)) ERR-NOT-AUTHORIZED)
            (map-set community-engagement
                { campaign-id: campaign-id, engagement-type: engagement-type }
                (merge engagement-data {
                    actual-attendance: (some actual-attendance),
                    is-completed: true
                })
            )
            (ok true)
        )
    )
)

;; Resolve crisis
(define-public (resolve-crisis (crisis-id uint))
    (let ((crisis-data (unwrap! (map-get? crisis-management { crisis-id: crisis-id }) ERR-CRISIS-NOT-FOUND)))
        (begin
            (asserts! (is-eq tx-sender (get response-coordinator crisis-data)) ERR-NOT-AUTHORIZED)
            (map-set crisis-management
                { crisis-id: crisis-id }
                (merge crisis-data {
                    resolution-date: (some stacks-block-height),
                    is-resolved: true
                })
            )
            (ok true)
        )
    )
)

;; Read-only functions

;; Get campaign details
(define-read-only (get-campaign (campaign-id uint))
    (map-get? pr-campaigns { campaign-id: campaign-id })
)

;; Get media contact
(define-read-only (get-media-contact (contact-id uint))
    (map-get? media-contacts { contact-id: contact-id })
)

;; Get crisis details
(define-read-only (get-crisis (crisis-id uint))
    (map-get? crisis-management { crisis-id: crisis-id })
)

;; Get community engagement
(define-read-only (get-engagement (campaign-id uint) (engagement-type (string-ascii 50)))
    (map-get? community-engagement { campaign-id: campaign-id, engagement-type: engagement-type })
)

;; Get reputation monitoring
(define-read-only (get-reputation-monitoring (campaign-id uint) (monitoring-period uint))
    (map-get? reputation-monitoring { campaign-id: campaign-id, monitoring-period: monitoring-period })
)

;; Get crisis response
(define-read-only (get-crisis-response (crisis-id uint) (response-sequence uint))
    (map-get? crisis-responses { crisis-id: crisis-id, response-sequence: response-sequence })
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (var-get contract-owner)
)


;; title: pr-coordinator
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

