# Maritime Insurance and Regulatory Compliance Platform

## Overview

A comprehensive blockchain-based system built on Stacks for managing vessel registration, conducting multi-factor risk assessments, automating insurance policy issuance and premium calculations, processing claims, and monitoring regulatory compliance through digital inspections and certifications for maritime operations.

## Features

### Vessel Management
- Comprehensive vessel registration system
- Operational status tracking
- Owner verification and authentication
- Detailed vessel metadata storage (IMO number, flag state, tonnage, construction year)

### Risk Assessment
- Multi-factor risk evaluation system
- Six weighted risk components:
  - Vessel age (15% weight)
  - Maintenance history (25% weight)
  - Navigation route (20% weight)
  - Crew qualification (15% weight)
  - Weather exposure (15% weight)
  - Cargo hazard (10% weight)
- Automated risk score calculation (1-100 scale)
- Risk classification: LOW, MEDIUM, or HIGH

### Insurance Management
- Automated premium calculation based on risk profile
- Policy purchase and expiration tracking
- Coverage duration: 30-365 days
- Claims submission and processing workflow
- Maximum claim amount: 10,000,000,000 units

### Compliance and Inspection
- Regulatory compliance inspection recording
- Deficiency identification and tracking
- Corrective action management
- Compliance certification issuance (score >= 80)
- Inspection validity tracking

## Contract Architecture

### Constants

**Role Identifiers:**
- Administrator Role: 1
- Compliance Inspector Role: 2
- Vessel Operator Role: 3

**Risk Thresholds:**
- Maximum Risk Score: 100
- Minimum Risk Score: 1
- High Risk Threshold: 70
- Medium Risk Threshold: 40

**Insurance Parameters:**
- Base Annual Premium Rate: 1000
- Risk Adjustment Multiplier: 10
- Maximum Single Claim Amount: 10,000,000,000

## Role-Based Access Control

### Administrator (Role 1)
- Assign and revoke user roles
- Process insurance claims
- Toggle emergency system pause
- Permanently disable contract

### Compliance Inspector (Role 2)
- Perform vessel risk assessments
- Conduct compliance inspections
- Issue compliance certificates
- Update vessel operational status

### Vessel Operator (Role 3)
- Register new vessels
- Purchase insurance policies
- Submit insurance claims
- Update owned vessel status

## Core Functionality

### Vessel Registration

```clarity
(register-new-vessel 
  vessel-identifier 
  vessel-name 
  vessel-type 
  imo-registration-number 
  flag-state-code 
  gross-tonnage 
  construction-year)
```

Registers a new vessel in the platform registry. Requires valid vessel information including:
- Unique vessel identifier (max 20 characters)
- Vessel name (max 50 characters)
- Vessel classification type (max 20 characters)
- International Maritime Organization number (max 15 characters)
- Flag state code (3 characters)
- Gross tonnage (must be greater than 0)
- Construction year (must be after 1900)

### Risk Assessment

```clarity
(perform-vessel-risk-assessment
  vessel-identifier
  age-risk-factor
  maintenance-risk-factor
  route-risk-factor
  crew-risk-factor
  weather-risk-factor
  cargo-risk-factor
  assessment-notes)
```

Conducts a comprehensive multi-factor risk assessment. Each factor is scored 0-100. The system calculates a weighted total risk score that updates the vessel's risk profile.

### Insurance Purchase

```clarity
(purchase-vessel-insurance-policy 
  vessel-identifier
  declared-vessel-value
  coverage-duration-days)
```

Processes insurance policy purchase with automated premium calculation. Premium is calculated based on:
- Vessel's current risk assessment score
- Declared vessel value
- Coverage duration (30-365 days)

Formula: `premium = (vessel-value * (100 + risk-score * 10)) / 10000`

### Claims Management

```clarity
(submit-insurance-claim
  vessel-identifier
  claimed-loss-amount
  incident-type-classification
  incident-occurrence-date
  incident-description)
```

Submits an insurance claim for a covered maritime incident. Claims must be submitted while the policy is active.

```clarity
(process-submitted-claim 
  claim-id
  approve-claim
  approved-payout-amount)
```

Processes pending claims (administrator only). Claims can be approved or rejected with specified payout amounts.

### Compliance Inspection

```clarity
(conduct-compliance-inspection
  vessel-identifier
  inspection-type
  compliance-score
  identified-deficiencies
  corrective-actions)
```

Records regulatory compliance inspections. Vessels with scores of 80 or above receive compliance certification.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-UNAUTHORIZED-ACCESS | Caller lacks required permissions |
| 101 | ERR-VESSEL-NOT-REGISTERED | Vessel identifier not found |
| 102 | ERR-VESSEL-ALREADY-REGISTERED | Duplicate vessel registration |
| 103 | ERR-RISK-SCORE-OUT-OF-RANGE | Risk score not in valid range (0-100) |
| 104 | ERR-CLAIM-DOES-NOT-EXIST | Claim reference number invalid |
| 105 | ERR-CLAIM-ALREADY-PROCESSED | Claim already approved/rejected |
| 106 | ERR-INSUFFICIENT-PREMIUM-PAYMENT | Premium payment insufficient |
| 107 | ERR-INSURANCE-POLICY-EXPIRED | Policy expiration block exceeded |
| 108 | ERR-INSPECTION-DATE-INVALID | Inspection date validation failed |
| 109 | ERR-COMPLIANCE-CERTIFICATE-EXPIRED | Certificate validity expired |
| 110 | ERR-VESSEL-CLASSIFICATION-INVALID | Invalid vessel type classification |
| 111 | ERR-USER-ROLE-INVALID | Role identifier out of bounds |
| 112 | ERR-CONTRACT-PERMANENTLY-DISABLED | Contract operations disabled |
| 113 | ERR-SYSTEM-TEMPORARILY-PAUSED | Emergency pause active |
| 114 | ERR-BUILD-YEAR-OUT-OF-RANGE | Construction year invalid |
| 115 | ERR-VESSEL-TONNAGE-INVALID | Tonnage value invalid |
| 116 | ERR-INSURED-VALUE-INVALID | Declared value invalid |
| 117 | ERR-COVERAGE-DURATION-INVALID | Duration outside valid range |
| 118 | ERR-CLAIM-AMOUNT-EXCEEDS-MAXIMUM | Claim exceeds maximum limit |
| 119 | ERR-INCIDENT-DATE-IN-FUTURE | Incident date after current block |
| 120 | ERR-COMPLIANCE-SCORE-OUT-OF-RANGE | Compliance score not 0-100 |
| 121 | ERR-FUNCTION-PARAMETER-INVALID | Invalid function parameter |
| 122 | ERR-STRING-CANNOT-BE-EMPTY | Required string is empty |
| 123 | ERR-LIST-ITEM-LENGTH-EXCEEDED | List element exceeds max length |

## Data Structures

### Vessel Registry
Stores comprehensive vessel information including owner, specifications, insurance status, and compliance records.

### Risk Assessment Records
Maintains historical risk assessments with detailed factor breakdowns and validity periods.

### Insurance Claims
Tracks claim submissions, processing status, and final outcomes with complete incident documentation.

### Compliance Inspections
Records inspection findings, deficiencies, corrective actions, and certification status.

### User Permissions
Manages role assignments and access control for all platform users.

## Usage Guide

### Initial Setup

1. Contract deploys with deployer as administrator
2. Administrator assigns roles to users:
   ```clarity
   (assign-user-access-role user-principal role-number)
   ```

### Typical Workflow

1. Vessel operator registers vessel
2. Compliance inspector performs risk assessment
3. Vessel operator purchases insurance policy
4. Regular compliance inspections conducted
5. Claims submitted and processed as needed

### Read-Only Functions

Query vessel information:
```clarity
(get-vessel-information vessel-identifier)
(get-vessel-risk-classification vessel-identifier)
(verify-complete-compliance-status vessel-identifier)
```

Query claims and assessments:
```clarity
(get-claim-information claim-id)
(get-risk-assessment-details vessel-identifier assessment-id)
(get-compliance-inspection-record vessel-identifier record-id)
```

Check user permissions:
```clarity
(get-user-role-information user-principal)
```

## Security Considerations

### Access Control
- All sensitive operations require role-based authorization
- Contract owner has ultimate administrative control
- Emergency pause mechanism for critical situations

### Data Validation
- Comprehensive input validation on all public functions
- String length constraints enforced
- Numeric ranges validated
- Principal addresses verified

### Immutability Protections
- Vessel identifiers are unique and immutable
- Claims cannot be reprocessed once finalized
- Historical records are permanent

### Emergency Controls
- Emergency pause functionality for temporary suspension
- Permanent contract disable option (irreversible)
- Only accessible by contract owner