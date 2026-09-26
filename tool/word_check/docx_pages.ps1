param([string]$file, [string]$outPrefix)
# Opens a .docx read-only in Word (never saves) and writes each page as an EMF picture.
$ErrorActionPreference = 'Stop'
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
try {
  $doc = $word.Documents.Open($file, $false, $true, $false)
  $doc.ActiveWindow.View.Type = 3  # print layout
  'pages: ' + $doc.ComputeStatistics(2)
  'shapes: ' + $doc.Shapes.Count + ' inline pictures: ' + $doc.InlineShapes.Count + ' tables: ' + $doc.Tables.Count
  $pane = $doc.ActiveWindow.Panes.Item(1)
  $n = $pane.Pages.Count
  for ($i = 1; $i -le $n; $i++) {
    $bits = $pane.Pages.Item($i).EnhMetaFileBits
    [IO.File]::WriteAllBytes("$outPrefix-$i.emf", [byte[]]$bits)
  }
  $doc.Close([ref]0)
} finally {
  $word.Quit([ref]0)
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($word)
}
