# ⚖️ Case Filing Timestamp Contract

A robust blockchain-based system for timestamping legal case filings with immutable proof and comprehensive case management features.

## 🚀 Features

- **📁 Case Filing**: Secure timestamped case creation with unique identifiers
- **👨‍⚖️ Judge Assignment**: Assign authorized judges to cases
- **📄 Document Management**: Upload, verify, and manage case documents
- **🔐 Access Control**: Role-based permissions for clerks, judges, and case owners
- **📊 Case Tracking**: Monitor case status, priority, and progress
- **🔍 Integrity Verification**: Cryptographic proof of case filing timestamps
- **📈 Statistics**: Comprehensive case analytics and reporting

## 🏗️ Contract Structure

### Core Data Maps
- `cases`: Primary case storage with metadata
- `case-documents`: Document attachments with verification status
- `case-history`: Audit trail of all case actions
- `authorized-clerks`: Clerk authorization registry
- `authorized-judges`: Judge authorization registry
- `case-access`: User access permissions per case

## 🔧 Usage

### Filing a New Case
```clarity
(contract-call? .case-filing-timestamp-contract file-case
  "CASE-2024-001"     ;; case-number
  "civil"             ;; case-type
  "high"              ;; priority (high/medium/low)
  (some 'SP2...456)   ;; defendant (optional)
  "District Court A"  ;; court
  "Contract dispute"  ;; description
)
```

### Uploading Documents
```clarity
(contract-call? .case-filing-timestamp-contract upload-document
  u1                          ;; case-id
  0x1234...                   ;; doc-hash
  "evidence-photo.jpg"        ;; doc-name
  "evidence"                  ;; doc-type
  u1024                       ;; file-size
)
```

### Updating Case Status
```clarity
(contract-call? .case-filing-timestamp-contract update-case-status
  u1        ;; case-id
  "active"  ;; new-status (filed/pending/active/closed/dismissed)
)
```

### Assigning a Judge
```clarity
(contract-call? .case-filing-timestamp-contract assign-judge
  u1              ;; case-id
  'SP3...789      ;; judge-principal
)
```

## 🔍 Query Functions

### Get Case Information
```clarity
(contract-call? .case-filing-timestamp-contract get-case u1)
(contract-call? .case-filing-timestamp-contract get-case-by-number "CASE-2024-001")
(contract-call? .case-filing-timestamp-contract get-case-summary u1)
```

### Verify Timestamp Proof
```clarity
(contract-call? .case-filing-timestamp-contract get-timestamp-proof u1)
(contract-call? .case-filing-timestamp-contract verify-case-integrity u1)
```

### Get Statistics
```clarity
(contract-call? .case-filing-timestamp-contract get-case-statistics)
(contract-call? .case-filing-timestamp-contract get-case-progress u1)
```

## 👥 Access Control

### Admin Functions
- Transfer admin rights
- Add/remove authorized clerks and judges
- Full case access

### Clerk Functions
- File new cases
- Update case status and priority
- Verify documents
- Grant case access

### Judge Functions
- Update case status
- Verify documents
- Close cases

### Case Owner Functions
- Upload documents
- Add notes
- Grant limited access

## 🔒 Security Features

- **Role-based Authorization**: Strict permission checks
- **Case Ownership**: Plaintiff maintains case control
- **Document Integrity**: Hash-based verification
- **Access Logging**: Complete audit trail
- **Timestamp Immutability**: Blockchain-based proof

## 📊 Error Codes

- `u100`: Unauthorized access
- `u101`: Case not found
- `u102`: Case already exists
- `u103`: Invalid status
- `u104`: Access denied
- `u105`: Invalid priority
- `u106`: Invalid document index

## 🎯 Priority Levels

- `high`: Urgent cases requiring immediate attention
- `medium`: Standard processing priority
- `low`: Non-urgent cases

## 📋 Case Status Types

- `filed`: Newly filed case
- `pending`: Under review
- `active`: Currently being processed
- `closed`: Case concluded
- `dismissed`: Case dismissed

## 🧪 Testing

Run the test suite:
```bash
npm install
npm test
```

Check contract validity:
```bash
clarinet check
```

## 🚀 Deployment

Deploy to testnet:
```bash
clarinet integrate
```

Deploy to mainnet:
```bash
clarinet deploy --network mainnet
```

## 📖 API Reference

### Public Functions
- `file-case`: Create a new case filing
- `update-case-status`: Change case status
- `assign-judge`: Assign judge to case
- `upload-document`: Add document to case
- `verify-document`: Mark document as verified
- `grant-case-access`: Grant user access
- `revoke-case-access`: Remove user access
- `close-case`: Close case with reason
- `add-case-note`: Add note to case
- `update-case-priority`: Change case priority
- `update-case-description`: Update case description
- `set-case-metadata`: Add tags and complexity score
- `remove-document`: Remove case document

### Read-Only Functions
- `get-case`: Retrieve case by ID
- `get-case-by-number`: Retrieve case by number
- `get-timestamp-proof`: Get cryptographic proof
- `verify-case-integrity`: Verify case data integrity
- `get-case-statistics`: System-wide statistics
- `get-case-progress`: Individual case progress
- `check-case-status`: Check if case has specific status
- `is-authorized-clerk`: Check clerk authorization
- `is-authorized-judge`: Check judge authorization

## 🏛️ Architecture

The contract implements a three-tier authorization system:
1. **Admin**: Full system control
2. **Officers** (Clerks/Judges): Case management permissions
3. **Users**: Case-specific access rights

All case actions are logged in an immutable history for complete transparency and auditability.

## 📝 License

This contract is provided as-is for educational and demonstration purposes.
