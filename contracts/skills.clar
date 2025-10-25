;; SkillVault - Decentralized Learning Achievement Platform

(define-trait achievement-badge-trait
  (
    (transfer (uint principal principal) (response bool uint))
    (get-owner (uint) (response (optional principal) uint))
    (get-last-token-id () (response uint uint))
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
  )
)

(define-constant ERR-UNAUTHORIZED (err u300))
(define-constant ERR-MIN-PAYMENT (err u301))
(define-constant ERR-INVALID-OPERATION (err u302))
(define-constant ERR-MILESTONE-CLAIMED (err u303))
(define-constant ERR-INVALID-TARGET (err u304))
(define-constant ERR-LOCKED (err u305))
(define-constant ERR-EXECUTION-FAIL (err u306))
(define-constant ERR-INSUFFICIENT-XP (err u307))
(define-constant ERR-INVALID-BADGE (err u308))
(define-constant ERR-LEARNER-NOT-FOUND (err u309))
(define-constant ERR-EMPTY-VALUE (err u310))

(define-constant platform-admin tx-sender)
(define-constant badge-metadata "https://skillvault.learn/badge")
(define-constant milestone-threshold u20)
(define-constant xp-bonus-rate u8)
(define-constant session-blocks u720)

(define-data-var course-fee uint u2000000)
(define-data-var cumulative-enrollment uint u0)
(define-data-var registered-learners uint u0)
(define-data-var platform-locked bool false)
(define-data-var enrollment-sequence uint u0)

(define-map learner-progress 
    principal 
    {
        total-invested: uint,
        courses-completed: uint,
        last-session-block: uint,
        milestone-unlocked: bool,
        learning-momentum: uint
    }
)

(define-map enrollment-records 
    uint 
    {
        learner: principal,
        payment: uint,
        enrolled-at: uint,
        badge-number: uint,
        subject-area: (optional (string-ascii 64))
    }
)

(define-fungible-token experience-points)

(define-private (check-admin)
    (is-eq tx-sender platform-admin)
)

(define-private (load-progress (student principal))
    (default-to 
        {
            total-invested: u0,
            courses-completed: u0,
            last-session-block: u0,
            milestone-unlocked: false,
            learning-momentum: u0
        }
        (map-get? learner-progress student)
    )
)

(define-private (update-progress (student principal) (fee uint))
    (let (
        (profile (load-progress student))
        (completed (+ (get courses-completed profile) u1))
        (invested (+ (get total-invested profile) fee))
        (momentum (get learning-momentum profile))
        (previous-block (get last-session-block profile))
        (updated-momentum (if (< (- block-height previous-block) session-blocks)
            (+ momentum u1)
            u1))
    )
    (map-set learner-progress 
        student
        {
            total-invested: invested,
            courses-completed: completed,
            last-session-block: block-height,
            milestone-unlocked: (get milestone-unlocked profile),
            learning-momentum: updated-momentum
        }
    ))
)

(define-public (enroll-course (fee uint) (subject (optional (string-ascii 64))))
    (begin
        (asserts! (not (var-get platform-locked)) ERR-LOCKED)
        (asserts! (> fee u0) ERR-EMPTY-VALUE)
        (asserts! (>= fee (var-get course-fee)) ERR-MIN-PAYMENT)
        
        (try! (stx-transfer? fee tx-sender (as-contract tx-sender)))
        
        (var-set cumulative-enrollment (+ (var-get cumulative-enrollment) fee))
        (update-progress tx-sender fee)
        
        (try! (ft-mint? experience-points fee tx-sender))
        
        (map-set enrollment-records 
            (var-get enrollment-sequence)
            {
                learner: tx-sender,
                payment: fee,
                enrolled-at: block-height,
                badge-number: (var-get enrollment-sequence),
                subject-area: subject
            }
        )
        
        (var-set enrollment-sequence (+ (var-get enrollment-sequence) u1))
        
        (if (is-eq (get courses-completed (load-progress tx-sender)) u1)
            (var-set registered-learners (+ (var-get registered-learners) u1))
            true
        )
        
        (ok true)
    )
)

(define-public (unlock-milestone-reward)
    (let (
        (profile (load-progress tx-sender))
    )
    (begin
        (asserts! (not (var-get platform-locked)) ERR-LOCKED)
        (asserts! (>= (get total-invested profile) 
            (* (var-get course-fee) milestone-threshold)) 
            ERR-INSUFFICIENT-XP)
        (asserts! (not (get milestone-unlocked profile)) ERR-MILESTONE-CLAIMED)
        
        (map-set learner-progress 
            tx-sender
            (merge profile { milestone-unlocked: true })
        )
        
        (try! (ft-mint? experience-points 
            (/ (get total-invested profile) xp-bonus-rate) 
            tx-sender))
        
        (ok true)
    ))
)

(define-public (adjust-course-fee (new-fee uint))
    (begin
        (asserts! (check-admin) ERR-UNAUTHORIZED)
        (asserts! (> new-fee u0) ERR-EMPTY-VALUE)
        (var-set course-fee new-fee)
        (ok true)
    )
)

(define-public (toggle-lock)
    (begin
        (asserts! (check-admin) ERR-UNAUTHORIZED)
        (var-set platform-locked (not (var-get platform-locked)))
        (ok true)
    )
)

(define-public (extract-funds (amount uint))
    (begin
        (asserts! (check-admin) ERR-UNAUTHORIZED)
        (asserts! (> amount u0) ERR-EMPTY-VALUE)
        (try! (as-contract (stx-transfer? amount tx-sender platform-admin)))
        (ok true)
    )
)

(define-read-only (fetch-learner-stats (student principal))
    (match (map-get? learner-progress student)
        data (ok data)
        ERR-LEARNER-NOT-FOUND
    )
)

(define-read-only (fetch-enrollment (id uint))
    (match (map-get? enrollment-records id)
        record (ok record)
        ERR-LEARNER-NOT-FOUND
    )
)

(define-read-only (platform-metrics)
    (ok {
        total-revenue: (var-get cumulative-enrollment),
        learner-count: (var-get registered-learners),
        base-fee: (var-get course-fee),
        locked-status: (var-get platform-locked),
        enrollment-id: (var-get enrollment-sequence)
    })
)