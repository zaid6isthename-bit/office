/*
    =============================================================================
    Table Query: dim_TransportMode (Production)
    Description: Dimension extracting unique Transport Mode values from
                 fct_ShipmentTracking (Air, Sea, Courier, Sea + Air, Unclassified)
                 with 100% unique Transport_Mode_Key.
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    Source = fct_ShipmentTracking,
    Selected = Table.SelectColumns(Source, {"Transport_Mode", "Transport_Mode_Key"}),
    Filtered = Table.SelectRows(Selected, each [Transport_Mode_Key] <> null and [Transport_Mode_Key] <> ""),
    Deduplicated = Table.Distinct(Filtered, {"Transport_Mode_Key"}),
    
    AddModeGroup = Table.AddColumn(Deduplicated, "Mode_Category", each 
        if [Transport_Mode] = "Sea" then "Maritime"
        else if [Transport_Mode] = "Air" then "Aviation"
        else if [Transport_Mode] = "Courier" then "Express Parcel"
        else if [Transport_Mode] = "Sea + Air" then "Multimodal"
        else "Unclassified", type text),
        
    Sorted = Table.Sort(AddModeGroup, {{"Transport_Mode", Order.Ascending}})
in
    Sorted
