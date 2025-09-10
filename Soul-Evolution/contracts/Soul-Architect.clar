;; Reincarnation Engine - Advanced Digital Soul Management Smart Contract
;; A sophisticated blockchain platform for creating, evolving, and managing digital soul entities
;; through multiple incarnation cycles. Features karma-based evolution mechanics, interdimensional
;; travel capabilities, spiritual relationship mapping, and comprehensive lifecycle tracking.
;; Enables users to nurture digital souls through various forms of existence across different realms.

;; Core error response constants for contract operations
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-SOUL-NOT-FOUND (err u101))
(define-constant ERR-ENTITY-ALREADY-EXISTS (err u102))
(define-constant ERR-INSUFFICIENT-KARMA (err u103))
(define-constant ERR-INVALID-FORM-TYPE (err u104))
(define-constant ERR-EVOLUTION-ON-COOLDOWN (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-SOUL-IS-BOUND (err u107))
(define-constant ERR-INVALID-REALM (err u108))
(define-constant ERR-INVALID-PARAMETERS (err u109))

;; System operational parameters and configuration
(define-constant contract-owner tx-sender)
(define-constant base-evolution-karma-cost 100)
(define-constant evolution-cooldown-blocks u144) ;; Approximately 24 hours with 10-minute blocks

;; Soul entity lifecycle states
(define-constant soul-state-active u1)
(define-constant soul-state-dormant u2)
(define-constant soul-state-evolving u3)
(define-constant soul-state-bound u4)

;; Available incarnation forms for soul entities
(define-constant form-human u1)
(define-constant form-beast u2)
(define-constant form-plant u3)
(define-constant form-spirit u4)
(define-constant form-machine u5)

;; Dimensional realms where souls can exist
(define-constant realm-physical u1)
(define-constant realm-digital u2)
(define-constant realm-astral u3)
(define-constant realm-void u4)

;; Global system state tracking variables
(define-data-var maintenance-mode-active bool false)
(define-data-var total-souls-created uint u0)
(define-data-var evolution-fee-amount uint u1000000) ;; 1 STX in microSTX
(define-data-var global-event-id-counter uint u0)

;; Primary registry storing all soul entity data
(define-map soul-registry
  { soul-id: uint }
  {
    owner-address: principal,
    birth-block-height: uint,
    current-form: uint,
    total-incarnations: uint,
    karma-balance: int,
    lifecycle-state: uint,
    last-evolution-block: uint,
    current-realm: uint,
    spiritual-power-level: uint,
    bound-to-contract: (optional principal),
    entity-description: (string-ascii 256)
  }
)

;; Historical record of all incarnation cycles
(define-map incarnation-records
  { soul-id: uint, incarnation-number: uint }
  {
    form-type: uint,
    start-block-height: uint,
    end-block-height: (optional uint),
    karma-earned-this-life: int,
    realm-location: uint,
    achievements-unlocked: (list 10 (string-ascii 64)),
    life-experiences: (string-ascii 512)
  }
)

;; Comprehensive karma transaction history
(define-map karma-ledger
  { soul-id: uint, transaction-id: uint }
  {
    karma-change-amount: int,
    reason-for-change: (string-ascii 128),
    block-height-recorded: uint,
    authorizing-principal: principal
  }
)

;; Soul-to-soul relationship mapping system
(define-map soul-relationships
  { primary-soul-id: uint, connected-soul-id: uint }
  {
    relationship-type: uint,
    bond-strength-level: uint,
    connection-established-at: uint
  }
)

;; Transaction sequence tracking for each soul
(define-map soul-transaction-counters
  { soul-id: uint }
  { next-transaction-id: uint }
)

;; Owner-based soul collection mapping
(define-map owner-soul-collections
  { owner-principal: principal }
  { owned-soul-ids: (list 100 uint) }
)

;; System-wide event logging for auditing
(define-map system-event-registry
  { event-id: uint }
  {
    related-soul-id: uint,
    event-type: (string-ascii 64),
    event-description: (string-ascii 256),
    event-block-height: uint,
    additional-metadata: (string-ascii 512)
  }
)

;; System validation and utility functions
(define-private (is-maintenance-mode-enabled)
  (var-get maintenance-mode-active)
)

(define-private (generate-new-soul-id)
  (let ((current-total (var-get total-souls-created)))
    (var-set total-souls-created (+ current-total u1))
    (+ current-total u1)
  )
)

(define-private (is-valid-soul-id (soul-id uint))
  (and (> soul-id u0) (<= soul-id (var-get total-souls-created)))
)

(define-private (is-valid-incarnation-form (form-type uint))
  (and 
    (>= form-type form-human)
    (<= form-type form-machine)
  )
)

(define-private (is-valid-realm-type (realm-type uint))
  (and 
    (>= realm-type realm-physical)
    (<= realm-type realm-void)
  )
)

(define-private (is-valid-relationship-type (rel-type uint))
  (and (>= rel-type u1) (<= rel-type u10))
)

(define-private (is-valid-karma-amount (amount int))
  (and (> amount 0) (< amount 1000000))
)

(define-private (is-valid-fee-amount (fee uint))
  (and (>= fee u0) (<= fee u100000000))
)

;; Karma calculation and requirements
(define-private (calculate-evolution-karma-cost (target-form uint))
  (if (is-eq target-form form-spirit)
    (* base-evolution-karma-cost 3)
    (if (is-eq target-form form-machine)
      (* base-evolution-karma-cost 2)
      base-evolution-karma-cost
    )
  )
)

;; Transaction counter management utilities
(define-private (get-next-transaction-id-for-soul (soul-id uint))
  (default-to u0 (get next-transaction-id (map-get? soul-transaction-counters { soul-id: soul-id })))
)

(define-private (increment-soul-transaction-counter (soul-id uint))
  (let ((current-count (get-next-transaction-id-for-soul soul-id)))
    (map-set soul-transaction-counters 
      { soul-id: soul-id }
      { next-transaction-id: (+ current-count u1) }
    )
    (+ current-count u1)
  )
)

;; Ownership management and tracking
(define-private (add-soul-to-owner-collection (owner principal) (soul-id uint))
  (let ((current-collection (default-to (list) (get owned-soul-ids (map-get? owner-soul-collections { owner-principal: owner })))))
    (map-set owner-soul-collections
      { owner-principal: owner }
      { owned-soul-ids: (unwrap-panic (as-max-len? (append current-collection soul-id) u100)) }
    )
  )
)

;; System event logging and tracking
(define-private (record-system-event (soul-id uint) (event-type (string-ascii 64)) (description (string-ascii 256)) (metadata (string-ascii 512)))
  (let ((next-event-id (+ (var-get global-event-id-counter) u1)))
    (if (is-valid-soul-id soul-id)
      (begin
        (var-set global-event-id-counter next-event-id)
        (map-set system-event-registry
          { event-id: next-event-id }
          {
            related-soul-id: soul-id,
            event-type: event-type,
            event-description: description,
            event-block-height: stacks-block-height,
            additional-metadata: metadata
          }
        )
        next-event-id
      )
      u0
    )
  )
)

;; Core soul entity creation function
(define-public (create-new-soul (soul-description (string-ascii 256)))
  (let ((new-soul-id (generate-new-soul-id))
        (validated-description (if (> (len soul-description) u0) soul-description "A newly awakened soul")))
    (asserts! (not (is-maintenance-mode-enabled)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (<= (len soul-description) u256) ERR-INVALID-PARAMETERS)
    
    (map-set soul-registry
      { soul-id: new-soul-id }
      {
        owner-address: tx-sender,
        birth-block-height: stacks-block-height,
        current-form: form-human,
        total-incarnations: u1,
        karma-balance: 0,
        lifecycle-state: soul-state-active,
        last-evolution-block: stacks-block-height,
        current-realm: realm-physical,
        spiritual-power-level: u100,
        bound-to-contract: none,
        entity-description: validated-description
      }
    )
    
    (add-soul-to-owner-collection tx-sender new-soul-id)
    (record-system-event new-soul-id "soul-birth" "New soul entity created and awakened" validated-description)
    (ok new-soul-id)
  )
)

;; Soul evolution and reincarnation mechanics
(define-public (evolve-soul-to-new-form (soul-id uint) (target-form uint) (destination-realm uint))
  (let ((soul-data (unwrap! (map-get? soul-registry { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (evolution-cost (calculate-evolution-karma-cost target-form)))
    (asserts! (not (is-maintenance-mode-enabled)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner-address soul-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-incarnation-form target-form) ERR-INVALID-FORM-TYPE)
    (asserts! (is-valid-realm-type destination-realm) ERR-INVALID-REALM)
    (asserts! (>= (get karma-balance soul-data) evolution-cost) ERR-INSUFFICIENT-KARMA)
    (asserts! (>= stacks-block-height (+ (get last-evolution-block soul-data) evolution-cooldown-blocks)) ERR-EVOLUTION-ON-COOLDOWN)
    (asserts! (is-none (get bound-to-contract soul-data)) ERR-SOUL-IS-BOUND)
    
    ;; Finalize current incarnation cycle
    (match (map-get? incarnation-records { soul-id: soul-id, incarnation-number: (get total-incarnations soul-data) })
      current-incarnation
      (map-set incarnation-records
        { soul-id: soul-id, incarnation-number: (get total-incarnations soul-data) }
        (merge current-incarnation { end-block-height: (some stacks-block-height) })
      )
      true
    )
    
    ;; Update soul with evolution changes
    (map-set soul-registry
      { soul-id: soul-id }
      (merge soul-data {
        current-form: target-form,
        total-incarnations: (+ (get total-incarnations soul-data) u1),
        karma-balance: (- (get karma-balance soul-data) evolution-cost),
        lifecycle-state: soul-state-active,
        last-evolution-block: stacks-block-height,
        current-realm: destination-realm,
        spiritual-power-level: (+ (get spiritual-power-level soul-data) u10)
      })
    )
    
    ;; Create new incarnation record
    (map-set incarnation-records
      { soul-id: soul-id, incarnation-number: (+ (get total-incarnations soul-data) u1) }
      {
        form-type: target-form,
        start-block-height: stacks-block-height,
        end-block-height: none,
        karma-earned-this-life: 0,
        realm-location: destination-realm,
        achievements-unlocked: (list),
        life-experiences: ""
      }
    )
    
    (record-system-event soul-id "soul-evolution" "Soul successfully evolved to new form" 
      (concat (concat "New form: " (uint-to-simple-string target-form)) 
              (concat ", Realm: " (uint-to-simple-string destination-realm))))
    (ok true)
  )
)

;; Karma enhancement and management
(define-public (add-karma-to-soul (soul-id uint) (karma-amount int) (karma-reason (string-ascii 128)))
  (let ((soul-data (unwrap! (map-get? soul-registry { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (validated-reason (if (> (len karma-reason) u0) karma-reason "Karma enhancement"))
        (new-transaction-id (increment-soul-transaction-counter soul-id)))
    (asserts! (not (is-maintenance-mode-enabled)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-karma-amount karma-amount) ERR-INVALID-AMOUNT)
    (asserts! (<= (len karma-reason) u128) ERR-INVALID-PARAMETERS)
    
    ;; Update soul karma balance
    (map-set soul-registry
      { soul-id: soul-id }
      (merge soul-data {
        karma-balance: (+ (get karma-balance soul-data) karma-amount)
      })
    )
    
    ;; Record karma transaction in ledger
    (map-set karma-ledger
      { soul-id: soul-id, transaction-id: new-transaction-id }
      {
        karma-change-amount: karma-amount,
        reason-for-change: validated-reason,
        block-height-recorded: stacks-block-height,
        authorizing-principal: tx-sender
      }
    )
    
    ;; Update current incarnation karma tracking
    (match (map-get? incarnation-records { soul-id: soul-id, incarnation-number: (get total-incarnations soul-data) })
      current-incarnation
      (map-set incarnation-records
        { soul-id: soul-id, incarnation-number: (get total-incarnations soul-data) }
        (merge current-incarnation { karma-earned-this-life: (+ (get karma-earned-this-life current-incarnation) karma-amount) })
      )
      true
    )
    
    (record-system-event soul-id "karma-added" validated-reason (int-to-simple-string karma-amount))
    (ok true)
  )
)

;; Soul ownership transfer functionality
(define-public (transfer-soul-ownership (soul-id uint) (new-owner principal))
  (let ((soul-data (unwrap! (map-get? soul-registry { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (is-maintenance-mode-enabled)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner-address soul-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-none (get bound-to-contract soul-data)) ERR-SOUL-IS-BOUND)
    (asserts! (not (is-eq new-owner tx-sender)) ERR-INVALID-PARAMETERS)
    
    (map-set soul-registry
      { soul-id: soul-id }
      (merge soul-data { owner-address: new-owner })
    )
    
    (add-soul-to-owner-collection new-owner soul-id)
    (record-system-event soul-id "ownership-transferred" "Soul ownership successfully transferred" 
      (principal-to-simple-string new-owner))
    (ok true)
  )
)

;; Soul binding to external contracts
(define-public (bind-soul-to-external-contract (soul-id uint) (contract-address principal))
  (let ((soul-data (unwrap! (map-get? soul-registry { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (is-maintenance-mode-enabled)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner-address soul-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-none (get bound-to-contract soul-data)) ERR-SOUL-IS-BOUND)
    (asserts! (not (is-eq contract-address tx-sender)) ERR-INVALID-PARAMETERS)
    
    (map-set soul-registry
      { soul-id: soul-id }
      (merge soul-data { 
        bound-to-contract: (some contract-address),
        lifecycle-state: soul-state-bound
      })
    )
    
    (record-system-event soul-id "soul-bound" "Soul bound to external smart contract" 
      (principal-to-simple-string contract-address))
    (ok true)
  )
)

;; Release soul from contract binding
(define-public (release-soul-from-contract-binding (soul-id uint))
  (let ((soul-data (unwrap! (map-get? soul-registry { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (is-maintenance-mode-enabled)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner-address soul-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-some (get bound-to-contract soul-data)) ERR-SOUL-NOT-FOUND)
    
    (map-set soul-registry
      { soul-id: soul-id }
      (merge soul-data { 
        bound-to-contract: none,
        lifecycle-state: soul-state-active
      })
    )
    
    (record-system-event soul-id "soul-released" "Soul released from contract binding" "")
    (ok true)
  )
)

;; Establish connections between soul entities
(define-public (create-soul-relationship (primary-soul-id uint) (secondary-soul-id uint) (relationship-type uint))
  (let ((primary-soul (unwrap! (map-get? soul-registry { soul-id: primary-soul-id }) ERR-SOUL-NOT-FOUND))
        (secondary-soul (unwrap! (map-get? soul-registry { soul-id: secondary-soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (is-maintenance-mode-enabled)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id primary-soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-soul-id secondary-soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (not (is-eq primary-soul-id secondary-soul-id)) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-relationship-type relationship-type) ERR-INVALID-PARAMETERS)
    (asserts! (or (is-eq (get owner-address primary-soul) tx-sender) (is-eq (get owner-address secondary-soul) tx-sender)) ERR-UNAUTHORIZED-ACCESS)
    
    (map-set soul-relationships
      { primary-soul-id: primary-soul-id, connected-soul-id: secondary-soul-id }
      {
        relationship-type: relationship-type,
        bond-strength-level: u1,
        connection-established-at: stacks-block-height
      }
    )
    
    (record-system-event primary-soul-id "relationship-created" "New soul relationship established" 
      (concat "Connected to soul: " (uint-to-simple-string secondary-soul-id)))
    (ok true)
  )
)

;; Read-only query functions for data retrieval
(define-read-only (get-soul-information (soul-id uint))
  (if (is-valid-soul-id soul-id)
    (map-get? soul-registry { soul-id: soul-id })
    none
  )
)

(define-read-only (get-incarnation-details (soul-id uint) (incarnation-number uint))
  (if (and (is-valid-soul-id soul-id) (> incarnation-number u0))
    (map-get? incarnation-records { soul-id: soul-id, incarnation-number: incarnation-number })
    none
  )
)

(define-read-only (get-karma-transaction-info (soul-id uint) (transaction-id uint))
  (if (and (is-valid-soul-id soul-id) (> transaction-id u0))
    (map-get? karma-ledger { soul-id: soul-id, transaction-id: transaction-id })
    none
  )
)

(define-read-only (get-relationship-info (primary-id uint) (secondary-id uint))
  (if (and (is-valid-soul-id primary-id) (is-valid-soul-id secondary-id))
    (map-get? soul-relationships { primary-soul-id: primary-id, connected-soul-id: secondary-id })
    none
  )
)

(define-read-only (get-owner-soul-collection (owner principal))
  (map-get? owner-soul-collections { owner-principal: owner })
)

(define-read-only (get-system-event-info (event-id uint))
  (if (> event-id u0)
    (map-get? system-event-registry { event-id: event-id })
    none
  )
)

(define-read-only (get-system-stats)
  {
    total-souls-created: (var-get total-souls-created),
    current-evolution-fee: (var-get evolution-fee-amount),
    maintenance-mode-status: (var-get maintenance-mode-active),
    total-events-logged: (var-get global-event-id-counter)
  }
)

(define-read-only (check-evolution-readiness (soul-id uint) (target-form uint))
  (if (and (is-valid-soul-id soul-id) (is-valid-incarnation-form target-form))
    (match (map-get? soul-registry { soul-id: soul-id })
      soul-data
      (let ((required-karma (calculate-evolution-karma-cost target-form)))
        {
          can-evolve: (and 
            (>= (get karma-balance soul-data) required-karma)
            (>= stacks-block-height (+ (get last-evolution-block soul-data) evolution-cooldown-blocks))
            (is-none (get bound-to-contract soul-data))
          ),
          karma-cost: required-karma,
          current-karma: (get karma-balance soul-data),
          blocks-until-ready: (if (>= stacks-block-height (+ (get last-evolution-block soul-data) evolution-cooldown-blocks))
            u0
            (- (+ (get last-evolution-block soul-data) evolution-cooldown-blocks) stacks-block-height)
          )
        }
      )
      { can-evolve: false, karma-cost: 0, current-karma: 0, blocks-until-ready: u0 }
    )
    { can-evolve: false, karma-cost: 0, current-karma: 0, blocks-until-ready: u0 }
  )
)

;; Administrative control functions
(define-public (set-maintenance-mode (is-maintenance-active bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (var-set maintenance-mode-active is-maintenance-active)
    (ok true)
  )
)

(define-public (update-evolution-fee (new-fee-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-fee-amount new-fee-amount) ERR-INVALID-AMOUNT)
    (var-set evolution-fee-amount new-fee-amount)
    (ok true)
  )
)

(define-public (admin-adjust-soul-karma (soul-id uint) (karma-adjustment int) (adjustment-reason (string-ascii 128)))
  (let ((soul-data (unwrap! (map-get? soul-registry { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (validated-reason (if (> (len adjustment-reason) u0) adjustment-reason "Administrative karma adjustment"))
        (new-transaction-id (increment-soul-transaction-counter soul-id)))
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (and (>= karma-adjustment -1000000) (<= karma-adjustment 1000000)) ERR-INVALID-AMOUNT)
    (asserts! (<= (len adjustment-reason) u128) ERR-INVALID-PARAMETERS)
    
    (map-set soul-registry
      { soul-id: soul-id }
      (merge soul-data {
        karma-balance: (+ (get karma-balance soul-data) karma-adjustment)
      })
    )
    
    (map-set karma-ledger
      { soul-id: soul-id, transaction-id: new-transaction-id }
      {
        karma-change-amount: karma-adjustment,
        reason-for-change: validated-reason,
        block-height-recorded: stacks-block-height,
        authorizing-principal: tx-sender
      }
    )
    
    (record-system-event soul-id "admin-karma-adjustment" validated-reason (int-to-simple-string karma-adjustment))
    (ok true)
  )
)

;; Simple utility functions for data conversion
(define-private (uint-to-simple-string (value uint))
  (if (is-eq value u0) "0"
    (if (is-eq value u1) "1"
      (if (is-eq value u2) "2"
        (if (is-eq value u3) "3"
          (if (is-eq value u4) "4"
            (if (is-eq value u5) "5"
              (if (is-eq value u6) "6"
                (if (is-eq value u7) "7"
                  (if (is-eq value u8) "8"
                    (if (is-eq value u9) "9"
                      "NUMBER"
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

(define-private (int-to-simple-string (value int))
  (if (> value 0)
    (uint-to-simple-string (to-uint value))
    (concat "-" (uint-to-simple-string (to-uint (- value))))
  )
)

(define-private (principal-to-simple-string (address principal))
  "ADDRESS"
)