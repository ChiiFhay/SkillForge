;; SkillForge - Decentralized Skills Marketplace on Stacks
;; A peer-to-peer platform connecting clients with specialists using Bitcoin-secured escrow

;; Constants
(define-constant platform-controller tx-sender)
(define-constant err-controller-access (err u100))
(define-constant err-not-exists (err u101))
(define-constant err-unauthorized-action (err u102))
(define-constant err-profile-taken (err u103))
(define-constant err-payment-error (err u104))
(define-constant err-opportunity-locked (err u105))
(define-constant err-submission-exists (err u106))
(define-constant err-balance-low (err u107))

;; Platform commission (2.5% = 250 basis points)
(define-data-var platform-commission uint u250)

;; Sequential IDs
(define-data-var opportunity-id-counter uint u0)
(define-data-var submission-id-counter uint u0)

;; Opportunity status constants
(define-constant STATUS-ACCEPTING u1)
(define-constant STATUS-ENGAGED u2)
(define-constant STATUS-FULFILLED u3)
(define-constant STATUS-VOIDED u4)

;; Data Maps
(define-map opportunities
  uint
  {
    client: principal,
    position-title: (string-ascii 100),
    position-details: (string-utf8 500),
    compensation-pool: uint,
    reserved-funds: uint,
    opportunity-status: uint,
    engaged-specialist: (optional principal),
    creation-block: uint,
    delivery-deadline: uint
  }
)

(define-map submissions
  uint
  {
    opportunity-id: uint,
    specialist: principal,
    pitch-message: (string-utf8 500),
    quoted-rate: uint,
    submission-block: uint
  }
)

(define-map opportunity-submissions
  { opportunity-id: uint, specialist: principal }
  uint
)

(define-map specialist-profiles
  principal
  {
    profile-name: (string-ascii 50),
    bio-content: (string-utf8 200),
    engagements-completed: uint,
    earnings-lifetime: uint,
    reputation-points: uint
  }
)

;; Read-only functions
(define-read-only (query-opportunity (opportunity-id uint))
  (map-get? opportunities opportunity-id)
)

(define-read-only (query-submission (submission-id uint))
  (map-get? submissions submission-id)
)

(define-read-only (query-specialist-profile (specialist principal))
  (map-get? specialist-profiles specialist)
)

(define-read-only (query-platform-commission)
  (var-get platform-commission)
)

(define-read-only (check-has-submitted (opportunity-id uint) (specialist principal))
  (is-some (map-get? opportunity-submissions { opportunity-id: opportunity-id, specialist: specialist }))
)

(define-read-only (query-block-height)
  stacks-block-height
)

;; Public functions

;; Register specialist profile
(define-public (register-specialist (profile-name (string-ascii 50)) (bio-content (string-utf8 200)))
  (let
    (
      (existing-profile (map-get? specialist-profiles tx-sender))
    )
    (asserts! (is-none existing-profile) err-profile-taken)
    (ok (map-set specialist-profiles tx-sender {
      profile-name: profile-name,
      bio-content: bio-content,
      engagements-completed: u0,
      earnings-lifetime: u0,
      reputation-points: u0
    }))
  )
)

;; Post new opportunity
(define-public (post-opportunity 
  (position-title (string-ascii 100))
  (position-details (string-utf8 500))
  (compensation-pool uint)
  (delivery-deadline uint))
  (let
    (
      (opportunity-id (+ (var-get opportunity-id-counter) u1))
    )
    (asserts! (> compensation-pool u0) err-payment-error)
    
    ;; Lock funds in escrow
    (try! (stx-transfer? compensation-pool tx-sender (as-contract tx-sender)))
    
    (map-set opportunities opportunity-id {
      client: tx-sender,
      position-title: position-title,
      position-details: position-details,
      compensation-pool: compensation-pool,
      reserved-funds: compensation-pool,
      opportunity-status: STATUS-ACCEPTING,
      engaged-specialist: none,
      creation-block: stacks-block-height,
      delivery-deadline: delivery-deadline
    })
    
    (var-set opportunity-id-counter opportunity-id)
    (ok opportunity-id)
  )
)

;; Submit application to opportunity
(define-public (submit-application
  (opportunity-id uint)
  (pitch-message (string-utf8 500))
  (quoted-rate uint))
  (let
    (
      (opportunity (unwrap! (map-get? opportunities opportunity-id) err-not-exists))
      (submission-id (+ (var-get submission-id-counter) u1))
    )
    (asserts! (is-eq (get opportunity-status opportunity) STATUS-ACCEPTING) err-opportunity-locked)
    (asserts! (not (check-has-submitted opportunity-id tx-sender)) err-submission-exists)
    (asserts! (<= quoted-rate (get compensation-pool opportunity)) err-payment-error)
    
    (map-set submissions submission-id {
      opportunity-id: opportunity-id,
      specialist: tx-sender,
      pitch-message: pitch-message,
      quoted-rate: quoted-rate,
      submission-block: stacks-block-height
    })
    
    (map-set opportunity-submissions 
      { opportunity-id: opportunity-id, specialist: tx-sender }
      submission-id
    )
    
    (var-set submission-id-counter submission-id)
    (ok submission-id)
  )
)

;; Engage specialist
(define-public (engage-specialist (opportunity-id uint) (specialist principal))
  (let
    (
      (opportunity (unwrap! (map-get? opportunities opportunity-id) err-not-exists))
    )
    (asserts! (is-eq tx-sender (get client opportunity)) err-unauthorized-action)
    (asserts! (is-eq (get opportunity-status opportunity) STATUS-ACCEPTING) err-opportunity-locked)
    (asserts! (check-has-submitted opportunity-id specialist) err-not-exists)
    
    (map-set opportunities opportunity-id (merge opportunity {
      opportunity-status: STATUS-ENGAGED,
      engaged-specialist: (some specialist)
    }))
    
    (ok true)
  )
)

;; Finalize and pay specialist
(define-public (finalize-opportunity (opportunity-id uint))
  (let
    (
      (opportunity (unwrap! (map-get? opportunities opportunity-id) err-not-exists))
      (specialist (unwrap! (get engaged-specialist opportunity) err-not-exists))
      (total-reserved (get reserved-funds opportunity))
      (commission-cut (/ (* total-reserved (var-get platform-commission)) u10000))
      (specialist-earnings (- total-reserved commission-cut))
      (specialist-info (default-to 
        { profile-name: "", bio-content: u"", engagements-completed: u0, earnings-lifetime: u0, reputation-points: u0 }
        (map-get? specialist-profiles specialist)))
    )
    (asserts! (is-eq tx-sender (get client opportunity)) err-unauthorized-action)
    (asserts! (is-eq (get opportunity-status opportunity) STATUS-ENGAGED) err-opportunity-locked)
    
    ;; Pay specialist
    (try! (as-contract (stx-transfer? specialist-earnings tx-sender specialist)))
    
    ;; Pay platform commission
    (try! (as-contract (stx-transfer? commission-cut tx-sender platform-controller)))
    
    ;; Update opportunity status
    (map-set opportunities opportunity-id (merge opportunity { opportunity-status: STATUS-FULFILLED }))
    
    ;; Update specialist metrics
    (map-set specialist-profiles specialist (merge specialist-info {
      engagements-completed: (+ (get engagements-completed specialist-info) u1),
      earnings-lifetime: (+ (get earnings-lifetime specialist-info) specialist-earnings)
    }))
    
    (ok true)
  )
)

;; Void opportunity and refund
(define-public (void-opportunity (opportunity-id uint))
  (let
    (
      (opportunity (unwrap! (map-get? opportunities opportunity-id) err-not-exists))
      (refund-amount (get reserved-funds opportunity))
    )
    (asserts! (is-eq tx-sender (get client opportunity)) err-unauthorized-action)
    (asserts! (is-eq (get opportunity-status opportunity) STATUS-ACCEPTING) err-opportunity-locked)
    
    ;; Refund client
    (try! (as-contract (stx-transfer? refund-amount tx-sender (get client opportunity))))
    
    ;; Update opportunity status
    (map-set opportunities opportunity-id (merge opportunity { 
      opportunity-status: STATUS-VOIDED,
      reserved-funds: u0
    }))
    
    (ok true)
  )
)

;; Admin: Modify platform commission
(define-public (modify-platform-commission (new-commission uint))
  (begin
    (asserts! (is-eq tx-sender platform-controller) err-controller-access)
    (asserts! (<= new-commission u1000) err-payment-error) ;; Max 10%
    (var-set platform-commission new-commission)
    (ok true)
  )
)