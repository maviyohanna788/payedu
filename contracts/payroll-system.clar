;; PayEdu - Tokenized Teacher Payroll System
;; A transparent, blockchain-based payroll management system for educational institutions

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-TEACHER-NOT-FOUND (err u101))
(define-constant ERR-TEACHER-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-TEACHER-INACTIVE (err u104))
(define-constant ERR-INVALID-ADDRESS (err u105))
(define-constant ERR-PAYMENT-FAILED (err u106))
(define-constant ERR-ALREADY-INITIALIZED (err u107))
(define-constant ERR-NOT-INITIALIZED (err u108))
(define-constant ERR-INVALID-PERIOD (err u109))
(define-constant ERR-PAYMENT-ALREADY-PROCESSED (err u110))

;; Data Variables
(define-data-var contract-admin principal CONTRACT-OWNER)
(define-data-var is-initialized bool false)
(define-data-var total-teachers-registered uint u0)
(define-data-var total-payments-made uint u0)
(define-data-var total-amount-disbursed uint u0)

;; Data Maps

;; Teacher profile with employment details
(define-map teachers
  principal
  {
    name: (string-ascii 100),
    employee-id: (string-ascii 50),
    base-salary: uint,
    date-registered: uint,
    is-active: bool,
    total-payments-received: uint,
    last-payment-block: uint
  }
)

;; Payment records for audit trail
(define-map payment-records
  { teacher: principal, payment-id: uint }
  {
    period: (string-ascii 20),
    base-amount: uint,
    bonus: uint,
    deductions: uint,
    net-amount: uint,
    payment-block: uint,
    processed-by: principal
  }
)

;; Bonuses for performance-based incentives
(define-map teacher-bonuses
  { teacher: principal, period: (string-ascii 20) }
  {
    amount: uint,
    reason: (string-ascii 200),
    added-by: principal,
    added-at: uint
  }
)

;; Deductions for taxes, benefits, etc.
(define-map teacher-deductions
  { teacher: principal, period: (string-ascii 20) }
  {
    amount: uint,
    reason: (string-ascii 200),
    added-by: principal,
    added-at: uint
  }
)

;; Track processed payments to prevent double-payment
(define-map processed-payments
  { teacher: principal, period: (string-ascii 20) }
  bool
)

;; Payment counter for each teacher
(define-map teacher-payment-counter
  principal
  uint
)

;; Public Functions

;; Initialize the contract with admin
(define-public (initialize-contract (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-initialized)) ERR-ALREADY-INITIALIZED)
    (var-set contract-admin admin)
    (var-set is-initialized true)
    (ok true)
  )
)

;; Register a new teacher in the system
(define-public (register-teacher 
    (teacher-address principal)
    (name (string-ascii 100))
    (employee-id (string-ascii 50))
    (base-salary uint)
  )
  (begin
    (asserts! (var-get is-initialized) ERR-NOT-INITIALIZED)
    (asserts! (is-admin-or-owner tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> base-salary u0) ERR-INVALID-AMOUNT)
    (asserts! (is-none (map-get? teachers teacher-address)) ERR-TEACHER-ALREADY-EXISTS)
    
    (map-set teachers teacher-address {
      name: name,
      employee-id: employee-id,
      base-salary: base-salary,
      date-registered: stacks-block-height,
      is-active: true,
      total-payments-received: u0,
      last-payment-block: u0
    })
    
    (map-set teacher-payment-counter teacher-address u0)
    (var-set total-teachers-registered (+ (var-get total-teachers-registered) u1))
    (ok true)
  )
)

;; Update teacher's base salary
(define-public (update-teacher-salary (teacher-address principal) (new-salary uint))
  (let
    (
      (teacher (unwrap! (map-get? teachers teacher-address) ERR-TEACHER-NOT-FOUND))
    )
    (asserts! (var-get is-initialized) ERR-NOT-INITIALIZED)
    (asserts! (is-admin-or-owner tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> new-salary u0) ERR-INVALID-AMOUNT)
    
    (map-set teachers teacher-address
      (merge teacher { base-salary: new-salary })
    )
    (ok true)
  )
)

;; Deactivate a teacher (remove from active payroll)
(define-public (deactivate-teacher (teacher-address principal))
  (let
    (
      (teacher (unwrap! (map-get? teachers teacher-address) ERR-TEACHER-NOT-FOUND))
    )
    (asserts! (var-get is-initialized) ERR-NOT-INITIALIZED)
    (asserts! (is-admin-or-owner tx-sender) ERR-NOT-AUTHORIZED)
    
    (map-set teachers teacher-address
      (merge teacher { is-active: false })
    )
    (ok true)
  )
)

;; Reactivate a teacher
(define-public (reactivate-teacher (teacher-address principal))
  (let
    (
      (teacher (unwrap! (map-get? teachers teacher-address) ERR-TEACHER-NOT-FOUND))
    )
    (asserts! (var-get is-initialized) ERR-NOT-INITIALIZED)
    (asserts! (is-admin-or-owner tx-sender) ERR-NOT-AUTHORIZED)
    
    (map-set teachers teacher-address
      (merge teacher { is-active: true })
    )
    (ok true)
  )
)

;; Add bonus for a teacher in a specific period
(define-public (add-bonus
    (teacher-address principal)
    (period (string-ascii 20))
    (amount uint)
    (reason (string-ascii 200))
  )
  (begin
    (asserts! (var-get is-initialized) ERR-NOT-INITIALIZED)
    (asserts! (is-admin-or-owner tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? teachers teacher-address)) ERR-TEACHER-NOT-FOUND)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    
    (map-set teacher-bonuses
      { teacher: teacher-address, period: period }
      {
        amount: amount,
        reason: reason,
        added-by: tx-sender,
        added-at: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Add deduction for a teacher in a specific period
(define-public (add-deduction
    (teacher-address principal)
    (period (string-ascii 20))
    (amount uint)
    (reason (string-ascii 200))
  )
  (begin
    (asserts! (var-get is-initialized) ERR-NOT-INITIALIZED)
    (asserts! (is-admin-or-owner tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? teachers teacher-address)) ERR-TEACHER-NOT-FOUND)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    
    (map-set teacher-deductions
      { teacher: teacher-address, period: period }
      {
        amount: amount,
        reason: reason,
        added-by: tx-sender,
        added-at: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Process monthly payment for a teacher
(define-public (process-monthly-payment
    (teacher-address principal)
    (period (string-ascii 20))
  )
  (let
    (
      (teacher (unwrap! (map-get? teachers teacher-address) ERR-TEACHER-NOT-FOUND))
      (base-salary (get base-salary teacher))
      (bonus-data (map-get? teacher-bonuses { teacher: teacher-address, period: period }))
      (deduction-data (map-get? teacher-deductions { teacher: teacher-address, period: period }))
      (bonus-amount (default-to u0 (get amount bonus-data)))
      (deduction-amount (default-to u0 (get amount deduction-data)))
      (gross-amount (+ base-salary bonus-amount))
      (net-amount (if (>= gross-amount deduction-amount) (- gross-amount deduction-amount) u0))
      (payment-counter (default-to u0 (map-get? teacher-payment-counter teacher-address)))
      (new-counter (+ payment-counter u1))
    )
    (asserts! (var-get is-initialized) ERR-NOT-INITIALIZED)
    (asserts! (is-admin-or-owner tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active teacher) ERR-TEACHER-INACTIVE)
    (asserts! (> net-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-none (map-get? processed-payments { teacher: teacher-address, period: period })) 
              ERR-PAYMENT-ALREADY-PROCESSED)
    
    ;; Record the payment
    (map-set payment-records
      { teacher: teacher-address, payment-id: new-counter }
      {
        period: period,
        base-amount: base-salary,
        bonus: bonus-amount,
        deductions: deduction-amount,
        net-amount: net-amount,
        payment-block: stacks-block-height,
        processed-by: tx-sender
      }
    )
    
    ;; Mark period as processed
    (map-set processed-payments { teacher: teacher-address, period: period } true)
    
    ;; Update teacher record
    (map-set teachers teacher-address
      (merge teacher {
        total-payments-received: (+ (get total-payments-received teacher) u1),
        last-payment-block: stacks-block-height
      })
    )
    
    ;; Update payment counter
    (map-set teacher-payment-counter teacher-address new-counter)
    
    ;; Update global statistics
    (var-set total-payments-made (+ (var-get total-payments-made) u1))
    (var-set total-amount-disbursed (+ (var-get total-amount-disbursed) net-amount))
    
    (ok net-amount)
  )
)

;; Change contract admin
(define-public (set-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-admin new-admin)
    (ok true)
  )
)

;; Read-only Functions

;; Get teacher information
(define-read-only (get-teacher-info (teacher-address principal))
  (map-get? teachers teacher-address)
)

;; Get payment record
(define-read-only (get-payment-record (teacher-address principal) (payment-id uint))
  (map-get? payment-records { teacher: teacher-address, payment-id: payment-id })
)

;; Get bonus information
(define-read-only (get-bonus (teacher-address principal) (period (string-ascii 20)))
  (map-get? teacher-bonuses { teacher: teacher-address, period: period })
)

;; Get deduction information
(define-read-only (get-deduction (teacher-address principal) (period (string-ascii 20)))
  (map-get? teacher-deductions { teacher: teacher-address, period: period })
)

;; Check if payment was processed for a period
(define-read-only (is-payment-processed (teacher-address principal) (period (string-ascii 20)))
  (default-to false (map-get? processed-payments { teacher: teacher-address, period: period }))
)

;; Calculate net pay for a teacher in a period
(define-read-only (calculate-net-pay (teacher-address principal) (period (string-ascii 20)))
  (let
    (
      (teacher (unwrap! (map-get? teachers teacher-address) ERR-TEACHER-NOT-FOUND))
      (base-salary (get base-salary teacher))
      (bonus-data (map-get? teacher-bonuses { teacher: teacher-address, period: period }))
      (deduction-data (map-get? teacher-deductions { teacher: teacher-address, period: period }))
      (bonus-amount (default-to u0 (get amount bonus-data)))
      (deduction-amount (default-to u0 (get amount deduction-data)))
      (gross-amount (+ base-salary bonus-amount))
      (net-amount (if (>= gross-amount deduction-amount) (- gross-amount deduction-amount) u0))
    )
    (ok {
      base-salary: base-salary,
      bonus: bonus-amount,
      deductions: deduction-amount,
      gross: gross-amount,
      net: net-amount
    })
  )
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  (ok {
    total-teachers: (var-get total-teachers-registered),
    total-payments: (var-get total-payments-made),
    total-disbursed: (var-get total-amount-disbursed),
    is-initialized: (var-get is-initialized),
    admin: (var-get contract-admin)
  })
)

;; Get teacher payment count
(define-read-only (get-teacher-payment-count (teacher-address principal))
  (ok (default-to u0 (map-get? teacher-payment-counter teacher-address)))
)

;; Get current admin
(define-read-only (get-admin)
  (ok (var-get contract-admin))
)

;; Check if address is admin
(define-read-only (is-admin (address principal))
  (is-eq address (var-get contract-admin))
)

;; Check if contract is initialized
(define-read-only (is-contract-initialized)
  (ok (var-get is-initialized))
)

;; Private Functions

;; Check if caller is admin or owner
(define-private (is-admin-or-owner (caller principal))
  (or (is-eq caller CONTRACT-OWNER) (is-eq caller (var-get contract-admin)))
)

;; title: payroll-system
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

