/*
    =============================================================================
    Table Query: dim_Forwarder (Production)
    Description: Dimension extracting unique Freight Forwarder / CHA entities
                 from fct_ShipmentTracking with 100% unique Forwarder_Key.
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    Source = fct_ShipmentTracking,
    Selected = Table.SelectColumns(Source, {"Freight_Forwarder", "Forwarder_Key"}),
    Filtered = Table.SelectRows(Selected, each [Forwarder_Key] <> null and [Forwarder_Key] <> "" and [Forwarder_Key] <> "unassigned_forwarder"),
    Deduplicated = Table.Distinct(Filtered, {"Forwarder_Key"}),
    
    UnknownRow = #table(
        {"Freight_Forwarder", "Forwarder_Key"},
        {{"UNASSIGNED_FORWARDER", "unassigned_forwarder"}}
    ),
    Combined = Table.Combine({Deduplicated, UnknownRow}),
    UniqueTable = Table.Distinct(Combined, {"Forwarder_Key"}),
    Sorted = Table.Sort(UniqueTable, {{"Freight_Forwarder", Order.Ascending}})
in
    Sorted
