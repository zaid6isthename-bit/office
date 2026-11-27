# Security & Enterprise Governance Audit (Phase 2)
## Group Export – Logistics Control Tower

### 1. Executive Summary & Security Posture
A comprehensive cybersecurity, privacy, and enterprise compliance audit of the development workspace was conducted by the Principal Power BI Solution Architect.

#### Overall Security Verdict: **COMPLIANT FOR OFFLINE DEVELOPMENT; BLOCKED FOR PRODUCTION SHAREPOINT ACCESS PENDING TENANT SECRETS PROVISIONING.**

---

### 2. Detailed Audit Findings

| Audit Check | Scope / Target Files | Audit Finding | Risk Level | Status |
| :--- | :--- | :--- | :---: | :---: |
| **Credentials & Secrets Scan** | Entire workspace (`*.pq`, `*.dax`, `*.json`, `*.md`, `*.py`) | **Zero plaintext credentials, API tokens, passwords, or Azure AD client secrets discovered.** | **NONE** | **SECURE** |
| **Tenant URL Exposure** | Ingestion queries & documentation | **Zero proprietary SharePoint Online tenant URLs discovered.** Parameterized as `pSharePointSiteURL`. | **NONE** | **SECURE** |
| **Confidential Company Data** | Sample data & documentation | **Zero real company shipments, invoices, customer records, or pricing data discovered.** Synthetic dataset uses fictitious entities. | **NONE** | **SECURE** |
| **Personal File Paths (DEF-07)** | `fnGetSharePointList.pq` | Hardcoded developer path `"c:\Users\Zaid Mohammed\..."` was discovered in Phase 1 code. **Remediated in Phase 2** using relative path `"SampleData/sample_shipment_tracking_synthetic.csv"`. | **LOW** | **RESOLVED** |
| **Insecure Scripting / Macros** | Repository files | No VBA macros, unmanaged binaries, or dynamic external web downloads. | **NONE** | **SECURE** |
| **Row-Level Security (RLS)** | Semantic model | **Strictly avoided inventing unauthorized RLS roles or dummy user email mappings.** | **NONE** | **GOVERNED** |

---

### 3. Row-Level Security (RLS) Governance & Design Principles
- **Current Status**: **No RLS rules have been implemented.**
- **Policy**: In accordance with project instructions, RLS must **never** be implemented using invented employee names, dummy customer permissions, or assumed hierarchical access trees.
- **Production RLS Blueprint (When Authorized)**:
  - If plant managers require isolation to their manufacturing facility, an organizational table `sec_UserPlantSecurity` (mapping Azure AD UserPrincipalName `USERPRINCIPALNAME()` to `Plant_Code`) must be provided by the IT Security Administrator.
  - If freight forwarders require external portal access, forwarder domain partitions must be established via Azure AD B2B collaboration.

---

### 4. Administrator Approvals Required Prior to Production Deployment

Before connecting this project to the client's corporate Microsoft 365 environment, the Enterprise IT Administrator must formally approve:

1. **Authentication Mode**:
   - Recommendation: Azure AD OAuth 2.0 with organizational account delegation for desktop testing, and an **Azure AD App Registration (Service Principal)** with `Sites.Read.All` permissions for unattended Power BI service scheduled refreshes.
2. **SharePoint Site Permissions**:
   - Read-only access to the list `Group Export Shipment Tracking`.
3. **Data Gateway Requirements**:
   - Determine whether list access requires an On-Premises Data Gateway or can execute via direct cloud-to-cloud Microsoft 365 Fabric connector.
4. **Export Boundary Compliance**:
   - Confirm that export shipment operational metrics comply with internal corporate data classification policies (e.g. "Internal Confidential").

