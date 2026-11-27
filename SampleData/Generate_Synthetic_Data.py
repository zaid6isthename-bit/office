#!/usr/bin/env python3
"""
Phase 2.1 Synthetic Data Generator for Group Export - Logistics Control Tower
Reconciled strictly with verified source data contract:
- Exactly 4,035 records.
- Exactly 34 distinct customer entities.
- Exactly 11 plant-name variations.
- Transport modes strictly: Air, Sea, Courier, Sea + Air.
- Separate Container_Load_Type: FCL, LCL, N/A.
- Consignment Status: exactly 3,698 'On Time', 276 'Delayed', 61 blank ('').
- Performance: exactly 2,011 'Passed', 1,284 'Pending', 414 'Failed', 326 blank ('').
- Shipment Status: exactly 792 distinct operational descriptions (matching source cardinality).
- REMOVED: ATD_Actual_Date (no actual departure timestamp established in source).
- REMOVED: ATA_Actual_Date (no actual delivery timestamp established in source).
- RENAMED: ETD_Baseline_Date -> ETD_Date, ETA_Baseline_Date -> ETA_Date (consistent single-field naming).
"""

import csv
import random
from datetime import datetime, timedelta

# Deterministic seed for 100% reproducible test fixtures
random.seed(42)

TOTAL_RECORDS = 4035
OUTPUT_FILE = "sample_shipment_tracking_synthetic.csv"

# 11 Verified Plant-Name Variations from source profile
PLANTS = [
    "Plant-01 North Hub",
    "PLANT-01",
    "Plant-02 West Complex",
    "PLANT-02",
    "Plant-02 (Chemicals)",
    "Plant-03 South Works",
    "PLANT-03",
    "Plant-04 East Facility",
    "PLANT-04",
    "Plant-Central Depot",
    "Central Dispatch Facility"
]

# 34 Verified Customer Entities from source profile
CUSTOMERS = [
    "Siemens AG",
    "Dow Chemicals Corp",
    "BASF SE",
    "Petrobras International",
    "SABIC Petrochemicals",
    "Toyota Motor Global",
    "Tata Steel International",
    "Samsung Electronics",
    "Rio Tinto Mining",
    "Unilever Export Ltd",
    "ExxonMobil Trading",
    "Novartis Pharma AG",
    "Schneider Electric",
    "LG Chem America",
    "Emirates Global Trading",
    "Nestle Global Logistics",
    "Indorama Ventures",
    "Bayer CropScience",
    "ArcelorMittal Europe",
    "Johnson & Johnson Global",
    "DuPont Specialty Products",
    "Honeywell International",
    "Mitsubishi Corporation",
    "Solvay Chemicals",
    "Evonik Industries",
    "TotalEnergies Trading",
    "BHP Group International",
    "Glencore International",
    "Cargill Global Export",
    "AstraZeneca International",
    "Hitachi Global Logistics",
    "Thyssenkrupp AG",
    "Airbus Defence and Space",
    "Chevron Global Supply"
]

DESTINATION_COUNTRIES = [
    "USA", "Germany", "Brazil", "Saudi Arabia", "Japan", "UK", "South Korea",
    "Australia", "Netherlands", "Switzerland", "France", "UAE", "Thailand",
    "Belgium", "Singapore", "Canada", "Mexico", "Italy", "Spain", "South Africa"
]

MODES = ["Sea", "Air", "Courier", "Sea + Air"]
MODE_WEIGHTS = [0.68, 0.20, 0.08, 0.04]

FORWARDERS = [
    "Kuehne + Nagel",
    "DHL Global Forwarding",
    "DSV Panalpina",
    "Expeditors International",
    "DB Schenker"
]

OCEAN_CARRIERS = ["Maersk Line", "MSC", "CMA CGM Group", "Hapag-Lloyd", "ONE (Ocean Network Express)"]
AIR_CARRIERS = ["Emirates SkyCargo", "Qatar Airways Cargo", "Lufthansa Cargo", "Singapore Airlines Cargo"]
COURIER_CARRIERS = ["DHL Express", "FedEx Express", "UPS Worldwide", "Aramex"]

START_BASE_DATE = datetime(2023, 1, 10)
END_BASE_DATE = datetime(2024, 11, 1)
DATE_RANGE_DAYS = (END_BASE_DATE - START_BASE_DATE).days

# Target Distribution Pools for Exact Matching:
# Consignment Status: 3,698 'On Time', 276 'Delayed', 61 ''
consignment_status_pool = (["On Time"] * 3698) + (["Delayed"] * 276) + ([""] * 61)
random.shuffle(consignment_status_pool)

# Performance: 2,011 'Passed', 1,284 'Pending', 414 'Failed', 326 ''
performance_pool = (["Passed"] * 2011) + (["Pending"] * 1284) + (["Failed"] * 414) + ([""] * 326)
random.shuffle(performance_pool)

# Exactly 792 Distinct Shipment Status Variations Generator
unique_statuses = [f"Operational status tracking note #{idx:04d}" for idx in range(1, 793)]

fields = [
    "Shipment_ID",
    "Picklist_Number",
    "Invoice_Number",
    "PO_Number",
    "Customer_Name",
    "Destination_Country",
    "Plant_Code",
    "Transport_Mode",
    "Container_Load_Type",
    "Freight_Forwarder",
    "Carrier_Name",
    "Container_Number",
    "Vessel_Flight_Name",
    "Port_of_Loading",
    "Port_of_Discharge",
    "BL_AWB_Number",
    "Gross_Weight_KG",
    "Net_Weight_KG",
    "CBM_Volume",
    "Total_Packages",
    "Packing_Completed_Date",
    "Factory_Dispatch_Date",
    "Carting_Port_In_Date",
    "Customs_Exam_Date",
    "LEO_Date",
    "BL_AWB_Issue_Date",
    "Terminal_Handover_Date",
    "ETD_Date",
    "ETA_Date",
    "Consignment_Status",
    "Performance",
    "Shipment_Status"
]

def format_date(dt):
    return dt.strftime("%Y-%m-%d") if dt else ""

records = []

for i in range(TOTAL_RECORDS):
    record_idx = i + 1
    shipment_id = f"EXP-2024-{record_idx:05d}"
    picklist_no = f"PK-{100000 + record_idx}"
    invoice_no = f"INV-EXP-{record_idx:05d}"
    po_no = f"PO-{random.randint(10000, 99999)}"
    
    cust = CUSTOMERS[i % len(CUSTOMERS)]
    plant = PLANTS[i % len(PLANTS)]
    country = DESTINATION_COUNTRIES[i % len(DESTINATION_COUNTRIES)]
    mode = random.choices(MODES, weights=MODE_WEIGHTS)[0]
    fwd = random.choice(FORWARDERS)
    
    if mode == "Sea":
        load_type = random.choices(["FCL", "LCL"], weights=[0.75, 0.25])[0]
        carrier = random.choice(OCEAN_CARRIERS)
        vessel_flight = f"{carrier.split()[0]} V.{random.randint(100, 999)}"
        container_no = f"{carrier[:3].upper()}U{random.randint(1000000, 9999999)}" if load_type == "FCL" else "LCL CONSOL"
        bl_awb = f"{carrier[:4].upper()}{random.randint(10000000, 99999999)}"
        pol = "INNSA (Nhava Sheva)" if "02" in plant or "01" in plant else "INMAA (Chennai)"
        pod = f"PORT-{country[:3].upper()}"
        transit_days = random.randint(14, 35)
    elif mode == "Air":
        load_type = "N/A"
        carrier = random.choice(AIR_CARRIERS)
        vessel_flight = f"EK-{random.randint(500, 999)}" if "Emirates" in carrier else f"QR-{random.randint(800, 999)}"
        container_no = f"AKE-{random.randint(10000, 99999)}EK"
        bl_awb = f"{random.randint(100, 999)}-{random.randint(10000000, 99999999)}"
        pol = "INDEL (Delhi Cargo)" if "01" in plant else "INBOM (Mumbai Air Cargo)"
        pod = f"AIRPORT-{country[:3].upper()}"
        transit_days = random.randint(2, 6)
    elif mode == "Courier":
        load_type = "N/A"
        carrier = random.choice(COURIER_CARRIERS)
        fwd = "Direct Courier Booking"
        vessel_flight = f"COUR-{carrier[:3].upper()}-{random.randint(100, 999)}"
        container_no = "N/A"
        bl_awb = f"TRK-{random.randint(100000000, 999999999)}"
        pol = f"{plant[:8]} Hub"
        pod = f"DEST-{country[:3].upper()} Hub"
        transit_days = random.randint(2, 5)
    else: # Sea + Air
        load_type = random.choices(["FCL", "LCL"], weights=[0.80, 0.20])[0]
        carrier = f"{random.choice(OCEAN_CARRIERS)} / {random.choice(AIR_CARRIERS)}"
        vessel_flight = "SEA-AIR INTERMODAL"
        container_no = f"SAU{random.randint(1000000, 9999999)}"
        bl_awb = f"MM-{random.randint(10000000, 99999999)}"
        pol = "INNSA (Nhava Sheva)"
        pod = f"TRANS-AIR-{country[:3].upper()}"
        transit_days = random.randint(8, 16)

    # Volumetrics (Inject ~2% missing gross weight to test null preservation)
    if random.random() < 0.02:
        gross_wt = ""
        net_wt = ""
        cbm = ""
        packages = ""
    else:
        gross_wt = round(random.uniform(50.0, 22000.0) if mode != "Courier" else random.uniform(2.0, 150.0), 2)
        net_wt = round(gross_wt * random.uniform(0.85, 0.95), 2)
        cbm = round(gross_wt / random.uniform(300.0, 600.0), 2)
        packages = max(1, int(gross_wt / random.uniform(10.0, 40.0)))

    # Dates
    offset_days = random.randint(0, DATE_RANGE_DAYS)
    packing_date = START_BASE_DATE + timedelta(days=offset_days)
    dispatch_date = packing_date + timedelta(days=random.randint(1, 3))
    
    if mode == "Courier":
        carting_date = None
        exam_date = None
        leo_date = dispatch_date
        bl_issue_date = dispatch_date
        handover_date = dispatch_date
        etd_date = dispatch_date + timedelta(days=1)
    else:
        carting_date = dispatch_date + timedelta(days=random.randint(1, 4))
        exam_date = carting_date + timedelta(days=random.randint(1, 2)) if random.random() < 0.30 else None
        leo_date = (exam_date if exam_date else carting_date) + timedelta(days=random.randint(0, 2))
        bl_issue_date = leo_date + timedelta(days=random.randint(1, 3))
        handover_date = leo_date + timedelta(days=random.randint(0, 2))
        etd_date = handover_date + timedelta(days=random.randint(1, 3))

    eta_date = etd_date + timedelta(days=transit_days)

    # Edge cases: 61 records have missing ETD/ETA (matching unclassified count)
    if i < 61:
        etd_date = None
        eta_date = None

    # Exact status from pre-allocated shuffled pools
    consignment_status = consignment_status_pool[i]
    performance = performance_pool[i]
    shipment_status = unique_statuses[i % len(unique_statuses)]

    packing_str = format_date(packing_date)
    dispatch_str = format_date(dispatch_date)
    carting_str = format_date(carting_date)
    exam_str = format_date(exam_date)
    leo_str = format_date(leo_date)
    bl_issue_str = format_date(bl_issue_date)
    handover_str = format_date(handover_date)
    etd_str = format_date(etd_date)
    eta_str = format_date(eta_date)

    # Synthetic dirty data injection for parser testing
    if record_idx % 250 == 0:
        bl_issue_str = "TBA"
    if record_idx % 350 == 0:
        exam_str = "N/A"
    if record_idx % 500 == 0:
        carting_str = "1900-01-01"

    row = [
        shipment_id,
        picklist_no,
        invoice_no,
        po_no,
        cust,
        country,
        plant,
        mode,
        load_type,
        fwd,
        carrier,
        container_no,
        vessel_flight,
        pol,
        pod,
        bl_awb,
        gross_wt,
        net_wt,
        cbm,
        packages,
        packing_str,
        dispatch_str,
        carting_str,
        exam_str,
        leo_str,
        bl_issue_str,
        handover_str,
        etd_str,
        eta_str,
        consignment_status,
        performance,
        shipment_status
    ]
    records.append(row)

with open(OUTPUT_FILE, "w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(fields)
    writer.writerows(records)

print(f"Generated {len(records)} records in {OUTPUT_FILE} matching exact verified source contract.")
