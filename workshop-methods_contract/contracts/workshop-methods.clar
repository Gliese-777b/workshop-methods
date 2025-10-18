;; title: workshop-methods
;; version: 1.0.0
;; summary: IP registry for educational workshop and training methodology ownership
;; description: A smart contract that enables registration, ownership management, and licensing of educational workshop methodologies

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-for-sale (err u105))
(define-constant err-insufficient-payment (err u106))

;; data vars
(define-data-var last-methodology-id uint u0)

;; data maps
;; Main registry: stores methodology information
(define-map methodologies
    { methodology-id: uint }
    {
        owner: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        created-at: uint,
        is-active: bool,
        license-type: (string-ascii 50)
    }
)

;; Ownership tracking: allows querying methodologies by owner
(define-map owner-methodologies
    { owner: principal, methodology-id: uint }
    { registered: bool }
)

;; Licensing information: tracks pricing and availability
(define-map methodology-licenses
    { methodology-id: uint }
    {
        is-for-sale: bool,
        price: uint,
        total-licenses-sold: uint
    }
)

;; License holders: tracks who has licensed a methodology
(define-map license-holders
    { methodology-id: uint, licensee: principal }
    {
        licensed-at: uint,
        expires-at: (optional uint)
    }
)

;; public functions

;; Register a new workshop methodology
(define-public (register-methodology
    (title (string-ascii 100))
    (description (string-utf8 500))
    (license-type (string-ascii 50)))
    (let
        (
            (new-id (+ (var-get last-methodology-id) u1))
        )
        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)

        ;; Store methodology
        (map-set methodologies
            { methodology-id: new-id }
            {
                owner: tx-sender,
                title: title,
                description: description,
                created-at: block-height,
                is-active: true,
                license-type: license-type
            }
        )

        ;; Track ownership
        (map-set owner-methodologies
            { owner: tx-sender, methodology-id: new-id }
            { registered: true }
        )

        ;; Initialize license info
        (map-set methodology-licenses
            { methodology-id: new-id }
            {
                is-for-sale: false,
                price: u0,
                total-licenses-sold: u0
            }
        )

        ;; Update counter
        (var-set last-methodology-id new-id)

        (ok new-id)
    )
)

;; Transfer methodology ownership
(define-public (transfer-methodology (methodology-id uint) (new-owner principal))
    (let
        (
            (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner methodology)) err-unauthorized)

        ;; Update methodology owner
        (map-set methodologies
            { methodology-id: methodology-id }
            (merge methodology { owner: new-owner })
        )

        ;; Update ownership tracking
        (map-delete owner-methodologies { owner: tx-sender, methodology-id: methodology-id })
        (map-set owner-methodologies
            { owner: new-owner, methodology-id: methodology-id }
            { registered: true }
        )

        (ok true)
    )
)

;; Update methodology details
(define-public (update-methodology
    (methodology-id uint)
    (title (string-ascii 100))
    (description (string-utf8 500))
    (license-type (string-ascii 50)))
    (let
        (
            (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner methodology)) err-unauthorized)

        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)

        ;; Update methodology
        (map-set methodologies
            { methodology-id: methodology-id }
            (merge methodology {
                title: title,
                description: description,
                license-type: license-type
            })
        )

        (ok true)
    )
)

;; Set methodology status (activate/deactivate)
(define-public (set-methodology-status (methodology-id uint) (is-active bool))
    (let
        (
            (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner methodology)) err-unauthorized)

        ;; Update status
        (map-set methodologies
            { methodology-id: methodology-id }
            (merge methodology { is-active: is-active })
        )

        (ok true)
    )
)

;; Set methodology for sale with pricing
(define-public (set-license-for-sale (methodology-id uint) (price uint))
    (let
        (
            (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id }) err-not-found))
            (license-info (unwrap! (map-get? methodology-licenses { methodology-id: methodology-id }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner methodology)) err-unauthorized)

        ;; Update license info
        (map-set methodology-licenses
            { methodology-id: methodology-id }
            (merge license-info {
                is-for-sale: true,
                price: price
            })
        )

        (ok true)
    )
)

;; Remove methodology from sale
(define-public (remove-license-from-sale (methodology-id uint))
    (let
        (
            (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id }) err-not-found))
            (license-info (unwrap! (map-get? methodology-licenses { methodology-id: methodology-id }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner methodology)) err-unauthorized)

        ;; Update license info
        (map-set methodology-licenses
            { methodology-id: methodology-id }
            (merge license-info {
                is-for-sale: false,
                price: u0
            })
        )

        (ok true)
    )
)

;; Purchase a license for a methodology
(define-public (purchase-license (methodology-id uint))
    (let
        (
            (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id }) err-not-found))
            (license-info (unwrap! (map-get? methodology-licenses { methodology-id: methodology-id }) err-not-found))
            (owner (get owner methodology))
            (price (get price license-info))
        )
        ;; Check if for sale
        (asserts! (get is-for-sale license-info) err-not-for-sale)
        (asserts! (> price u0) err-invalid-input)

        ;; Transfer payment to methodology owner
        (try! (stx-transfer? price tx-sender owner))

        ;; Grant license
        (map-set license-holders
            { methodology-id: methodology-id, licensee: tx-sender }
            {
                licensed-at: block-height,
                expires-at: none
            }
        )

        ;; Update total licenses sold
        (map-set methodology-licenses
            { methodology-id: methodology-id }
            (merge license-info {
                total-licenses-sold: (+ (get total-licenses-sold license-info) u1)
            })
        )

        (ok true)
    )
)

;; read only functions

;; Get methodology details
(define-read-only (get-methodology (methodology-id uint))
    (map-get? methodologies { methodology-id: methodology-id })
)

;; Get methodology license info
(define-read-only (get-license-info (methodology-id uint))
    (map-get? methodology-licenses { methodology-id: methodology-id })
)

;; Check if address owns a methodology
(define-read-only (is-methodology-owner (methodology-id uint) (address principal))
    (match (map-get? methodologies { methodology-id: methodology-id })
        methodology (is-eq address (get owner methodology))
        false
    )
)

;; Check if address has a license for a methodology
(define-read-only (has-license (methodology-id uint) (address principal))
    (is-some (map-get? license-holders { methodology-id: methodology-id, licensee: address }))
)

;; Get license holder info
(define-read-only (get-license-holder-info (methodology-id uint) (licensee principal))
    (map-get? license-holders { methodology-id: methodology-id, licensee: licensee })
)

;; Get total registered methodologies
(define-read-only (get-total-methodologies)
    (ok (var-get last-methodology-id))
)

;; Check if owner has registered a specific methodology
(define-read-only (check-owner-methodology (owner principal) (methodology-id uint))
    (default-to false
        (get registered
            (map-get? owner-methodologies { owner: owner, methodology-id: methodology-id })
        )
    )
)
