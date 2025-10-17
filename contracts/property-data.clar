(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROPERTY_NOT_FOUND (err u101))
(define-constant ERR_INVALID_DATA (err u102))

(define-map properties
  { property-id: uint }
  {
    address: (string-ascii 100),
    price: uint,
    square-feet: uint,
    owner: principal,
    listing-date: uint
  }
)

(define-map market-data
  { region: (string-ascii 50) }
  {
    avg-price: uint,
    total-properties: uint
  }
)

(define-data-var next-property-id uint u1)

(define-public (register-property 
  (address (string-ascii 100))
  (price uint))
  (let ((property-id (var-get next-property-id)))
    (asserts! (> price u0) ERR_INVALID_DATA)
    (map-set properties
      { property-id: property-id }
      {
        address: address,
        price: price,
        square-feet: u1000,
        owner: tx-sender,
        listing-date: stacks-block-height
      })
    (var-set next-property-id (+ property-id u1))
    (ok property-id)))

(define-public (update-property-price
  (property-id uint)
  (new-price uint))
  (let ((property (unwrap! (map-get? properties { property-id: property-id }) ERR_PROPERTY_NOT_FOUND)))
    (asserts! (is-eq (get owner property) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (> new-price u0) ERR_INVALID_DATA)
    (map-set properties
      { property-id: property-id }
      (merge property { price: new-price }))
    (ok true)))

(define-read-only (get-property (property-id uint))
  (map-get? properties { property-id: property-id }))

(define-read-only (get-property-price (property-id uint))
  (match (map-get? properties { property-id: property-id })
    property (ok (get price property))
    (err ERR_PROPERTY_NOT_FOUND)))

(define-read-only (get-next-property-id)
  (var-get next-property-id))
