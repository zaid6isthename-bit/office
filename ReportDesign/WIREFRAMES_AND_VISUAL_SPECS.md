# Visual Wireframes & Interaction Specifications (Revised)
## Group Export – Logistics Control Tower

### 1. Page Wireframe Schematics (ASCII Blueprint)

#### Executive Overview Wireframe
```
+----------------------------------------------------------------------------------------------------+
|  GROUP EXPORT - LOGISTICS CONTROL TOWER                     [ FY: Config v ] [ Mode: ALL v ]       |
+----------------------------------------------------------------------------------------------------+
| [ TOTAL SHIPMENTS ] [ REPORTED DELIVERED ] [ ACTIVE PIPELINE ] [ ON-TIME DEPARTURE % ] [ PAST ETA ] |
|      4,035                 3,142                  893                    88.4%             74      |
+----------------------------------------------------------------------------------------------------+
| [!] DATA NOTICE: Actual delivery confirmation (ATA) is not in source data. Delivery = Consignment Status  |
+-----------------------------------------------------------------+----------------------------------+
|  VOLUME & DEPARTURE ON-TIME TREND                               |  PLANT TO DESTINATION REGION     |
|                                                                 |                                  |
|   Vol |  [ Sea ] [ Air ] [ Courier ] [ Sea+Air ]   -- Dep OTD % |  Plant-01 ====> North America    |
|       |    |||   |||    |||    |||    |||    |||       92%    |  Plant-02 ====> Europe           |
|       |    |||   |||    |||    |||    |||    |||       86%    |  Plant-03 ====> Middle East      |
|       |    |||   |||    |||    |||    |||    |||       88%    |  Plant-04 ====> Asia Pacific     |
|       +---------------------------------------------            |                                  |
|            Jan   Feb    Mar    Apr    May    Jun                |                                  |
+-----------------------------------------------------------------+----------------------------------+
|  DEPARTURE VARIANCE BY CARRIER & MODE                           |  DATA COMPLETENESS BAROMETER     |
|                                                                 |                                  |
|  Maersk (Sea)       [==== 1.8 Days Departure Delay ]            |  Overall Completeness:  94.6%    |
|  Emirates (Air)     [== 0.4 Days Departure Delay   ]            |  Missing BL/AWB Count:   14      |
|  DHL Express (Cour) [= 0.1 Days Departure Delay    ]            |  Missing Baseline ETD:   12      |
|  MSC (Sea)          [===== 2.3 Days Departure Delay]            |  Missing Delivery (ATA): 4,035   |
+----------------------------------------------------------------------------------------------------+
```

#### Operational Shipment Register Wireframe
```
+----------------------------------------------------------------------------------------------------+
| SEARCH: [ Enter Shipment ID, BL, Container, Customer... ] [ Mode: ALL v ] [ Load Type: ALL v ]     |
+----------------------------------------------------------------------------------------------------+
| CONSIGNMENT STAT | SHIPMENT ID | CUSTOMER       | PLANT | MODE    | LOAD | CARRIER | ETD   | ATD   |
+------------------+-------------+----------------+-------+---------+------+---------+-------+-------+
| Delivered        | EXP-24-0012 | SIEMENS AG     | PL-01 | Sea     | FCL  | MAERSK  | 12-04 | 12-04 |
| In Transit       | EXP-24-0013 | DOW CHEMICALS  | PL-02 | Sea     | LCL  | MSC     | 14-04 | 16-04 |
| In Transit       | EXP-24-0014 | BASF CORP      | PL-02 | Air     | N/A  | EMIRATES| 15-04 | 15-04 |
| Delivered        | EXP-24-0015 | PETROBRAS      | PL-03 | Sea+Air | FCL  | CMA CGM | 18-04 | 19-04 |
| Delivered        | EXP-24-0016 | ARAMCO         | PL-01 | Courier | N/A  | DHL EXP | 20-04 | 20-04 |
+----------------------------------------------------------------------------------------------------+
```

---

### 2. Interaction & Visual Rules
1. **Source Status vs. Departure Adherence**:
   - The first column clearly indicates operational `Consignment Status` as entered by users.
   - Departure performance is visually highlighted via numeric variance (`ATD - ETD`).
2. **Missing Delivery Confirmation Highlighting**:
   - All reports clearly highlight that actual physical arrival data (`ATA`) is missing from the source system.
3. **Drill-Through Actions**:
   - Right-click any row to view verified milestone dates (M1 through M8).
