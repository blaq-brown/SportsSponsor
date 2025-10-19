;; title: SportsSponsor
;; version: 1.0.0
;; summary: Multi-signature wallet for sports sponsorship requiring team, sponsor, and league approval
;; description: A smart contract that manages sports sponsorship funds with three-party approval system

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-proposal (err u102))
(define-constant err-already-approved (err u103))
(define-constant err-already-executed (err u104))
(define-constant err-not-approved (err u105))
(define-constant err-insufficient-funds (err u106))
(define-constant err-invalid-signer (err u107))

;; data vars
(define-data-var team-signer principal contract-owner)
(define-data-var sponsor-signer principal contract-owner)
(define-data-var league-signer principal contract-owner)
(define-data-var proposal-nonce uint u0)

;; data maps
(define-map proposals
  uint
  {
    recipient: principal,
    amount: uint,
    memo: (string-utf8 256),
    team-approved: bool,
    sponsor-approved: bool,
    league-approved: bool,
    executed: bool,
    created-at: uint
  }
)

;; Tracks individual approvals for each proposal
(define-map proposal-approvals
  { proposal-id: uint, signer: principal }
  bool
)

;; read only functions

(define-read-only (get-team-signer)
  (ok (var-get team-signer))
)

(define-read-only (get-sponsor-signer)
  (ok (var-get sponsor-signer))
)

(define-read-only (get-league-signer)
  (ok (var-get league-signer))
)

(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals proposal-id))
)

(define-read-only (get-proposal-nonce)
  (ok (var-get proposal-nonce))
)

(define-read-only (get-contract-balance)
  (ok (stx-get-balance (as-contract tx-sender)))
)

(define-read-only (has-approved (proposal-id uint) (signer principal))
  (default-to false (map-get? proposal-approvals { proposal-id: proposal-id, signer: signer }))
)

(define-read-only (is-fully-approved (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal (ok (and
      (get team-approved proposal)
      (get sponsor-approved proposal)
      (get league-approved proposal)
    ))
    (err err-invalid-proposal)
  )
)

;; private functions

(define-private (is-valid-signer (signer principal))
  (or
    (is-eq signer (var-get team-signer))
    (is-eq signer (var-get sponsor-signer))
    (is-eq signer (var-get league-signer))
  )
)

(define-private (get-signer-type (signer principal))
  (if (is-eq signer (var-get team-signer))
    "team"
    (if (is-eq signer (var-get sponsor-signer))
      "sponsor"
      (if (is-eq signer (var-get league-signer))
        "league"
        "invalid"
      )
    )
  )
)

;; public functions

;; Initialize the multi-sig wallet with the three required signers
(define-public (initialize (team principal) (sponsor principal) (league principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set team-signer team)
    (var-set sponsor-signer sponsor)
    (var-set league-signer league)
    (ok true)
  )
)

;; Update team signer (only contract owner)
(define-public (set-team-signer (new-signer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set team-signer new-signer)
    (ok true)
  )
)

;; Update sponsor signer (only contract owner)
(define-public (set-sponsor-signer (new-signer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set sponsor-signer new-signer)
    (ok true)
  )
)

;; Update league signer (only contract owner)
(define-public (set-league-signer (new-signer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set league-signer new-signer)
    (ok true)
  )
)

;; Deposit STX into the sponsorship wallet
(define-public (deposit (amount uint))
  (begin
    (asserts! (> amount u0) err-insufficient-funds)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok true)
  )
)

;; Create a new spending proposal
(define-public (create-proposal (recipient principal) (amount uint) (memo (string-utf8 256)))
  (let
    (
      (proposal-id (var-get proposal-nonce))
    )
    (asserts! (is-valid-signer tx-sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-proposal)

    (map-set proposals proposal-id
      {
        recipient: recipient,
        amount: amount,
        memo: memo,
        team-approved: false,
        sponsor-approved: false,
        league-approved: false,
        executed: false,
        created-at: stacks-block-height
      }
    )

    (var-set proposal-nonce (+ proposal-id u1))
    (ok proposal-id)
  )
)

;; Approve a proposal (must be one of the three authorized signers)
(define-public (approve-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
      (signer-type (get-signer-type tx-sender))
    )
    (asserts! (not (is-eq signer-type "invalid")) err-not-authorized)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (not (has-approved proposal-id tx-sender)) err-already-approved)

    ;; Record the approval
    (map-set proposal-approvals { proposal-id: proposal-id, signer: tx-sender } true)

    ;; Update the proposal with the appropriate approval
    (map-set proposals proposal-id
      (merge proposal
        {
          team-approved: (if (is-eq signer-type "team") true (get team-approved proposal)),
          sponsor-approved: (if (is-eq signer-type "sponsor") true (get sponsor-approved proposal)),
          league-approved: (if (is-eq signer-type "league") true (get league-approved proposal))
        }
      )
    )

    (ok true)
  )
)

;; Execute a fully approved proposal
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
    )
    (asserts! (is-valid-signer tx-sender) err-not-authorized)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (get team-approved proposal) err-not-approved)
    (asserts! (get sponsor-approved proposal) err-not-approved)
    (asserts! (get league-approved proposal) err-not-approved)
    (asserts! (>= (stx-get-balance (as-contract tx-sender)) (get amount proposal)) err-insufficient-funds)

    ;; Mark as executed
    (map-set proposals proposal-id
      (merge proposal { executed: true })
    )

    ;; Transfer the funds
    (try! (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal))))

    (ok true)
  )
)

;; Revoke approval (allows a signer to change their mind before execution)
(define-public (revoke-approval (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
      (signer-type (get-signer-type tx-sender))
    )
    (asserts! (not (is-eq signer-type "invalid")) err-not-authorized)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (has-approved proposal-id tx-sender) err-not-approved)

    ;; Remove the approval record
    (map-delete proposal-approvals { proposal-id: proposal-id, signer: tx-sender })

    ;; Update the proposal
    (map-set proposals proposal-id
      (merge proposal
        {
          team-approved: (if (is-eq signer-type "team") false (get team-approved proposal)),
          sponsor-approved: (if (is-eq signer-type "sponsor") false (get sponsor-approved proposal)),
          league-approved: (if (is-eq signer-type "league") false (get league-approved proposal))
        }
      )
    )

    (ok true)
  )
)
