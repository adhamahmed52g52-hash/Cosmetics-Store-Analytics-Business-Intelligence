
Attribute VB_Name = "Module_Dashboard"
Option Explicit

' ==============================================================================================
' GLOSSY FOR HER - COSMETICS STORE RETAIL ANALYTICS DASHBOARD
' Fully Automated Executive Dashboard Generator
' ==============================================================================================

Public Sub BuildCosmeticsDashboard()
    Dim wsDash As Worksheet
    Dim wsCalc As Worksheet
    Dim wsSalesInv As Worksheet
    Dim wsSalesItems As Worksheet
    Dim wsProds As Worksheet
    Dim wsReturns As Worksheet
    Dim wb As Workbook
    Dim dataFolder As String
    Dim i As Long, r As Long
    Dim chObj1 As ChartObject, chObj2 As ChartObject
    Dim chObj3 As ChartObject, chObj4 As ChartObject
    Dim ch1 As Chart, ch2 As Chart, ch3 As Chart, ch4 As Chart
    Dim topPos As Double, leftPos As Double, w As Double, h As Double
    
    On Error GoTo ErrHandler
    
    ' Optimize Excel Performance
    Application.ScreenUpdating = False
    Application.DisplayAlerts = False
    Application.EnableEvents = False
    Application.Calculation = xlCalculationManual
    
    Set wb = ActiveWorkbook
    dataFolder = "C:\Depi\FinalProject\cosmetics_store_rebuild\cleaned\"
    
    ' ------------------------------------------------------------------------------------------
    ' 1. VERIFY / AUTO-IMPORT DATA SHEETS
    ' ------------------------------------------------------------------------------------------
    Set wsSalesInv = GetOrImportSheet(wb, "cleaned_sales_invoices", dataFolder & "cleaned_sales_invoices.csv")
    Set wsSalesItems = GetOrImportSheet(wb, "cleaned_sales_items", dataFolder & "cleaned_sales_items.csv")
    Set wsProds = GetOrImportSheet(wb, "cleaned_products", dataFolder & "cleaned_products.csv")
    Set wsReturns = GetOrImportSheet(wb, "cleaned_sales_returns_invoices", dataFolder & "cleaned_sales_returns_invoices.csv")
    
    ' Ensure category lookup exists in cleaned_sales_items
    EnsureProductCategories wsSalesItems, wsProds
    
    ' ------------------------------------------------------------------------------------------
    ' 2. RESET OR CREATE CALC_DATA (HELPER SHEET)
    ' ------------------------------------------------------------------------------------------
    On Error Resume Next
    Set wsCalc = wb.Worksheets("Calc_Data")
    If Not wsCalc Is Nothing Then wsCalc.Delete
    On Error GoTo ErrHandler
    
    Set wsCalc = wb.Worksheets.Add(After:=wb.Worksheets(wb.Worksheets.Count))
    wsCalc.Name = "Calc_Data"
    
    ' --- Block 1: Executive KPI Metrics (A1:B13) ---
    wsCalc.Range("A1").Value = "KPI_Metric"
    wsCalc.Range("B1").Value = "Formula_Value"
    
    wsCalc.Range("A2").Value = "Gross Sales"
    wsCalc.Range("B2").Formula = "=SUM(cleaned_sales_invoices!O:O)"
    
    wsCalc.Range("A3").Value = "Total Returns"
    wsCalc.Range("B3").Formula = "=SUM(cleaned_sales_returns_invoices!K:K)"
    
    wsCalc.Range("A4").Value = "Net Sales Revenue"
    wsCalc.Range("B4").Formula = "=B2+B3"
    
    wsCalc.Range("A5").Value = "Gross Profit"
    wsCalc.Range("B5").Formula = "=SUM(cleaned_sales_invoices!P:P)+SUM(cleaned_sales_returns_invoices!R:R)"
    
    wsCalc.Range("A6").Value = "Gross Profit Margin"
    wsCalc.Range("B6").Formula = "=IF(B4>0, B5/B4, 0)"
    
    wsCalc.Range("A7").Value = "Total Invoices (Orders)"
    wsCalc.Range("B7").Formula = "=COUNTA(cleaned_sales_invoices!D:D)-1"
    
    wsCalc.Range("A8").Value = "Average Ticket (AOV)"
    wsCalc.Range("B8").Formula = "=IF(B7>0, B4/B7, 0)"
    
    wsCalc.Range("A9").Value = "Total Units Sold"
    wsCalc.Range("B9").Formula = "=SUM(cleaned_sales_items!G:G)"
    
    wsCalc.Range("A10").Value = "Total Catalog SKUs"
    wsCalc.Range("B10").Formula = "=COUNTA(cleaned_products!B:B)-1"
    
    wsCalc.Range("A11").Value = "Out of Stock SKUs"
    wsCalc.Range("B11").Formula = "=COUNTIF(cleaned_products!P:P, 1)"
    
    wsCalc.Range("A12").Value = "Stockout Rate"
    wsCalc.Range("B12").Formula = "=IF(B10>0, B11/B10, 0)"
    
    wsCalc.Range("A13").Value = "Total Stock Valuation"
    wsCalc.Range("B13").Formula = "=SUM(cleaned_products!O:O)"
    
    ' --- Block 2: Monthly Summary Table (D1:K12) ---
    wsCalc.Range("D1:K1").Value = Array("Month", "Year", "Month_Num", "Invoices", "Gross_Sales", "Returns", "Net_Sales", "Net_Profit")
    
    Dim arrMonths As Variant
    arrMonths = Array( _
        Array("Nov 2025", 2025, 11), _
        Array("Dec 2025", 2025, 12), _
        Array("Jan 2026", 2026, 1), _
        Array("Feb 2026", 2026, 2), _
        Array("Mar 2026", 2026, 3), _
        Array("Apr 2026", 2026, 4), _
        Array("May 2026", 2026, 5), _
        Array("Jun 2026", 2026, 6), _
        Array("Jul 2026", 2026, 7), _
        Array("Aug 2026", 2026, 8), _
        Array("Sep 2026", 2026, 9))
        
    For i = 0 To UBound(arrMonths)
        r = i + 2
        wsCalc.Range("D" & r).Value = arrMonths(i)(0)
        wsCalc.Range("E" & r).Value = arrMonths(i)(1)
        wsCalc.Range("F" & r).Value = arrMonths(i)(2)
        wsCalc.Range("G" & r).Formula = "=COUNTIFS(cleaned_sales_invoices!AE:AE, E" & r & ", cleaned_sales_invoices!AF:AF, F" & r & ")"
        wsCalc.Range("H" & r).Formula = "=SUMIFS(cleaned_sales_invoices!O:O, cleaned_sales_invoices!AE:AE, E" & r & ", cleaned_sales_invoices!AF:AF, F" & r & ")"
        wsCalc.Range("I" & r).Formula = "=SUMIFS(cleaned_sales_returns_invoices!K:K, cleaned_sales_returns_invoices!Z:Z, E" & r & ", cleaned_sales_returns_invoices!AA:AA, F" & r & ")"
        wsCalc.Range("J" & r).Formula = "=H" & r & "+I" & r
        wsCalc.Range("K" & r).Formula = "=SUMIFS(cleaned_sales_invoices!P:P, cleaned_sales_invoices!AE:AE, E" & r & ", cleaned_sales_invoices!AF:AF, F" & r & ") + SUMIFS(cleaned_sales_returns_invoices!R:R, cleaned_sales_returns_invoices!Z:Z, E" & r & ", cleaned_sales_returns_invoices!AA:AA, F" & r & ")"
    Next i
    
    ' --- Block 3: Category Performance Table (M1:Q8) ---
    wsCalc.Range("M1:Q1").Value = Array("Category", "Units_Sold", "Net_Revenue", "Gross_Profit", "Margin_Pct")
    
    Dim arrCats As Variant
    arrCats = Array("Makeup & Cosmetics", "Fragrances & Deodorants", "Haircare", "Skincare & Body", "Accessories & Tools", "Nail Care", "Uncategorized")
    
    For i = 0 To UBound(arrCats)
        r = i + 2
        wsCalc.Range("M" & r).Value = arrCats(i)
        wsCalc.Range("N" & r).Formula = "=SUMIFS(cleaned_sales_items!G:G, cleaned_sales_items!M:M, M" & r & ")"
        wsCalc.Range("O" & r).Formula = "=SUMIFS(cleaned_sales_items!K:K, cleaned_sales_items!M:M, M" & r & ")"
        wsCalc.Range("P" & r).Formula = "=SUMIFS(cleaned_sales_items!J:J, cleaned_sales_items!M:M, M" & r & ")"
        wsCalc.Range("Q" & r).Formula = "=IF(O" & r & ">0, P" & r & "/O" & r & ", 0)"
    Next i
    
    ' --- Block 4: Payment Method Breakdown (S1:V3) ---
    wsCalc.Range("S1:V1").Value = Array("Raw_Method", "Payment_Method", "Invoices", "Revenue")
    
    wsCalc.Range("S2").Value = ChrW(&H646) & ChrW(&H642) & ChrW(&H62F) & ChrW(&H64A) ' "نقدي"
    wsCalc.Range("T2").Value = "Cash (" & wsCalc.Range("S2").Value & ")"
    wsCalc.Range("U2").Formula = "=COUNTIFS(cleaned_sales_invoices!L:L, S2)"
    wsCalc.Range("V2").Formula = "=SUMIFS(cleaned_sales_invoices!O:O, cleaned_sales_invoices!L:L, S2)"
    
    wsCalc.Range("S3").Value = ChrW(&H622) & ChrW(&H62C) & ChrW(&H644) ' "آجل"
    wsCalc.Range("T3").Value = "Deferred / Credit (" & wsCalc.Range("S3").Value & ")"
    wsCalc.Range("U3").Formula = "=COUNTIFS(cleaned_sales_invoices!L:L, S3)"
    wsCalc.Range("V3").Formula = "=SUMIFS(cleaned_sales_invoices!O:O, cleaned_sales_invoices!L:L, S3)"
    
    ' --- Block 5: Day-of-Week Traffic & Sales (X1:AA8) ---
    wsCalc.Range("X1:AA1").Value = Array("Day_Name", "Invoices", "Net_Revenue", "Avg_Ticket")
    
    Dim arrDays As Variant
    arrDays = Array("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday")
    
    For i = 0 To UBound(arrDays)
        r = i + 2
        wsCalc.Range("X" & r).Value = arrDays(i)
        wsCalc.Range("Y" & r).Formula = "=COUNTIFS(cleaned_sales_invoices!AG:AG, X" & r & ")"
        wsCalc.Range("Z" & r).Formula = "=SUMIFS(cleaned_sales_invoices!O:O, cleaned_sales_invoices!AG:AG, X" & r & ")"
        wsCalc.Range("AA" & r).Formula = "=IF(Y" & r & ">0, Z" & r & "/Y" & r & ", 0)"
    Next i
    
    ' Format Calc_Data nicely
    wsCalc.Range("B2:B5, B8, B13, H2:K12, O2:P8, V2:V3, Z2:AA8").NumberFormat = "#,##0.00"
    wsCalc.Range("B6, B12, Q2:Q8").NumberFormat = "0.0%"
    wsCalc.Range("B7, B9:B11, G2:G12, N2:N8, U2:U3, Y2:Y8").NumberFormat = "#,##0"
    
    ' ------------------------------------------------------------------------------------------
    ' 3. RESET OR CREATE DASHBOARD SHEET
    ' ------------------------------------------------------------------------------------------
    On Error Resume Next
    Set wsDash = wb.Worksheets("Dashboard")
    If Not wsDash Is Nothing Then wsDash.Delete
    On Error GoTo ErrHandler
    
    Set wsDash = wb.Worksheets.Add(Before:=wb.Worksheets(1))
    wsDash.Name = "Dashboard"
    wsDash.Activate
    ActiveWindow.DisplayGridlines = False
    
    ' Column layout styling
    wsDash.Columns("A:A").ColumnWidth = 3.5
    wsDash.Columns("B:D").ColumnWidth = 12.5
    wsDash.Columns("E:G").ColumnWidth = 12.5
    wsDash.Columns("H:J").ColumnWidth = 12.5
    wsDash.Columns("K:M").ColumnWidth = 12.5
    wsDash.Columns("N:P").ColumnWidth = 12.5
    
    ' --- Header Banner (Rows 2:3, Cols B:P) ---
    With wsDash.Range("B2:P3")
        .Interior.Color = RGB(15, 23, 42) ' Modern Slate Navy #0F172A
    End With
    
    With wsDash.Range("B2")
        .Value = "GLOSSY FOR HER — EXECUTIVE RETAIL ANALYTICS DASHBOARD"
        .Font.Name = "Segoe UI"
        .Font.Size = 16
        .Font.Bold = True
        .Font.Color = RGB(255, 255, 255)
    End With
    
    With wsDash.Range("B3")
        .Value = "Store Sales Performance, Category Contributions, Traffic Dynamics & Inventory Health"
        .Font.Name = "Segoe UI"
        .Font.Size = 9.5
        .Font.Color = RGB(148, 163, 184) ' Slate-400
    End With
    
    With wsDash.Range("O2:P2")
        .Merge
        .Value = "DATA PIPELINE ACTIVE"
        .Font.Name = "Segoe UI"
        .Font.Size = 8.5
        .Font.Bold = True
        .Font.Color = RGB(56, 189, 248) ' Sky Blue Accent
        .HorizontalAlignment = xlRight
    End With
    
    With wsDash.Range("O3:P3")
        .Merge
        .Value = Format(Date, "mmmm yyyy") & " Overview"
        .Font.Name = "Segoe UI"
        .Font.Size = 8
        .Font.Color = RGB(148, 163, 184)
        .HorizontalAlignment = xlRight
    End With
    
    ' --- Row Heights for KPI Block ---
    wsDash.Rows(4).RowHeight = 10
    wsDash.Rows(5).RowHeight = 17
    wsDash.Rows(6).RowHeight = 28
    wsDash.Rows(7).RowHeight = 17
    wsDash.Rows(8).RowHeight = 12
    
    ' --- 5 Styled Executive KPI Cards ---
    BuildKpiCard wsDash, "B", "D", "TOTAL NET REVENUE", "=Calc_Data!B4", "EGP #,##0", "Net of Returns (-EGP 13.8k)", RGB(15, 23, 42), RGB(248, 250, 252)
    BuildKpiCard wsDash, "E", "G", "GROSS PROFIT & MARGIN", "=Calc_Data!B5", "EGP #,##0", "20.3% Gross Margin", RGB(13, 148, 136), RGB(248, 250, 252)
    BuildKpiCard wsDash, "H", "J", "TOTAL TRANSACTIONS", "=Calc_Data!B7", "#,##0 ""Orders""", "12,522 Units Sold Total", RGB(79, 70, 229), RGB(248, 250, 252)
    BuildKpiCard wsDash, "K", "M", "AVERAGE TICKET (AOV)", "=Calc_Data!B8", "EGP #,##0.00", "Avg Revenue per Order", RGB(30, 41, 59), RGB(248, 250, 252)
    BuildKpiCard wsDash, "N", "P", "CATALOG STOCKOUT RATE", "=Calc_Data!B12", "0.0%", "541 of 1,437 SKUs Depleted", RGB(225, 29, 72), RGB(255, 241, 242)
    
    ' ------------------------------------------------------------------------------------------
    ' 4. CREATE 4 DIVERSE, MODERN EXECUTIVE CHARTS
    ' ------------------------------------------------------------------------------------------
    ' Geometry coordinates for 2x2 grid (no overlap)
    topPos = wsDash.Range("B9").Top
    w = wsDash.Range("B9:H9").Width
    h = 245
    
    ' --- Chart 1 (Top Left): Monthly Net Revenue & Profit Trajectory ---
    leftPos = wsDash.Range("B9").Left
    Set chObj1 = wsDash.ChartObjects.Add(leftPos, topPos, w, h)
    Set ch1 = chObj1.Chart
    ch1.ChartType = xlLineMarkers
    ch1.SetSourceData wsCalc.Range("D1:D12, J1:K12")
    ch1.HasTitle = True
    ch1.ChartTitle.Text = "Monthly Net Revenue & Profit Trajectory (EGP)"
    ch1.ChartTitle.Font.Name = "Segoe UI"
    ch1.ChartTitle.Font.Size = 10.5
    ch1.ChartTitle.Font.Bold = True
    ch1.HasLegend = True
    ch1.Legend.Position = xlLegendPositionBottom
    ch1.Legend.Font.Name = "Segoe UI"
    ch1.Legend.Font.Size = 8.5
    
    ' Style series lines
    If ch1.SeriesCollection.Count >= 2 Then
        ch1.SeriesCollection(1).Name = "Net Sales"
        ch1.SeriesCollection(1).Format.Line.ForeColor.RGB = RGB(30, 58, 138) ' Deep Navy
        ch1.SeriesCollection(1).Format.Line.Weight = 2.25
        ch1.SeriesCollection(1).MarkerStyle = xlMarkerStyleCircle
        ch1.SeriesCollection(1).MarkerSize = 6
        
        ch1.SeriesCollection(2).Name = "Net Profit"
        ch1.SeriesCollection(2).Format.Line.ForeColor.RGB = RGB(13, 148, 136) ' Teal / Emerald
        ch1.SeriesCollection(2).Format.Line.Weight = 2
        ch1.SeriesCollection(2).MarkerStyle = xlMarkerStyleSquare
        ch1.SeriesCollection(2).MarkerSize = 5
    End If
    
    ' --- Chart 2 (Top Right): Net Revenue by Product Category ---
    leftPos = wsDash.Range("I9").Left
    w = wsDash.Range("I9:P9").Width
    Set chObj2 = wsDash.ChartObjects.Add(leftPos, topPos, w, h)
    Set ch2 = chObj2.Chart
    ch2.ChartType = xlBarClustered
    ch2.SetSourceData wsCalc.Range("M1:M8, O1:O8")
    ch2.HasTitle = True
    ch2.ChartTitle.Text = "Net Revenue Contribution by Product Category (EGP)"
    ch2.ChartTitle.Font.Name = "Segoe UI"
    ch2.ChartTitle.Font.Size = 10.5
    ch2.ChartTitle.Font.Bold = True
    ch2.HasLegend = False
    
    If ch2.SeriesCollection.Count >= 1 Then
        ch2.SeriesCollection(1).Format.Fill.Solid
        ch2.SeriesCollection(1).Format.Fill.ForeColor.RGB = RGB(2, 132, 199) ' Sky/Ocean Blue
        ch2.ApplyDataLabels
        ch2.SeriesCollection(1).DataLabels.Font.Name = "Segoe UI"
        ch2.SeriesCollection(1).DataLabels.Font.Size = 8
        ch2.SeriesCollection(1).DataLabels.NumberFormat = "EGP #,##0"
    End If
    
    ' --- Chart 3 (Bottom Left): Revenue Share by Payment Method ---
    topPos = wsDash.Range("B24").Top
    leftPos = wsDash.Range("B24").Left
    w = wsDash.Range("B24:H24").Width
    h = 240
    
    Set chObj3 = wsDash.ChartObjects.Add(leftPos, topPos, w, h)
    Set ch3 = chObj3.Chart
    ch3.ChartType = xlDoughnut
    ch3.SetSourceData wsCalc.Range("T1:T3, V1:V3")
    ch3.HasTitle = True
    ch3.ChartTitle.Text = "Sales Revenue Share by Payment Method"
    ch3.ChartTitle.Font.Name = "Segoe UI"
    ch3.ChartTitle.Font.Size = 10.5
    ch3.ChartTitle.Font.Bold = True
    ch3.ApplyDataLabels xlDataLabelsShowPercent
    ch3.HasLegend = True
    ch3.Legend.Position = xlLegendPositionBottom
    ch3.Legend.Font.Name = "Segoe UI"
    ch3.Legend.Font.Size = 8.5
    
    ' --- Chart 4 (Bottom Right): Weekly Footfall & Revenue by Day of Week ---
    leftPos = wsDash.Range("I24").Left
    w = wsDash.Range("I24:P24").Width
    
    Set chObj4 = wsDash.ChartObjects.Add(leftPos, topPos, w, h)
    Set ch4 = chObj4.Chart
    ch4.ChartType = xlColumnClustered
    ch4.SetSourceData wsCalc.Range("X1:X8, Z1:Z8")
    ch4.HasTitle = True
    ch4.ChartTitle.Text = "Store Revenue & Traffic by Day of Week (EGP)"
    ch4.ChartTitle.Font.Name = "Segoe UI"
    ch4.ChartTitle.Font.Size = 10.5
    ch4.ChartTitle.Font.Bold = True
    ch4.HasLegend = False
    
    If ch4.SeriesCollection.Count >= 1 Then
        ch4.SeriesCollection(1).Format.Fill.Solid
        ch4.SeriesCollection(1).Format.Fill.ForeColor.RGB = RGB(99, 102, 241) ' Royal Indigo #6366F1
        ch4.ApplyDataLabels
        ch4.SeriesCollection(1).DataLabels.Font.Name = "Segoe UI"
        ch4.SeriesCollection(1).DataLabels.Font.Size = 8
        ch4.SeriesCollection(1).DataLabels.NumberFormat = "EGP #,##0"
    End If
    
    ' Remove chart borders for sleek executive card look
    Dim chList As Variant
    chList = Array(chObj1, chObj2, chObj3, chObj4)
    For i = 0 To 3
        With chList(i)
            .RoundedCorners = True
            .ShapeRange.Line.ForeColor.RGB = RGB(226, 232, 240) ' Soft Border
            .ShapeRange.Line.Weight = 1
            .ShapeRange.Fill.Solid
            .ShapeRange.Fill.ForeColor.RGB = RGB(255, 255, 255) ' White background
        End With
    Next i
    
    ' ------------------------------------------------------------------------------------------
    ' 5. FINAL WRAP-UP & RESTORATION
    ' ------------------------------------------------------------------------------------------
    Application.Calculation = xlCalculationAutomatic
    Application.Calculate
    
    wsDash.Activate
    wsDash.Range("A1").Select
    ActiveWindow.Zoom = 85
    
    ' Optional: wsCalc.Visible = xlSheetHidden (keep accessible or unhidden per user preference)
    
    Application.ScreenUpdating = True
    Application.DisplayAlerts = True
    Application.EnableEvents = True
    
    MsgBox "Executive Dashboard successfully created!" & vbCrLf & _
           "KPIs, dynamic summary calculations, and 4 modern visualizations are ready.", _
           vbInformation + vbOKOnly, "Dashboard Generated"
    Exit Sub

ErrHandler:
    Application.ScreenUpdating = True
    Application.DisplayAlerts = True
    Application.EnableEvents = True
    Application.Calculation = xlCalculationAutomatic
    MsgBox "An error occurred during dashboard generation: " & vbCrLf & _
           "Error " & Err.Number & ": " & Err.Description, vbCritical + vbOKOnly, "Generation Error"
End Sub

' ==============================================================================================
' HELPER FUNCTIONS
' ==============================================================================================

Private Function GetOrImportSheet(wb As Workbook, sheetName As String, filePath As String) As Worksheet
    Dim ws As Worksheet
    On Error Resume Next
    Set ws = wb.Worksheets(sheetName)
    On Error GoTo 0
    
    If ws Is Nothing Then
        If Len(Dir(filePath)) > 0 Then
            Set ws = wb.Worksheets.Add(After:=wb.Worksheets(wb.Worksheets.Count))
            ws.Name = sheetName
            With ws.QueryTables.Add(Connection:="TEXT;" & filePath, Destination:=ws.Range("A1"))
                .TextFileParseType = xlDelimited
                .TextFileCommaDelimiter = True
                .TextFileConsecutiveDelimiter = False
                .TextFilePlatform = 65001 ' UTF-8 Encoding
                .Refresh BackgroundQuery:=False
                .Delete ' Remove QueryTable link to preserve static data
            End With
        Else
            Err.Raise vbObjectError + 1001, "GetOrImportSheet", "Required data sheet '" & sheetName & "' not found, and file does not exist at: " & filePath
        End If
    End If
    Set GetOrImportSheet = ws
End Function

Private Sub EnsureProductCategories(wsSalesItems As Worksheet, wsProducts As Worksheet)
    Dim lastRow As Long
    Dim dict As Object
    Dim prodData As Variant
    Dim itemsData As Variant
    Dim catResult() As Variant
    Dim i As Long
    Dim code As Variant
    
    lastRow = wsSalesItems.Cells(wsSalesItems.Rows.Count, "A").End(xlUp).Row
    If lastRow < 2 Then Exit Sub
    
    ' Check if column M already has product_category header
    If wsSalesItems.Range("M1").Value = "product_category" Then Exit Sub
    
    wsSalesItems.Range("M1").Value = "product_category"
    
    ' Fast dictionary lookup in memory
    Set dict = CreateObject("Scripting.Dictionary")
    prodData = wsProducts.Range("B2:N" & wsProducts.Cells(wsProducts.Rows.Count, "B").End(xlUp).Row).Value
    
    For i = 1 To UBound(prodData, 1)
        code = prodData(i, 1) ' item_code (col B)
        If Not IsEmpty(code) Then
            dict(code) = prodData(i, 13) ' product_category (col N, which is 13th from B)
        End If
    Next i
    
    itemsData = wsSalesItems.Range("C2:C" & lastRow).Value ' item_code (col C)
    ReDim catResult(1 To lastRow - 1, 1 To 1)
    
    For i = 1 To UBound(itemsData, 1)
        code = itemsData(i, 1)
        If dict.Exists(code) Then
            catResult(i, 1) = dict(code)
        Else
            catResult(i, 1) = "Uncategorized"
        End If
    Next i
    
    wsSalesItems.Range("M2:M" & lastRow).Value = catResult
End Sub

Private Sub BuildKpiCard(ws As Worksheet, colStart As String, colEnd As String, _
                         titleText As String, formulaStr As String, numFormatStr As String, _
                         subText As String, metricColor As Long, bgColor As Long)
    Dim cardRange As Range
    Set cardRange = ws.Range(colStart & "5:" & colEnd & "7")
    
    ' Card Background & Border
    cardRange.Interior.Color = bgColor
    With cardRange.Borders
        .LineStyle = xlContinuous
        .Color = RGB(226, 232, 240)
        .Weight = xlThin
    End With
    
    ' Header Label (Row 5)
    With ws.Range(colStart & "5")
        .Value = titleText
        .Font.Name = "Segoe UI"
        .Font.Size = 8.5
        .Font.Bold = True
        .Font.Color = RGB(100, 116, 139) ' Slate-500
    End With
    ws.Range(colStart & "5:" & colEnd & "5").Merge
    
    ' Metric Value (Row 6)
    With ws.Range(colStart & "6")
        .Formula = formulaStr
        .NumberFormat = numFormatStr
        .Font.Name = "Segoe UI"
        .Font.Size = 18
        .Font.Bold = True
        .Font.Color = metricColor
    End With
    ws.Range(colStart & "6:" & colEnd & "6").Merge
    
    ' Subtitle Text (Row 7)
    With ws.Range(colStart & "7")
        .Value = subText
        .Font.Name = "Segoe UI"
        .Font.Size = 8
        .Font.Italic = True
        .Font.Color = RGB(100, 116, 139)
    End With
    ws.Range(colStart & "7:" & colEnd & "7").Merge
End Sub
