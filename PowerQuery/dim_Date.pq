/*
    =============================================================================
    Table Query: dim_Date
    Description: Generates an enterprise calendar dimension.
                 Fiscal year start month is configurable via parameter pFiscalYearStartMonth
                 (awaiting formal business confirmation).
    Author: Senior Power BI Architect & Data Engineer
    =============================================================================
*/

let
    // Configuration Parameters (Configurable, awaiting business confirmation)
    // p_FiscalYearStartMonth: 1 = January, 4 = April, 7 = July, 10 = October
    FiscalYearStartMonth = if (try p_FiscalYearStartMonth otherwise null) = null then 1 else p_FiscalYearStartMonth,
    
    StartDate = #date(2021, 1, 1),
    EndDate = #date(Date.Year(DateTime.Date(DateTime.LocalNow())) + 1, 12, 31),
    
    // Generate Contiguous Date List
    DayCount = Duration.Days(EndDate - StartDate) + 1,
    DateList = List.Dates(StartDate, DayCount, #duration(1, 0, 0, 0)),
    TableFromList = Table.FromList(DateList, Splitter.SplitByNothing(), {"Date"}, null, ExtraValues.Error),
    ChangedType = Table.TransformColumnTypes(TableFromList, {{"Date", type date}}),
    
    // Core Temporal Attributes
    AddDateKey = Table.AddColumn(ChangedType, "Date_Key", each Date.Year([Date]) * 10000 + Date.Month([Date]) * 100 + Date.Day([Date]), Int64.Type),
    AddYear = Table.AddColumn(AddDateKey, "Year", each Date.Year([Date]), Int64.Type),
    AddQuarterNo = Table.AddColumn(AddYear, "Quarter_Number", each Date.QuarterOfYear([Date]), Int64.Type),
    AddQuarter = Table.AddColumn(AddQuarterNo, "Quarter", each "Q" & Text.From(Date.QuarterOfYear([Date])), type text),
    AddYearQuarter = Table.AddColumn(AddQuarter, "Year_Quarter", each Text.From(Date.Year([Date])) & "-Q" & Text.From(Date.QuarterOfYear([Date])), type text),
    AddMonthNo = Table.AddColumn(AddYearQuarter, "Month_Number", each Date.Month([Date]), Int64.Type),
    AddMonthName = Table.AddColumn(AddMonthNo, "Month_Name", each Date.MonthName([Date]), type text),
    AddMonthShort = Table.AddColumn(AddMonthName, "Month_Short", each Text.Start(Date.MonthName([Date]), 3), type text),
    AddYearMonth = Table.AddColumn(AddMonthShort, "Year_Month", each Text.From(Date.Year([Date])) & "-" & Text.PadStart(Text.From(Date.Month([Date])), 2, "0"), type text),
    AddDayOfMonth = Table.AddColumn(AddYearMonth, "Day_of_Month", each Date.Day([Date]), Int64.Type),
    AddDayOfWeekNo = Table.AddColumn(AddDayOfMonth, "Day_of_Week_Number", each Date.DayOfWeek([Date], Day.Monday) + 1, Int64.Type),
    AddDayOfWeekName = Table.AddColumn(AddDayOfWeekNo, "Day_of_Week_Name", each Date.DayOfWeekName([Date]), type text),
    
    // Business Day Attributes
    AddIsWeekend = Table.AddColumn(AddDayOfWeekName, "Is_Weekend", each if [Day_of_Week_Number] >= 6 then true else false, type logical),
    AddIsWorkday = Table.AddColumn(AddIsWeekend, "Is_Workday", each not [Is_Weekend], type logical),
    
    // Fiscal Year Calculations (Driven by configurable start month)
    AddFiscalYear = Table.AddColumn(AddIsWorkday, "Fiscal_Year", each 
        if [Month_Number] >= FiscalYearStartMonth then 
            "FY" & Text.End(Text.From([Year]), 2) & "-" & Text.End(Text.From([Year] + 1), 2)
        else 
            "FY" & Text.End(Text.From([Year] - 1), 2) & "-" & Text.End(Text.From([Year]), 2), type text),
            
    AddFiscalQuarter = Table.AddColumn(AddFiscalYear, "Fiscal_Quarter", each 
        "FQ" & Text.From(Number.IntegerDivide(Number.Mod([Month_Number] - FiscalYearStartMonth + 12, 12), 3) + 1), type text),
        
    // Dynamic Offsets
    TodayDate = DateTime.Date(DateTime.LocalNow()),
    AddDayOffset = Table.AddColumn(AddFiscalQuarter, "Day_Offset", each Duration.Days([Date] - TodayDate), Int64.Type),
    AddMonthOffset = Table.AddColumn(AddDayOffset, "Month_Offset", each 
        (Date.Year([Date]) - Date.Year(TodayDate)) * 12 + (Date.Month([Date]) - Date.Month(TodayDate)), Int64.Type),
    AddYearOffset = Table.AddColumn(AddMonthOffset, "Year_Offset", each Date.Year([Date]) - Date.Year(TodayDate), Int64.Type),
    
    // Relative Period Flags
    AddIsCurrentMonth = Table.AddColumn(AddYearOffset, "Is_Current_Month", each [Month_Offset] = 0, type logical),
    AddIsCurrentYear = Table.AddColumn(AddIsCurrentMonth, "Is_Current_Year", each [Year_Offset] = 0, type logical),
    AddIsPast = Table.AddColumn(AddIsCurrentYear, "Is_Past", each [Date] < TodayDate, type logical),
    AddIsFuture = Table.AddColumn(AddIsPast, "Is_Future", each [Date] > TodayDate, type logical)
in
    AddIsFuture
