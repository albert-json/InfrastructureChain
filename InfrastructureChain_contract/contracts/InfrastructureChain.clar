;; title: InfrastructureChain
;; version: 1.0.0
;; summary: Municipal coordination platform for infrastructure and civic works initiatives
;; description: Features transparent proposals, multi-phase authorizations, and escrow-managed initiative funding

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-phase (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-proposal-not-active (err u106))
(define-constant err-already-voted (err u107))
(define-constant err-invalid-amount (err u108))
(define-constant err-phase-not-completed (err u109))
(define-constant err-already-approved (err u110))

;; Proposal phases
(define-constant phase-proposed u1)
(define-constant phase-community-review u2)
(define-constant phase-technical-review u3)
(define-constant phase-funding-approved u4)
(define-constant phase-in-progress u5)
(define-constant phase-completed u6)
(define-constant phase-rejected u7)

;; data vars
(define-data-var proposal-nonce uint u0)
(define-data-var min-community-approvals uint u5)
(define-data-var technical-reviewer-count uint u0)

;; data maps

;; Stores proposal details
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    requested-amount: uint,
    current-phase: uint,
    community-approvals: uint,
    technical-approvals: uint,
    created-at: uint,
    funded-amount: uint,
    is-active: bool
  }
)

;; Tracks community votes on proposals
(define-map community-votes
  { proposal-id: uint, voter: principal }
  { approved: bool, voted-at: uint }
)

;; Tracks technical reviewer approvals
(define-map technical-reviews
  { proposal-id: uint, reviewer: principal }
  { approved: bool, reviewed-at: uint, notes: (string-ascii 200) }
)

;; Authorized technical reviewers
(define-map technical-reviewers
  { reviewer: principal }
  { authorized: bool, added-at: uint }
)

;; Escrow funds for each proposal
(define-map proposal-escrow
  { proposal-id: uint }
  { amount: uint, released: uint }
)

;; Milestone tracking for proposals
(define-map proposal-milestones
  { proposal-id: uint, milestone-id: uint }
  {
    description: (string-ascii 200),
    amount: uint,
    completed: bool,
    approved-by: (optional principal)
  }
)

;; Track milestone count per proposal
(define-map milestone-count
  { proposal-id: uint }
  { count: uint }
)

;; public functions

;; Submit a new infrastructure proposal
(define-public (submit-proposal (title (string-ascii 100)) (description (string-ascii 500)) (requested-amount uint))
  (let
    (
      (proposal-id (+ (var-get proposal-nonce) u1))
    )
    (asserts! (> requested-amount u0) err-invalid-amount)
    (map-set proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        requested-amount: requested-amount,
        current-phase: phase-proposed,
        community-approvals: u0,
        technical-approvals: u0,
        created-at: stacks-block-height,
        funded-amount: u0,
        is-active: true
      }
    )
    (map-set proposal-escrow
      { proposal-id: proposal-id }
      { amount: u0, released: u0 }
    )
    (var-set proposal-nonce proposal-id)
    (ok proposal-id)
  )
)

;; Community members vote to approve a proposal
(define-public (community-approve-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (existing-vote (map-get? community-votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    (asserts! (get is-active proposal) err-proposal-not-active)
    (asserts! (is-none existing-vote) err-already-voted)
    (asserts! (or (is-eq (get current-phase proposal) phase-proposed)
                  (is-eq (get current-phase proposal) phase-community-review)) err-invalid-phase)

    ;; Record the vote
    (map-set community-votes
      { proposal-id: proposal-id, voter: tx-sender }
      { approved: true, voted-at: stacks-block-height }
    )

    ;; Update approval count
    (let
      (
        (new-approvals (+ (get community-approvals proposal) u1))
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal {
          community-approvals: new-approvals,
          current-phase: (if (>= new-approvals (var-get min-community-approvals))
                            phase-technical-review
                            phase-community-review)
        })
      )
      (ok true)
    )
  )
)

;; Technical reviewer approves a proposal
(define-public (technical-approve-proposal (proposal-id uint) (notes (string-ascii 200)))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (reviewer-status (unwrap! (map-get? technical-reviewers { reviewer: tx-sender }) err-unauthorized))
      (existing-review (map-get? technical-reviews { proposal-id: proposal-id, reviewer: tx-sender }))
    )
    (asserts! (get authorized reviewer-status) err-unauthorized)
    (asserts! (get is-active proposal) err-proposal-not-active)
    (asserts! (is-none existing-review) err-already-approved)
    (asserts! (is-eq (get current-phase proposal) phase-technical-review) err-invalid-phase)

    ;; Record the technical review
    (map-set technical-reviews
      { proposal-id: proposal-id, reviewer: tx-sender }
      { approved: true, reviewed-at: stacks-block-height, notes: notes }
    )

    ;; Update technical approval count
    (let
      (
        (new-tech-approvals (+ (get technical-approvals proposal) u1))
        (required-approvals (/ (var-get technical-reviewer-count) u2))
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal {
          technical-approvals: new-tech-approvals,
          current-phase: (if (>= new-tech-approvals required-approvals)
                            phase-funding-approved
                            phase-technical-review)
        })
      )
      (ok true)
    )
  )
)

;; Fund a proposal (transfers STX to escrow)
(define-public (fund-proposal (proposal-id uint) (amount uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (escrow (unwrap! (map-get? proposal-escrow { proposal-id: proposal-id }) err-not-found))
    )
    (asserts! (get is-active proposal) err-proposal-not-active)
    (asserts! (is-eq (get current-phase proposal) phase-funding-approved) err-invalid-phase)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Transfer STX to contract escrow
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    ;; Update escrow and proposal funded amount
    (let
      (
        (new-escrow-amount (+ (get amount escrow) amount))
        (new-funded-amount (+ (get funded-amount proposal) amount))
      )
      (map-set proposal-escrow
        { proposal-id: proposal-id }
        { amount: new-escrow-amount, released: (get released escrow) }
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal {
          funded-amount: new-funded-amount,
          current-phase: (if (>= new-funded-amount (get requested-amount proposal))
                            phase-in-progress
                            phase-funding-approved)
        })
      )
      (ok true)
    )
  )
)

;; Add a milestone to a proposal
(define-public (add-milestone (proposal-id uint) (description (string-ascii 200)) (amount uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (current-count (default-to { count: u0 } (map-get? milestone-count { proposal-id: proposal-id })))
      (milestone-id (+ (get count current-count) u1))
    )
    (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)
    (asserts! (get is-active proposal) err-proposal-not-active)
    (asserts! (is-eq (get current-phase proposal) phase-in-progress) err-invalid-phase)

    (map-set proposal-milestones
      { proposal-id: proposal-id, milestone-id: milestone-id }
      {
        description: description,
        amount: amount,
        completed: false,
        approved-by: none
      }
    )
    (map-set milestone-count
      { proposal-id: proposal-id }
      { count: milestone-id }
    )
    (ok milestone-id)
  )
)

;; Approve milestone completion and release funds
(define-public (approve-milestone (proposal-id uint) (milestone-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (milestone (unwrap! (map-get? proposal-milestones { proposal-id: proposal-id, milestone-id: milestone-id }) err-not-found))
      (reviewer-status (unwrap! (map-get? technical-reviewers { reviewer: tx-sender }) err-unauthorized))
      (escrow (unwrap! (map-get? proposal-escrow { proposal-id: proposal-id }) err-not-found))
    )
    (asserts! (get authorized reviewer-status) err-unauthorized)
    (asserts! (get is-active proposal) err-proposal-not-active)
    (asserts! (is-eq (get current-phase proposal) phase-in-progress) err-invalid-phase)
    (asserts! (not (get completed milestone)) err-already-approved)

    (let
      (
        (milestone-amount (get amount milestone))
        (available-funds (- (get amount escrow) (get released escrow)))
      )
      (asserts! (>= available-funds milestone-amount) err-insufficient-funds)

      ;; Mark milestone as completed
      (map-set proposal-milestones
        { proposal-id: proposal-id, milestone-id: milestone-id }
        (merge milestone { completed: true, approved-by: (some tx-sender) })
      )

      ;; Release funds to proposer
      (try! (as-contract (stx-transfer? milestone-amount tx-sender (get proposer proposal))))

      ;; Update escrow released amount
      (map-set proposal-escrow
        { proposal-id: proposal-id }
        { amount: (get amount escrow), released: (+ (get released escrow) milestone-amount) }
      )
      (ok true)
    )
  )
)

;; Mark proposal as completed
(define-public (complete-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)
    (asserts! (get is-active proposal) err-proposal-not-active)
    (asserts! (is-eq (get current-phase proposal) phase-in-progress) err-invalid-phase)

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { current-phase: phase-completed })
    )
    (ok true)
  )
)

;; Reject a proposal (owner only, can be used to handle disputes)
(define-public (reject-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get is-active proposal) err-proposal-not-active)

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        current-phase: phase-rejected,
        is-active: false
      })
    )
    (ok true)
  )
)

;; Add a technical reviewer (owner only)
(define-public (add-technical-reviewer (reviewer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? technical-reviewers { reviewer: reviewer })) err-already-exists)

    (map-set technical-reviewers
      { reviewer: reviewer }
      { authorized: true, added-at: stacks-block-height }
    )
    (var-set technical-reviewer-count (+ (var-get technical-reviewer-count) u1))
    (ok true)
  )
)

;; Remove a technical reviewer (owner only)
(define-public (remove-technical-reviewer (reviewer principal))
  (let
    (
      (reviewer-status (unwrap! (map-get? technical-reviewers { reviewer: reviewer }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get authorized reviewer-status) err-not-found)

    (map-set technical-reviewers
      { reviewer: reviewer }
      (merge reviewer-status { authorized: false })
    )
    (var-set technical-reviewer-count (- (var-get technical-reviewer-count) u1))
    (ok true)
  )
)

;; Update minimum community approvals required (owner only)
(define-public (set-min-community-approvals (min-approvals uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> min-approvals u0) err-invalid-amount)
    (var-set min-community-approvals min-approvals)
    (ok true)
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get proposal escrow details
(define-read-only (get-proposal-escrow (proposal-id uint))
  (map-get? proposal-escrow { proposal-id: proposal-id })
)

;; Get community vote status
(define-read-only (get-community-vote (proposal-id uint) (voter principal))
  (map-get? community-votes { proposal-id: proposal-id, voter: voter })
)

;; Get technical review
(define-read-only (get-technical-review (proposal-id uint) (reviewer principal))
  (map-get? technical-reviews { proposal-id: proposal-id, reviewer: reviewer })
)

;; Check if address is a technical reviewer
(define-read-only (is-technical-reviewer (reviewer principal))
  (match (map-get? technical-reviewers { reviewer: reviewer })
    reviewer-data (get authorized reviewer-data)
    false
  )
)

;; Get milestone details
(define-read-only (get-milestone (proposal-id uint) (milestone-id uint))
  (map-get? proposal-milestones { proposal-id: proposal-id, milestone-id: milestone-id })
)

;; Get milestone count for a proposal
(define-read-only (get-milestone-count (proposal-id uint))
  (match (map-get? milestone-count { proposal-id: proposal-id })
    count-data (get count count-data)
    u0
  )
)

;; Get current proposal nonce (total proposals created)
(define-read-only (get-proposal-nonce)
  (var-get proposal-nonce)
)

;; Get minimum community approvals required
(define-read-only (get-min-community-approvals)
  (var-get min-community-approvals)
)

;; Get total technical reviewer count
(define-read-only (get-technical-reviewer-count)
  (var-get technical-reviewer-count)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  contract-owner
)
