# Synthetic Test Data Specification (Revised)
## Group Export – Logistics Control Tower

### 1. Development & Testing Mandate
- **Strictly for Development & Testing**: This synthetic dataset is generated solely for offline Power Query transformation validation, TMDL data model testing, and DAX measure benchmarking.
- **Clear Distinction from Real Figures**:
  > [!WARNING]
  > All numbers, metrics, and KPI outputs derived from this synthetic dataset are **fictitious test values** and must **NEVER** be cited as company-reported figures or operational benchmarks.
- **Zero Company Data Exposure**: No real customer names, employee identities, internal URLs, or commercial transaction amounts are present.

---

### 2. Entity & Distribution Specifications

#### 2.1. Volume & Transport Modalities
- **Total Historical Records**: 4,035 synthetic records.
- **Transport Modes (Exact Source Values)**:
  - `Sea`: 68% of volume
  - `Air`: 20% of volume
  - `Courier`: 8% of volume
  - `Sea + Air`: 4% of volume
- **Container Load Types (`Container_Load_Type` - Separate Field)**:
  - For `Sea` shipments: `FCL` (75%), `LCL` (25%).
  - For `Air`, `Courier`, `Sea + Air`: `N/A`.
- **Logistics Partners**:
  - Ocean: `Maersk Line`, `MSC`, `CMA CGM Group`, `Hapag-Lloyd`, `ONE (Ocean Network Express)`.
  - Air: `Emirates SkyCargo`, `Qatar Airways Cargo`, `Lufthansa Cargo`, `Singapore Airlines Cargo`.
  - Courier: `DHL Express`, `FedEx Express`, `UPS Worldwide`, `Aramex`.

#### 2.2. Dates & Status Logic
- **Verified Milestone Dates**: Generates M1 (Packing) through M8 (Departure) and baseline ETA.
- **No ATA (Actual Arrival) Date**: `ATA_Actual_Date` is **omitted entirely** to match the source workbook reality.
- **Consignment Status**: Includes operational text statuses:
  - `Delivered`: 78%
  - `In Transit`: 16%
  - `Customs Hold`: 3%
  - `Cancelled`: 2%
  - `Draft / Planning`: 1%
