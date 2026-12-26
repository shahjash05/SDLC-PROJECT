-- =============================================================================
-- SEED SCRIPT: Library Management System (Demo Project)
-- Project Key: LIB
-- Team: Jash Shah (Admin/Leader), Pramey Shah (Dev), Mahek Savla (Dev)
-- Organization: Cloud Architecture Guild (1d2b7d36-abdc-4e2d-9cfb-c590606bb420)
-- =============================================================================

BEGIN;

-- 1. Ensure Roles for Jash Shah (Team Leader & Admin)
INSERT INTO user_roles (user_id, role_id)
SELECT '3d82b57b-5529-4c59-a129-2eb9d08ece15', r.id
FROM roles r WHERE r.name IN ('ROLE_TEAM_LEADER', 'ROLE_ADMIN')
ON CONFLICT DO NOTHING;

-- 1.1 Remove any test/audit organizations to keep only Cloud Architecture Guild
DELETE FROM organizations WHERE slug != 'cloud-arch-guild';

-- 2. Ensure Mahek Savla is in Cloud Architecture Guild Organization
INSERT INTO organization_members (id, organization_id, user_id, role, created_at)
VALUES (
  '00000000-0000-0000-0000-000000000003',
  '1d2b7d36-abdc-4e2d-9cfb-c590606bb420',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  'MEMBER',
  NOW()
)
ON CONFLICT (organization_id, user_id) DO UPDATE SET role = 'MEMBER';

-- 3. Create or Update Team: Library Engineering Team
INSERT INTO teams (id, organization_id, name, description, leader_id, created_at, updated_at)
VALUES (
  '00000000-0000-0000-0000-0000000007e1',
  '1d2b7d36-abdc-4e2d-9cfb-c590606bb420',
  'Library Engineering Team',
  'Core development team for the Library Management System academic project',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '60 days',
  NOW()
)
ON CONFLICT (organization_id, name) DO UPDATE 
SET description = EXCLUDED.description, leader_id = EXCLUDED.leader_id;

-- Team Members
INSERT INTO team_members (id, team_id, user_id, role, created_at)
VALUES 
  ('00000000-0000-0000-0000-000000000711', '00000000-0000-0000-0000-0000000007e1', '3d82b57b-5529-4c59-a129-2eb9d08ece15', 'LEADER', NOW()),
  ('00000000-0000-0000-0000-000000000712', '00000000-0000-0000-0000-0000000007e1', '11d9c8da-029a-4372-a1ae-87fa683983e7', 'MEMBER', NOW()),
  ('00000000-0000-0000-0000-000000000713', '00000000-0000-0000-0000-0000000007e1', 'c1d346ea-b708-4730-a8b8-cf16a1d558b7', 'MEMBER', NOW())
ON CONFLICT (team_id, user_id) DO UPDATE SET role = EXCLUDED.role;

-- 4. Clean up any previous demo data for LIB project and remove any non-MINFRA projects
DELETE FROM projects WHERE project_key = 'LIB' AND organization_id = '1d2b7d36-abdc-4e2d-9cfb-c590606bb420';
DELETE FROM projects WHERE project_key NOT IN ('MINFRA', 'LIB');

-- 5. Create Project: Library Management System
INSERT INTO projects (id, organization_id, team_id, name, project_key, description, status, created_by, created_at, updated_at)
VALUES (
  '00000000-0000-0000-0000-00000000011b',
  '1d2b7d36-abdc-4e2d-9cfb-c590606bb420',
  '00000000-0000-0000-0000-0000000007e1',
  'Library Management System',
  'LIB',
  'A web-based system for managing library books, members, book issuing, returns, and availability.',
  'ACTIVE',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '55 days',
  NOW()
);

-- 6. Create Sprints (6 Distinct Sprints)
INSERT INTO sprints (id, project_id, name, goal, start_date, end_date, status, created_by, created_at, updated_at)
VALUES 
(
  '11111111-0001-0000-0000-000000000001',
  '00000000-0000-0000-0000-00000000011b',
  'Sprint 1 â€” Project Setup & Requirements',
  'Define project scope, finalize requirements REQ-001 through REQ-006, create user stories, and prepare product backlog.',
  CURRENT_DATE - INTERVAL '50 days',
  CURRENT_DATE - INTERVAL '37 days',
  'COMPLETED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '52 days',
  NOW() - INTERVAL '37 days'
),
(
  '11111111-0001-0000-0000-000000000002',
  '00000000-0000-0000-0000-00000000011b',
  'Sprint 2 â€” System Design & Database',
  'Architect system components, design database schema and ER diagram, specify REST API endpoints, and document key ADRs.',
  CURRENT_DATE - INTERVAL '36 days',
  CURRENT_DATE - INTERVAL '23 days',
  'COMPLETED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '37 days',
  NOW() - INTERVAL '23 days'
),
(
  '11111111-0001-0000-0000-000000000003',
  '00000000-0000-0000-0000-00000000011b',
  'Sprint 3 â€” Book & Member Management',
  'Implement book catalogue CRUD, search by ISBN/title, member registration, member profile lookup, and input validation.',
  CURRENT_DATE - INTERVAL '22 days',
  CURRENT_DATE - INTERVAL '9 days',
  'COMPLETED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '23 days',
  NOW() - INTERVAL '9 days'
),
(
  '11111111-0001-0000-0000-000000000004',
  '00000000-0000-0000-0000-00000000011b',
  'Sprint 4 â€” Book Issuing & Returns',
  'Implement book checkout flow, return processing, active loan tracking, due date calculation, and quota enforcement.',
  CURRENT_DATE - INTERVAL '8 days',
  CURRENT_DATE + INTERVAL '5 days',
  'ACTIVE',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '9 days',
  NOW()
),
(
  '11111111-0001-0000-0000-000000000005',
  '00000000-0000-0000-0000-00000000011b',
  'Sprint 5 â€” Testing & Defect Resolution',
  'Execute comprehensive test suites across all modules, log and remediate defects, and verify fixes through regression runs.',
  CURRENT_DATE + INTERVAL '6 days',
  CURRENT_DATE + INTERVAL '19 days',
  'PLANNED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '2 days',
  NOW()
),
(
  '11111111-0001-0000-0000-000000000006',
  '00000000-0000-0000-0000-00000000011b',
  'Sprint 6 â€” Integration & Release',
  'Complete end-to-end integration verification, review requirements traceability, audit quality gates, and prepare v1.0.0 release.',
  CURRENT_DATE + INTERVAL '20 days',
  CURRENT_DATE + INTERVAL '33 days',
  'PLANNED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '1 day',
  NOW()
);

-- 7. Create Project Documents & Design Artifacts (9 Artifacts)
-- Doc 1: Software Requirements Specification (SRS) / PRD
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000001',
  '00000000-0000-0000-0000-00000000011b',
  'Software Requirements Specification (SRS) - Library Management System',
  'PRODUCT_REQUIREMENTS',
  '{
    "problemStatement": "Educational institutions face significant administrative overhead, tracking errors, and book loss due to manual ledger-based library management. The Library Management System provides a unified, web-based digital platform to streamline book catalogue tracking, member registration, automated issuing and returns, real-time availability calculations, and administrative oversight.",
    "targetAudience": "University librarians, library staff administrators, faculty members, and enrolled students.",
    "goals": [
      "Digitize 100% of the physical book catalogue with ISBN and category tagging.",
      "Reduce member checkout and check-in processing duration to under 15 seconds.",
      "Eliminate manual inventory discrepancies through transactional availability counters.",
      "Provide administrators with live statistical dashboards tracking loans, overdue returns, and collection metrics."
    ],
    "functionalRequirements": [
      {
        "id": "REQ-001",
        "title": "Book Management",
        "description": "Add, view, search, update, and soft-delete books with title, author, ISBN-10/13, category, total copies, and available copies.",
        "priority": "HIGH"
      },
      {
        "id": "REQ-002",
        "title": "Member Management",
        "description": "Register library members with contact information, track membership status, and search members by ID or email.",
        "priority": "HIGH"
      },
      {
        "id": "REQ-003",
        "title": "Book Issuing",
        "description": "Issue available book copies to registered members, record issue and due dates, and enforce borrowing quotas (max 5 books).",
        "priority": "CRITICAL"
      },
      {
        "id": "REQ-004",
        "title": "Book Returns",
        "description": "Process book returns, update available book inventory, calculate overdue fines, and prevent duplicate returns.",
        "priority": "CRITICAL"
      },
      {
        "id": "REQ-005",
        "title": "Dashboard and Availability",
        "description": "Display real-time KPI scorecards for total books, available books, issued books, active members, and overdue loans.",
        "priority": "MEDIUM"
      },
      {
        "id": "REQ-006",
        "title": "Data Validation",
        "description": "Validate mandatory fields, ISBN checksums, prevent negative inventory quantities, and return standard RFC 7807 error envelopes.",
        "priority": "HIGH"
      }
    ],
    "nonFunctionalRequirements": [
      "p95 API response latency under 200ms under standard concurrency.",
      "Zero data loss via PostgreSQL ACID transactional persistence.",
      "Role-based access control protecting administrative endpoints via JWT Bearer authentication."
    ]
  }',
  NULL,
  1,
  'APPROVED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '48 days',
  NOW() - INTERVAL '35 days'
);

-- Doc 2: System Architecture Overview Diagram (PlantUML)
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000002',
  '00000000-0000-0000-0000-00000000011b',
  'System Architecture Diagram - Library Platform',
  'ARCHITECTURE_DIAGRAM',
  '@startuml
skinparam backgroundColor #FFFFFF
skinparam componentStyle uml2
skinparam packageStyle rectangle

package "Client Layer (Frontend)" {
  [React 19 SPA] as ReactApp
  [Vite / TypeScript] as BuildTool
  [Tailwind CSS UI] as DesignSystem
}

package "Application Layer (Backend)" {
  [Spring Boot 3.4 API Gateway] as Gateway
  [Security & JWT Filter] as AuthFilter
  [Book Service] as BookSvc
  [Member Service] as MemberSvc
  [Loan & Return Service] as LoanSvc
  [Dashboard Metrics Service] as DashSvc
}

package "Persistence Layer (Database)" {
  database "PostgreSQL 16" {
    [books] as BooksTable
    [members] as MembersTable
    [book_loans] as LoansTable
    [fines] as FinesTable
  }
}

ReactApp --> Gateway : HTTPS / REST (JSON)
Gateway --> AuthFilter : Authenticate Bearer JWT
AuthFilter --> BookSvc : Authorized Request
AuthFilter --> MemberSvc
AuthFilter --> LoanSvc
AuthFilter --> DashSvc

BookSvc --> BooksTable : JPA / Hibernate
MemberSvc --> MembersTable
LoanSvc --> LoansTable : ACID Transaction
LoanSvc --> BooksTable : Update Available Count
LoanSvc --> FinesTable : Assess Overdue
DashSvc --> BooksTable : Aggregate Counters
DashSvc --> MembersTable
DashSvc --> LoansTable
@enduml',
  'PLANTUML',
  1,
  'APPROVED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '34 days',
  NOW() - INTERVAL '25 days'
);

-- Doc 3: Functional and Non-Functional Technical Specifications
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000003',
  '00000000-0000-0000-0000-00000000011b',
  'Functional and Non-Functional Technical Specifications',
  'TECHNICAL_SPEC',
  '# Technical Specifications â€” Library Management System

## 1. Scope & Technology Standards
* **Backend Runtime:** Java 21 LTS with Spring Boot 3.4.x, Spring Data JPA, and Spring Security.
* **Frontend Runtime:** React 19, TypeScript 5.x, Vite, and Tailwind CSS.
* **Database Management:** PostgreSQL 16 with Flyway automated schema migrations.
* **Protocol & Enveloping:** RESTful HTTP over TLS, exchanging application/json payloads wrapped in standardized ApiResponse envelopes.

## 2. Functional Rules Engine
* **Borrowing Limit:** A member can hold a maximum of 5 active (unreturned) book loans simultaneously.
* **Default Loan Period:** 14 calendar days from the moment of book issuance.
* **Pessimistic Locking:** Book copy availability decrement uses database row-level locking (`SELECT FOR UPDATE`) to prevent double-checkout race conditions when availability equals 1.
* **Soft Deletion:** Books referenced by historical loans are marked `is_deleted = true` rather than hard deleted from the database.

## 3. Non-Functional Performance & Security SLA
* **Response Latency:** 95% of read queries (search, catalogue listing) resolve in < 150ms.
* **Data Integrity:** Strict foreign key referential integrity with cascading updates and restricted parent deletes on active loans.
* **Authentication:** Stateless RFC 7519 JWT Bearer tokens signed with HMAC-SHA256 (minimum 256-bit secret key).
* **Audit Trail:** Automatic timestamping (`created_at`, `updated_at`) and user attribution across all loan operations.',
  NULL,
  1,
  'APPROVED',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '32 days',
  NOW() - INTERVAL '20 days'
);

-- Doc 4: Database Entity Relationship Diagram (ERD PlantUML)
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000004',
  '00000000-0000-0000-0000-00000000011b',
  'Database Entity Relationship Diagram (ERD)',
  'ARCHITECTURE_DIAGRAM',
  '@startuml
skinparam linetype ortho
skinparam monochrome false
skinparam packageStyle rectangle

entity "books" as books {
  * id : UUID <<PK>>
  --
  * isbn : VARCHAR(20) <<UQ>>
  * title : VARCHAR(250)
  * author : VARCHAR(150)
  * category : VARCHAR(100)
  * total_copies : INT
  * available_copies : INT
  * created_at : TIMESTAMPTZ
  * updated_at : TIMESTAMPTZ
}

entity "members" as members {
  * id : UUID <<PK>>
  --
  * membership_number : VARCHAR(50) <<UQ>>
  * full_name : VARCHAR(150)
  * email : VARCHAR(150) <<UQ>>
  * phone : VARCHAR(30)
  * status : VARCHAR(30)
  * registered_at : TIMESTAMPTZ
}

entity "book_loans" as loans {
  * id : UUID <<PK>>
  --
  * book_id : UUID <<FK>>
  * member_id : UUID <<FK>>
  * issue_date : DATE
  * due_date : DATE
  * return_date : DATE
  * status : VARCHAR(30)
  * created_by : UUID <<FK>>
}

entity "fines" as fines {
  * id : UUID <<PK>>
  --
  * loan_id : UUID <<FK>>
  * amount : NUMERIC(8,2)
  * status : VARCHAR(20)
  * assessed_at : TIMESTAMPTZ
  * paid_at : TIMESTAMPTZ
}

books ||--o{ loans : "issued via"
members ||--o{ loans : "borrows"
loans ||--o| fines : "incurs"
@enduml',
  'PLANTUML',
  1,
  'APPROVED',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '30 days',
  NOW() - INTERVAL '18 days'
);

-- Doc 5: API Design Document
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000005',
  '00000000-0000-0000-0000-00000000011b',
  'REST API Specification - Library Management System',
  'API_DESIGN',
  '# REST API Specification â€” Library Management System

Base URI: `/api/v1`

### 1. Book Management
* `POST /api/v1/books` â€” Register a new book title in catalogue.
  * Request Body: `{ "title": "Design Patterns", "author": "Gang of Four", "isbn": "9780201633610", "category": "Computer Science", "totalCopies": 5 }`
  * Response: HTTP 201 Created
* `GET /api/v1/books` â€” Search & list catalogue with pagination and query filters (`query`, `category`, `availableOnly`).
  * Response: HTTP 200 OK
* `GET /api/v1/books/{id}` â€” Retrieve book details and active loan history.
* `PUT /api/v1/books/{id}` â€” Update book metadata or replenish copy inventory.
* `DELETE /api/v1/books/{id}` â€” Soft delete book title (prevented if active loans exist).

### 2. Member Management
* `POST /api/v1/members` â€” Register new library member.
  * Request Body: `{ "fullName": "Alice Johnson", "email": "alice@university.edu", "phone": "+1-555-0199" }`
  * Response: HTTP 201 Created with generated `membershipNumber: "LIB-M-00101"`.
* `GET /api/v1/members` â€” List members with search filter.
* `GET /api/v1/members/{id}/loans` â€” Inspect member loan records and outstanding balances.

### 3. Book Issuing & Returns
* `POST /api/v1/loans/issue` â€” Issue an available copy to member.
  * Request Body: `{ "bookId": "uuid", "memberId": "uuid", "loanDays": 14 }`
  * Response: HTTP 201 Created (Decrements `available_copies` by 1).
* `POST /api/v1/loans/return` â€” Process book return.
  * Request Body: `{ "loanId": "uuid", "condition": "GOOD" }`
  * Response: HTTP 200 OK (Increments `available_copies` by 1).

### 4. Dashboard & Metrics
* `GET /api/v1/dashboard/stats` â€” Real-time aggregate statistics: `{ "totalBooks": 1250, "availableBooks": 840, "issuedBooks": 410, "activeMembers": 620, "overdueLoans": 14 }`.',
  NULL,
  1,
  'APPROVED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '28 days',
  NOW() - INTERVAL '15 days'
);

-- Doc 6: Core Domain Engine & Loan Workflow Specification
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000006',
  '00000000-0000-0000-0000-00000000011b',
  'Core Domain Engine & Loan Workflow Specification',
  'TECHNICAL_SPEC',
  '# Core Domain Engine & Loan Workflow Specification

## Loan Lifecycle State Machine
```
[AVAILABLE] â”€â”€(Issue Book)â”€â”€> [ACTIVE_LOAN] â”€â”€(Return Book)â”€â”€> [RETURNED]
                                    â”‚
                              (Due Date Passes)
                                    â–¼
                              [OVERDUE] â”€â”€(Return Book)â”€â”€> [FINE_ASSESSED] â”€â”€(Pay Fine)â”€â”€> [SETTLED]
```

## Validation Invariants
1. **Zero Availability Invariant:** If `books.available_copies <= 0`, any invocation to `/loans/issue` must immediately abort with `HTTP 409 Conflict: No available copies remain for checkout`.
2. **Quota Exceeded Invariant:** If `count(active_loans WHERE member_id = ?) >= 5`, abort with `HTTP 400 Bad Request: Member loan quota (5 books) reached`.
3. **Idempotent Return Invariant:** A loan in `RETURNED` state cannot be returned again. Double-return attempts must be rejected with `HTTP 400 Bad Request: Loan is already marked returned`.',
  NULL,
  1,
  'APPROVED',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '25 days',
  NOW() - INTERVAL '12 days'
);

-- Doc 7: Architecture Decision Record (ADR-001)
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000007',
  '00000000-0000-0000-0000-00000000011b',
  'ADR-001: Adoption of PostgreSQL with Row-Level Locking for Book Availability',
  'DECISION_RECORD',
  '# ADR-001: Adoption of PostgreSQL with Row-Level Locking for Book Availability

* **Status:** ACCEPTED
* **Date:** 2026-09-20
* **Deciders:** Jash Shah (Lead Architect), Pramey Shah (Backend Engineer), Mahek Savla (Software Engineer)

## Context
When high-demand books (such as academic course textbooks) have only 1 copy remaining, concurrent checkout requests from multiple members could lead to double-issuing race conditions if inventory checks and updates are non-atomic.

## Options Considered
1. **Optimistic Locking via JPA `@Version` column:** Aborts conflicting transaction on commit. Requires client-side retry logic and can cause high failure rates during registration rushes.
2. **Pessimistic Row-Level Locking (`SELECT FOR UPDATE`):** Acquires exclusive lock on the specific book row inside the transactional scope until loan checkout completes.
3. **Redis Distributed In-Memory Counter:** Adds operational complexity and requires dual-phase commit coordination with the primary relational database.

## Decision Outcome
Chosen Option: **Option 2 (Pessimistic Row-Level Locking)**. PostgreSQL native `SELECT FOR UPDATE` guarantees zero double-allocation at the database level with negligible overhead for single-row lookups.

## Consequences
* **Positive:** Guaranteed inventory consistency; eliminated race conditions on last remaining book copies.
* **Negative:** Slight latency increase under extreme simultaneous contention on the exact same book row.',
  NULL,
  1,
  'APPROVED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '24 days',
  NOW() - INTERVAL '10 days'
);

-- Doc 8: Testing Strategy
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000008',
  '00000000-0000-0000-0000-00000000011b',
  'Comprehensive Software Testing Strategy & QA Plan',
  'GENERAL',
  '# Comprehensive Software Testing Strategy & QA Plan â€” Library Management System

## 1. Test Pyramid & Automation Strategy
* **Unit Testing (JUnit 5 + Mockito):** Covers isolated business rules: ISBN validation, fine algorithms, loan duration calculators. Target code coverage: > 85%.
* **Integration Testing (Spring MockMvc + H2 / PostgreSQL):** Validates controller REST contracts, security filter chains, JPA queries, and database constraint enforcement.
* **Component & UI Testing (Vitest + React Testing Library):** Validates form field validation, modal flows, and optimistic status updates.
* **End-to-End Workflow Testing:** Complete user journey from member creation through book checkout, availability verification, and return reconciliation.

## 2. Quality Gates for Release
* Gate 1: 100% of critical requirement user stories mapped to verified test cases.
* Gate 2: Zero open Critical or High severity defects.
* Gate 3: Test execution pass rate >= 90% across the regression suite.
* Gate 4: Clean build with zero TypeScript compilation errors.',
  NULL,
  1,
  'APPROVED',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '20 days',
  NOW() - INTERVAL '8 days'
);

-- Doc 9: Deployment and Release Plan
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000009',
  '00000000-0000-0000-0000-00000000011b',
  'Production Deployment and Release Readiness Plan',
  'GENERAL',
  '# Production Deployment and Release Readiness Plan

## 1. Release Milestone: LIB v1.0.0
* **Target Release Environment:** Containerized Docker Compose stack (Spring Boot + React + PostgreSQL 16).
* **Release Manager:** Jash Shah
* **Lead QA Engineer:** Pramey Shah
* **Deployment Engineer:** Mahek Savla

## 2. Pre-Deployment Verification Checklist
1. All Flyway database migrations (V1 through V9) validated and idempotent.
2. Production JWT secret configured via environment variable with >= 256 bits of entropy.
3. Health check probes `/actuator/health` reporting `UP` across database and disk space components.
4. Requirements Traceability matrix audited with 100% critical feature test coverage.

## 3. Rollback Strategy
In the event of critical defect discovery post-deployment:
* Docker container rollback to previous immutable image tag.
* Database backup snapshot restored if Flyway schema version incompatibility is detected.',
  NULL,
  1,
  'APPROVED',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '15 days',
  NOW() - INTERVAL '5 days'
);

-- Create corresponding version 1 records in document_versions
INSERT INTO document_versions (document_id, version_number, title, content, diagram_syntax, change_summary, created_by, created_at)
SELECT id, 1, title, content, diagram_syntax, 'Initial baseline document creation', created_by, created_at
FROM documents WHERE project_id = '00000000-0000-0000-0000-00000000011b';

-- 8. Create User Stories (20 Stories distributed across 6 requirements and 3 team members)
-- REQ-001: Book Management (Stories 1 to 4)
INSERT INTO user_stories (id, project_id, sprint_id, story_number, title, description, acceptance_criteria, status, priority, story_points, assignee_id, created_by, created_at, updated_at)
VALUES 
(
  '33333333-0001-0000-0000-000000000001',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000003', -- Sprint 3
  1,
  'Add new book to catalogue with ISBN and category',
  'As a librarian, I want to add new books to the catalogue so that they become available for members to borrow.',
  'Given valid title, author, 13-digit ISBN, category, and quantity >= 1, when submitted, then book is saved with available copies matching total quantity.',
  'DONE',
  'HIGH',
  5,
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '21 days',
  NOW() - INTERVAL '10 days'
),
(
  '33333333-0001-0000-0000-000000000002',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000003', -- Sprint 3
  2,
  'Search books by title, author, or category filters',
  'As a librarian or member, I want to search the catalogue by keyword so that I can quickly locate specific books.',
  'Given search query string, system returns matching books with title, author, ISBN, category, and available copies indicator.',
  'DONE',
  'MEDIUM',
  3,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Mahek Savla
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '20 days',
  NOW() - INTERVAL '10 days'
),
(
  '33333333-0001-0000-0000-000000000003',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000003', -- Sprint 3
  3,
  'Update existing book information and copy inventory',
  'As a librarian, I want to update book details or add new purchased copies so that inventory remains current.',
  'Given existing book ID, when author, category, or total copy count is modified, changes persist and available copies adjust accordingly.',
  'DONE',
  'MEDIUM',
  3,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '19 days',
  NOW() - INTERVAL '9 days'
),
(
  '33333333-0001-0000-0000-000000000004',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000003', -- Sprint 3
  4,
  'Soft-delete obsolete book records with safety check',
  'As an administrator, I want to remove damaged or discontinued books while preserving historical borrowing logs.',
  'Given book with zero active loans, deletion succeeds; if active loans exist, system rejects deletion with explanatory error.',
  'DONE',
  'LOW',
  2,
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '18 days',
  NOW() - INTERVAL '9 days'
),

-- REQ-002: Member Management (Stories 5 to 7)
(
  '33333333-0001-0000-0000-000000000005',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000003', -- Sprint 3
  5,
  'Register library members with unique membership number',
  'As a librarian, I want to register members so that they are authorized to borrow library resources.',
  'Given valid name, unique email, and phone number, member record is created with auto-generated membership number (e.g. LIB-M-001).',
  'DONE',
  'HIGH',
  5,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Mahek Savla
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '18 days',
  NOW() - INTERVAL '9 days'
),
(
  '33333333-0001-0000-0000-000000000006',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000003', -- Sprint 3
  6,
  'Search members by membership number, name, or email',
  'As a librarian, I want to search registered members quickly during book checkout transactions.',
  'Given keyword query, system returns matching member profiles with active loan counts.',
  'DONE',
  'MEDIUM',
  3,
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '17 days',
  NOW() - INTERVAL '9 days'
),
(
  '33333333-0001-0000-0000-000000000007',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000003', -- Sprint 3
  7,
  'View member loan history and active borrowed books',
  'As a librarian, I want to inspect a member profile to see their current loans, due dates, and past return history.',
  'Member detail modal displays list of all loans with status (ACTIVE, RETURNED, OVERDUE) and fine balance.',
  'DONE',
  'MEDIUM',
  3,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '16 days',
  NOW() - INTERVAL '9 days'
),

-- REQ-003: Book Issuing (Stories 8 to 11)
(
  '33333333-0001-0000-0000-000000000008',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000004', -- Sprint 4 (Active)
  8,
  'Issue available book to member and decrement inventory',
  'As a librarian, I want to issue a book to a member so that their loan is officially recorded.',
  'Given registered member and book with available_copies > 0, system records loan with issue_date = today, due_date = today + 14 days, and decrements available_copies by 1.',
  'IN_PROGRESS',
  'URGENT',
  5,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '7 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000009',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000004', -- Sprint 4 (Active)
  9,
  'Enforce maximum borrowing limit of 5 books per member',
  'As a library administrator, I want to prevent hoarding by limiting active borrowings to 5 books per person.',
  'Given member holding 5 unreturned loans, checkout attempt is blocked with 400 Bad Request error.',
  'IN_PROGRESS',
  'HIGH',
  3,
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '6 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000010',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000004', -- Sprint 4 (Active)
  10,
  'Generate checkout loan receipt with due date reminder',
  'As a member, I want to receive a transaction confirmation showing book title, checkout date, and return deadline.',
  'Upon successful issue transaction, digital loan confirmation is generated with return deadline clearly highlighted.',
  'TODO',
  'MEDIUM',
  3,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Mahek Savla
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '5 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000011',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000004', -- Sprint 4 (Active)
  11,
  'Prevent issuing books when available copy count is zero',
  'As a librarian, I want the system to block checkout attempts for unavailable books so that inventory errors do not occur.',
  'Given book with available_copies = 0, issue button is disabled and API call rejects with HTTP 409 Conflict.',
  'IN_REVIEW',
  'URGENT',
  5,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '6 days',
  NOW()
),

-- REQ-004: Book Returns (Stories 12 to 14)
(
  '33333333-0001-0000-0000-000000000012',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000004', -- Sprint 4 (Active)
  12,
  'Record book return and increment available inventory count',
  'As a librarian, I want to process returned books so that they become immediately available for other members.',
  'Given active loan record, submitting return sets return_date = today, status = RETURNED, and increments available_copies by 1.',
  'IN_PROGRESS',
  'URGENT',
  5,
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '7 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000013',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000004', -- Sprint 4 (Active)
  13,
  'Prevent invalid or duplicate returns on already returned loans',
  'As a librarian, I want duplicate return submissions rejected so that catalogue count is not artificially inflated.',
  'Given loan with status = RETURNED, re-submitting return request returns error and does not increment inventory twice.',
  'IN_REVIEW',
  'HIGH',
  3,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Mahek Savla
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '5 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000014',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000004', -- Sprint 4 (Active)
  14,
  'Calculate overdue fines for delayed book returns',
  'As an administrator, I want automatic fine calculation ($0.50/day overdue) assessed when books are returned past due date.',
  'Given loan where return_date > due_date, system automatically generates fine record with days_late * 0.50 amount.',
  'TODO',
  'MEDIUM',
  3,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '4 days',
  NOW()
),

-- REQ-005: Dashboard and Availability (Stories 15 to 17)
(
  '33333333-0001-0000-0000-000000000015',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000005', -- Sprint 5 (Planned)
  15,
  'Real-time dashboard KPI summary counters',
  'As an administrator, I want to view accurate metrics for total books, available books, issued books, and active members.',
  'Dashboard displays live summary cards aggregating database records accurately with instant refresh.',
  'TODO',
  'HIGH',
  5,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Mahek Savla
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '2 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000016',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000005', -- Sprint 5 (Planned)
  16,
  'Category-wise book availability and popular titles chart',
  'As a librarian, I want graphical visualization of book distribution across categories and checkout frequencies.',
  'Dashboard renders category breakdown chart showing circulating versus idle inventory.',
  'TODO',
  'MEDIUM',
  3,
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '2 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000017',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000005', -- Sprint 5 (Planned)
  17,
  'Recent checkout and return audit transaction log feed',
  'As an administrator, I want to inspect recent borrow and return activities to audit staff transactions.',
  'Activity feed lists 10 most recent transactions with timestamps, librarian name, book title, and member ID.',
  'TODO',
  'LOW',
  2,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '2 days',
  NOW()
),

-- REQ-006: Data Validation (Stories 18 to 20)
(
  '33333333-0001-0000-0000-000000000018',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000002', -- Sprint 2
  18,
  'Validate 10-digit and 13-digit ISBN format and checksums',
  'As a librarian, I want invalid ISBN numbers rejected so that catalogue data adheres to international publishing standards.',
  'System checks ISBN-10 or ISBN-13 checksum algorithm; invalid digits are rejected with 400 Bad Request.',
  'DONE',
  'HIGH',
  3,
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '35 days',
  NOW() - INTERVAL '24 days'
),
(
  '33333333-0001-0000-0000-000000000019',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000002', -- Sprint 2
  19,
  'Reject negative book quantities and zero copy initializations',
  'As a system, I want input constraints to prevent negative quantities or corrupted stock levels.',
  'Entering totalCopies < 1 raises validation error: Book copy quantity must be at least 1.',
  'DONE',
  'HIGH',
  3,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Mahek Savla
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '34 days',
  NOW() - INTERVAL '24 days'
),
(
  '33333333-0001-0000-0000-000000000020',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000002', -- Sprint 2
  20,
  'Standardized JSON error envelope for invalid requests',
  'As a client application, I want clear, structured validation error responses matching ApiResponse envelope.',
  'Invalid field inputs return HTTP 400 with success = false and specific field error messages.',
  'DONE',
  'MEDIUM',
  3,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '33 days',
  NOW() - INTERVAL '24 days'
);

-- Child Work Items / Tasks for Sprint Stories
INSERT INTO tasks (id, story_id, title, description, status, estimated_hours, actual_hours, assignee_id, created_at, updated_at)
VALUES
-- Tasks for Story 8 (Issue Book)
('44444444-0001-0000-0000-000000000001', '33333333-0001-0000-0000-000000000008', 'Implement transactional issue endpoint in LoanService', 'Create /api/v1/loans/issue with pessimistic row locking on books table', 'DONE', 4.0, 3.5, '3d82b57b-5529-4c59-a129-2eb9d08ece15', NOW() - INTERVAL '7 days', NOW() - INTERVAL '4 days'),
('44444444-0001-0000-0000-000000000002', '33333333-0001-0000-0000-000000000008', 'Design Book Issuing Modal dialog in React UI', 'Member search autocomplete, book selection, and return date picker', 'IN_PROGRESS', 5.0, 2.5, '3d82b57b-5529-4c59-a129-2eb9d08ece15', NOW() - INTERVAL '4 days', NOW()),

-- Tasks for Story 9 (Borrowing limit check)
('44444444-0001-0000-0000-000000000003', '33333333-0001-0000-0000-000000000009', 'Add member loan count validation interceptor', 'Query active loans for member_id and verify count < 5 before checkout', 'DONE', 3.0, 2.5, '11d9c8da-029a-4372-a1ae-87fa683983e7', NOW() - INTERVAL '6 days', NOW() - INTERVAL '3 days'),
('44444444-0001-0000-0000-000000000004', '33333333-0001-0000-0000-000000000009', 'Display quota badge indicator on member search', 'Visual badge: 3/5 books borrowed currently', 'IN_PROGRESS', 2.5, 1.0, '11d9c8da-029a-4372-a1ae-87fa683983e7', NOW() - INTERVAL '3 days', NOW()),

-- Tasks for Story 11 (Zero availability check)
('44444444-0001-0000-0000-000000000005', '33333333-0001-0000-0000-000000000011', 'Database check constraint: available_copies >= 0', 'Ensure negative inventory is strictly disallowed at DDL level', 'DONE', 2.0, 1.5, '3d82b57b-5529-4c59-a129-2eb9d08ece15', NOW() - INTERVAL '5 days', NOW() - INTERVAL '2 days'),
('44444444-0001-0000-0000-000000000006', '33333333-0001-0000-0000-000000000011', 'Disable checkout button when copy count is zero', 'Grey out button with tooltip: All copies currently on loan', 'DONE', 2.0, 1.8, '3d82b57b-5529-4c59-a129-2eb9d08ece15', NOW() - INTERVAL '4 days', NOW() - INTERVAL '2 days'),

-- Tasks for Story 12 (Book return)
('44444444-0001-0000-0000-000000000007', '33333333-0001-0000-0000-000000000012', 'Create POST /api/v1/loans/return service method', 'Verify loan exists, update return timestamp, and increment available count', 'DONE', 3.5, 3.0, '11d9c8da-029a-4372-a1ae-87fa683983e7', NOW() - INTERVAL '6 days', NOW() - INTERVAL '3 days'),
('44444444-0001-0000-0000-000000000008', '33333333-0001-0000-0000-000000000012', 'Return Book confirmation dialog with fine calculator', 'Prompt librarian with book condition and overdue fine status if applicable', 'IN_PROGRESS', 4.0, 2.0, '11d9c8da-029a-4372-a1ae-87fa683983e7', NOW() - INTERVAL '3 days', NOW()),

-- Tasks for Story 13 (Duplicate return guard)
('44444444-0001-0000-0000-000000000009', '33333333-0001-0000-0000-000000000013', 'Add guard clause in LoanService against already returned status', 'Throw IllegalStateException when loan status != ACTIVE', 'DONE', 2.0, 1.5, 'c1d346ea-b708-4730-a8b8-cf16a1d558b7', NOW() - INTERVAL '4 days', NOW() - INTERVAL '2 days');

-- 9. Create Test Suites (5 Suites)
INSERT INTO test_suites (id, project_id, name, description, created_by, created_at, updated_at)
VALUES 
(
  '55555555-0001-0000-0000-000000000001',
  '00000000-0000-0000-0000-00000000011b',
  'Book Management Suite',
  'Functional and boundary tests for catalogue additions, search filters, metadata updates, and deletion rules.',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '15 days',
  NOW()
),
(
  '55555555-0001-0000-0000-000000000002',
  '00000000-0000-0000-0000-00000000011b',
  'Member Management Suite',
  'Tests covering member registrations, contact validations, uniqueness rules, and borrowing history queries.',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '15 days',
  NOW()
),
(
  '55555555-0001-0000-0000-000000000003',
  '00000000-0000-0000-0000-00000000011b',
  'Book Issuing and Returns Suite',
  'Verification of checkout availability, return processing, borrowing quota enforcement, and race condition prevention.',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '14 days',
  NOW()
),
(
  '55555555-0001-0000-0000-000000000004',
  '00000000-0000-0000-0000-00000000011b',
  'Dashboard and Validation Suite',
  'Metrics verification, ISBN algorithm checks, negative quantity guards, and aggregation correctness.',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '14 days',
  NOW()
),
(
  '55555555-0001-0000-0000-000000000005',
  '00000000-0000-0000-0000-00000000011b',
  'Authentication and Authorization Suite',
  'Tests securing administrative endpoints, verifying JWT Bearer token claims, and checking persistence.',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '13 days',
  NOW()
);

-- 10. Create Detailed Test Cases (22 Test Cases)
INSERT INTO test_cases (id, project_id, suite_id, case_number, title, description, preconditions, test_steps, expected_result, priority, status, user_story_id, requirement_id, created_by, created_at, updated_at)
VALUES
-- Suite 1: Book Management
(
  '66666666-0001-0000-0000-000000000001',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000001',
  1,
  'Adding a book with valid details persists in catalogue',
  'Verify that submitting complete, valid book data adds the title to the catalogue.',
  'Authenticated librarian user session.',
  '1. Send POST /api/v1/books with title: Clean Architecture, author: Robert Martin, isbn: 9780134494166, quantity: 4' || E'\n' || '2. Check response status code' || E'\n' || '3. Assert returned ID and available_copies = 4',
  'HTTP 201 Created returned. Book appears in catalogue with available_copies = 4.',
  'URGENT',
  'PASSED',
  '33333333-0001-0000-0000-000000000001',
  '22222222-0001-0000-0000-000000000001',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '12 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000002',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000001',
  2,
  'Rejecting missing or invalid book details with 400 Bad Request',
  'Ensures books missing mandatory title or author fields are rejected by the API.',
  'Authenticated librarian user session.',
  '1. Send POST /api/v1/books with empty title and empty author' || E'\n' || '2. Inspect response status code and error envelope',
  'HTTP 400 Bad Request returned with validation error messages: Title is required; Author is required.',
  'HIGH',
  'PASSED',
  '33333333-0001-0000-0000-000000000001',
  '22222222-0001-0000-0000-000000000001',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '12 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000003',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000001',
  3,
  'Viewing and searching books by title keyword or author',
  'Verify case-insensitive search filtering across book catalogue records.',
  'Multiple book titles seeded in database.',
  '1. Send GET /api/v1/books?query=Architecture' || E'\n' || '2. Verify returned list contains only matching titles',
  'HTTP 200 OK returned with matching books and available inventory counts.',
  'MEDIUM',
  'PASSED',
  '33333333-0001-0000-0000-000000000002',
  '22222222-0001-0000-0000-000000000001',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '11 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000004',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000001',
  4,
  'Updating book information and adjusting total copies',
  'Verify updating book metadata and adding newly purchased copies.',
  'Existing book in catalogue with 3 copies.',
  '1. Send PUT /api/v1/books/{id} with totalCopies = 5' || E'\n' || '2. Verify updated available_copies = 5',
  'HTTP 200 OK returned. Total copies and available copies reflect new inventory.',
  'MEDIUM',
  'PASSED',
  '33333333-0001-0000-0000-000000000003',
  '22222222-0001-0000-0000-000000000001',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '10 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000005',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000001',
  5,
  'Deleting a book when permitted (no active loans)',
  'Verify soft delete succeeds when zero active borrowings reference the title.',
  'Existing book with 0 active loans.',
  '1. Send DELETE /api/v1/books/{id}' || E'\n' || '2. Send GET /api/v1/books/{id} to verify 404 Not Found',
  'HTTP 200 OK returned upon deletion; subsequent queries return 404.',
  'LOW',
  'PASSED',
  '33333333-0001-0000-0000-000000000004',
  '22222222-0001-0000-0000-000000000001',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '10 days',
  NOW()
),

-- Suite 2: Member Management
(
  '66666666-0001-0000-0000-000000000006',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000002',
  6,
  'Registering a member with valid details issues membership ID',
  'Verify member registration generates unique membership number.',
  'Unique email and phone number.',
  '1. Send POST /api/v1/members with fullName: David Miller, email: david@univ.edu, phone: +1-555-0144' || E'\n' || '2. Assert membershipNumber format LIB-M-xxxxx',
  'HTTP 201 Created with generated membership number and active status.',
  'HIGH',
  'PASSED',
  '33333333-0001-0000-0000-000000000005',
  '22222222-0001-0000-0000-000000000001',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '9 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000007',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000002',
  7,
  'Rejecting invalid member details with malformed email',
  'Verify email format validation rejects invalid patterns.',
  'Authenticated librarian session.',
  '1. Send POST /api/v1/members with email: not-an-email' || E'\n' || '2. Verify HTTP 400 response',
  'HTTP 400 Bad Request with validation message: Must be a well-formed email address.',
  'MEDIUM',
  'PASSED',
  '33333333-0001-0000-0000-000000000005',
  '22222222-0001-0000-0000-000000000001',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '9 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000008',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000002',
  8,
  'Searching members by membership number or email keyword',
  'Verify rapid member lookup during desk transactions.',
  'Members registered in system.',
  '1. Send GET /api/v1/members?query=david@univ.edu' || E'\n' || '2. Verify member record returned',
  'HTTP 200 OK with matching member record and borrowing status.',
  'MEDIUM',
  'PASSED',
  '33333333-0001-0000-0000-000000000006',
  '22222222-0001-0000-0000-000000000001',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '8 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000009',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000002',
  9,
  'Viewing member borrowing history and active loan records',
  'Verify complete audit log of past and ongoing member book loans.',
  'Member with active and returned loans in database.',
  '1. Send GET /api/v1/members/{id}/loans' || E'\n' || '2. Assert loan records list with status and due dates',
  'HTTP 200 OK with list of all loans, book titles, and fine balances.',
  'MEDIUM',
  'PASSED',
  '33333333-0001-0000-0000-000000000007',
  '22222222-0001-0000-0000-000000000001',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '8 days',
  NOW()
),

-- Suite 3: Book Issuing and Returns
(
  '66666666-0001-0000-0000-000000000010',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000003',
  10,
  'Issuing an available book decrements available copies count',
  'Verify checkout flow decreases book copy availability and sets due date.',
  'Book with available_copies = 3; active member.',
  '1. Send POST /api/v1/loans/issue with bookId and memberId' || E'\n' || '2. Check book available_copies' || E'\n' || '3. Assert loan due_date is +14 days',
  'HTTP 201 Created returned. Book available_copies decremented to 2; due date set accurately.',
  'URGENT',
  'PASSED',
  '33333333-0001-0000-0000-000000000008',
  '22222222-0001-0000-0000-000000000001',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '7 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000011',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000003',
  11,
  'Preventing issuance of unavailable books when available count is zero',
  'Verify system rejects checkout requests when book has 0 copies remaining.',
  'Book with available_copies = 0.',
  '1. Send POST /api/v1/loans/issue for book with 0 copies' || E'\n' || '2. Check HTTP status code and message',
  'HTTP 409 Conflict returned: No available copies remain for checkout.',
  'URGENT',
  'PASSED',
  '33333333-0001-0000-0000-000000000011',
  '22222222-0001-0000-0000-000000000001',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '6 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000012',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000003',
  12,
  'Enforce maximum borrowing limit of 5 books per member',
  'Verify system blocks 6th book checkout attempt for member holding 5 active loans.',
  'Member currently holding 5 active unreturned loans.',
  '1. Send POST /api/v1/loans/issue for 6th book' || E'\n' || '2. Check response status code',
  'HTTP 400 Bad Request returned: Member borrowing quota of 5 books reached.',
  'HIGH',
  'PASSED',
  '33333333-0001-0000-0000-000000000009',
  '22222222-0001-0000-0000-000000000001',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '6 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000013',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000003',
  13,
  'Returning an issued book restores available copy count',
  'Verify check-in transaction increments book availability and marks loan RETURNED.',
  'Active loan record in database; book available_copies = 2.',
  '1. Send POST /api/v1/loans/return with loanId' || E'\n' || '2. Assert book available_copies increments to 3' || E'\n' || '3. Assert loan return_date is populated',
  'HTTP 200 OK returned. Book available_copies increments to 3; loan marked RETURNED.',
  'URGENT',
  'PASSED',
  '33333333-0001-0000-0000-000000000012',
  '22222222-0001-0000-0000-000000000001',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '5 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000014',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000003',
  14,
  'Preventing duplicate returns on already returned loans',
  'Verify that attempting to return an already returned book loan is rejected.',
  'Loan previously returned and marked RETURNED.',
  '1. Send POST /api/v1/loans/return for loanId already returned' || E'\n' || '2. Verify error response is returned and inventory is NOT incremented twice',
  'HTTP 400 Bad Request returned with error message. Inventory copy count remains unchanged.',
  'URGENT',
  'FAILED', -- FAILED (Defect DEF-LIB-003)
  '33333333-0001-0000-0000-000000000013',
  '22222222-0001-0000-0000-000000000001',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '4 days',
  NOW()
),

-- Suite 4: Dashboard and Validation
(
  '66666666-0001-0000-0000-000000000015',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000004',
  15,
  'Displaying accurate dashboard statistics matching database records',
  'Verify dashboard KPI scorecards reflect live counts after borrow and return actions.',
  'Books, members, and loans in database.',
  '1. Process a book return' || E'\n' || '2. Call GET /api/v1/dashboard/stats' || E'\n' || '3. Assert issuedBooks count decreased by 1',
  'Dashboard issuedBooks counter decrements immediately to reflect the return transaction.',
  'HIGH',
  'FAILED', -- FAILED (Defect DEF-LIB-002)
  '33333333-0001-0000-0000-000000000015',
  '22222222-0001-0000-0000-000000000001',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '4 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000016',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000004',
  16,
  'Rejecting negative book quantities and zero copy initializations',
  'Verify validation blocks entering negative stock quantities during book creation.',
  'Authenticated librarian session.',
  '1. Send POST /api/v1/books with totalCopies: -5' || E'\n' || '2. Check response status code',
  'HTTP 400 Bad Request returned with validation error message: Quantity must be greater than zero.',
  'URGENT',
  'FAILED', -- FAILED (Defect DEF-LIB-001)
  '33333333-0001-0000-0000-000000000019',
  '22222222-0001-0000-0000-000000000001',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '3 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000017',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000004',
  17,
  'Validating 10-digit and 13-digit ISBN checksum algorithm',
  'Verify ISBN validation rejects invalid characters or corrupted checksums.',
  'Librarian catalogue entry form.',
  '1. Send POST /api/v1/books with isbn: 9780134494160 (invalid check digit)' || E'\n' || '2. Assert 400 response',
  'HTTP 400 Bad Request returned: Invalid ISBN-13 checksum.',
  'HIGH',
  'PASSED',
  '33333333-0001-0000-0000-000000000018',
  '22222222-0001-0000-0000-000000000001',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '3 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000018',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000004',
  18,
  'Verifying state persistence after browser page refresh',
  'Verify frontend Zustand/React state restores correctly after user hard refresh.',
  'Active selected sprint board view with filtered items.',
  '1. Filter board by In Progress status' || E'\n' || '2. Refresh browser window (F5)' || E'\n' || '3. Assert project and sprint selections persist',
  'Workspace restores selected project, active sprint, and column states seamlessly.',
  'LOW',
  'PASSED',
  '33333333-0001-0000-0000-000000000015',
  '22222222-0001-0000-0000-000000000001',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '2 days',
  NOW()
),

-- Suite 5: Authentication and Authorization
(
  '66666666-0001-0000-0000-000000000019',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000005',
  19,
  'Handling unauthorized API requests without JWT token',
  'Verify secured endpoints reject requests lacking Authorization Bearer header.',
  'Unauthenticated HTTP client.',
  '1. Send GET /api/v1/projects/{id}/stories without Authorization header' || E'\n' || '2. Check response code',
  'HTTP 401 Unauthorized returned with standard error envelope.',
  'URGENT',
  'PASSED',
  '33333333-0001-0000-0000-000000000020',
  '22222222-0001-0000-0000-000000000001',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '2 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000020',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000005',
  20,
  'Checking appropriate HTTP status codes across error responses',
  'Ensures REST responses map to 400 Bad Request, 401 Unauthorized, 403 Forbidden, 404 Not Found, 409 Conflict.',
  'Test client executing invalid scenarios.',
  '1. Assert 400 on malformed JSON' || E'\n' || '2. Assert 404 on missing book ID' || E'\n' || '3. Assert 409 on duplicate ISBN entry',
  'All endpoints return correct HTTP status codes matching OpenAPI specification.',
  'HIGH',
  'PASSED',
  '33333333-0001-0000-0000-000000000020',
  '22222222-0001-0000-0000-000000000001',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '2 days',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000021',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000005',
  21,
  'Verifying database persistence after container restart',
  'Verify all catalogue, member, and loan records persist safely after PostgreSQL service restart.',
  'Docker environment running.',
  '1. Seed records' || E'\n' || '2. Restart database container' || E'\n' || '3. Assert all counts match',
  'Zero data loss. Database volume persists all transactional records.',
  'URGENT',
  'BLOCKED', -- BLOCKED (Demo simulation: test requires container orchestration privileges in CI)
  '33333333-0001-0000-0000-000000000020',
  '22222222-0001-0000-0000-000000000001',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '1 day',
  NOW()
),
(
  '66666666-0001-0000-0000-000000000022',
  '00000000-0000-0000-0000-00000000011b',
  '55555555-0001-0000-0000-000000000003',
  22,
  'Regression test suite verification after defect remediation',
  'Ensures defect fixes for duplicate returns and negative quantities pass without regressions.',
  'Defects resolved in sprint 5 development branch.',
  '1. Execute automated regression test runner' || E'\n' || '2. Assert 100% test pass rate',
  'All 22 test cases pass without regressions.',
  'HIGH',
  'DRAFT', -- DRAFT (Pending sprint 5 test run)
  '33333333-0001-0000-0000-000000000014',
  '22222222-0001-0000-0000-000000000001',
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '1 day',
  NOW()
);

-- 11. Create Test Executions (18 Execution records)
INSERT INTO test_executions (id, test_case_id, project_id, status, actual_result, notes, duration_ms, executed_by, executed_at)
VALUES
(
  '88888888-0001-0000-0000-000000000001',
  '66666666-0001-0000-0000-000000000001',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Book Clean Architecture (ISBN: 9780134494166) created successfully with 4 available copies. HTTP 201 Created.',
  'Automated API Integration Test Run [DEMO/VERIFIED]',
  128,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '10 days'
),
(
  '88888888-0001-0000-0000-000000000002',
  '66666666-0001-0000-0000-000000000002',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Validation rejected empty title with HTTP 400 Bad Request and clear error envelope.',
  'Spring MockMvc Controller Test [DEMO/VERIFIED]',
  85,
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '10 days'
),
(
  '88888888-0001-0000-0000-000000000003',
  '66666666-0001-0000-0000-000000000003',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Search returned 3 matching titles in 64ms with accurate available copies count.',
  'Query Performance Test [DEMO/VERIFIED]',
  64,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '9 days'
),
(
  '88888888-0001-0000-0000-000000000004',
  '66666666-0001-0000-0000-000000000004',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Total copies increased from 3 to 5; available copies recalculated to 5.',
  'Inventory Update Test [DEMO/VERIFIED]',
  92,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '9 days'
),
(
  '88888888-0001-0000-0000-000000000005',
  '66666666-0001-0000-0000-000000000005',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Soft deletion executed cleanly. Subsequent lookup returned HTTP 404 Not Found.',
  'Lifecycle Deletion Test [DEMO/VERIFIED]',
  110,
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '8 days'
),
(
  '88888888-0001-0000-0000-000000000006',
  '66666666-0001-0000-0000-000000000006',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Member David Miller registered with ID LIB-M-00101. HTTP 201 Created.',
  'Member Registration Test [DEMO/VERIFIED]',
  140,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '8 days'
),
(
  '88888888-0001-0000-0000-000000000007',
  '66666666-0001-0000-0000-000000000007',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Malformed email rejected with HTTP 400 Bad Request and validation details.',
  'Validation Suite Test [DEMO/VERIFIED]',
  78,
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '7 days'
),
(
  '88888888-0001-0000-0000-000000000008',
  '66666666-0001-0000-0000-000000000008',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Member lookup by email returned profile in 45ms with active loan count = 0.',
  'Member Query Test [DEMO/VERIFIED]',
  45,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '7 days'
),
(
  '88888888-0001-0000-0000-000000000009',
  '66666666-0001-0000-0000-000000000009',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'History API returned complete array of historical borrowings with accurate return timestamps.',
  'History Audit Test [DEMO/VERIFIED]',
  88,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '6 days'
),
(
  '88888888-0001-0000-0000-000000000010',
  '66666666-0001-0000-0000-000000000010',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Book checkout completed. available_copies decremented from 3 to 2. Due date set to +14 days.',
  'Checkout Transaction Test [DEMO/VERIFIED]',
  165,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '5 days'
),
(
  '88888888-0001-0000-0000-000000000011',
  '66666666-0001-0000-0000-000000000011',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Zero availability checkout rejected with HTTP 409 Conflict. Zero inventory preserved.',
  'Concurrency Guard Test [DEMO/VERIFIED]',
  95,
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '5 days'
),
(
  '88888888-0001-0000-0000-000000000012',
  '66666666-0001-0000-0000-000000000012',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Member holding 5 loans blocked from 6th checkout attempt with HTTP 400 Bad Request.',
  'Quota Limit Test [DEMO/VERIFIED]',
  82,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '4 days'
),
(
  '88888888-0001-0000-0000-000000000013',
  '66666666-0001-0000-0000-000000000013',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Return processed. Book copy count restored from 2 to 3. Loan status set to RETURNED.',
  'Return Reconciliation Test [DEMO/VERIFIED]',
  145,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '4 days'
),
(
  '88888888-0001-0000-0000-000000000014',
  '66666666-0001-0000-0000-000000000014',
  '00000000-0000-0000-0000-00000000011b',
  'FAILED',
  'Re-submitting return on an already returned loan succeeded and incremented copy count a second time! Defect logged: DEF-LIB-003.',
  'Defect Verification Test [DEMO/SIMULATED]',
  120,
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '3 days'
),
(
  '88888888-0001-0000-0000-000000000015',
  '66666666-0001-0000-0000-000000000015',
  '00000000-0000-0000-0000-00000000011b',
  'FAILED',
  'Dashboard statistics counter cached previous value and failed to refresh issued-book count after return transaction. Defect logged: DEF-LIB-002.',
  'Metrics Sync Test [DEMO/SIMULATED]',
  210,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '3 days'
),
(
  '88888888-0001-0000-0000-000000000016',
  '66666666-0001-0000-0000-000000000016',
  '00000000-0000-0000-0000-00000000011b',
  'FAILED',
  'Submitting negative totalCopies (-5) was accepted without validation rejection! Defect logged: DEF-LIB-001.',
  'Boundary Validation Test [DEMO/SIMULATED]',
  95,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '2 days'
),
(
  '88888888-0001-0000-0000-000000000017',
  '66666666-0001-0000-0000-000000000017',
  '00000000-0000-0000-0000-00000000011b',
  'PASSED',
  'Checksum validation algorithm correctly rejected invalid 10-digit and 13-digit test ISBNs with HTTP 400.',
  'Algorithm Check Test [DEMO/VERIFIED]',
  60,
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '2 days'
),
(
  '88888888-0001-0000-0000-000000000021',
  '66666666-0001-0000-0000-000000000021',
  '00000000-0000-0000-0000-00000000011b',
  'BLOCKED',
  'Automated container restart test blocked: Local test execution environment lacks Docker daemon socket permissions.',
  'Infrastructure Gate Test [DEMO/SIMULATED]',
  500,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '1 day'
);

-- 12. Create Defects (3 Demonstration Defects)
INSERT INTO defects (id, project_id, defect_number, title, description, steps_to_reproduce, expected_result, actual_result, severity, priority, status, test_case_id, test_execution_id, reporter_id, assignee_id, created_at, updated_at, resolved_at, closed_at)
VALUES
(
  '99999999-0001-0000-0000-000000000001',
  '00000000-0000-0000-0000-00000000011b',
  1,
  'DEF-LIB-001: Invalid book quantity is accepted during creation',
  'The book creation API endpoint does not enforce positive integer constraints on totalCopies, allowing negative or zero quantities to be saved to database.',
  '1. Send POST /api/v1/books with payload: { "title": "Corrupted Book", "author": "Tester", "isbn": "9780134494166", "totalCopies": -5 }' || E'\n' || '2. Inspect HTTP response code' || E'\n' || '3. Query database to inspect available_copies column',
  'HTTP 400 Bad Request returned with validation error: Book copy quantity must be at least 1.',
  'HTTP 201 Created returned. Book saved with total_copies = -5 and available_copies = -5 in database.',
  'URGENT',
  'HIGH',
  'OPEN',
  '66666666-0001-0000-0000-000000000016',
  '88888888-0001-0000-0000-000000000016',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Reporter: Jash Shah
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Assignee: Mahek Savla
  NOW() - INTERVAL '2 days',
  NOW(),
  NULL,
  NULL
),
(
  '99999999-0001-0000-0000-000000000002',
  '00000000-0000-0000-0000-00000000011b',
  2,
  'DEF-LIB-002: Dashboard issued-book count does not refresh after a return',
  'The administrative dashboard metrics cache does not evict after book return transactions, causing issuedBooks count to show stale numbers until backend service reboot.',
  '1. Note current issuedBooks count on dashboard' || E'\n' || '2. Process a book return via POST /api/v1/loans/return' || E'\n' || '3. Refresh dashboard page' || E'\n' || '4. Inspect issuedBooks metric',
  'Dashboard issuedBooks count decrements by 1 immediately after successful return.',
  'issuedBooks count remains at previous number due to missing cache invalidation key in LoanService.',
  'HIGH',
  'MEDIUM',
  'IN_PROGRESS',
  '66666666-0001-0000-0000-000000000015',
  '88888888-0001-0000-0000-000000000015',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Reporter: Jash Shah
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Assignee: Pramey Shah
  NOW() - INTERVAL '3 days',
  NOW(),
  NULL,
  NULL
),
(
  '99999999-0001-0000-0000-000000000003',
  '00000000-0000-0000-0000-00000000011b',
  3,
  'DEF-LIB-003: Duplicate book return is not rejected causing negative loan count',
  'Submitting multiple return requests on the exact same loan record succeeds repeatedly, incrementing the book available_copies beyond the physical total_copies count.',
  '1. Take an active loan record' || E'\n' || '2. Submit POST /api/v1/loans/return' || E'\n' || '3. Submit identical POST /api/v1/loans/return again with the same loanId' || E'\n' || '4. Check book available_copies',
  'Second return request returns HTTP 400 Bad Request: Loan is already marked returned. Available copies count unchanged.',
  'Second return request succeeds with HTTP 200 OK and increments available_copies a second time, exceeding total copies in catalogue.',
  'URGENT',
  'HIGH',
  'OPEN',
  '66666666-0001-0000-0000-000000000014',
  '88888888-0001-0000-0000-000000000014',
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Reporter: Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Assignee: Jash Shah
  NOW() - INTERVAL '3 days',
  NOW(),
  NULL,
  NULL
);





-- 1. Fix Sprint Names
UPDATE sprints SET name = 'Sprint 1 - Project Setup & Requirements' WHERE id = '11111111-0001-0000-0000-000000000001';
UPDATE sprints SET name = 'Sprint 2 - System Design & Database' WHERE id = '11111111-0001-0000-0000-000000000002';
UPDATE sprints SET name = 'Sprint 3 - Book & Member Management' WHERE id = '11111111-0001-0000-0000-000000000003';
UPDATE sprints SET name = 'Sprint 4 - Book Issuing & Returns' WHERE id = '11111111-0001-0000-0000-000000000004';
UPDATE sprints SET name = 'Sprint 5 - Testing & Defect Resolution' WHERE id = '11111111-0001-0000-0000-000000000005';
UPDATE sprints SET name = 'Sprint 6 - Integration & Release' WHERE id = '11111111-0001-0000-0000-000000000006';

-- 2. Add Document 10: Use Case Diagram (PlantUML)
INSERT INTO documents (id, project_id, title, type, content, diagram_syntax, current_version, status, created_by, created_at, updated_at)
VALUES (
  '22222222-0001-0000-0000-000000000010',
  '00000000-0000-0000-0000-00000000011b',
  'Library System Use Case Diagram',
  'ARCHITECTURE_DIAGRAM',
  '# Library Management System - Use Case Specification

This PlantUML diagram models the primary interactions between Library Staff, Registered Members, and System Administrators across the core SDLC workflows.

@startuml
left to right direction
skinparam packageStyle rectangle
skinparam roundcorner 8

actor "Librarian" as Librarian #LightBlue
actor "Library Member" as Member #LightGreen
actor "Administrator" as Admin #LightCoral

rectangle "Library Management System" {
  usecase "Search Catalogue" as UC_Search
  usecase "Issue Book Copy" as UC_Issue
  usecase "Return Book Copy" as UC_Return
  usecase "Register Member" as UC_RegMember
  usecase "Manage Catalogue & ISBN" as UC_ManageBooks
  usecase "View Dashboard & Metrics" as UC_Dashboard
  usecase "Calculate Overdue Fines" as UC_Fines
}

Member --> UC_Search

Librarian --> UC_Search
Librarian --> UC_Issue
Librarian --> UC_Return
Librarian --> UC_RegMember
Librarian --> UC_ManageBooks

UC_Issue ..> UC_Search : <<includes>>
UC_Return ..> UC_Fines : <<extends>>

Admin --> UC_Dashboard
Admin --> UC_ManageBooks
@enduml',
  'PLANTUML',
  1,
  'APPROVED',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '35 days',
  NOW() - INTERVAL '20 days'
)
ON CONFLICT (id) DO UPDATE SET content = EXCLUDED.content, title = EXCLUDED.title;

INSERT INTO document_versions (id, document_id, version_number, title, content, diagram_syntax, change_summary, created_by, created_at)
VALUES (
  '22222222-0002-0000-0000-000000000010',
  '22222222-0001-0000-0000-000000000010',
  1,
  'Library System Use Case Diagram',
  '# Library Management System - Use Case Specification',
  'PLANTUML',
  'Initial approved release of System Use Case Model',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '35 days'
)
ON CONFLICT (id) DO NOTHING;

-- 3. Add User Stories for Sprint 1 (Project Setup & Requirements) and Sprint 6 (Integration & Release)
INSERT INTO user_stories (id, project_id, sprint_id, story_number, title, description, acceptance_criteria, priority, story_points, status, assignee_id, created_by, created_at, updated_at)
VALUES
-- Sprint 1 Stories
(
  '33333333-0001-0000-0000-000000000021',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000001',
  21,
  'Project scope, repository setup, and development environment configuration',
  'As a team leader, I want to establish repository structures, Maven dependencies, and container orchestration so that the team can build and run the system collaboratively.',
  '1. Spring Boot 3.4 and React 18 scaffolds operational.' || E'\n' || '2. Docker compose launches PostgreSQL 16 on port 5432 and PlantUML on port 8085.' || E'\n' || '3. Team access verified for all 3 members.',
  'CRITICAL',
  5,
  'DONE',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '48 days',
  NOW() - INTERVAL '38 days'
),
(
  '33333333-0001-0000-0000-000000000022',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000001',
  22,
  'Stakeholder requirement finalization and SRS specification authoring',
  'As a business analyst and developer, I want to detail functional requirements REQ-001 through REQ-006 so that system design conforms to library stakeholder expectations.',
  '1. SRS document created and peer-reviewed.' || E'\n' || '2. Requirements REQ-001 to REQ-006 defined with acceptance criteria.' || E'\n' || '3. Signed off by project team.',
  'HIGH',
  5,
  'DONE',
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '46 days',
  NOW() - INTERVAL '37 days'
),
(
  '33333333-0001-0000-0000-000000000023',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000001',
  23,
  'Initial backlog preparation, story point estimation, and sprint roadmap planning',
  'As a developer, I want to decompose requirements into estimated user stories so that sprint backlogs can be planned chronologically.',
  '1. Stories mapped to REQ-001 to REQ-006.' || E'\n' || '2. Story points estimated across 6 sprints.' || E'\n' || '3. Work assigned to Jash, Pramey, and Mahek.',
  'HIGH',
  3,
  'DONE',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Mahek Savla
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '44 days',
  NOW() - INTERVAL '36 days'
),

-- Sprint 6 Stories
(
  '33333333-0001-0000-0000-000000000024',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000006',
  24,
  'End-to-end integration verification and cross-module workflow testing',
  'As a developer, I want to execute full-lifecycle integration runs (book addition -> member registration -> checkout -> return -> dashboard sync) to ensure end-to-end cohesion.',
  '1. Cross-module REST flow succeeds without errors.' || E'\n' || '2. Database state matches expectations at every stage.' || E'\n' || '3. Verification log documented.',
  'CRITICAL',
  5,
  'TODO',
  '11d9c8da-029a-4372-a1ae-87fa683983e7', -- Pramey Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '2 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000025',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000006',
  25,
  'Requirements traceability matrix audit and verification coverage sign-off',
  'As a QA reviewer, I want to audit the traceability matrix to ensure 100% of requirements map to test cases and executed runs.',
  '1. Traceability matrix reports all 6 requirements.' || E'\n' || '2. Test cases and executions linked to stories and requirements.' || E'\n' || '3. Quality report generated.',
  'HIGH',
  3,
  'TODO',
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7', -- Mahek Savla
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '2 days',
  NOW()
),
(
  '33333333-0001-0000-0000-000000000026',
  '00000000-0000-0000-0000-00000000011b',
  '11111111-0001-0000-0000-000000000006',
  26,
  'Academic release readiness assessment and live presentation demo preparation',
  'As a team leader, I want to assess release gates, review defect blockers, and prepare demonstration scripts for academic evaluation.',
  '1. Release readiness gate calculated with known blocker analysis.' || E'\n' || '2. Presentation walkthrough script prepared.' || E'\n' || '3. Live demonstration verified on UI.',
  'CRITICAL',
  5,
  'TODO',
  '3d82b57b-5529-4c59-a129-2eb9d08ece15', -- Jash Shah
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '1 day',
  NOW()
)
ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  sprint_id = EXCLUDED.sprint_id,
  status = EXCLUDED.status,
  assignee_id = EXCLUDED.assignee_id;

INSERT INTO tasks (id, story_id, title, description, status, estimated_hours, actual_hours, assignee_id, created_at, updated_at)
VALUES
(
  '44444444-0001-0000-0000-000000000010',
  '33333333-0001-0000-0000-000000000021',
  'Initialize Spring Boot backend and Vite frontend Git repository',
  'Set up root directory, packages, and build scripts.',
  'DONE',
  6,
  5,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '47 days',
  NOW() - INTERVAL '45 days'
),
(
  '44444444-0001-0000-0000-000000000011',
  '33333333-0001-0000-0000-000000000022',
  'Draft detailed SRS document for REQ-001 to REQ-006',
  'Write functional specifications, input constraints, and error response standards.',
  'DONE',
  8,
  8,
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '45 days',
  NOW() - INTERVAL '42 days'
),
(
  '44444444-0001-0000-0000-000000000012',
  '33333333-0001-0000-0000-000000000023',
  'Decompose user stories into sprint backlogs 1 through 6',
  'Map stories to sprints and assign story points.',
  'DONE',
  6,
  6,
  'c1d346ea-b708-4730-a8b8-cf16a1d558b7',
  NOW() - INTERVAL '43 days',
  NOW() - INTERVAL '40 days'
),
(
  '44444444-0001-0000-0000-000000000013',
  '33333333-0001-0000-0000-000000000024',
  'Execute end-to-end integration walkthrough',
  'Simulate book addition, member checkout, return, and inventory updates.',
  'TODO',
  8,
  0,
  '11d9c8da-029a-4372-a1ae-87fa683983e7',
  NOW() - INTERVAL '2 days',
  NOW()
),
(
  '44444444-0001-0000-0000-000000000014',
  '33333333-0001-0000-0000-000000000026',
  'Prepare academic demonstration slides and verification script',
  'Synthesize SDLC workflow artifacts and test execution evidence.',
  'TODO',
  6,
  0,
  '3d82b57b-5529-4c59-a129-2eb9d08ece15',
  NOW() - INTERVAL '1 day',
  NOW()
)
ON CONFLICT (id) DO NOTHING;

COMMIT;

