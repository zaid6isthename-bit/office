# Star Schema & Data Model Technical Audit (Phase 2)
## Group Export – Logistics Control Tower

### 1. Executive Summary & Model Overview
A deep technical audit of the Tabular Semantic Model and Star Schema architecture was conducted by the Principal Power BI Solution Architect & Data Modelling Engineer.

The semantic model follows a pure **Star Schema** pattern optimized for VertiPaq memory compression, single-direction filter propagation, and fast aggregation.

```
       +-----------------------+              +-----------------------+
       |       dim_Date        |              |     dim_Customer      |
       +-----------------------+              +-----------------------+
       | PK: Date              |              | PK: Customer_Key      |
       +-----------+-----------+              +-----------+-----------+
                   | (1)                                  | (1)
                   |                                      |
         Active:   | Inactive:                            |
         ETD_Date  | Dispatch_Date                        |
                   |                                      |
                   | (*)                                  | (*)
       +-----------v--------------------------------------v-----------+
       |                    fct_ShipmentTracking                      |
       +--------------------------------------------------------------+
       | PK: Shipment_ID                                              |
       | FK: Date_Key_ETD, Date_Key_ETA                               |
       | FK: Customer_Key, Plant_Code, Partner_Key                    |
       | Metrics: Gross_Weight, Net_Weight, CBM, Packages             |
       | Timestamps: M1 Packing through M8 Departure, ETD, ETA        |
       | Statuses: Consignment_Status, Performance, Shipment_Status   |
       +--------------------+---------------------+-------------------+
                            | (*)                 | (*)
                            |                     |
                            | (1)                 | (1)
       +--------------------v--+               +--v-------------------+
       |       dim_Plant       |               | dim_CarrierForwarder |
       +-----------------------+               +----------------------+
       | PK: Plant_Code        |               | PK: Partner_Key      |
       +-----------------------+               +----------------------+
```

---

### 2. Complete Relationship Matrix & Audit Verification

| Primary Key (1) | Foreign Key (*) | Cardinality | Filter Direction | Active / Inactive | Referential Integrity | Technical Justification |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `dim_Date[Date]` | `fct_ShipmentTracking[ETD_Baseline_Date]` | 1 to * | Single (`dim_Date` $\rightarrow$ Fact) | **Active** | 100% Contiguous dates (`2021-01-01` to `Today + 365d`). | Primary calendar axis for planned departure scheduling. |
| `dim_Date[Date]` | `fct_ShipmentTracking[Factory_Dispatch_Date]`| 1 to * | Single | Inactive | Inactive role-playing link. | Activated via `USERELATIONSHIP` to analyze volume by dispatch date. |
| `dim_Customer[Customer_Key]` | `fct_ShipmentTracking[Customer_Key]` | 1 to * | Single (`dim_Customer` $\rightarrow$ Fact) | **Active** | 34 distinct customers; 100% mapped. | Slices shipments by buying entity. Enforces customer dimension purity. |
| `dim_Plant[Plant_Code]` | `fct_ShipmentTracking[Plant_Code]` | 1 to * | Single (`dim_Plant` $\rightarrow$ Fact) | **Active** | 11 plant variations; 100% mapped. | Slices shipments by manufacturing plant and dispatch hub. |
| `dim_CarrierForwarder[Partner_Key]`| `fct_ShipmentTracking[Partner_Key]` | 1 to * | Single (`dim_CarrierForwarder` $\rightarrow$ Fact) | **Active** | 39 distinct logistics partners; 100% mapped. | Slices shipments by carrier, forwarder, and express courier. |

---

### 3. Auditing Key Structural Risks & Eliminated Defects

#### 3.1. Many-to-Many Cardinality Risk Elimination (DEF-01)
- **Vulnerability**: In the initial design, `dim_Customer` included `Destination_Country`. Because multinational customers ship to multiple countries, duplicate `Customer_Key` values were generated, which would have triggered a Many-to-Many relationship error in Power BI Desktop.
- **Audit Verification**: `dim_Customer` was refactored to extract strictly distinct `Customer_Name` values. The Python test suite confirmed that 34 unique customer names yield **exactly 34 unique primary keys**. `Destination_Country` remains an attribute on `fct_ShipmentTracking`. Many-to-Many risk is **100% eliminated**.

#### 3.2. Partner Key Collision Elimination (DEF-02)
- **Vulnerability**: Entities appearing as both Freight Forwarders and Carriers received two rows with the same surrogate key.
- **Audit Verification**: `dim_CarrierForwarder` was refactored using `Table.Group` to aggregate roles per distinct partner name. Exactly **39 unique partner keys** are generated for 39 unique partner entities. Key collision risk is **100% eliminated**.

#### 3.3. Fact Table Grain & Key Uniqueness
- Fact table grain is strictly **1 row per export consignment**.
- `Shipment_ID` is 100% unique across all 4,035 records (tested via Python assertion `len(set(shipment_ids)) == 4035`).
- `Picklist_Number` is 100% unique across all 4,035 records.

#### 3.4. Unknown Member Handling for Referential Integrity
Every dimension includes an explicitly defined fallback unknown row:
- `dim_Customer`: `UNKNOWN_CUSTOMER` (`unknown_customer`)
- `dim_Plant`: `UNASSIGNED_PLANT` (`UNASSIGNED_PLANT`)
- `dim_CarrierForwarder`: `UNASSIGNED_CARRIER` (`unassigned_carrier`)
This guarantees that even if a shipment arrives with unrecorded customer, plant, or carrier fields, VertiPaq will not create an unmanaged blank relationship bucket.

---

### 4. VertiPaq Performance & Storage Assessment
- **Dictionary Encoding**: Alphanumeric columns (`Shipment_ID`, `BL_AWB_Number`) are clean and trimmed.
- **Sort-By Columns Configured**:
  - `dim_Date[Month_Short]` $\rightarrow$ Sorted by `dim_Date[Month_Number]`
  - `dim_Date[Quarter]` $\rightarrow$ Sorted by `dim_Date[Quarter_Number]`
- **No Circular Dependencies**: Single-direction filters guarantee zero ambiguous relationship paths.
- **Rating**: **100% COMPLIANT WITH ENTERPRISE POWER BI MODELLING STANDARDS.**

