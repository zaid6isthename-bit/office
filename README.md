# GROUP EXPORT – LOGISTICS CONTROL TOWER
## Group Export – Logistics Control Tower (Production-Oriented Workspace)

> ### **CURRENT READINESS VERDICT: `READY FOR OFFICE-LAPTOP CONFIGURATION`**
> - **Production SharePoint Power Query Pipeline**: Implemented (`p_SharePointSiteUrl`, `p_SharePointListName`, zero synthetic CSV dependencies).
> - **Schema & Customer Code Discovery**: Implemented (`qry_SharePoint_SchemaDiscovery.pq`, `qry_CustomerCode_Validation.pq`).
> - **Star Schema & DAX**: Implemented (`fct_ShipmentTracking`, `dim_Date`, `dim_Customer`, `dim_Plant`, `dim_Forwarder`, `dim_Carrier`, `dim_TransportMode`, `dim_MilestoneStatus`, `_Measures`).
> - **Live SharePoint Connection & Power BI Desktop Refresh**: **PENDING / BLOCKED** until executed on the authorized corporate office laptop with M365 authentication.

---

### Production Setup & Verification Entry Points
- **Office Laptop Setup & Refresh**: [`PRODUCTION_SETUP_GUIDE.md`](file:///c:/Users/Zaid%20Mohammed/Downloads/GroupExport_ControlTower/PRODUCTION_SETUP_GUIDE.md)
- **Production QA Checklist**: [`PRODUCTION_VALIDATION_CHECKLIST.md`](file:///c:/Users/Zaid%20Mohammed/Downloads/GroupExport_ControlTower/PRODUCTION_VALIDATION_CHECKLIST.md)
- **Known Limitations**: [`KNOWN_LIMITATIONS.md`](file:///c:/Users/Zaid%20Mohammed/Downloads/GroupExport_ControlTower/KNOWN_LIMITATIONS.md)
- **Model & Report Guides**: [`PHASE_3_MODEL_CONFIGURATION.md`](file:///c:/Users/Zaid%20Mohammed/Downloads/GroupExport_ControlTower/PHASE_3_MODEL_CONFIGURATION.md) | [`PHASE_3_REPORT_BUILD_GUIDE.md`](file:///c:/Users/Zaid%20Mohammed/Downloads/GroupExport_ControlTower/PHASE_3_REPORT_BUILD_GUIDE.md)

---

### 2. Workspace Directory Structure

```plaintext
GroupExport_ControlTower/
├── AUDIT/                                    # Phase 2 Technical Audit Reports & Evidence
│   ├── MASTER_TECHNICAL_AUDIT.md             # Master audit findings, readiness status & evidence
│   ├── DEFECT_REGISTER.md                    # Detailed log of all defects, root causes & fixes
│   ├── SYNTHETIC_DATA_TEST_RESULTS.md        # Python test harness & 12 passing test assertions
│   ├── POWER_QUERY_AUDIT.md                  # Comprehensive M query audit (7 scripts)
│   ├── DAX_AUDIT.md                          # Comprehensive DAX measure dictionary & categories
│   ├── DATA_MODEL_AUDIT.md                   # Star Schema relationship matrix & cardinality audit
│   ├── MILESTONE_LOGIC_AUDIT.md              # 9-stage milestone rules & mode applicability matrix
│   ├── SECURITY_AUDIT.md                     # Credentials scan, privacy, paths & RLS governance
│   ├── POWER_BI_READINESS.md                 # Readiness assessment by layer & file classification
│   └── MANUAL_VERIFICATION_GUIDE.md          # Step-by-step developer import & testing guide
├── Documentation/
│   ├── PROJECT_ARCHITECTURE.md               # Architectural topology, Fabric/PBIP setup
│   ├── DATA_DICTIONARY.md                    # 107-field functional taxonomy & source contract
│   ├── BUSINESS_RULES.md                     # Configurable SLA rules, mode applicability matrix
│   ├── DATA_QUALITY_REPORT.md                # Profiling risks, missing arrival data gaps
│   └── VALIDATION_CHECKLIST.md               # Rigorous QA checklist across M, TMDL, DAX, and UX
├── PowerQuery/
│   ├── fnGetSharePointList.pq                # Parameterized connector with offline fallback
│   ├── fct_ShipmentTracking.pq               # Master fact table ETL (Modes, Load Type, Performance)
│   ├── dim_Date.pq                           # Dynamic calendar with configurable fiscal start month
│   ├── dim_Customer.pq                       # Customer dimension (34 unique keys; 0 duplicates)
│   ├── dim_Plant.pq                          # Plant dimension (11 verified source plant variations)
│   ├── dim_CarrierForwarder.pq               # Partner dimension (39 unique keys; 0 collisions)
│   └── dim_MilestoneStatus.pq                # Milestone reference dimension & mode applicability
├── DAX/
│   ├── 01_BaseMeasures.dax                   # Volumes, weights, modes, Consignment & Performance status
│   ├── 02_MilestoneMeasures.dax              # Verified milestone counts and cycle time durations
│   ├── 03_PerformanceMeasures.dax            # Calculated departure compliance & schedule monitoring
│   └── 04_DataQualityMeasures.dax            # Completeness scoring, missing arrival gap audits
├── Themes/
│   └── Legrand_Minimal_Theme.json            # Valid Power BI theme JSON (White / Grey / Legrand Red)
├── DataModel/
│   └── STAR_SCHEMA_SPECIFICATION.md          # Star Schema ERD, relationships & cardinalities
├── ReportDesign/
│   ├── DASHBOARD_DESIGN_SPECIFICATION.md     # 4-page dashboard specifications & visual layout
│   └── WIREFRAMES_AND_VISUAL_SPECS.md         # UI/UX grid blueprints, interaction matrix, tooltips
├── SampleData/
│   ├── SYNTHETIC_DATA_SPECIFICATION.md       # Statistical distribution rules for synthetic records
│   ├── Generate_Synthetic_Data.py            # Reproducible Python generator (4,035 rows)
│   └── sample_shipment_tracking_synthetic.csv# 100% verified test fixtures (33 columns, 4,035 rows)
├── Validation/
│   ├── DATA_VALIDATION_RULES.md              # Unit validation rules and data cleansing assertions
│   └── SYNTAX_AND_SCHEMA_CHECKS.md           # Executed tests log & pending live verification items
├── CHANGELOG.md                              # Chronological record of all refinements & fixes
├── OPEN_QUESTIONS.md                         # Inventory of unresolved business & technical queries
└── README.md                                 # Master developer manual & project guide (This file)
```

---

### 3. Step-by-Step Developer Implementation in Power BI Desktop

For complete Phase 3 step-by-step instructions on initializing `.pbip`, configuring parameters, loading M scripts, configuring relationships, building the 4 report pages, and verifying expected values, refer to:
- **[`PHASE_3_IMPLEMENTATION_GUIDE.md`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PHASE_3_IMPLEMENTATION_GUIDE.md)**
- **[`PHASE_3_MODEL_CONFIGURATION.md`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PHASE_3_MODEL_CONFIGURATION.md)**
- **[`PHASE_3_REPORT_BUILD_GUIDE.md`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PHASE_3_REPORT_BUILD_GUIDE.md)**
- **[`PHASE_3_VALIDATION_EXPECTATIONS.md`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PHASE_3_VALIDATION_EXPECTATIONS.md)**
- **[`AUDIT/MANUAL_VERIFICATION_GUIDE.md`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/AUDIT/MANUAL_VERIFICATION_GUIDE.md)**
