/*
    =============================================================================
    Table Query: dim_Carrier (Production)
    Description: Dimension extracting unique Mainline Carrier / Airline / Courier
                 entities from fct_ShipmentTracking with 100% unique Carrier_Key.
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    Source = fct_ShipmentTracking,
    Selected = Table.SelectColumns(Source, {"Carrier_Name", "Carrier_Key"}),
    Filtered = Table.SelectRows(Selected, each [Carrier_Key] <> null and [Carrier_Key] <> "" and [Carrier_Key] <> "unassigned_carrier"),
    Deduplicated = Table.Distinct(Filtered, {"Carrier_Key"}),
    
    UnknownRow = #table(
        {"Carrier_Name", "Carrier_Key"},
        {{"UNASSIGNED_CARRIER", "unassigned_carrier"}}
    ),
    Combined = Table.Combine({Deduplicated, UnknownRow}),
    UniqueTable = Table.Distinct(Combined, {"Carrier_Key"}),
    Sorted = Table.Sort(UniqueTable, {{"Carrier_Name", Order.Ascending}})
in
    Sorted
