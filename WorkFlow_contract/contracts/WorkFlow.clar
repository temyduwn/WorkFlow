;; WorkFlow - Remote Work Infrastructure Oracle
;; Aggregates collaboration tech adoption and distributed workforce trends
;; into synthetic trading positions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-metric (err u102))
(define-constant err-position-not-found (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-oracle-not-registered (err u106))
(define-constant err-already-registered (err u107))

;; Data Variables
(define-data-var position-counter uint u0)
(define-data-var oracle-count uint u0)
(define-data-var total-value-locked uint u0)

;; Data Maps
;; Oracle registry - tracks authorized data providers
(define-map oracles
    principal
    {
        registered: bool,
        reputation-score: uint,
        submissions: uint
    }
)

;; Collaboration metrics - tracks various remote work metrics
(define-map collaboration-metrics
    {metric-type: (string-ascii 50), timestamp: uint}
    {
        value: uint,
        oracle: principal,
        verified: bool
    }
)

;; Workforce trends - tracks distributed workforce data
(define-map workforce-trends
    {trend-type: (string-ascii 50), period: uint}
    {
        adoption-rate: uint,
        growth-rate: int,
        data-points: uint
    }
)

;; Synthetic positions - trading positions based on oracle data
(define-map synthetic-positions
    uint
    {
        owner: principal,
        position-type: (string-ascii 20),
        entry-value: uint,
        current-value: uint,
        collateral: uint,
        is-long: bool,
        created-at: uint,
        active: bool
    }
)

;; User balances - tracks user collateral
(define-map user-balances
    principal
    uint
)

;; Position ownership tracking
(define-map user-positions
    {user: principal, position-id: uint}
    bool
)

;; Read-only functions

(define-read-only (get-oracle-info (oracle principal))
    (map-get? oracles oracle)
)

(define-read-only (get-collaboration-metric (metric-type (string-ascii 50)) (timestamp uint))
    (map-get? collaboration-metrics {metric-type: metric-type, timestamp: timestamp})
)

(define-read-only (get-workforce-trend (trend-type (string-ascii 50)) (period uint))
    (map-get? workforce-trends {trend-type: trend-type, period: period})
)

(define-read-only (get-position (position-id uint))
    (map-get? synthetic-positions position-id)
)

(define-read-only (get-user-balance (user principal))
    (default-to u0 (map-get? user-balances user))
)

(define-read-only (get-total-value-locked)
    (ok (var-get total-value-locked))
)

(define-read-only (get-position-count)
    (ok (var-get position-counter))
)

(define-read-only (is-oracle (address principal))
    (match (map-get? oracles address)
        oracle-data (ok (get registered oracle-data))
        (ok false)
    )
)

(define-read-only (owns-position (user principal) (position-id uint))
    (default-to false (map-get? user-positions {user: user, position-id: position-id}))
)

;; Public functions - Oracle Management

(define-public (register-oracle)
    (let ((caller tx-sender))
        (match (map-get? oracles caller)
            existing-oracle err-already-registered
            (begin
                (map-set oracles caller {
                    registered: true,
                    reputation-score: u100,
                    submissions: u0
                })
                (var-set oracle-count (+ (var-get oracle-count) u1))
                (ok true)
            )
        )
    )
)

(define-public (revoke-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (match (map-get? oracles oracle)
            oracle-data (begin
                (map-set oracles oracle (merge oracle-data {registered: false}))
                (ok true)
            )
            err-oracle-not-registered
        )
    )
)

;; Public functions - Data Submission

(define-public (submit-collaboration-metric
    (metric-type (string-ascii 50))
    (value uint)
    (timestamp uint))
    (let (
        (caller tx-sender)
        (oracle-data (unwrap! (map-get? oracles caller) err-oracle-not-registered))
    )
        (asserts! (get registered oracle-data) err-not-authorized)
        (map-set collaboration-metrics
            {metric-type: metric-type, timestamp: timestamp}
            {
                value: value,
                oracle: caller,
                verified: true
            }
        )
        (map-set oracles caller
            (merge oracle-data {submissions: (+ (get submissions oracle-data) u1)})
        )
        (ok true)
    )
)

(define-public (submit-workforce-trend
    (trend-type (string-ascii 50))
    (period uint)
    (adoption-rate uint)
    (growth-rate int))
    (let (
        (caller tx-sender)
        (oracle-data (unwrap! (map-get? oracles caller) err-oracle-not-registered))
    )
        (asserts! (get registered oracle-data) err-not-authorized)
        (match (map-get? workforce-trends {trend-type: trend-type, period: period})
            existing-trend
                (map-set workforce-trends
                    {trend-type: trend-type, period: period}
                    {
                        adoption-rate: adoption-rate,
                        growth-rate: growth-rate,
                        data-points: (+ (get data-points existing-trend) u1)
                    }
                )
            (map-set workforce-trends
                {trend-type: trend-type, period: period}
                {
                    adoption-rate: adoption-rate,
                    growth-rate: growth-rate,
                    data-points: u1
                }
            )
        )
        (ok true)
    )
)

;; Public functions - Position Management

(define-public (deposit-collateral (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (let (
            (caller tx-sender)
            (current-balance (get-user-balance caller))
        )
            (map-set user-balances caller (+ current-balance amount))
            (var-set total-value-locked (+ (var-get total-value-locked) amount))
            (ok true)
        )
    )
)

(define-public (withdraw-collateral (amount uint))
    (let (
        (caller tx-sender)
        (current-balance (get-user-balance caller))
    )
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (map-set user-balances caller (- current-balance amount))
        (var-set total-value-locked (- (var-get total-value-locked) amount))
        (ok true)
    )
)

(define-public (open-position
    (position-type (string-ascii 20))
    (collateral-amount uint)
    (is-long bool))
    (let (
        (caller tx-sender)
        (user-balance (get-user-balance caller))
        (position-id (var-get position-counter))
        (current-value collateral-amount)
    )
        (asserts! (>= user-balance collateral-amount) err-insufficient-balance)
        (asserts! (> collateral-amount u0) err-invalid-amount)

        ;; Deduct collateral from user balance
        (map-set user-balances caller (- user-balance collateral-amount))

        ;; Create position
        (map-set synthetic-positions position-id {
            owner: caller,
            position-type: position-type,
            entry-value: current-value,
            current-value: current-value,
            collateral: collateral-amount,
            is-long: is-long,
            created-at: stacks-block-height,
            active: true
        })

        ;; Track ownership
        (map-set user-positions {user: caller, position-id: position-id} true)

        ;; Increment counter
        (var-set position-counter (+ position-id u1))

        (ok position-id)
    )
)

(define-public (close-position (position-id uint))
    (let (
        (caller tx-sender)
        (position (unwrap! (map-get? synthetic-positions position-id) err-position-not-found))
    )
        (asserts! (is-eq caller (get owner position)) err-not-authorized)
        (asserts! (get active position) err-position-not-found)

        ;; Return collateral to user
        (let ((user-balance (get-user-balance caller)))
            (map-set user-balances caller
                (+ user-balance (get current-value position))
            )
        )

        ;; Mark position as closed
        (map-set synthetic-positions position-id
            (merge position {active: false})
        )

        (ok (get current-value position))
    )
)

(define-public (update-position-value (position-id uint) (new-value uint))
    (let (
        (caller tx-sender)
        (oracle-data (unwrap! (map-get? oracles caller) err-oracle-not-registered))
        (position (unwrap! (map-get? synthetic-positions position-id) err-position-not-found))
    )
        (asserts! (get registered oracle-data) err-not-authorized)
        (asserts! (get active position) err-position-not-found)

        (map-set synthetic-positions position-id
            (merge position {current-value: new-value})
        )

        (ok true)
    )
)

;; Administrative functions

(define-public (update-oracle-reputation (oracle principal) (new-score uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (match (map-get? oracles oracle)
            oracle-data (begin
                (map-set oracles oracle
                    (merge oracle-data {reputation-score: new-score})
                )
                (ok true)
            )
            err-oracle-not-registered
        )
    )
)
