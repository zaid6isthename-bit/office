/*
    =============================================================================
    Function: fnGetSharePointList (Production)
    Description: Connects directly to Microsoft 365 SharePoint Online List using
                 the native Power Query SharePoint.Tables connector (OData v2.0).
                 NO synthetic CSV fallback. NO embedded credentials.
    Parameters:
        siteUrl  - (Text) Root URL of SharePoint site collection (p_SharePointSiteUrl).
        listName - (Text) Display title of the target SharePoint List (p_SharePointListName).
    Authentication:
        Uses Organizational Microsoft 365 Account (OAuth 2.0) configured in
        Power BI Desktop Data Source Settings.
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    fnFetchList = (siteUrl as text, listName as text) as table =>
    let
        // Guard against blank or placeholder URL
        CleanUrl = Text.Trim(if siteUrl = null then "" else siteUrl),
        CleanList = Text.Trim(if listName = null then "" else listName),
        
        ValidateInputs = 
            if CleanUrl = "" or Text.Contains(Text.Lower(CleanUrl), "placeholder") then
                error Error.Record(
                    "Configuration.InvalidSharePointUrl",
                    "p_SharePointSiteUrl is blank or still set to a placeholder. Enter the authorized corporate SharePoint site URL.",
                    [Parameter = "p_SharePointSiteUrl", Value = CleanUrl]
                )
            else if CleanList = "" then
                error Error.Record(
                    "Configuration.InvalidListName",
                    "p_SharePointListName cannot be blank.",
                    [Parameter = "p_SharePointListName"]
                )
            else
                true,

        // Connect using native SharePoint Online connector (Implementation 2.0, ApiVersion 15)
        Source = if ValidateInputs then SharePoint.Tables(CleanUrl, [Implementation = "2.0", ApiVersion = 15]) else null,
        
        // Verify list exists before indexing to provide a clear diagnostic error
        MatchingLists = Table.SelectRows(Source, each [Title] = CleanList),
        TargetList = 
            if Table.IsEmpty(MatchingLists) then
                error Error.Record(
                    "SharePoint.ListNotFound",
                    "The SharePoint list '" & CleanList & "' was not found at '" & CleanUrl & "'. Available lists: " & Text.Combine(Source[Title], ", "),
                    [SiteUrl = CleanUrl, RequestedList = CleanList]
                )
            else
                MatchingLists{0}[Items]
    in
        TargetList
in
    fnFetchList
