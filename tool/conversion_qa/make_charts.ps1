# Authors the chart / note / SmartArt fixtures in test_assets/conversion with Word and PowerPoint COM:
#   docx_charts.docx  footnotes (2) + an endnote, a clustered column chart, a pie chart, a SmartArt vertical list
#   pptx_charts.pptx  a line chart and a SmartArt basic process
# Chart data is typed into each chart's embedded workbook (Excel opens briefly). SmartArt layouts are picked by id, so
# a localised Office works too. Then export the reference PDFs with office_render.ps1.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/conversion_qa/make_charts.ps1
$ErrorActionPreference = 'Stop'
# Word is busy for a moment after a chart's data workbook closes and rejects calls (RPC_E_CALL_REJECTED): an OLE
# message filter retries them instead of failing.
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
[ComImport, Guid("00000016-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IOleMessageFilter {
  [PreserveSig] int HandleInComingCall(int t, IntPtr h, int ms, IntPtr i);
  [PreserveSig] int RetryRejectedCall(IntPtr h, int ms, int t);
  [PreserveSig] int MessagePending(IntPtr h, int ms, int t);
}
public class RetryFilter : IOleMessageFilter {
  [DllImport("ole32.dll")] static extern int CoRegisterMessageFilter(IOleMessageFilter n, out IOleMessageFilter o);
  public static void Register() { IOleMessageFilter o; CoRegisterMessageFilter(new RetryFilter(), out o); }
  public static void Revoke() { IOleMessageFilter o; CoRegisterMessageFilter(null, out o); }
  public int HandleInComingCall(int t, IntPtr h, int ms, IntPtr i) { return 0; }
  public int RetryRejectedCall(IntPtr h, int ms, int t) { return t == 2 && ms < 60000 ? 200 : -1; }
  public int MessagePending(IntPtr h, int ms, int t) { return 2; }
}
'@
[RetryFilter]::Register()
$out = [IO.Path]::GetFullPath("$PSScriptRoot/../../test_assets/conversion")

function Set-ChartData($chart, [object[][]]$rows) {
  $chart.ChartData.Activate()
  $wb = $null
  for ($i = 0; $i -lt 40 -and -not $wb; $i++) { Start-Sleep -Milliseconds 250; try { $wb = $chart.ChartData.Workbook } catch { } }  # opens asynchronously
  if (-not $wb) { throw 'chart data workbook did not open' }
  $ws = $wb.Worksheets.Item(1)
  for ($r = 0; $r -lt $rows.Length; $r++) { for ($c = 0; $c -lt $rows[$r].Length; $c++) { $ws.Range([string][char](65 + $c) + ($r + 1)).Formula = [string]$rows[$r][$c] } }  # a late-bound Int32 Value2 is refused
  $last = [string][char](64 + $rows[0].Length) + $rows.Length
  if ($ws.ListObjects.Count -gt 0) { $ws.ListObjects.Item(1).Resize($ws.Range("A1:$last")) }
  $chart.SetSourceData("='$($ws.Name)'!A1:$last")
  $wb.Close()
  $chart.Refresh()
}

function Get-Layout($app, [string]$suffix) { foreach ($l in $app.SmartArtLayouts) { if ($l.Id.EndsWith($suffix)) { return $l } }; throw "no SmartArt layout $suffix" }

function Set-Nodes($smart, [string[]]$texts) {
  $nodes = $smart.AllNodes
  while ($nodes.Count -gt $texts.Length) { $nodes.Item($nodes.Count).Delete() }
  while ($nodes.Count -lt $texts.Length) { [void]$smart.AllNodes.Add() }
  for ($i = 0; $i -lt $texts.Length; $i++) { $smart.AllNodes.Item($i + 1).TextFrame2.TextRange.Text = $texts[$i] }
}

$word = New-Object -ComObject Word.Application
$word.Visible = $false; $word.DisplayAlerts = 0
try {
  $doc = $word.Documents.Add()
  $doc.PageSetup.PaperSize = 7  # wdPaperA4
  $doc.Styles.Item(-1).Font.Name = 'Calibri'; $doc.Styles.Item(-1).Font.Size = 11  # Normal
  $end = { $r = $doc.Content; $r.Collapse(0); $r }
  $r = & $end; $r.InsertAfter('Charts, notes and diagrams'); $r.Font.Bold = 1; $r.Font.Size = 16; $r.InsertParagraphAfter()
  $r = & $end; $r.InsertAfter('Revenue grew in every region this quarter, led by the north. Margins held steady across the year.'); $r.Font.Bold = 0; $r.Font.Size = 11; $r.InsertParagraphAfter()
  foreach ($w in @(@('quarter', 'Quarter ending 30 June, unaudited figures.', 'f'), @('north', 'The northern region includes two new stores.', 'f'), @('year', 'See the annual report for the full breakdown.', 'e'))) {
    $f = $doc.Content; [void]$f.Find.Execute($w[0]); $f.Collapse(0)
    if ($w[2] -eq 'f') { $n = $doc.Footnotes.Add($f) } else { $n = $doc.Endnotes.Add($f) }
    $n.Range.Text = $w[1]
  }
  $r = & $end; $col = $doc.InlineShapes.AddChart2(-1, 51, $r).Chart  # xlColumnClustered
  Set-ChartData $col @(@('', '2024', '2025'), @('North', 120, 150), @('South', 90, 80), @('East', 60, 110), @('West', 100, 130))
  $col.HasTitle = $true; $col.ChartTitle.Text = 'Sales by region'
  $r = & $end; $r.InsertParagraphAfter(); $r = & $end; $r.InsertAfter('Share of revenue by product line:'); $r.InsertParagraphAfter()
  $r = & $end; $pie = $doc.InlineShapes.AddChart2(-1, 5, $r).Chart  # xlPie
  Set-ChartData $pie @(@('', 'Share'), @('Scanner', 45), @('Converter', 30), @('Editor', 25))
  $pie.HasTitle = $true; $pie.ChartTitle.Text = 'Product mix'
  $r = & $end; $r.InsertParagraphAfter(); $r = & $end; $r.InsertAfter('Next steps:'); $r.InsertParagraphAfter()
  $r = & $end; $sa = $doc.InlineShapes.AddSmartArt((Get-Layout $word 'layout/vList2'), $r)  # Vertical Bullet List
  Set-Nodes $sa.SmartArt @('Plan the rollout', 'Train the teams', 'Measure the results')
  $doc.SaveAs2("$out/docx_charts.docx", 16); $doc.Close([ref]0)
} catch { Write-Host "word: line $($_.InvocationInfo.ScriptLineNumber): $_"; throw } finally { try { $word.Quit([ref]0) } catch { } }

$ppt = New-Object -ComObject PowerPoint.Application
try {
  $p = $ppt.Presentations.Add(-1)  # charts need a window
  $ppt.WindowState = 2
  $p.PageSetup.SlideSize = 15  # 16:9
  $s = $p.Slides.Add(1, 12)
  $t = $s.Shapes.AddTextbox(1, 40, 20, 640, 50); $t.TextFrame.TextRange.Text = 'Monthly active users'; $t.TextFrame.TextRange.Font.Size = 28
  $line = $s.Shapes.AddChart2(-1, 4, 40, 80, 640, 300).Chart  # xlLine
  Set-ChartData $line @(@('', 'Phone', 'Tablet'), @('Jan', 20, 8), @('Feb', 26, 9), @('Mar', 31, 12), @('Apr', 38, 12), @('May', 45, 15))
  $line.HasTitle = $true; $line.ChartTitle.Text = 'Users (thousands)'
  $s2 = $p.Slides.Add(2, 12)
  $t = $s2.Shapes.AddTextbox(1, 40, 20, 640, 50); $t.TextFrame.TextRange.Text = 'How a scan becomes a PDF'; $t.TextFrame.TextRange.Font.Size = 28
  $sa = $s2.Shapes.AddSmartArt((Get-Layout $ppt 'layout/process1'), 40, 120, 640, 200)  # Basic Process
  Set-Nodes $sa.SmartArt @('Capture', 'Enhance', 'Recognise', 'Export')
  $p.SaveAs("$out/pptx_charts.pptx"); $p.Close()
} catch { Write-Host "powerpoint: line $($_.InvocationInfo.ScriptLineNumber): $_"; throw } finally { try { $ppt.Quit() } catch { } }
Get-ChildItem "$out/*_charts.*" | ForEach-Object { "$($_.Name) $($_.Length)" }
[RetryFilter]::Revoke()
