;; Bootcamp Syllabus Triangulator Contract
;; Helps career switchers align their impulse decisions with bootcamp curricula
;; Tracks bootcamp programs, time requirements, and progress

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-invalid-status (err u105))

;; Data Variables
(define-data-var bootcamp-nonce uint u0)
(define-data-var total-bootcamps uint u0)

;; Data Maps
;; Main bootcamp storage
(define-map bootcamps
  { bootcamp-id: uint }
  {
    name: (string-ascii 100),
    description: (string-utf8 500),
    hours-required: uint,
    url: (string-ascii 256),
    creator: principal,
    status: (string-ascii 20),
    created-at: uint,
    updated-at: uint,
    is-active: bool
  }
)

;; Track user's bootcamps
(define-map user-bootcamps
  { user: principal, bootcamp-id: uint }
  { registered: bool, completion-percentage: uint }
)

;; Count bootcamps per user
(define-map user-bootcamp-count
  { user: principal }
  { count: uint }
)

;; Bootcamp metadata for additional tracking
(define-map bootcamp-metadata
  { bootcamp-id: uint }
  {
    curriculum-topics: (string-utf8 1000),
    prerequisites: (string-utf8 500),
    difficulty-level: (string-ascii 20),
    certificate-offered: bool
  }
)

;; Read-only functions

;; Get bootcamp details by ID
(define-read-only (get-bootcamp (bootcamp-id uint))
  (ok (map-get? bootcamps { bootcamp-id: bootcamp-id }))
)

;; Get bootcamp metadata
(define-read-only (get-bootcamp-metadata (bootcamp-id uint))
  (ok (map-get? bootcamp-metadata { bootcamp-id: bootcamp-id }))
)

;; Get user's bootcamp registration status
(define-read-only (get-user-bootcamp-status (user principal) (bootcamp-id uint))
  (ok (map-get? user-bootcamps { user: user, bootcamp-id: bootcamp-id }))
)

;; Get count of bootcamps registered by user
(define-read-only (get-user-bootcamp-count (user principal))
  (ok (default-to { count: u0 } 
    (map-get? user-bootcamp-count { user: user })))
)

;; Get total number of bootcamps in system
(define-read-only (get-total-bootcamps)
  (ok (var-get total-bootcamps))
)

;; Get current bootcamp nonce
(define-read-only (get-bootcamp-nonce)
  (ok (var-get bootcamp-nonce))
)

;; Check if bootcamp exists
(define-read-only (bootcamp-exists (bootcamp-id uint))
  (ok (is-some (map-get? bootcamps { bootcamp-id: bootcamp-id })))
)

;; Public functions

;; Register a new bootcamp program
(define-public (register-bootcamp 
  (name (string-ascii 100))
  (description (string-utf8 500))
  (hours-required uint)
  (url (string-ascii 256))
)
  (let
    (
      (bootcamp-id (+ (var-get bootcamp-nonce) u1))
      (caller tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> hours-required u0) err-invalid-input)
    
    ;; Create bootcamp entry
    (map-set bootcamps
      { bootcamp-id: bootcamp-id }
      {
        name: name,
        description: description,
        hours-required: hours-required,
        url: url,
        creator: caller,
        status: "not-started",
        created-at: stacks-block-height,
        updated-at: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Register user to bootcamp
    (map-set user-bootcamps
      { user: caller, bootcamp-id: bootcamp-id }
      { registered: true, completion-percentage: u0 }
    )
    
    ;; Update counters
    (var-set bootcamp-nonce bootcamp-id)
    (var-set total-bootcamps (+ (var-get total-bootcamps) u1))
    
    ;; Update user bootcamp count
    (let
      (
        (current-count (default-to { count: u0 } 
          (map-get? user-bootcamp-count { user: caller })))
      )
      (map-set user-bootcamp-count
        { user: caller }
        { count: (+ (get count current-count) u1) }
      )
    )
    
    (ok bootcamp-id)
  )
)

;; Add metadata to bootcamp
(define-public (add-bootcamp-metadata
  (bootcamp-id uint)
  (curriculum-topics (string-utf8 1000))
  (prerequisites (string-utf8 500))
  (difficulty-level (string-ascii 20))
  (certificate-offered bool)
)
  (let
    (
      (bootcamp (unwrap! (map-get? bootcamps { bootcamp-id: bootcamp-id }) err-not-found))
    )
    ;; Verify caller is the creator
    (asserts! (is-eq tx-sender (get creator bootcamp)) err-unauthorized)
    
    ;; Add metadata
    (map-set bootcamp-metadata
      { bootcamp-id: bootcamp-id }
      {
        curriculum-topics: curriculum-topics,
        prerequisites: prerequisites,
        difficulty-level: difficulty-level,
        certificate-offered: certificate-offered
      }
    )
    
    (ok true)
  )
)

;; Update bootcamp status
(define-public (update-bootcamp-status (bootcamp-id uint) (new-status (string-ascii 20)))
  (let
    (
      (bootcamp (unwrap! (map-get? bootcamps { bootcamp-id: bootcamp-id }) err-not-found))
      (user-registration (unwrap! (map-get? user-bootcamps 
        { user: tx-sender, bootcamp-id: bootcamp-id }) err-not-found))
    )
    ;; Verify user is registered
    (asserts! (get registered user-registration) err-unauthorized)
    
    ;; Update bootcamp status
    (map-set bootcamps
      { bootcamp-id: bootcamp-id }
      (merge bootcamp { status: new-status, updated-at: stacks-block-height })
    )
    
    (ok true)
  )
)

;; Update completion percentage
(define-public (update-completion (bootcamp-id uint) (percentage uint))
  (let
    (
      (user-registration (unwrap! (map-get? user-bootcamps 
        { user: tx-sender, bootcamp-id: bootcamp-id }) err-not-found))
    )
    ;; Validate percentage
    (asserts! (<= percentage u100) err-invalid-input)
    
    ;; Update completion
    (map-set user-bootcamps
      { user: tx-sender, bootcamp-id: bootcamp-id }
      (merge user-registration { completion-percentage: percentage })
    )
    
    (ok true)
  )
)

;; Toggle bootcamp active status (creator only)
(define-public (toggle-bootcamp-active (bootcamp-id uint))
  (let
    (
      (bootcamp (unwrap! (map-get? bootcamps { bootcamp-id: bootcamp-id }) err-not-found))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator bootcamp)) err-unauthorized)
    
    ;; Toggle active status
    (map-set bootcamps
      { bootcamp-id: bootcamp-id }
      (merge bootcamp { 
        is-active: (not (get is-active bootcamp)),
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Update bootcamp URL
(define-public (update-bootcamp-url (bootcamp-id uint) (new-url (string-ascii 256)))
  (let
    (
      (bootcamp (unwrap! (map-get? bootcamps { bootcamp-id: bootcamp-id }) err-not-found))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator bootcamp)) err-unauthorized)
    
    ;; Update URL
    (map-set bootcamps
      { bootcamp-id: bootcamp-id }
      (merge bootcamp { url: new-url, updated-at: stacks-block-height })
    )
    
    (ok true)
  )
)

;; title: bootcamp-syllabus-triangulator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

