;; title: immunization-screener
;; version: 1.0.0
;; summary: Vaccine safety platform for screening contraindications and ensuring appropriate immunization
;; description: Screen for contraindications, assess patient history, document screening, ensure appropriate vaccination, and prevent adverse events

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PATIENT_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_REGISTERED (err u102))
(define-constant ERR_INVALID_SCREENING (err u103))
(define-constant ERR_NOT_ELIGIBLE (err u104))
(define-constant ERR_INVALID_VACCINE (err u105))
(define-constant ERR_SCREENING_NOT_FOUND (err u106))
(define-constant ERR_ALREADY_VACCINATED (err u107))

;; Screening status constants
(define-constant STATUS_PENDING u0)
(define-constant STATUS_APPROVED u1)
(define-constant STATUS_DEFERRED u2)
(define-constant STATUS_CONTRAINDICATED u3)

;; Risk level constants
(define-constant RISK_LOW u0)
(define-constant RISK_MODERATE u1)
(define-constant RISK_HIGH u2)

;; data vars
(define-data-var patient-counter uint u0)
(define-data-var screening-counter uint u0)
(define-data-var vaccination-counter uint u0)

;; data maps

;; Healthcare provider authorization
(define-map authorized-providers principal bool)

;; Patient registry
(define-map patients
  { patient-id: uint }
  {
    patient-address: principal,
    age: uint,
    registration-date: uint,
    is-active: bool
  }
)

;; Patient address to ID mapping
(define-map patient-address-to-id principal uint)

;; Screening records
(define-map screenings
  { screening-id: uint }
  {
    patient-id: uint,
    vaccine-type: (string-ascii 50),
    provider: principal,
    screening-date: uint,
    status: uint,
    risk-level: uint,
    has-allergies: bool,
    has-contraindications: bool,
    is-pregnant: bool,
    is-immunocompromised: bool,
    has-fever: bool,
    notes: (string-ascii 500)
  }
)

;; Patient screening history
(define-map patient-screenings
  { patient-id: uint, index: uint }
  { screening-id: uint }
)

(define-map patient-screening-count
  { patient-id: uint }
  { count: uint }
)

;; Vaccination records
(define-map vaccinations
  { vaccination-id: uint }
  {
    patient-id: uint,
    screening-id: uint,
    vaccine-type: (string-ascii 50),
    provider: principal,
    vaccination-date: uint,
    site: (string-ascii 50),
    lot-number: (string-ascii 50)
  }
)

;; Adverse event tracking
(define-map adverse-events
  { vaccination-id: uint }
  {
    event-type: (string-ascii 100),
    severity: uint,
    onset-date: uint,
    reported-by: principal,
    notes: (string-ascii 500)
  }
)

;; public functions

;; Initialize contract owner as authorized provider
(begin
  (map-set authorized-providers CONTRACT_OWNER true)
)

;; Authorize a healthcare provider
(define-public (authorize-provider (provider principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set authorized-providers provider true))
  )
)

;; Revoke provider authorization
(define-public (revoke-provider (provider principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set authorized-providers provider false))
  )
)

;; Register a new patient
(define-public (register-patient (patient-address principal) (age uint))
  (let
    (
      (new-patient-id (+ (var-get patient-counter) u1))
      (existing-id (map-get? patient-address-to-id patient-address))
    )
    (asserts! (is-authorized-provider tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-none existing-id) ERR_ALREADY_REGISTERED)
    
    (map-set patients
      { patient-id: new-patient-id }
      {
        patient-address: patient-address,
        age: age,
        registration-date: block-height,
        is-active: true
      }
    )
    
    (map-set patient-address-to-id patient-address new-patient-id)
    (map-set patient-screening-count { patient-id: new-patient-id } { count: u0 })
    (var-set patient-counter new-patient-id)
    (ok new-patient-id)
  )
)

;; Submit screening questionnaire
(define-public (submit-screening
    (patient-id uint)
    (vaccine-type (string-ascii 50))
    (has-allergies bool)
    (has-contraindications bool)
    (is-pregnant bool)
    (is-immunocompromised bool)
    (has-fever bool)
    (notes (string-ascii 500))
  )
  (let
    (
      (new-screening-id (+ (var-get screening-counter) u1))
      (patient (map-get? patients { patient-id: patient-id }))
      (risk-level (calculate-risk-level has-allergies has-contraindications is-pregnant is-immunocompromised has-fever))
      (status (determine-status has-contraindications risk-level))
      (screening-count-data (default-to { count: u0 } (map-get? patient-screening-count { patient-id: patient-id })))
      (current-count (get count screening-count-data))
    )
    (asserts! (is-authorized-provider tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some patient) ERR_PATIENT_NOT_FOUND)
    (asserts! (> (len vaccine-type) u0) ERR_INVALID_VACCINE)
    
    (map-set screenings
      { screening-id: new-screening-id }
      {
        patient-id: patient-id,
        vaccine-type: vaccine-type,
        provider: tx-sender,
        screening-date: block-height,
        status: status,
        risk-level: risk-level,
        has-allergies: has-allergies,
        has-contraindications: has-contraindications,
        is-pregnant: is-pregnant,
        is-immunocompromised: is-immunocompromised,
        has-fever: has-fever,
        notes: notes
      }
    )
    
    (map-set patient-screenings
      { patient-id: patient-id, index: current-count }
      { screening-id: new-screening-id }
    )
    
    (map-set patient-screening-count
      { patient-id: patient-id }
      { count: (+ current-count u1) }
    )
    
    (var-set screening-counter new-screening-id)
    (ok new-screening-id)
  )
)

;; Approve vaccination based on screening
(define-public (approve-vaccination (screening-id uint))
  (let
    (
      (screening (map-get? screenings { screening-id: screening-id }))
    )
    (asserts! (is-authorized-provider tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some screening) ERR_SCREENING_NOT_FOUND)
    
    (match screening screening-data
      (begin
        (asserts! (not (get has-contraindications screening-data)) ERR_NOT_ELIGIBLE)
        (map-set screenings
          { screening-id: screening-id }
          (merge screening-data { status: STATUS_APPROVED })
        )
        (ok true)
      )
      ERR_SCREENING_NOT_FOUND
    )
  )
)

;; Defer vaccination with reason
(define-public (defer-vaccination (screening-id uint) (reason (string-ascii 500)))
  (let
    (
      (screening (map-get? screenings { screening-id: screening-id }))
    )
    (asserts! (is-authorized-provider tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some screening) ERR_SCREENING_NOT_FOUND)
    
    (match screening screening-data
      (begin
        (map-set screenings
          { screening-id: screening-id }
          (merge screening-data { status: STATUS_DEFERRED, notes: reason })
        )
        (ok true)
      )
      ERR_SCREENING_NOT_FOUND
    )
  )
)

;; Record vaccination administration
(define-public (record-vaccination
    (screening-id uint)
    (site (string-ascii 50))
    (lot-number (string-ascii 50))
  )
  (let
    (
      (new-vaccination-id (+ (var-get vaccination-counter) u1))
      (screening (map-get? screenings { screening-id: screening-id }))
    )
    (asserts! (is-authorized-provider tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some screening) ERR_SCREENING_NOT_FOUND)
    
    (match screening screening-data
      (begin
        (asserts! (is-eq (get status screening-data) STATUS_APPROVED) ERR_NOT_ELIGIBLE)
        
        (map-set vaccinations
          { vaccination-id: new-vaccination-id }
          {
            patient-id: (get patient-id screening-data),
            screening-id: screening-id,
            vaccine-type: (get vaccine-type screening-data),
            provider: tx-sender,
            vaccination-date: block-height,
            site: site,
            lot-number: lot-number
          }
        )
        
        (var-set vaccination-counter new-vaccination-id)
        (ok new-vaccination-id)
      )
      ERR_SCREENING_NOT_FOUND
    )
  )
)

;; Report adverse event
(define-public (report-adverse-event
    (vaccination-id uint)
    (event-type (string-ascii 100))
    (severity uint)
    (event-notes (string-ascii 500))
  )
  (let
    (
      (vaccination (map-get? vaccinations { vaccination-id: vaccination-id }))
    )
    (asserts! (is-authorized-provider tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some vaccination) ERR_INVALID_SCREENING)
    
    (map-set adverse-events
      { vaccination-id: vaccination-id }
      {
        event-type: event-type,
        severity: severity,
        onset-date: block-height,
        reported-by: tx-sender,
        notes: event-notes
      }
    )
    (ok true)
  )
)

;; read only functions

;; Check if provider is authorized
(define-read-only (is-authorized-provider (provider principal))
  (default-to false (map-get? authorized-providers provider))
)

;; Get patient information
(define-read-only (get-patient (patient-id uint))
  (map-get? patients { patient-id: patient-id })
)

;; Get patient ID from address
(define-read-only (get-patient-id (patient-address principal))
  (map-get? patient-address-to-id patient-address)
)

;; Get screening details
(define-read-only (get-screening (screening-id uint))
  (map-get? screenings { screening-id: screening-id })
)

;; Get patient screening by index
(define-read-only (get-patient-screening-at-index (patient-id uint) (index uint))
  (map-get? patient-screenings { patient-id: patient-id, index: index })
)

;; Get patient screening count
(define-read-only (get-patient-screening-count (patient-id uint))
  (default-to { count: u0 } (map-get? patient-screening-count { patient-id: patient-id }))
)

;; Get vaccination record
(define-read-only (get-vaccination (vaccination-id uint))
  (map-get? vaccinations { vaccination-id: vaccination-id })
)

;; Get adverse event
(define-read-only (get-adverse-event (vaccination-id uint))
  (map-get? adverse-events { vaccination-id: vaccination-id })
)

;; Check eligibility status
(define-read-only (check-eligibility (screening-id uint))
  (match (map-get? screenings { screening-id: screening-id })
    screening-data
    (ok {
      is-eligible: (is-eq (get status screening-data) STATUS_APPROVED),
      status: (get status screening-data),
      risk-level: (get risk-level screening-data)
    })
    ERR_SCREENING_NOT_FOUND
  )
)

;; Get total counts
(define-read-only (get-patient-count)
  (ok (var-get patient-counter))
)

(define-read-only (get-screening-count)
  (ok (var-get screening-counter))
)

(define-read-only (get-vaccination-count)
  (ok (var-get vaccination-counter))
)

;; private functions

;; Calculate risk level based on screening responses
(define-private (calculate-risk-level
    (has-allergies bool)
    (has-contraindications bool)
    (is-pregnant bool)
    (is-immunocompromised bool)
    (has-fever bool)
  )
  (let
    (
      (risk-score (+ 
        (if has-allergies u2 u0)
        (if has-contraindications u3 u0)
        (if is-pregnant u2 u0)
        (if is-immunocompromised u2 u0)
        (if has-fever u1 u0)
      ))
    )
    (if (>= risk-score u5)
      RISK_HIGH
      (if (>= risk-score u2)
        RISK_MODERATE
        RISK_LOW
      )
    )
  )
)

;; Determine screening status
(define-private (determine-status (has-contraindications bool) (risk-level uint))
  (if has-contraindications
    STATUS_CONTRAINDICATED
    (if (is-eq risk-level RISK_HIGH)
      STATUS_DEFERRED
      STATUS_PENDING
    )
  )
)

