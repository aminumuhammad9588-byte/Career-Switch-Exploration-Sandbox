;; Portfolio Placeholder Generator Contract
;; Auto-generates 'Coming Soon' pages with aspirational hover effects
;; Tracks portfolio project placeholders with full metadata and status management

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-already-exists (err u204))
(define-constant err-invalid-status (err u205))

;; Status constants
(define-constant status-coming-soon "coming-soon")
(define-constant status-in-progress "in-progress")
(define-constant status-completed "completed")
(define-constant status-archived "archived")

;; Data Variables
(define-data-var project-nonce uint u0)
(define-data-var total-projects uint u0)
(define-data-var total-completed uint u0)

;; Data Maps
;; Main project storage
(define-map projects
  { project-id: uint }
  {
    title: (string-utf8 200),
    description: (string-utf8 1000),
    url: (string-ascii 256),
    creator: principal,
    status: (string-ascii 20),
    created-at: uint,
    updated-at: uint,
    is-public: bool,
    view-count: uint
  }
)

;; Project design elements
(define-map project-design
  { project-id: uint }
  {
    hover-effect: (string-ascii 50),
    background-color: (string-ascii 20),
    text-color: (string-ascii 20),
    animation: (string-ascii 50)
  }
)

;; Project technical details
(define-map project-tech
  { project-id: uint }
  {
    tech-stack: (string-utf8 500),
    github-repo: (string-ascii 256),
    live-demo: (string-ascii 256),
    estimated-hours: uint
  }
)

;; User project mapping
(define-map user-projects
  { user: principal, project-id: uint }
  { is-owner: bool }
)

;; User project count
(define-map user-project-count
  { user: principal }
  { count: uint }
)

;; Project tags for categorization
(define-map project-tags
  { project-id: uint }
  { tags: (string-utf8 500) }
)

;; Read-only functions

;; Get project by ID
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

;; Get project design
(define-read-only (get-project-design (project-id uint))
  (ok (map-get? project-design { project-id: project-id }))
)

;; Get project tech details
(define-read-only (get-project-tech (project-id uint))
  (ok (map-get? project-tech { project-id: project-id }))
)

;; Get project tags
(define-read-only (get-project-tags (project-id uint))
  (ok (map-get? project-tags { project-id: project-id }))
)

;; Check if user owns project
(define-read-only (is-project-owner (user principal) (project-id uint))
  (ok (get is-owner (default-to { is-owner: false } 
      (map-get? user-projects { user: user, project-id: project-id }))))
)

;; Get user project count
(define-read-only (get-user-project-count (user principal))
  (ok (get count (default-to { count: u0 } 
    (map-get? user-project-count { user: user }))))
)

;; Get total projects
(define-read-only (get-total-projects)
  (ok (var-get total-projects))
)

;; Get total completed projects
(define-read-only (get-total-completed)
  (ok (var-get total-completed))
)

;; Get project nonce
(define-read-only (get-project-nonce)
  (ok (var-get project-nonce))
)

;; Check if project exists
(define-read-only (project-exists (project-id uint))
  (ok (is-some (map-get? projects { project-id: project-id })))
)

;; Public functions

;; Create new portfolio placeholder
(define-public (create-placeholder
  (title (string-utf8 200))
  (description (string-utf8 1000))
  (url (string-ascii 256))
)
  (let
    (
      (project-id (+ (var-get project-nonce) u1))
      (caller tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    
    ;; Create project
    (map-set projects
      { project-id: project-id }
      {
        title: title,
        description: description,
        url: url,
        creator: caller,
        status: status-coming-soon,
        created-at: stacks-block-height,
        updated-at: stacks-block-height,
        is-public: true,
        view-count: u0
      }
    )
    
    ;; Set default design
    (map-set project-design
      { project-id: project-id }
      {
        hover-effect: "fade-in",
        background-color: "#ffffff",
        text-color: "#000000",
        animation: "none"
      }
    )
    
    ;; Map user to project
    (map-set user-projects
      { user: caller, project-id: project-id }
      { is-owner: true }
    )
    
    ;; Update counters
    (var-set project-nonce project-id)
    (var-set total-projects (+ (var-get total-projects) u1))
    
    ;; Update user project count
    (let
      (
        (current-count (default-to { count: u0 } 
          (map-get? user-project-count { user: caller })))
      )
      (map-set user-project-count
        { user: caller }
        { count: (+ (get count current-count) u1) }
      )
    )
    
    (ok project-id)
  )
)

;; Update project status
(define-public (update-project-status (project-id uint) (new-status (string-ascii 20)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (old-status (get status project))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    
    ;; Update status
    (map-set projects
      { project-id: project-id }
      (merge project { status: new-status, updated-at: stacks-block-height })
    )
    
    ;; Update completed count if status changed to completed
    (if (and (is-eq new-status status-completed) 
             (not (is-eq old-status status-completed)))
      (var-set total-completed (+ (var-get total-completed) u1))
      true
    )
    
    (ok true)
  )
)

;; Add hover effect to project
(define-public (add-hover-effect
  (project-id uint)
  (hover-effect (string-ascii 50))
  (animation (string-ascii 50))
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (design (unwrap! (map-get? project-design { project-id: project-id }) err-not-found))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    
    ;; Update design
    (map-set project-design
      { project-id: project-id }
      (merge design { 
        hover-effect: hover-effect,
        animation: animation 
      })
    )
    
    (ok true)
  )
)

;; Update project colors
(define-public (update-project-colors
  (project-id uint)
  (background-color (string-ascii 20))
  (text-color (string-ascii 20))
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (design (unwrap! (map-get? project-design { project-id: project-id }) err-not-found))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    
    ;; Update colors
    (map-set project-design
      { project-id: project-id }
      (merge design { 
        background-color: background-color,
        text-color: text-color 
      })
    )
    
    (ok true)
  )
)

;; Add technical details
(define-public (add-tech-details
  (project-id uint)
  (tech-stack (string-utf8 500))
  (github-repo (string-ascii 256))
  (live-demo (string-ascii 256))
  (estimated-hours uint)
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    
    ;; Add tech details
    (map-set project-tech
      { project-id: project-id }
      {
        tech-stack: tech-stack,
        github-repo: github-repo,
        live-demo: live-demo,
        estimated-hours: estimated-hours
      }
    )
    
    (ok true)
  )
)

;; Add tags to project
(define-public (add-project-tags (project-id uint) (tags (string-utf8 500)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    
    ;; Add tags
    (map-set project-tags
      { project-id: project-id }
      { tags: tags }
    )
    
    (ok true)
  )
)

;; Toggle project visibility
(define-public (toggle-visibility (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    
    ;; Toggle visibility
    (map-set projects
      { project-id: project-id }
      (merge project { 
        is-public: (not (get is-public project)),
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Increment view count
(define-public (increment-view-count (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    ;; Update view count
    (map-set projects
      { project-id: project-id }
      (merge project { view-count: (+ (get view-count project) u1) })
    )
    
    (ok true)
  )
)

;; Update project description
(define-public (update-description (project-id uint) (new-description (string-utf8 1000)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    ;; Verify caller is creator
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    (asserts! (> (len new-description) u0) err-invalid-input)
    
    ;; Update description
    (map-set projects
      { project-id: project-id }
      (merge project { 
        description: new-description,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; title: portfolio-placeholder-generator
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

