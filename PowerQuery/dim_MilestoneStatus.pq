/*
    =============================================================================
    Table Query: dim_MilestoneStatus (Phase 2.1 Reconciled)
    Description: Master reference dimension for export milestones.
                 Clearly identifies verified gates (M1 to M7) versus
                 unverified/missing external gates (M8 ATD and M9 ATA).
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    MilestoneData = {
        // {Seq, Name, Stage Group, Responsible Dept, Applies_Sea, Applies_Air, Applies_Courier, Applies_Sea_Air, Source_Verification_Status}
        {1, "M1: Packing Completed", "Origin & Plant", "Plant Operations", true, true, true, true, "VERIFIED (Recorded in Source)"},
        {2, "M2: Factory Dispatch", "Origin & Plant", "Logistics / Dispatch", true, true, true, true, "VERIFIED (Recorded in Source)"},
        {3, "M3: Carting / Port In", "Gateway Logistics", "Transporter / Forwarder", true, true, false, true, "VERIFIED (Recorded in Source; N/A Courier)"},
        {4, "M4: Customs Examination", "Customs & Compliance", "Customs Broker (CHA)", true, true, false, true, "VERIFIED (Recorded in Source; Conditional)"},
        {5, "M5: LEO Clearance", "Customs & Compliance", "Customs Broker (CHA)", true, true, true, true, "VERIFIED (Recorded in Source)"},
        {6, "M6: BL / AWB Release", "Documentation", "Forwarder / Carrier", true, true, true, true, "VERIFIED (Recorded in Source)"},
        {7, "M7: Terminal Handover", "Port / Hub Terminal", "Terminal Operator", true, true, false, true, "VERIFIED (Recorded in Source; N/A Courier)"},
        {8, "M8: Actual Departure (ATD)", "Freight Transit", "Carrier / Airline", false, false, false, false, "MISSING DATA GAP (No ATD in Source)"},
        {9, "M9: Actual Arrival (ATA)", "Destination", "Destination Agent", false, false, false, false, "MISSING DATA GAP (No ATA in Source)"}
    },
    
    TableDefinition = Table.FromRows(MilestoneData, {
        "Milestone_Sequence", 
        "Milestone_Name", 
        "Stage_Group", 
        "Responsible_Dept", 
        "Applies_Sea", 
        "Applies_Air", 
        "Applies_Courier", 
        "Applies_Sea_Air", 
        "Source_Verification_Status"
    }),
    
    TypedTable = Table.TransformColumnTypes(TableDefinition, {
        {"Milestone_Sequence", Int64.Type},
        {"Milestone_Name", type text},
        {"Stage_Group", type text},
        {"Responsible_Dept", type text},
        {"Applies_Sea", type logical},
        {"Applies_Air", type logical},
        {"Applies_Courier", type logical},
        {"Applies_Sea_Air", type logical},
        {"Source_Verification_Status", type text}
    }),
    
    AddSurrogateKey = Table.AddColumn(TypedTable, "Milestone_Key", each "M" & Text.From([Milestone_Sequence]), type text)
in
    AddSurrogateKey
