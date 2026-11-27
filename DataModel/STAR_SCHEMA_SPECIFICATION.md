# Star Schema Data Model Specification (Production Architecture)
## Group Export – Logistics Control Tower

### 1. Conceptual Model Topology (7 Tables + Disconnected Metadata & Measure Table)

```mermaid
erDiagram
    dim_Date ||--o{ fct_ShipmentTracking : "Date = ETD_Date (Active)"
    dim_Date ||--o{ fct_ShipmentTracking : "Date = Factory_Dispatch_Date (Inactive)"
    dim_Customer ||--o{ fct_ShipmentTracking : "Customer_Key (1 to *)"
    dim_Plant ||--o{ fct_ShipmentTracking : "Plant_Key (1 to *)"
    dim_Forwarder ||--o{ fct_ShipmentTracking : "Forwarder_Key (1 to *)"
    dim_Carrier ||--o{ fct_ShipmentTracking : "Carrier_Key (1 to *)"
    dim_TransportMode ||--o{ fct_ShipmentTracking : "Transport_Mode_Key (1 to *)"

    fct_ShipmentTracking {
        string Shipment_ID PK
        string Picklist_Number
        string Customer_Key FK
        string Plant_Code FK
        string Forwarder_Key FK
        string Carrier_Key FK
        string Transport_Mode_Key FK
        string Container_Load_Type
        string Destination_Country
        string BL_AWB_Number
        decimal Gross_Weight_KG "Null-preserving"
        decimal Net_Weight_KG "Null-preserving"
        decimal CBM_Volume "Null-preserving"
        int Total_Packages "Null-preserving"
        date Packing_Completed_Date
        date Factory_Dispatch_Date
        date Carting_Port_In_Date
        date Customs_Exam_Date
        date LEO_Date
        date BL_AWB_Issue_Date
        date Terminal_Handover_Date
        date ETD_Date
        date ETA_Date
        string Last_Recorded_Milestone
        date Last_Milestone_Date
        string Consignment_Status "Source-reported"
        string Performance "Source-reported"
        string Shipment_Status "Free-text narrative"
    }
```

---

### 2. Production Relationships Matrix

| From Table & Column (1-Side) | To Table & Column (*-Side) | Cardinality | Status | Cross-Filter | Business Justification |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `dim_Date[Date]` | `fct_ShipmentTracking[ETD_Date]` | `1 : *` | **Active** | Single | Primary calendar axis for scheduled departure trends. |
| `dim_Date[Date]` | `fct_ShipmentTracking[Factory_Dispatch_Date]` | `1 : *` | **Inactive** | Single | Activated via `USERELATIONSHIP` for `[Dispatched Shipments (By Dispatch Date)]`. |
| `dim_Customer[Customer_Key]` | `fct_ShipmentTracking[Customer_Key]` | `1 : *` | **Active** | Single | Slices shipments by customer without Many-to-Many risk. |
| `dim_Plant[Plant_Key]` | `fct_ShipmentTracking[Plant_Key]` | `1 : *` | **Active** | Single | Slices shipments by uppercase Plant_Key (case-safe in VertiPaq) while preserving raw plant variations. |
| `dim_Forwarder[Forwarder_Key]` | `fct_ShipmentTracking[Forwarder_Key]` | `1 : *` | **Active** | Single | Independent slicing by Freight Forwarder / CHA. |
| `dim_Carrier[Carrier_Key]` | `fct_ShipmentTracking[Carrier_Key]` | `1 : *` | **Active** | Single | Independent slicing by Shipping Line / Airline / Courier. |
| `dim_TransportMode[Transport_Mode_Key]` | `fct_ShipmentTracking[Transport_Mode_Key]` | `1 : *` | **Active** | Single | Independent slicing by verified Transport Mode (`Air`, `Sea`, `Courier`, `Sea + Air`). |

- `dim_MilestoneStatus` remains a disconnected reference table documenting milestone gates M1–M7 (verified) and M8–M9 (missing data gaps).
- `_Measures` is a pure Measure Table holding all DAX measures.
