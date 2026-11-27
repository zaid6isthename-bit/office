/*
    =============================================================================
    Table Query: dim_MilestoneStatus (Raw Data Reference)
    Description: Master reference dimension for export milestone date fields.
                 Identifies verified recorded date fields (M1 to M7) vs.
                 missing source fields (M8 ATD and M9 ATA).
                 No departmental ownership or SLA performance scoring.
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    MilestoneData = {
        // {Seq, Name, Stage Group, Applies_Sea, Applies_Air, Applies_Courier, Applies_Sea_Air, Source_Verification_Status}
        {1, "M1: Packing Completed", "Origin", true, true, true, true, "VERIFIED (Recorded in Source)"},
        {2, "M2: Factory Dispatch", "Origin", true, true, true, true, "VERIFIED (Recorded in Source)"},
        {3, "M3: Carting / Port In", "Gateway", true, true, false, true, "VERIFIED (Recorded in Source; N/A Courier)"},
        {4, "M4: Customs Examination", "Customs", true, true, false, true, "VERIFIED (Recorded in Source; Conditional)"},
        {5, "M5: LEO Clearance", "Customs", true, true, true, true, "VERIFIED (Recorded in Source)"},
        {6, "M6: BL / AWB Release", "Documentation", true, true, true, true, "VERIFIED (Recorded in Source)"},
        {7, "M7: Terminal Handover", "Gateway", true, true, false, true, "VERIFIED (Recorded in Source; N/A Courier)"},
        {8, "M8: Actual Departure (ATD)", "Transit", false, false, false, false, "MISSING DATA GAP (No ATD in Source)"},
        {9, "M9: Actual Arrival (ATA)", "Destination", false, false, false, false, "MISSING DATA GAP (No ATA in Source)"}
    },
    
    TableDefinition = Table.FromRows(MilestoneData, {
        "Milestone_Sequence", 
        "Milestone_Name", 
        "Stage_Group", 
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
        {"Applies_Sea", type logical},
        {"Applies_Air", type logical},
        {"Applies_Courier", type logical},
        {"Applies_Sea_Air", type logical},
        {"Source_Verification_Status", type text}
    }),
    
    AddSurrogateKey = Table.AddColumn(TypedTable, "Milestone_Key", each "M" & Text.From([Milestone_Sequence]), type text)
in
    AddSurrogateKey
