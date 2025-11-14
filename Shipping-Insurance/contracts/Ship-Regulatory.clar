;; Maritime Insurance and Regulatory Compliance Platform Contract
;; A comprehensive blockchain-based system for managing vessel registration, conducting multi-factor
;; risk assessments, automating insurance policy issuance and premium calculations, processing claims,
;; and monitoring regulatory compliance through digital inspections and certifications for maritime operations

;; System administrator and contract deployer
(define-constant contract-deployer tx-sender)

;; Role-based access control levels for platform operations
(define-constant administrator-role u1)
(define-constant compliance-inspector-role u2)
(define-constant vessel-operator-role u3)

;; Error constants for system validation and authorization failures
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-VESSEL-NOT-REGISTERED (err u101))
(define-constant ERR-VESSEL-ALREADY-REGISTERED (err u102))
(define-constant ERR-RISK-SCORE-OUT-OF-RANGE (err u103))
(define-constant ERR-CLAIM-DOES-NOT-EXIST (err u104))
(define-constant ERR-CLAIM-ALREADY-PROCESSED (err u105))
(define-constant ERR-INSUFFICIENT-PREMIUM-PAYMENT (err u106))
(define-constant ERR-INSURANCE-POLICY-EXPIRED (err u107))
(define-constant ERR-INSPECTION-DATE-INVALID (err u108))
(define-constant ERR-COMPLIANCE-CERTIFICATE-EXPIRED (err u109))
(define-constant ERR-VESSEL-CLASSIFICATION-INVALID (err u110))
(define-constant ERR-USER-ROLE-INVALID (err u111))
(define-constant ERR-CONTRACT-PERMANENTLY-DISABLED (err u112))
(define-constant ERR-SYSTEM-TEMPORARILY-PAUSED (err u113))
(define-constant ERR-BUILD-YEAR-OUT-OF-RANGE (err u114))
(define-constant ERR-VESSEL-TONNAGE-INVALID (err u115))
(define-constant ERR-INSURED-VALUE-INVALID (err u116))
(define-constant ERR-COVERAGE-DURATION-INVALID (err u117))
(define-constant ERR-CLAIM-AMOUNT-EXCEEDS-MAXIMUM (err u118))
(define-constant ERR-INCIDENT-DATE-IN-FUTURE (err u119))
(define-constant ERR-COMPLIANCE-SCORE-OUT-OF-RANGE (err u120))
(define-constant ERR-FUNCTION-PARAMETER-INVALID (err u121))
(define-constant ERR-STRING-CANNOT-BE-EMPTY (err u122))
(define-constant ERR-LIST-ITEM-LENGTH-EXCEEDED (err u123))

;; Risk assessment scoring boundaries and classification thresholds
(define-constant maximum-risk-score u100)
(define-constant minimum-risk-score u1)
(define-constant high-risk-classification-threshold u70)
(define-constant medium-risk-classification-threshold u40)

;; Insurance premium calculation and claim processing parameters
(define-constant base-annual-premium-rate u1000)
(define-constant risk-adjustment-multiplier u10)
(define-constant maximum-single-claim-amount u10000000000)

;; Comprehensive vessel registry storing all ship information and current status
(define-map registered-vessels
  { vessel-identifier: (string-ascii 20) }
  {
    vessel-owner-principal: principal,
    vessel-registration-name: (string-ascii 50),
    vessel-classification-type: (string-ascii 20),
    international-maritime-organization-number: (string-ascii 15),
    vessel-flag-state-code: (string-ascii 3),
    vessel-gross-tonnage-weight: uint,
    vessel-construction-year: uint,
    current-risk-assessment-score: uint,
    annual-insurance-premium-amount: uint,
    insurance-policy-expiration-block: uint,
    most-recent-inspection-block: uint,
    regulatory-compliance-status: bool,
    vessel-operational-status: bool,
    initial-registration-block-height: uint
  }
)

;; Multi-factor risk assessment records with weighted component analysis
(define-map vessel-risk-assessments
  { vessel-identifier: (string-ascii 20), assessment-sequence-number: uint }
  {
    risk-assessor-principal: principal,
    risk-factor-components: {
      vessel-age-risk-factor: uint,
      maintenance-history-risk-factor: uint,
      navigation-route-risk-factor: uint,
      crew-qualification-risk-factor: uint,
      weather-exposure-risk-factor: uint,
      cargo-hazard-risk-factor: uint
    },
    calculated-total-risk-score: uint,
    assessment-completion-block-height: uint,
    assessment-validity-expiration-block: uint,
    assessor-detailed-notes: (string-ascii 200)
  }
)

;; Insurance claim submissions with incident tracking and approval workflow
(define-map insurance-claim-records
  { claim-reference-number: uint }
  {
    associated-vessel-identifier: (string-ascii 20),
    claim-filing-principal: principal,
    requested-claim-amount: uint,
    incident-classification-type: (string-ascii 30),
    incident-occurrence-block-height: uint,
    claim-submission-block-height: uint,
    incident-detailed-description: (string-ascii 300),
    claim-processing-status: (string-ascii 20),
    final-approved-claim-amount: uint,
    claim-processing-administrator: (optional principal),
    claim-finalization-block-height: (optional uint)
  }
)

;; Regulatory compliance inspection records and certification tracking
(define-map vessel-compliance-inspections
  { vessel-identifier: (string-ascii 20), inspection-sequence-number: uint }
  {
    authorized-inspector-principal: principal,
    inspection-category-type: (string-ascii 30),
    inspection-conducted-block-height: uint,
    compliance-evaluation-score: uint,
    identified-vessel-deficiencies: (list 10 (string-ascii 100)),
    required-corrective-action-items: (list 10 (string-ascii 100)),
    subsequent-inspection-due-block: uint,
    compliance-certificate-successfully-issued: bool
  }
)

;; User authentication and role-based permission management
(define-map platform-user-permissions
  { user-principal-address: principal }
  { 
    assigned-access-role: uint, 
    permission-currently-active: bool, 
    role-granted-by-administrator: principal, 
    role-assignment-block-height: uint 
  }
)

;; Sequential identifier generators for unique record tracking
(define-data-var next-available-assessment-id uint u1)
(define-data-var next-available-claim-id uint u1)
(define-data-var next-available-inspection-record-id uint u1)
(define-data-var contract-operational-status bool true)
(define-data-var emergency-system-pause-status bool false)

;; Validates that string input contains at least one character
(define-private (validate-non-empty-string (input-string (string-ascii 200)))
  (> (len input-string) u0)
)

;; Ensures vessel identifier meets format and length requirements
(define-private (validate-vessel-identifier-format (identifier-string (string-ascii 20)))
  (and 
    (> (len identifier-string) u0)
    (<= (len identifier-string) u20)
  )
)

;; Validates string length does not exceed specified maximum
(define-private (validate-string-length-constraint (input-string (string-ascii 300)) (maximum-allowed-length uint))
  (and 
    (> (len input-string) u0)
    (<= (len input-string) maximum-allowed-length)
  )
)

;; Confirms role identifier falls within valid system range
(define-private (validate-role-within-bounds (role-identifier uint))
  (and (>= role-identifier u1) (<= role-identifier u3))
)

;; Validates risk factor score is within acceptable percentage range
(define-private (validate-risk-factor-percentage (factor-score uint))
  (and (>= factor-score u0) (<= factor-score u100))
)

;; Checks compliance evaluation score against valid range
(define-private (validate-compliance-score-range (evaluation-score uint))
  (and (>= evaluation-score u0) (<= evaluation-score u100))
)

;; Prevents operations using invalid or zero principal address
(define-private (validate-principal-address (principal-to-check principal))
  (not (is-eq principal-to-check 'SP000000000000000000002Q6VF78))
)

;; Validates claim identifier is within acceptable system range
(define-private (validate-claim-identifier-range (claim-id-number uint))
  (and (> claim-id-number u0) (< claim-id-number u4294967295))
)

;; Checks individual list element meets length constraint
(define-private (validate-list-element-length (list-element (string-ascii 100)))
  (and (>= (len list-element) u0) (<= (len list-element) u100))
)

;; Validates all elements in string list meet length requirements
(define-private (validate-complete-string-list (string-list-items (list 10 (string-ascii 100))))
  (fold validate-list-item-in-sequence string-list-items true)
)

;; Helper function for sequential list validation processing
(define-private (validate-list-item-in-sequence (current-item (string-ascii 100)) (validation-status bool))
  (and validation-status (validate-list-element-length current-item))
)

;; Verifies if caller principal is the contract deployer
(define-read-only (check-if-contract-owner (user-principal principal))
  (is-eq user-principal contract-deployer)
)

;; Verifies user possesses required role and active permission status
(define-read-only (check-user-has-required-role (user-principal principal) (minimum-required-role uint))
  (match (map-get? platform-user-permissions { user-principal-address: user-principal })
    retrieved-role-data (and (>= (get assigned-access-role retrieved-role-data) minimum-required-role) (get permission-currently-active retrieved-role-data))
    false
  )
)

;; Determines if user is authorized for requested operation level
(define-read-only (verify-user-authorization (user-principal principal) (minimum-required-role uint))
  (or (check-if-contract-owner user-principal) (check-user-has-required-role user-principal minimum-required-role))
)

;; Activates or deactivates emergency system pause mechanism
(define-public (toggle-emergency-system-pause (pause-system-operations bool))
  (begin
    (asserts! (check-if-contract-owner tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (var-set emergency-system-pause-status pause-system-operations)
    (ok pause-system-operations)
  )
)

;; Permanently disables all contract functionality (irreversible action)
(define-public (permanently-disable-contract)
  (begin
    (asserts! (check-if-contract-owner tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (var-set contract-operational-status false)
    (ok true)
  )
)

;; Assigns access role and permissions to platform user
(define-public (assign-user-access-role (target-user-principal principal) (role-to-assign uint))
  (begin
    (asserts! (check-if-contract-owner tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-principal-address target-user-principal) ERR-FUNCTION-PARAMETER-INVALID)
    (asserts! (validate-role-within-bounds role-to-assign) ERR-USER-ROLE-INVALID)
    (ok (map-set platform-user-permissions
      { user-principal-address: target-user-principal }
      {
        assigned-access-role: role-to-assign,
        permission-currently-active: true,
        role-granted-by-administrator: tx-sender,
        role-assignment-block-height: block-height
      }
    ))
  )
)

;; Removes user access permissions and deactivates role
(define-public (revoke-user-access-permissions (target-user-principal principal))
  (begin
    (asserts! (check-if-contract-owner tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-principal-address target-user-principal) ERR-FUNCTION-PARAMETER-INVALID)
    (ok (map-set platform-user-permissions
      { user-principal-address: target-user-principal }
      {
        assigned-access-role: u0,
        permission-currently-active: false,
        role-granted-by-administrator: tx-sender,
        role-assignment-block-height: block-height
      }
    ))
  )
)

;; Registers new maritime vessel into the platform registry
(define-public (register-new-vessel 
  (vessel-identifier (string-ascii 20))
  (vessel-name (string-ascii 50))
  (vessel-type (string-ascii 20))
  (imo-registration-number (string-ascii 15))
  (flag-state-code (string-ascii 3))
  (gross-tonnage uint)
  (construction-year uint))
  
  (let ((current-block-height block-height))
    (begin
      (asserts! (var-get contract-operational-status) ERR-CONTRACT-PERMANENTLY-DISABLED)
      (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
      (asserts! (validate-string-length-constraint vessel-name u50) ERR-STRING-CANNOT-BE-EMPTY)
      (asserts! (validate-string-length-constraint vessel-type u20) ERR-STRING-CANNOT-BE-EMPTY)
      (asserts! (validate-string-length-constraint imo-registration-number u15) ERR-STRING-CANNOT-BE-EMPTY)
      (asserts! (validate-string-length-constraint flag-state-code u3) ERR-STRING-CANNOT-BE-EMPTY)
      (asserts! (is-none (map-get? registered-vessels { vessel-identifier: vessel-identifier })) ERR-VESSEL-ALREADY-REGISTERED)
      (asserts! (> construction-year u1900) ERR-BUILD-YEAR-OUT-OF-RANGE)
      (asserts! (> gross-tonnage u0) ERR-VESSEL-TONNAGE-INVALID)
      
      (ok (map-set registered-vessels
        { vessel-identifier: vessel-identifier }
        {
          vessel-owner-principal: tx-sender,
          vessel-registration-name: vessel-name,
          vessel-classification-type: vessel-type,
          international-maritime-organization-number: imo-registration-number,
          vessel-flag-state-code: flag-state-code,
          vessel-gross-tonnage-weight: gross-tonnage,
          vessel-construction-year: construction-year,
          current-risk-assessment-score: u50,
          annual-insurance-premium-amount: u0,
          insurance-policy-expiration-block: u0,
          most-recent-inspection-block: u0,
          regulatory-compliance-status: false,
          vessel-operational-status: true,
          initial-registration-block-height: current-block-height
        }
      ))
    )
  )
)

;; Updates vessel operational status flag in registry
(define-public (update-vessel-operational-status (vessel-identifier (string-ascii 20)) (set-active-status bool))
  (let ((vessel-record (unwrap! (map-get? registered-vessels { vessel-identifier: vessel-identifier }) ERR-VESSEL-NOT-REGISTERED)))
    (begin
      (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
      (asserts! (or (is-eq tx-sender (get vessel-owner-principal vessel-record)) 
                   (verify-user-authorization tx-sender administrator-role)) ERR-UNAUTHORIZED-ACCESS)
      
      (ok (map-set registered-vessels
        { vessel-identifier: vessel-identifier }
        (merge vessel-record { vessel-operational-status: set-active-status })
      ))
    )
  )
)

;; Computes weighted total risk score from individual factor components
(define-private (compute-weighted-risk-score 
  (age-factor uint)
  (maintenance-factor uint)
  (route-factor uint)
  (crew-factor uint)
  (weather-factor uint)
  (cargo-factor uint))
  
  (let ((weighted-component-sum (+ 
    (* age-factor u15)
    (* maintenance-factor u25)
    (* route-factor u20)
    (* crew-factor u15)
    (* weather-factor u15)
    (* cargo-factor u10)
  )))
    (/ weighted-component-sum u100)
  )
)

;; Conducts comprehensive multi-factor vessel risk assessment
(define-public (perform-vessel-risk-assessment
  (vessel-identifier (string-ascii 20))
  (age-risk-factor uint)
  (maintenance-risk-factor uint)
  (route-risk-factor uint)
  (crew-risk-factor uint)
  (weather-risk-factor uint)
  (cargo-risk-factor uint)
  (assessment-notes (string-ascii 200)))
  
  (let (
    (vessel-record (unwrap! (map-get? registered-vessels { vessel-identifier: vessel-identifier }) ERR-VESSEL-NOT-REGISTERED))
    (current-assessment-id (var-get next-available-assessment-id))
    (calculated-risk-score (compute-weighted-risk-score age-risk-factor maintenance-risk-factor route-risk-factor crew-risk-factor weather-risk-factor cargo-risk-factor))
  )
    (begin
      (asserts! (verify-user-authorization tx-sender compliance-inspector-role) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
      (asserts! (validate-risk-factor-percentage age-risk-factor) ERR-RISK-SCORE-OUT-OF-RANGE)
      (asserts! (validate-risk-factor-percentage maintenance-risk-factor) ERR-RISK-SCORE-OUT-OF-RANGE)
      (asserts! (validate-risk-factor-percentage route-risk-factor) ERR-RISK-SCORE-OUT-OF-RANGE)
      (asserts! (validate-risk-factor-percentage crew-risk-factor) ERR-RISK-SCORE-OUT-OF-RANGE)
      (asserts! (validate-risk-factor-percentage weather-risk-factor) ERR-RISK-SCORE-OUT-OF-RANGE)
      (asserts! (validate-risk-factor-percentage cargo-risk-factor) ERR-RISK-SCORE-OUT-OF-RANGE)
      (asserts! (validate-string-length-constraint assessment-notes u200) ERR-STRING-CANNOT-BE-EMPTY)
      
      (map-set vessel-risk-assessments
        { vessel-identifier: vessel-identifier, assessment-sequence-number: current-assessment-id }
        {
          risk-assessor-principal: tx-sender,
          risk-factor-components: {
            vessel-age-risk-factor: age-risk-factor,
            maintenance-history-risk-factor: maintenance-risk-factor,
            navigation-route-risk-factor: route-risk-factor,
            crew-qualification-risk-factor: crew-risk-factor,
            weather-exposure-risk-factor: weather-risk-factor,
            cargo-hazard-risk-factor: cargo-risk-factor
          },
          calculated-total-risk-score: calculated-risk-score,
          assessment-completion-block-height: block-height,
          assessment-validity-expiration-block: (+ block-height u8640),
          assessor-detailed-notes: assessment-notes
        }
      )
      
      (map-set registered-vessels
        { vessel-identifier: vessel-identifier }
        (merge vessel-record { current-risk-assessment-score: calculated-risk-score })
      )
      
      (var-set next-available-assessment-id (+ current-assessment-id u1))
      (ok calculated-risk-score)
    )
  )
)

;; Calculates annual insurance premium based on risk profile and insured value
(define-private (calculate-insurance-premium (risk-score uint) (insured-vessel-value uint))
  (let ((risk-adjusted-multiplier (+ u100 (* risk-score risk-adjustment-multiplier))))
    (/ (* insured-vessel-value risk-adjusted-multiplier) u10000)
  )
)

;; Processes insurance policy purchase and premium calculation
(define-public (purchase-vessel-insurance-policy 
  (vessel-identifier (string-ascii 20))
  (declared-vessel-value uint)
  (coverage-duration-days uint))
  
  (let (
    (vessel-record (unwrap! (map-get? registered-vessels { vessel-identifier: vessel-identifier }) ERR-VESSEL-NOT-REGISTERED))
    (calculated-premium (calculate-insurance-premium (get current-risk-assessment-score vessel-record) declared-vessel-value))
  )
    (begin
      (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
      (asserts! (is-eq tx-sender (get vessel-owner-principal vessel-record)) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (> declared-vessel-value u0) ERR-INSURED-VALUE-INVALID)
      (asserts! (and (>= coverage-duration-days u30) (<= coverage-duration-days u365)) ERR-COVERAGE-DURATION-INVALID)
      (ok (map-set registered-vessels
        { vessel-identifier: vessel-identifier }
        (merge vessel-record {
          annual-insurance-premium-amount: calculated-premium,
          insurance-policy-expiration-block: (+ block-height (* coverage-duration-days u144))
        })
      ))
    )
  )
)

;; Submits insurance claim for covered maritime incident
(define-public (submit-insurance-claim
  (vessel-identifier (string-ascii 20))
  (claimed-loss-amount uint)
  (incident-type-classification (string-ascii 30))
  (incident-occurrence-date uint)
  (incident-description (string-ascii 300)))
  
  (let (
    (vessel-record (unwrap! (map-get? registered-vessels { vessel-identifier: vessel-identifier }) ERR-VESSEL-NOT-REGISTERED))
    (new-claim-id (var-get next-available-claim-id))
  )
    (begin
      (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
      (asserts! (validate-string-length-constraint incident-type-classification u30) ERR-STRING-CANNOT-BE-EMPTY)
      (asserts! (validate-string-length-constraint incident-description u300) ERR-STRING-CANNOT-BE-EMPTY)
      (asserts! (is-eq tx-sender (get vessel-owner-principal vessel-record)) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (> (get insurance-policy-expiration-block vessel-record) block-height) ERR-INSURANCE-POLICY-EXPIRED)
      (asserts! (<= claimed-loss-amount maximum-single-claim-amount) ERR-CLAIM-AMOUNT-EXCEEDS-MAXIMUM)
      (asserts! (<= incident-occurrence-date block-height) ERR-INCIDENT-DATE-IN-FUTURE)
      
      (map-set insurance-claim-records
        { claim-reference-number: new-claim-id }
        {
          associated-vessel-identifier: vessel-identifier,
          claim-filing-principal: tx-sender,
          requested-claim-amount: claimed-loss-amount,
          incident-classification-type: incident-type-classification,
          incident-occurrence-block-height: incident-occurrence-date,
          claim-submission-block-height: block-height,
          incident-detailed-description: incident-description,
          claim-processing-status: "pending",
          final-approved-claim-amount: u0,
          claim-processing-administrator: none,
          claim-finalization-block-height: none
        }
      )
      
      (var-set next-available-claim-id (+ new-claim-id u1))
      (ok new-claim-id)
    )
  )
)

;; Processes insurance claim approval or rejection decision
(define-public (process-submitted-claim 
  (claim-id uint)
  (approve-claim bool)
  (approved-payout-amount uint))
  
  (let ((claim-record (unwrap! (map-get? insurance-claim-records { claim-reference-number: claim-id }) ERR-CLAIM-DOES-NOT-EXIST)))
    (begin
      (asserts! (verify-user-authorization tx-sender administrator-role) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (validate-claim-identifier-range claim-id) ERR-FUNCTION-PARAMETER-INVALID)
      (asserts! (is-eq (get claim-processing-status claim-record) "pending") ERR-CLAIM-ALREADY-PROCESSED)
      
      (ok (map-set insurance-claim-records
        { claim-reference-number: claim-id }
        (merge claim-record {
          claim-processing-status: (if approve-claim "approved" "rejected"),
          final-approved-claim-amount: (if approve-claim approved-payout-amount u0),
          claim-processing-administrator: (some tx-sender),
          claim-finalization-block-height: (some block-height)
        })
      ))
    )
  )
)

;; Conducts regulatory compliance inspection and records findings
(define-public (conduct-compliance-inspection
  (vessel-identifier (string-ascii 20))
  (inspection-type (string-ascii 30))
  (compliance-score uint)
  (identified-deficiencies (list 10 (string-ascii 100)))
  (corrective-actions (list 10 (string-ascii 100))))
  
  (let (
    (vessel-record (unwrap! (map-get? registered-vessels { vessel-identifier: vessel-identifier }) ERR-VESSEL-NOT-REGISTERED))
    (new-inspection-record-id (var-get next-available-inspection-record-id))
  )
    (begin
      (asserts! (verify-user-authorization tx-sender compliance-inspector-role) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
      (asserts! (validate-string-length-constraint inspection-type u30) ERR-STRING-CANNOT-BE-EMPTY)
      (asserts! (validate-compliance-score-range compliance-score) ERR-COMPLIANCE-SCORE-OUT-OF-RANGE)
      (asserts! (validate-complete-string-list identified-deficiencies) ERR-LIST-ITEM-LENGTH-EXCEEDED)
      (asserts! (validate-complete-string-list corrective-actions) ERR-LIST-ITEM-LENGTH-EXCEEDED)
      
      (map-set vessel-compliance-inspections
        { vessel-identifier: vessel-identifier, inspection-sequence-number: new-inspection-record-id }
        {
          authorized-inspector-principal: tx-sender,
          inspection-category-type: inspection-type,
          inspection-conducted-block-height: block-height,
          compliance-evaluation-score: compliance-score,
          identified-vessel-deficiencies: identified-deficiencies,
          required-corrective-action-items: corrective-actions,
          subsequent-inspection-due-block: (+ block-height u4320),
          compliance-certificate-successfully-issued: (>= compliance-score u80)
        }
      )
      
      (map-set registered-vessels
        { vessel-identifier: vessel-identifier }
        (merge vessel-record {
          most-recent-inspection-block: block-height,
          regulatory-compliance-status: (>= compliance-score u80)
        })
      )
      
      (var-set next-available-inspection-record-id (+ new-inspection-record-id u1))
      (ok new-inspection-record-id)
    )
  )
)

;; Retrieves complete vessel registration information from registry
(define-read-only (get-vessel-information (vessel-identifier (string-ascii 20)))
  (begin
    (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
    (ok (map-get? registered-vessels { vessel-identifier: vessel-identifier }))
  )
)

;; Retrieves specific risk assessment record details
(define-read-only (get-risk-assessment-details (vessel-identifier (string-ascii 20)) (assessment-id uint))
  (begin
    (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
    (ok (map-get? vessel-risk-assessments { vessel-identifier: vessel-identifier, assessment-sequence-number: assessment-id }))
  )
)

;; Retrieves insurance claim record by claim identifier
(define-read-only (get-claim-information (claim-id uint))
  (ok (map-get? insurance-claim-records { claim-reference-number: claim-id }))
)

;; Retrieves compliance inspection record details
(define-read-only (get-compliance-inspection-record (vessel-identifier (string-ascii 20)) (record-id uint))
  (begin
    (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
    (ok (map-get? vessel-compliance-inspections { vessel-identifier: vessel-identifier, inspection-sequence-number: record-id }))
  )
)

;; Retrieves user role and permission information
(define-read-only (get-user-role-information (user-principal principal))
  (ok (map-get? platform-user-permissions { user-principal-address: user-principal }))
)

;; Determines vessel risk classification based on current score
(define-read-only (get-vessel-risk-classification (vessel-identifier (string-ascii 20)))
  (begin
    (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
    (ok (match (map-get? registered-vessels { vessel-identifier: vessel-identifier })
      vessel-record 
      (let ((risk-score (get current-risk-assessment-score vessel-record)))
        (if (>= risk-score high-risk-classification-threshold)
          "HIGH-RISK"
          (if (>= risk-score medium-risk-classification-threshold)
            "MEDIUM-RISK"
            "LOW-RISK"
          )
        )
      )
      "UNKNOWN"
    ))
  )
)

;; Verifies vessel meets all compliance and insurance requirements
(define-read-only (verify-complete-compliance-status (vessel-identifier (string-ascii 20)))
  (begin
    (asserts! (validate-vessel-identifier-format vessel-identifier) ERR-FUNCTION-PARAMETER-INVALID)
    (ok (match (map-get? registered-vessels { vessel-identifier: vessel-identifier })
      vessel-record 
      (and 
        (get regulatory-compliance-status vessel-record)
        (> (get insurance-policy-expiration-block vessel-record) block-height)
      )
      false
    ))
  )
)

;; Initialize contract deployer with administrator privileges
(map-set platform-user-permissions
  { user-principal-address: contract-deployer }
  {
    assigned-access-role: administrator-role,
    permission-currently-active: true,
    role-granted-by-administrator: contract-deployer,
    role-assignment-block-height: block-height
  }
)