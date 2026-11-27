/*
    =============================================================================
    Table Query: dim_Customer (Production)
    Description: Dimension extracting unique customer/consignee entities from
                 fct_ShipmentTracking. Enforces strict 1-to-many relationship
                 integrity via deterministic Customer_Key.
                 Preserves Customer_Code (if present in source) for audit;
                 promote Customer_Code to PK only after qry_CustomerCode_Validation
                 confirms 100% completeness and 1:1 stability.
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    Source = fct_ShipmentTracking,
    SelectedColumns = Table.SelectColumns(Source, {"Customer_Name", "Customer_Key", "Customer_Code"}),
    FilteredBlanks = Table.SelectRows(SelectedColumns, each [Customer_Key] <> null and [Customer_Key] <> "" and [Customer_Key] <> "unknown_customer"),
    
    // Aggregate Customer_Code safely in case multiple codes or nulls exist per Customer_Key
    GroupedCustomers = Table.Group(FilteredBlanks, {"Customer_Key", "Customer_Name"}, {
        {"Customer_Code", each 
            let
                nonNullCodes = List.Distinct(List.Select([Customer_Code], each _ <> null and _ <> ""))
            in
                if List.IsEmpty(nonNullCodes) then null
                else if List.Count(nonNullCodes) = 1 then nonNullCodes{0}
                else Text.Combine(nonNullCodes, " | "), type text}
    }),
    
    UnknownRow = #table(
        {"Customer_Key", "Customer_Name", "Customer_Code"},
        {{"unknown_customer", "UNKNOWN_CUSTOMER", null}}
    ),
    CombinedWithDefault = Table.Combine({GroupedCustomers, UnknownRow}),
    UniqueKeyTable = Table.Distinct(CombinedWithDefault, {"Customer_Key"}),
    SortedRows = Table.Sort(UniqueKeyTable, {{"Customer_Name", Order.Ascending}})
in
    SortedRows
