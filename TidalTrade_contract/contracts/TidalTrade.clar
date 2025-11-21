;; title: TidalTrade
;; version: 1.0.0
;; summary: Marine economy synthetic protocol for tracking fisheries, shipping logistics, and blue sector innovation
;; description: A comprehensive smart contract for tokenizing and managing marine economy assets including
;;              fishery operations, shipping logistics, and blue economy innovation projects

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for the TidalTrade ecosystem
(define-fungible-token tidal-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-asset-not-found (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-asset-not-active (err u106))

;; Asset type constants
(define-constant ASSET-TYPE-FISHERY u1)
(define-constant ASSET-TYPE-SHIPPING u2)
(define-constant ASSET-TYPE-INNOVATION u3)

;; data vars
;;
(define-data-var asset-id-nonce uint u0)
(define-data-var total-assets uint u0)
(define-data-var protocol-fee-percentage uint u250) ;; 2.5% (250 basis points)

;; data maps
;;
;; Marine asset registry - tracks all tokenized marine economy assets
(define-map marine-assets
    { asset-id: uint }
    {
        owner: principal,
        asset-type: uint,
        name: (string-ascii 64),
        valuation: uint,
        is-active: bool,
        created-at: uint,
        metadata-uri: (string-ascii 256)
    }
)

;; Asset performance metrics for fisheries
(define-map fishery-metrics
    { asset-id: uint }
    {
        catch-volume: uint,
        sustainability-score: uint,
        vessel-count: uint,
        last-updated: uint
    }
)

;; Asset performance metrics for shipping
(define-map shipping-metrics
    { asset-id: uint }
    {
        cargo-capacity: uint,
        routes-count: uint,
        efficiency-score: uint,
        last-updated: uint
    }
)

;; Innovation project metrics
(define-map innovation-metrics
    { asset-id: uint }
    {
        funding-goal: uint,
        funding-raised: uint,
        milestone-count: uint,
        impact-score: uint,
        last-updated: uint
    }
)

;; User balances for tokenized assets
(define-map asset-balances
    { asset-id: uint, holder: principal }
    { balance: uint }
)

;; Total supply per asset
(define-map asset-supply
    { asset-id: uint }
    { total-supply: uint }
)

;; Authorized asset managers
(define-map asset-managers
    { asset-id: uint, manager: principal }
    { authorized: bool }
)

;; public functions
;;

;; Mint initial Tidal tokens for protocol usage
(define-public (mint-tidal-tokens (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (ft-mint? tidal-token amount recipient)
    )
)

;; Register a new marine economy asset
(define-public (register-marine-asset
    (asset-type uint)
    (name (string-ascii 64))
    (valuation uint)
    (metadata-uri (string-ascii 256))
    (initial-supply uint))
    (let
        (
            (new-asset-id (+ (var-get asset-id-nonce) u1))
        )
        (asserts! (> valuation u0) err-invalid-amount)
        (asserts! (> initial-supply u0) err-invalid-amount)
        (asserts! (or (is-eq asset-type ASSET-TYPE-FISHERY)
                     (or (is-eq asset-type ASSET-TYPE-SHIPPING)
                         (is-eq asset-type ASSET-TYPE-INNOVATION)))
                 err-not-authorized)

        ;; Store asset details
        (map-set marine-assets
            { asset-id: new-asset-id }
            {
                owner: tx-sender,
                asset-type: asset-type,
                name: name,
                valuation: valuation,
                is-active: true,
                created-at: stacks-block-height,
                metadata-uri: metadata-uri
            }
        )

        ;; Set initial supply
        (map-set asset-supply
            { asset-id: new-asset-id }
            { total-supply: initial-supply }
        )

        ;; Assign initial balance to creator
        (map-set asset-balances
            { asset-id: new-asset-id, holder: tx-sender }
            { balance: initial-supply }
        )

        ;; Authorize creator as manager
        (map-set asset-managers
            { asset-id: new-asset-id, manager: tx-sender }
            { authorized: true }
        )

        ;; Update counters
        (var-set asset-id-nonce new-asset-id)
        (var-set total-assets (+ (var-get total-assets) u1))

        (ok new-asset-id)
    )
)

;; Transfer tokenized asset shares
(define-public (transfer-asset-tokens (asset-id uint) (amount uint) (recipient principal))
    (let
        (
            (sender-balance (default-to u0 (get balance (map-get? asset-balances { asset-id: asset-id, holder: tx-sender }))))
            (recipient-balance (default-to u0 (get balance (map-get? asset-balances { asset-id: asset-id, holder: recipient }))))
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (>= sender-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (get is-active asset-info) err-asset-not-active)

        ;; Update sender balance
        (map-set asset-balances
            { asset-id: asset-id, holder: tx-sender }
            { balance: (- sender-balance amount) }
        )

        ;; Update recipient balance
        (map-set asset-balances
            { asset-id: asset-id, holder: recipient }
            { balance: (+ recipient-balance amount) }
        )

        (ok true)
    )
)

;; Update fishery metrics
(define-public (update-fishery-metrics
    (asset-id uint)
    (catch-volume uint)
    (sustainability-score uint)
    (vessel-count uint))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
            (is-manager (default-to false (get authorized (map-get? asset-managers { asset-id: asset-id, manager: tx-sender }))))
        )
        (asserts! (or (is-eq tx-sender (get owner asset-info)) is-manager) err-not-authorized)
        (asserts! (is-eq (get asset-type asset-info) ASSET-TYPE-FISHERY) err-not-authorized)

        (map-set fishery-metrics
            { asset-id: asset-id }
            {
                catch-volume: catch-volume,
                sustainability-score: sustainability-score,
                vessel-count: vessel-count,
                last-updated: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Update shipping metrics
(define-public (update-shipping-metrics
    (asset-id uint)
    (cargo-capacity uint)
    (routes-count uint)
    (efficiency-score uint))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
            (is-manager (default-to false (get authorized (map-get? asset-managers { asset-id: asset-id, manager: tx-sender }))))
        )
        (asserts! (or (is-eq tx-sender (get owner asset-info)) is-manager) err-not-authorized)
        (asserts! (is-eq (get asset-type asset-info) ASSET-TYPE-SHIPPING) err-not-authorized)

        (map-set shipping-metrics
            { asset-id: asset-id }
            {
                cargo-capacity: cargo-capacity,
                routes-count: routes-count,
                efficiency-score: efficiency-score,
                last-updated: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Update innovation project metrics
(define-public (update-innovation-metrics
    (asset-id uint)
    (funding-raised uint)
    (milestone-count uint)
    (impact-score uint))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
            (is-manager (default-to false (get authorized (map-get? asset-managers { asset-id: asset-id, manager: tx-sender }))))
            (current-metrics (map-get? innovation-metrics { asset-id: asset-id }))
        )
        (asserts! (or (is-eq tx-sender (get owner asset-info)) is-manager) err-not-authorized)
        (asserts! (is-eq (get asset-type asset-info) ASSET-TYPE-INNOVATION) err-not-authorized)

        (map-set innovation-metrics
            { asset-id: asset-id }
            {
                funding-goal: (default-to u0 (get funding-goal current-metrics)),
                funding-raised: funding-raised,
                milestone-count: milestone-count,
                impact-score: impact-score,
                last-updated: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Set initial funding goal for innovation projects
(define-public (set-innovation-funding-goal (asset-id uint) (funding-goal uint))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq tx-sender (get owner asset-info)) err-not-authorized)
        (asserts! (is-eq (get asset-type asset-info) ASSET-TYPE-INNOVATION) err-not-authorized)
        (asserts! (is-none (map-get? innovation-metrics { asset-id: asset-id })) err-already-exists)

        (map-set innovation-metrics
            { asset-id: asset-id }
            {
                funding-goal: funding-goal,
                funding-raised: u0,
                milestone-count: u0,
                impact-score: u0,
                last-updated: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Authorize additional managers for an asset
(define-public (authorize-manager (asset-id uint) (manager principal))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq tx-sender (get owner asset-info)) err-not-authorized)

        (map-set asset-managers
            { asset-id: asset-id, manager: manager }
            { authorized: true }
        )
        (ok true)
    )
)

;; Revoke manager authorization
(define-public (revoke-manager (asset-id uint) (manager principal))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq tx-sender (get owner asset-info)) err-not-authorized)

        (map-set asset-managers
            { asset-id: asset-id, manager: manager }
            { authorized: false }
        )
        (ok true)
    )
)

;; Update asset valuation
(define-public (update-asset-valuation (asset-id uint) (new-valuation uint))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
            (is-manager (default-to false (get authorized (map-get? asset-managers { asset-id: asset-id, manager: tx-sender }))))
        )
        (asserts! (or (is-eq tx-sender (get owner asset-info)) is-manager) err-not-authorized)
        (asserts! (> new-valuation u0) err-invalid-amount)

        (map-set marine-assets
            { asset-id: asset-id }
            (merge asset-info { valuation: new-valuation })
        )
        (ok true)
    )
)

;; Deactivate an asset
(define-public (deactivate-asset (asset-id uint))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq tx-sender (get owner asset-info)) err-not-authorized)

        (map-set marine-assets
            { asset-id: asset-id }
            (merge asset-info { is-active: false })
        )
        (ok true)
    )
)

;; Reactivate an asset
(define-public (reactivate-asset (asset-id uint))
    (let
        (
            (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq tx-sender (get owner asset-info)) err-not-authorized)

        (map-set marine-assets
            { asset-id: asset-id }
            (merge asset-info { is-active: true })
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get asset details
(define-read-only (get-asset-details (asset-id uint))
    (map-get? marine-assets { asset-id: asset-id })
)

;; Get fishery metrics
(define-read-only (get-fishery-metrics (asset-id uint))
    (map-get? fishery-metrics { asset-id: asset-id })
)

;; Get shipping metrics
(define-read-only (get-shipping-metrics (asset-id uint))
    (map-get? shipping-metrics { asset-id: asset-id })
)

;; Get innovation metrics
(define-read-only (get-innovation-metrics (asset-id uint))
    (map-get? innovation-metrics { asset-id: asset-id })
)

;; Get asset balance for a holder
(define-read-only (get-asset-balance (asset-id uint) (holder principal))
    (default-to u0 (get balance (map-get? asset-balances { asset-id: asset-id, holder: holder })))
)

;; Get total supply of an asset
(define-read-only (get-asset-supply (asset-id uint))
    (default-to u0 (get total-supply (map-get? asset-supply { asset-id: asset-id })))
)

;; Check if an address is an authorized manager
(define-read-only (is-authorized-manager (asset-id uint) (manager principal))
    (default-to false (get authorized (map-get? asset-managers { asset-id: asset-id, manager: manager })))
)

;; Get total number of assets
(define-read-only (get-total-assets)
    (ok (var-get total-assets))
)

;; Get protocol fee percentage
(define-read-only (get-protocol-fee)
    (ok (var-get protocol-fee-percentage))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Get Tidal token balance
(define-read-only (get-tidal-balance (account principal))
    (ok (ft-get-balance tidal-token account))
)

;; private functions
;;

;; Calculate percentage (basis points)
(define-private (calculate-percentage (amount uint) (bps uint))
    (/ (* amount bps) u10000)
)
