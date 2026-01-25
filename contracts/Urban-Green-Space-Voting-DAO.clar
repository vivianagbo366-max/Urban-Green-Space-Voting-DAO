(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-UNAUTHORIZED (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-VOTING-ENDED (err u104))
(define-constant ERR-VOTING-ACTIVE (err u105))
(define-constant ERR-INSUFFICIENT-STAKE (err u106))
(define-constant ERR-PROPOSAL-EXISTS (err u107))
(define-constant ERR-INVALID-DURATION (err u108))
(define-constant ERR-INVALID-STAKE (err u109))
(define-constant ERR-SELF-DELEGATION (err u110))
(define-constant ERR-ALREADY-DELEGATED (err u111))
(define-constant ERR-NO-DELEGATION (err u112))

(define-data-var proposal-count uint u0)
(define-data-var min-stake-amount uint u1000)
(define-data-var voting-duration uint u1440)
(define-data-var dao-treasury uint u0)

(define-map proposals
  uint
  {
    id: uint,
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    location: (string-ascii 200),
    budget: uint,
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    executed: bool,
    stake-amount: uint
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, stake: uint, block-height: uint }
)

(define-map member-stakes
  principal
  uint
)

(define-map vote-delegations
  principal
  principal
)

(define-map delegated-power
  principal
  uint
)

(define-map green-spaces
  uint
  {
    id: uint,
    name: (string-ascii 100),
    location: (string-ascii 200),
    size: uint,
    status: (string-ascii 50),
    maintainer: (optional principal),
    funding: uint,
    created-block: uint
  }
)

(define-data-var space-count uint u0)

(define-public (stake-tokens (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-STAKE)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set dao-treasury (+ (var-get dao-treasury) amount))
    (map-set member-stakes tx-sender 
      (+ (default-to u0 (map-get? member-stakes tx-sender)) amount))
    (ok true)
  )
)

(define-public (unstake-tokens (amount uint))
  (let (
    (current-stake (default-to u0 (map-get? member-stakes tx-sender)))
  )
    (asserts! (>= current-stake amount) ERR-INSUFFICIENT-STAKE)
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    (var-set dao-treasury (- (var-get dao-treasury) amount))
    (map-set member-stakes tx-sender (- current-stake amount))
    (ok true)
  )
)

(define-public (create-proposal 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (location (string-ascii 200))
  (budget uint)
  (stake-amount uint)
)
  (let (
    (proposal-id (+ (var-get proposal-count) u1))
    (member-stake (default-to u0 (map-get? member-stakes tx-sender)))
    (start-block burn-block-height)
    (end-block (+ start-block (var-get voting-duration)))
  )
    (asserts! (>= member-stake (var-get min-stake-amount)) ERR-INSUFFICIENT-STAKE)
    (asserts! (>= stake-amount (var-get min-stake-amount)) ERR-INSUFFICIENT-STAKE)
    (asserts! (> (var-get voting-duration) u0) ERR-INVALID-DURATION)
    
    (map-set proposals proposal-id {
      id: proposal-id,
      proposer: tx-sender,
      title: title,
      description: description,
      location: location,
      budget: budget,
      votes-for: u0,
      votes-against: u0,
      start-block: start-block,
      end-block: end-block,
      executed: false,
      stake-amount: stake-amount
    })
    
    (var-set proposal-count proposal-id)
    (ok proposal-id)
  )
)

(define-public (vote (proposal-id uint) (support bool))
  (let (
    (proposal (unwrap! (map-get? proposals proposal-id) ERR-NOT-FOUND))
    (voter-stake (default-to u0 (map-get? member-stakes tx-sender)))
    (current-block burn-block-height)
  )
    (asserts! (>= voter-stake (var-get min-stake-amount)) ERR-INSUFFICIENT-STAKE)
    (asserts! (<= current-block (get end-block proposal)) ERR-VOTING-ENDED)
    (asserts! (>= current-block (get start-block proposal)) ERR-VOTING-ENDED)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR-ALREADY-VOTED)
    
    (map-set votes 
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: support, stake: voter-stake, block-height: current-block }
    )
    
    (if support
      (map-set proposals proposal-id 
        (merge proposal { votes-for: (+ (get votes-for proposal) voter-stake) })
      )
      (map-set proposals proposal-id 
        (merge proposal { votes-against: (+ (get votes-against proposal) voter-stake) })
      )
    )
    
    (ok true)
  )
)

(define-public (execute-proposal (proposal-id uint))
  (let (
    (proposal (unwrap! (map-get? proposals proposal-id) ERR-NOT-FOUND))
    (current-block burn-block-height)
  )
    (asserts! (is-eq tx-sender (get proposer proposal)) ERR-UNAUTHORIZED)
    (asserts! (> current-block (get end-block proposal)) ERR-VOTING-ACTIVE)
    (asserts! (not (get executed proposal)) ERR-VOTING-ENDED)
    (asserts! (> (get votes-for proposal) (get votes-against proposal)) ERR-UNAUTHORIZED)
    
    (map-set proposals proposal-id 
      (merge proposal { executed: true })
    )
    
    (unwrap-panic (create-green-space 
      (get title proposal)
      (get location proposal)
      (get budget proposal)
      (get proposer proposal)
    ))
    
    (ok true)
  )
)

(define-private (create-green-space 
  (name (string-ascii 100))
  (location (string-ascii 200))
  (funding uint)
  (maintainer principal)
)
  (let (
    (space-id (+ (var-get space-count) u1))
  )
    (map-set green-spaces space-id {
      id: space-id,
      name: name,
      location: location,
      size: u0,
      status: "planned",
      maintainer: (some maintainer),
      funding: funding,
      created-block: burn-block-height
    })
    
    (var-set space-count space-id)
    (ok space-id)
  )
)

(define-public (update-space-status (space-id uint) (new-status (string-ascii 50)))
  (let (
    (space (unwrap! (map-get? green-spaces space-id) ERR-NOT-FOUND))
  )
    (asserts! (is-eq (some tx-sender) (get maintainer space)) ERR-UNAUTHORIZED)
    
    (map-set green-spaces space-id 
      (merge space { status: new-status })
    )
    
    (ok true)
  )
)

(define-public (fund-space (space-id uint) (amount uint))
  (let (
    (space (unwrap! (map-get? green-spaces space-id) ERR-NOT-FOUND))
  )
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set dao-treasury (+ (var-get dao-treasury) amount))
    
    (map-set green-spaces space-id 
      (merge space { funding: (+ (get funding space) amount) })
    )
    
    (ok true)
  )
)

(define-public (withdraw-funds (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (<= amount (var-get dao-treasury)) ERR-INSUFFICIENT-STAKE)
    
    (try! (as-contract (stx-transfer? amount tx-sender recipient)))
    (var-set dao-treasury (- (var-get dao-treasury) amount))
    
    (ok true)
  )
)

(define-public (set-min-stake (new-amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set min-stake-amount new-amount)
    (ok true)
  )
)

(define-public (set-voting-duration (new-duration uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (> new-duration u0) ERR-INVALID-DURATION)
    (var-set voting-duration new-duration)
    (ok true)
  )
)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-member-stake (member principal))
  (default-to u0 (map-get? member-stakes member))
)

(define-read-only (get-green-space (space-id uint))
  (map-get? green-spaces space-id)
)

(define-read-only (get-proposal-count)
  (var-get proposal-count)
)

(define-read-only (get-space-count)
  (var-get space-count)
)

(define-read-only (get-dao-treasury)
  (var-get dao-treasury)
)

(define-read-only (get-min-stake)
  (var-get min-stake-amount)
)

(define-read-only (get-voting-duration)
  (var-get voting-duration)
)

(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
      (let (
        (current-block burn-block-height)
      )
        (and 
          (>= current-block (get start-block proposal))
          (<= current-block (get end-block proposal))
          (not (get executed proposal))
        )
      )
    false
  )
)

(define-read-only (get-proposal-result (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
      (let (
        (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
        (approval-rate (if (> total-votes u0)
          (/ (* (get votes-for proposal) u100) total-votes)
          u0
        ))
      )
        (ok {
          votes-for: (get votes-for proposal),
          votes-against: (get votes-against proposal),
          total-votes: total-votes,
          approval-rate: approval-rate,
          passed: (> (get votes-for proposal) (get votes-against proposal))
        })
      )
    ERR-NOT-FOUND
  )
)

(define-public (delegate-vote (delegate principal))
  (let (
    (delegator-stake (default-to u0 (map-get? member-stakes tx-sender)))
    (current-delegated (default-to u0 (map-get? delegated-power delegate)))
  )
    (asserts! (not (is-eq tx-sender delegate)) ERR-SELF-DELEGATION)
    (asserts! (is-none (map-get? vote-delegations tx-sender)) ERR-ALREADY-DELEGATED)
    (asserts! (> delegator-stake u0) ERR-INSUFFICIENT-STAKE)
    
    (map-set vote-delegations tx-sender delegate)
    (map-set delegated-power delegate (+ current-delegated delegator-stake))
    
    (ok true)
  )
)

(define-public (revoke-delegation)
  (let (
    (delegate (unwrap! (map-get? vote-delegations tx-sender) ERR-NO-DELEGATION))
    (delegator-stake (default-to u0 (map-get? member-stakes tx-sender)))
    (current-delegated (default-to u0 (map-get? delegated-power delegate)))
  )
    (map-delete vote-delegations tx-sender)
    (map-set delegated-power delegate 
      (if (>= current-delegated delegator-stake)
        (- current-delegated delegator-stake)
        u0
      )
    )
    
    (ok true)
  )
)

(define-read-only (get-delegate (member principal))
  (map-get? vote-delegations member)
)

(define-read-only (get-delegated-power (delegate principal))
  (default-to u0 (map-get? delegated-power delegate))
)

(define-read-only (get-total-voting-power (member principal))
  (let (
    (own-stake (default-to u0 (map-get? member-stakes member)))
    (received-power (default-to u0 (map-get? delegated-power member)))
  )
    (+ own-stake received-power)
  )
)
