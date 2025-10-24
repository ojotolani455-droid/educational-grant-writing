(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))

(define-map grant-opportunities
    uint
    {
        funder-name: (string-ascii 100),
        funding-amount: uint,
        deadline-block: uint,
        focus-area: (string-ascii 50),
        opportunity-type: (string-ascii 30),
        active: bool
    }
)

(define-map proposals
    uint
    {
        opportunity-id: uint,
        organization: principal,
        project-title: (string-ascii 150),
        requested-amount: uint,
        created-at: uint,
        status: (string-ascii 20),
        consultant: principal
    }
)

(define-map budget-items
    { proposal-id: uint, item-id: uint }
    {
        category: (string-ascii 50),
        description: (string-ascii 100),
        amount: uint,
        justification: (string-ascii 200)
    }
)

(define-map submissions
    uint
    {
        proposal-id: uint,
        submitted-at: uint,
        submission-method: (string-ascii 30),
        confirmation-code: (string-ascii 50),
        submitted-by: principal
    }
)

(define-data-var next-opportunity-id uint u1)
(define-data-var next-proposal-id uint u1)
(define-data-var next-budget-item-id uint u1)
(define-data-var next-submission-id uint u1)

(define-public (add-grant-opportunity 
    (funder-name (string-ascii 100)) 
    (funding-amount uint) 
    (deadline-block uint) 
    (focus-area (string-ascii 50))
    (opportunity-type (string-ascii 30)))
    (let ((opp-id (var-get next-opportunity-id)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set grant-opportunities opp-id {
            funder-name: funder-name,
            funding-amount: funding-amount,
            deadline-block: deadline-block,
            focus-area: focus-area,
            opportunity-type: opportunity-type,
            active: true
        })
        (var-set next-opportunity-id (+ opp-id u1))
        (ok opp-id)
    )
)

(define-public (create-proposal 
    (opportunity-id uint) 
    (project-title (string-ascii 150)) 
    (requested-amount uint))
    (let 
        (
            (proposal-id (var-get next-proposal-id))
            (organization tx-sender)
        )
        (asserts! (is-some (map-get? grant-opportunities opportunity-id)) err-not-found)
        (map-set proposals proposal-id {
            opportunity-id: opportunity-id,
            organization: organization,
            project-title: project-title,
            requested-amount: requested-amount,
            created-at: stacks-block-height,
            status: "draft",
            consultant: contract-owner
        })
        (var-set next-proposal-id (+ proposal-id u1))
        (ok proposal-id)
    )
)

(define-public (add-budget-item 
    (proposal-id uint) 
    (category (string-ascii 50)) 
    (description (string-ascii 100)) 
    (amount uint)
    (justification (string-ascii 200)))
    (let ((item-id (var-get next-budget-item-id)))
        (asserts! (is-some (map-get? proposals proposal-id)) err-not-found)
        (map-set budget-items { proposal-id: proposal-id, item-id: item-id } {
            category: category,
            description: description,
            amount: amount,
            justification: justification
        })
        (var-set next-budget-item-id (+ item-id u1))
        (ok item-id)
    )
)

(define-public (submit-proposal 
    (proposal-id uint) 
    (submission-method (string-ascii 30)) 
    (confirmation-code (string-ascii 50)))
    (let 
        (
            (submission-id (var-get next-submission-id))
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
        )
        (map-set proposals proposal-id (merge proposal { status: "submitted" }))
        (map-set submissions submission-id {
            proposal-id: proposal-id,
            submitted-at: stacks-block-height,
            submission-method: submission-method,
            confirmation-code: confirmation-code,
            submitted-by: tx-sender
        })
        (var-set next-submission-id (+ submission-id u1))
        (ok submission-id)
    )
)

(define-public (update-proposal-status (proposal-id uint) (new-status (string-ascii 20)))
    (let ((proposal (unwrap! (map-get? proposals proposal-id) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set proposals proposal-id (merge proposal { status: new-status }))
        (ok true)
    )
)

(define-read-only (get-grant-opportunity (opp-id uint))
    (map-get? grant-opportunities opp-id)
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-budget-item (proposal-id uint) (item-id uint))
    (map-get? budget-items { proposal-id: proposal-id, item-id: item-id })
)

(define-read-only (get-submission (submission-id uint))
    (map-get? submissions submission-id)
)

