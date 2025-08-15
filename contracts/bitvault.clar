;; BitVault Pro: Institutional Bitcoin Capital Markets Protocol
;;
;; An enterprise-grade decentralized finance infrastructure that transforms 
;; Bitcoin holdings into productive capital through sophisticated collateral 
;; management and algorithmic lending mechanisms on Stacks Layer 2.
;;
;; PROTOCOL OVERVIEW
;;
;; BitVault Pro revolutionizes Bitcoin-based lending by creating a trustless 
;; financial ecosystem where Bitcoin holders can unlock liquidity without 
;; selling their digital assets. Built on Stacks Layer 2, this protocol 
;; delivers institutional-grade performance while maintaining Bitcoin's 
;; inherent security and decentralization principles.

;; PROTOCOL CONSTANTS & ERROR DEFINITIONS

(define-constant CONTRACT-OWNER tx-sender)

;; Error Codes - Comprehensive error handling for all protocol operations
(define-constant ERR-NOT-AUTHORIZED (err u1000))
(define-constant ERR-INSUFFICIENT-BALANCE (err u1001))
(define-constant ERR-COLLATERAL-RATIO-TOO-LOW (err u1002))
(define-constant ERR-BORROW-LIMIT-REACHED (err u1003))
(define-constant ERR-NOT-LIQUIDATABLE (err u1004))
(define-constant ERR-ALREADY-INITIALIZED (err u1005))
(define-constant ERR-NOT-INITIALIZED (err u1006))
(define-constant ERR-INVALID-AMOUNT (err u1007))
(define-constant ERR-INSUFFICIENT-COLLATERAL (err u1008))
(define-constant ERR-REPAY-EXCEEDS-DEBT (err u1009))
(define-constant ERR-ORACLE-ERROR (err u1010))
(define-constant ERR-PAUSED (err u1011))
(define-constant ERR-LOAN-DOES-NOT-EXIST (err u1012))

;; PROTOCOL CONFIGURATION VARIABLES

;; Risk Management Parameters
(define-data-var minimum-collateral-ratio uint u150) ;; 150% minimum collateralization
(define-data-var liquidation-threshold uint u125) ;; 125% liquidation trigger
(define-data-var liquidation-penalty uint u10) ;; 10% liquidation penalty
(define-data-var interest-rate-per-block uint u100) ;; 0.01% per block (basis points)
(define-data-var protocol-fee uint u10) ;; 1% protocol fee on interest

;; Protocol State Management
(define-data-var protocol-paused bool false)
(define-data-var protocol-initialized bool false)

;; External Contract References
(define-data-var oracle-contract principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.btc-oracle)
(define-data-var dex-contract principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.dex)
(define-data-var stablecoin-contract principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.usda-token)
(define-data-var sbtc-contract principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.sbtc-token)

;; Protocol Analytics & Metrics
(define-data-var total-sbtc-locked uint u0)
(define-data-var total-stablecoin-borrowed uint u0)
(define-data-var last-block-interest-calculated uint u0)

;; DATA STORAGE MAPS

;; User Collateral Tracking
(define-map user-collateral
  { user: principal }
  { amount: uint }
)

;; User Loan Management
(define-map user-loans
  { user: principal }
  {
    borrowed-amount: uint,
    interest-accumulated: uint,
    last-interest-block: uint,
    liquidated: bool,
  }
)

;; Access Control Management
(define-map authorized-addresses
  { address: principal }
  { authorized: bool }
)

;; PROTOCOL INITIALIZATION

(define-public (initialize
    (sbtc-token-contract principal)
    (stablecoin-token-contract principal)
    (oracle-contract-address principal)
    (dex-contract-address principal)
  )
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get protocol-initialized)) ERR-ALREADY-INITIALIZED)

    (var-set sbtc-contract sbtc-token-contract)
    (var-set stablecoin-contract stablecoin-token-contract)
    (var-set oracle-contract oracle-contract-address)
    (var-set dex-contract dex-contract-address)
    (var-set protocol-initialized true)
    (var-set last-block-interest-calculated stacks-block-height)

    (ok true)
  )
)

;; ACCESS CONTROL & PERMISSIONS

(define-private (is-authorized)
  (or
    (is-eq tx-sender CONTRACT-OWNER)
    (default-to false
      (get authorized (map-get? authorized-addresses { address: tx-sender }))
    )
  )
)

(define-public (add-authorized-address (address principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-addresses { address: address } { authorized: true }))
  )
)

(define-public (remove-authorized-address (address principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-addresses { address: address } { authorized: false }))
  )
)

;; EMERGENCY CONTROLS

(define-public (pause-protocol)
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (ok (var-set protocol-paused true))
  )
)

(define-public (unpause-protocol)
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (ok (var-set protocol-paused false))
  )
)

;; PROTOCOL PARAMETER MANAGEMENT

(define-public (update-minimum-collateral-ratio (new-ratio uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (ok (var-set minimum-collateral-ratio new-ratio))
  )
)

(define-public (update-liquidation-threshold (new-threshold uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (ok (var-set liquidation-threshold new-threshold))
  )
)

(define-public (update-liquidation-penalty (new-penalty uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (ok (var-set liquidation-penalty new-penalty))
  )
)

(define-public (update-interest-rate (new-rate uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (try! (update-global-interest))
    (ok (var-set interest-rate-per-block new-rate))
  )
)

(define-public (update-protocol-fee (new-fee uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (ok (var-set protocol-fee new-fee))
  )
)

;; ORACLE PRICE FEED INTEGRATION

(define-read-only (get-sbtc-price)
  ;; For now, return a mock price - in production, this would integrate with actual oracle
  ;; The oracle integration would need to be implemented based on the specific oracle contract
  (ok u50000)
  ;; Mock BTC price of $50,000
)

;; COLLATERAL MANAGEMENT SYSTEM

(define-public (deposit-collateral (amount uint))
  (begin
    (asserts! (var-get protocol-initialized) ERR-NOT-INITIALIZED)
    (asserts! (not (var-get protocol-paused)) ERR-PAUSED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    (let ((transfer-result (contract-call? (var-get sbtc-contract) transfer amount tx-sender
        (as-contract tx-sender)
      )))
      (match transfer-result
        success (let (
            (current-collateral (default-to { amount: u0 }
              (map-get? user-collateral { user: tx-sender })
            ))
            (new-amount (+ (get amount current-collateral) amount))
          )
          (map-set user-collateral { user: tx-sender } { amount: new-amount })
          (var-set total-sbtc-locked (+ (var-get total-sbtc-locked) amount))
          (ok true)
        )
        error (err error)
      )
    )
  )
)

(define-public (withdraw-collateral (amount uint))
  (begin
    (asserts! (var-get protocol-initialized) ERR-NOT-INITIALIZED)
    (asserts! (not (var-get protocol-paused)) ERR-PAUSED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    (let (
        (current-collateral (default-to { amount: u0 } (map-get? user-collateral { user: tx-sender })))
        (current-loan (default-to {
          borrowed-amount: u0,
          interest-accumulated: u0,
          last-interest-block: u0,
          liquidated: false,
        }
          (map-get? user-loans { user: tx-sender })
        ))
      )
      (asserts! (>= (get amount current-collateral) amount)
        ERR-INSUFFICIENT-BALANCE
      )

      (let ((new-collateral-amount (- (get amount current-collateral) amount)))
        (if (>
            (+ (get borrowed-amount current-loan)
              (get interest-accumulated current-loan)
            )
            u0
          )
          (let (
              (price-response (try! (get-sbtc-price)))
              (collateral-value-after-withdrawal (* new-collateral-amount price-response))
              (total-debt (+ (get borrowed-amount current-loan)
                (get interest-accumulated current-loan)
              ))
              (collateral-ratio (if (> total-debt u0)
                (/ (* collateral-value-after-withdrawal u100) total-debt)
                u0
              ))
            )
            (asserts! (>= collateral-ratio (var-get minimum-collateral-ratio))
              ERR-COLLATERAL-RATIO-TOO-LOW
            )

            (map-set user-collateral { user: tx-sender } { amount: new-collateral-amount })
            (var-set total-sbtc-locked (- (var-get total-sbtc-locked) amount))

            (as-contract (contract-call? (var-get sbtc-contract) transfer amount tx-sender
              tx-sender
            ))
          )
          (begin
            (map-set user-collateral { user: tx-sender } { amount: new-collateral-amount })
            (var-set total-sbtc-locked (- (var-get total-sbtc-locked) amount))

            (as-contract (contract-call? (var-get sbtc-contract) transfer amount tx-sender
              tx-sender
            ))
          )
        )
      )
    )
  )
)

;; INTEREST CALCULATION ENGINE

(define-private (calculate-interest
    (principal uint)
    (interest-rate uint)
    (blocks uint)
  )
  (/ (* (* principal interest-rate) blocks) u100000000)
)

(define-private (update-loan-interest (user principal))
  (let ((current-loan (map-get? user-loans { user: user })))
    (match current-loan
      loan (let (
          (blocks-elapsed (- stacks-block-height (get last-interest-block loan)))
          (new-interest (calculate-interest (get borrowed-amount loan)
            (var-get interest-rate-per-block) blocks-elapsed
          ))
          (updated-interest (+ (get interest-accumulated loan) new-interest))
        )
        (map-set user-loans { user: user } {
          borrowed-amount: (get borrowed-amount loan),
          interest-accumulated: updated-interest,
          last-interest-block: stacks-block-height,
          liquidated: (get liquidated loan),
        })
        true
      )
      false
    )
  )
)

(define-public (update-global-interest)
  (begin
    (asserts! (var-get protocol-initialized) ERR-NOT-INITIALIZED)
    (var-set last-block-interest-calculated stacks-block-height)
    (ok true)
  )
)

;; LENDING & BORROWING OPERATIONS

(define-public (borrow (amount uint))
  (begin
    (asserts! (var-get protocol-initialized) ERR-NOT-INITIALIZED)
    (asserts! (not (var-get protocol-paused)) ERR-PAUSED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    (update-loan-interest tx-sender)

    (let (
        (current-collateral (default-to { amount: u0 } (map-get? user-collateral { user: tx-sender })))
        (current-loan (default-to {
          borrowed-amount: u0,
          interest-accumulated: u0,
          last-interest-block: stacks-block-height,
          liquidated: false,
        }
          (map-get? user-loans { user: tx-sender })
        ))
        (price-response (try! (get-sbtc-price)))
      )
      (let (
          (collateral-value (* (get amount current-collateral) price-response))
          (existing-debt (+ (get borrowed-amount current-loan)
            (get interest-accumulated current-loan)
          ))
          (new-total-debt (+ existing-debt amount))
          (new-collateral-ratio (if (> new-total-debt u0)
            (/ (* collateral-value u100) new-total-debt)
            u0
          ))
        )
        (asserts! (>= new-collateral-ratio (var-get minimum-collateral-ratio))
          ERR-COLLATERAL-RATIO-TOO-LOW
        )

        (map-set user-loans { user: tx-sender } {
          borrowed-amount: (+ (get borrowed-amount current-loan) amount),
          interest-accumulated: (get interest-accumulated current-loan),
          last-interest-block: stacks-block-height,
          liquidated: false,
        })

        (var-set total-stablecoin-borrowed
          (+ (var-get total-stablecoin-borrowed) amount)
        )

        (as-contract (contract-call? (var-get stablecoin-contract) transfer amount tx-sender
          tx-sender
        ))
      )
    )
  )
)

(define-public (repay (amount uint))
  (begin
    (asserts! (var-get protocol-initialized) ERR-NOT-INITIALIZED)
    (asserts! (not (var-get protocol-paused)) ERR-PAUSED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    (update-loan-interest tx-sender)

    (let ((current-loan (map-get? user-loans { user: tx-sender })))
      (match current-loan
        loan (let ((total-debt (+ (get borrowed-amount loan) (get interest-accumulated loan))))
          (asserts! (<= amount total-debt) ERR-REPAY-EXCEEDS-DEBT)

          (let (
              (interest-payment (if (< (get interest-accumulated loan) amount)
                (get interest-accumulated loan)
                amount
              ))
              (principal-payment (- amount interest-payment))
              (new-interest-accumulated (- (get interest-accumulated loan) interest-payment))
              (new-borrowed-amount (- (get borrowed-amount loan) principal-payment))
            )
            (map-set user-loans { user: tx-sender } {
              borrowed-amount: new-borrowed-amount,
              interest-accumulated: new-interest-accumulated,
              last-interest-block: stacks-block-height,
              liquidated: false,
            })

            (var-set total-stablecoin-borrowed
              (- (var-get total-stablecoin-borrowed) principal-payment)
            )

            (let (
                (protocol-fee-amount (/ (* interest-payment (var-get protocol-fee)) u100))
                (user-transfer-amount (- amount protocol-fee-amount))
              )
              (contract-call? (var-get stablecoin-contract) transfer amount
                tx-sender (as-contract tx-sender)
              )
            )
          )
        )
        ERR-LOAN-DOES-NOT-EXIST
      )
    )
  )
)

;; LIQUIDATION MANAGEMENT SYSTEM

(define-public (check-liquidation (user principal))
  (begin
    (asserts! (var-get protocol-initialized) ERR-NOT-INITIALIZED)
    (asserts! (not (var-get protocol-paused)) ERR-PAUSED)

    (update-loan-interest user)

    (let (
        (current-collateral (default-to { amount: u0 } (map-get? user-collateral { user: user })))
        (current-loan (map-get? user-loans { user: user }))
      )
      (match current-loan
        loan (let (
            (price-response (try! (get-sbtc-price)))
            (collateral-value (* (get amount current-collateral) price-response))
            (total-debt (+ (get borrowed-amount loan) (get interest-accumulated loan)))
            (collateral-ratio (if (> total-debt u0)
              (/ (* collateral-value u100) total-debt)
              u0
            ))
          )
          (if (< collateral-ratio (var-get liquidation-threshold))
            (ok true)
            (ok false)
          )
        )
        (ok false)
      )
    )
  )
)

(define-public (liquidate (user principal))
  (begin
    (asserts! (var-get protocol-initialized) ERR-NOT-INITIALIZED)
    (asserts! (not (var-get protocol-paused)) ERR-PAUSED)

    (let ((can-liquidate (try! (check-liquidation user))))
      (asserts! can-liquidate ERR-NOT-LIQUIDATABLE)

      (let (
          (current-collateral (default-to { amount: u0 } (map-get? user-collateral { user: user })))
          (current-loan (unwrap! (map-get? user-loans { user: user }) ERR-LOAN-DOES-NOT-EXIST))
          (price-response (try! (get-sbtc-price)))
          (total-debt (+ (get borrowed-amount current-loan)
            (get interest-accumulated current-loan)
          ))
        )
        (let (
            (debt-with-penalty (/ (* total-debt (+ u100 (var-get liquidation-penalty))) u100))
            (collateral-to-liquidate (get amount current-collateral))
            (collateral-value (* collateral-to-liquidate price-response))
          )
          (let ((liquidation-result (as-contract (contract-call? (var-get dex-contract) sell-sbtc
              collateral-to-liquidate
            ))))
            (match liquidation-result
              stablecoin-amount (let (
                  (debt-repaid (if (> stablecoin-amount total-debt)
                    total-debt
                    stablecoin-amount
                  ))
                  (excess-stablecoin (- stablecoin-amount debt-repaid))
                )
                (map-set user-loans { user: user } {
                  borrowed-amount: u0,
                  interest-accumulated: u0,
                  last-interest-block: stacks-block-height,
                  liquidated: true,
                })

                (map-set user-collateral { user: user } { amount: u0 })

                (var-set total-sbtc-locked
                  (- (var-get total-sbtc-locked) collateral-to-liquidate)
                )
                (var-set total-stablecoin-borrowed
                  (- (var-get total-stablecoin-borrowed)
                    (get borrowed-amount current-loan)
                  ))

                (if (> excess-stablecoin u0)
                  (as-contract (contract-call? (var-get stablecoin-contract) transfer
                    excess-stablecoin tx-sender user
                  ))
                  true
                )

                (ok true)
              )
              error (err error)
            )
          )
        )
      )
    )
  )
)

;; PROTOCOL DATA ACCESS FUNCTIONS

(define-read-only (get-user-collateral (user principal))
  (default-to { amount: u0 } (map-get? user-collateral { user: user }))
)

(define-read-only (get-user-loan (user principal))
  (map-get? user-loans { user: user })
)

(define-read-only (get-collateral-ratio (user principal))
  (let (
      (current-collateral (default-to { amount: u0 } (map-get? user-collateral { user: user })))
      (current-loan (map-get? user-loans { user: user }))
    )
    (match current-loan
      loan (let ((price-response (get-sbtc-price)))
        (match price-response
          price (let (
              (collateral-value (* (get amount current-collateral) price))
              (total-debt (+ (get borrowed-amount loan) (get interest-accumulated loan)))
            )
            (if (> total-debt u0)
              (ok (/ (* collateral-value u100) total-debt))
              (ok u0)
            )
          )
          error (err error)
        )
      )
      (err ERR-LOAN-DOES-NOT-EXIST)
    )
  )
)

(define-read-only (get-protocol-stats)
  {
    total-sbtc-locked: (var-get total-sbtc-locked),
    total-stablecoin-borrowed: (var-get total-stablecoin-borrowed),
    minimum-collateral-ratio: (var-get minimum-collateral-ratio),
    liquidation-threshold: (var-get liquidation-threshold),
    interest-rate-per-block: (var-get interest-rate-per-block),
    protocol-paused: (var-get protocol-paused),
  }
)

;; DEVELOPMENT & TESTING UTILITIES

(define-public (set-stacks-block-height (new-height uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (print { new-height: new-height })
    (ok true)
  )
)