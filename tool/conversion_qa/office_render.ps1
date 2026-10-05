param([Parameter(Mandatory)][string]$In, [Parameter(Mandatory)][string]$Out, [int]$TimeoutSec = 120)
# Renders a .docx/.xlsx/.pptx to PDF with the installed Office (COM), read-only, no alerts, in a background job
# with a timeout; a hung Office instance started by this script is killed. Prints "exported <pages>" on success.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File office_render.ps1 -In x.docx -Out x.pdf
$ErrorActionPreference = 'Stop'
$In = [IO.Path]::GetFullPath($In); $Out = [IO.Path]::GetFullPath($Out)
if (-not (Test-Path $In)) { throw "missing input $In" }
if (Test-Path $Out) { Remove-Item $Out -Force }
$ext = [IO.Path]::GetExtension($In).ToLower()
$proc = switch ($ext) { '.docx' { 'WINWORD' } '.xlsx' { 'EXCEL' } '.pptx' { 'POWERPNT' } default { throw "unsupported $ext" } }
$before = @(Get-Process $proc -ErrorAction SilentlyContinue | ForEach-Object Id)
$job = Start-Job -ArgumentList $In, $Out, $ext -ScriptBlock {
  param($In, $Out, $ext)
  $ErrorActionPreference = 'Stop'
  switch ($ext) {
    '.docx' {
      $app = New-Object -ComObject Word.Application; $app.Visible = $false; $app.DisplayAlerts = 0
      try { $d = $app.Documents.Open($In, $false, $true, $false); $d.ExportAsFixedFormat($Out, 17); $n = $d.ComputeStatistics(2); $d.Close([ref]0) } finally { $app.Quit([ref]0) }
    }
    '.xlsx' {
      $app = New-Object -ComObject Excel.Application; $app.Visible = $false; $app.DisplayAlerts = $false
      try { $w = $app.Workbooks.Open($In, 0, $true); $w.ExportAsFixedFormat(0, $Out); $n = $w.Worksheets.Count; $w.Close($false) } finally {
        $app.Quit()
        # Excel stays alive while a COM reference is held: release them, or every export leaves an EXCEL.EXE behind.
        if ($w) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($w) }
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($app); [GC]::Collect(); [GC]::WaitForPendingFinalizers()
      }
    }
    '.pptx' {
      $app = New-Object -ComObject PowerPoint.Application
      try { $p = $app.Presentations.Open($In, -1, 0, 0); $p.SaveCopyAs($Out, 32); $n = $p.Slides.Count; $p.Close() } finally { $app.Quit() }
    }
  }
  "exported $n"
}
$done = Wait-Job $job -Timeout $TimeoutSec
if ($done) { Receive-Job $job; Remove-Job $job }
else {
  Stop-Job $job; Remove-Job $job -Force
  Get-Process $proc -ErrorAction SilentlyContinue | Where-Object { $before -notcontains $_.Id } | Stop-Process -Force
  throw "office_render: $proc timed out after $TimeoutSec s on $In"
}
if (-not (Test-Path $Out)) { throw "office_render: no output for $In" }
