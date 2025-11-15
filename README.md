# Pharmacy Immunization Screening Questionnaire

## Overview

A blockchain-based vaccine safety platform that assesses contraindications, documents screening procedures, and ensures appropriate immunization administration. This system provides a transparent and immutable record of immunization screening processes, helping healthcare providers prevent adverse events through comprehensive patient assessment.

## Description

The Pharmacy Immunization Screening Questionnaire platform leverages blockchain technology to create a secure, auditable system for vaccine safety screening. By maintaining detailed records of patient contraindications, allergies, and screening results on-chain, the system ensures that all vaccination decisions are based on complete and accurate patient information.

This platform helps pharmacists and healthcare providers:
- Screen for contraindications before vaccine administration
- Assess patient medical history and current conditions
- Document all screening procedures and results
- Ensure appropriate vaccination based on patient profile
- Prevent adverse events through systematic evaluation
- Maintain compliance with immunization safety protocols

## Features

### Core Functionality

- **Patient Screening Management**: Comprehensive questionnaire system for pre-vaccination assessment
- **Contraindication Tracking**: Document and track absolute and relative contraindications
- **Medical History Assessment**: Record relevant patient medical history and conditions
- **Allergy Documentation**: Track allergies to vaccine components and previous reactions
- **Screening Results**: Store immutable records of screening outcomes and decisions
- **Vaccination Eligibility**: Determine patient eligibility based on screening criteria
- **Adverse Event Prevention**: Systematic approach to identifying risk factors
- **Audit Trail**: Complete history of all screening activities and decisions

### Smart Contract Features

- Patient registration and profile management
- Screening questionnaire submission and validation
- Contraindication assessment and documentation
- Risk factor evaluation and scoring
- Vaccination approval or deferral recommendations
- Healthcare provider authorization controls
- Immutable screening record storage
- Query capabilities for patient screening history

## Technical Architecture

### Smart Contract: `immunization-screener`

The core contract implements:

- **Patient Data Structures**: Storing patient demographics and medical history
- **Screening Records**: Comprehensive questionnaire responses and assessments
- **Contraindication Checks**: Logic for evaluating contraindications and precautions
- **Risk Assessment**: Scoring system for identifying high-risk patients
- **Authorization Controls**: Role-based access for healthcare providers
- **Data Validation**: Ensuring complete and accurate screening information
- **Query Functions**: Retrieving screening history and patient eligibility status

### Data Management

- On-chain storage of critical screening data
- Structured data formats for questionnaire responses
- Indexed patient records for efficient retrieval
- Immutable audit trail of all screening activities
- Privacy-preserving data structures

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm (for testing)
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/[username]/Pharmacy-immunization-screening-questionnaire.git
cd Pharmacy-immunization-screening-questionnaire
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage

### For Healthcare Providers

1. Register as an authorized healthcare provider
2. Register patients in the system
3. Administer screening questionnaire
4. Document patient responses and medical history
5. Review contraindication assessments
6. Make vaccination decisions based on screening results
7. Document vaccination administration or deferral

### For System Administrators

1. Manage healthcare provider authorizations
2. Monitor system usage and compliance
3. Generate reports on screening activities
4. Audit screening decisions and outcomes

## Contract Development

The smart contract is written in Clarity and includes:

- Public functions for screening operations
- Read-only functions for querying data
- Private helper functions for internal logic
- Comprehensive error handling
- Input validation and sanitization

### Key Functions

- `register-patient`: Register new patient
- `submit-screening`: Submit completed screening questionnaire
- `assess-contraindications`: Evaluate contraindications
- `approve-vaccination`: Approve patient for vaccination
- `defer-vaccination`: Defer vaccination with reason
- `get-screening-history`: Retrieve patient screening records
- `get-eligibility-status`: Check current vaccination eligibility

## Security Considerations

- Access control for healthcare providers only
- Patient data privacy protections
- Immutable screening records
- Audit trail for all modifications
- Input validation to prevent malicious data
- Authorization checks on all sensitive operations

## Compliance

This system supports compliance with:
- CDC immunization guidelines
- State pharmacy board regulations
- HIPAA privacy requirements
- Professional immunization standards
- Adverse event reporting requirements

## Testing

Comprehensive test suite includes:
- Unit tests for individual contract functions
- Integration tests for complete workflows
- Edge case testing for validation logic
- Security testing for access controls
- Performance testing for scalability

Run tests with:
```bash
npm test
```

## Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Acknowledgments

Built with Clarinet and the Stacks blockchain platform to improve vaccine safety and patient care through transparent, auditable immunization screening processes.
