# Authors the two PPTX fixtures in test_assets/conversion with PowerPoint COM (no python-pptx on this host).
# Needs test_assets/conversion/chart.png from make_fixtures.py first.
# Saved with a UTF-8 BOM so PowerShell 5.1 reads the Arabic literal correctly.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/conversion_qa/make_pptx.ps1
$ErrorActionPreference = 'Stop'
$out = [IO.Path]::GetFullPath("$PSScriptRoot/../../test_assets/conversion")
$pic = "$out/chart.png"
function bgr([int]$rgb) { return (($rgb -band 0xFF) -shl 16) -bor ($rgb -band 0xFF00) -bor (($rgb -shr 16) -band 0xFF) }
$app = New-Object -ComObject PowerPoint.Application
try {
  # 1. positioned title/body, picture, coloured background, table, two slides (16:9)
  $p = $app.Presentations.Add(0)
  $p.PageSetup.SlideSize = 15  # ppSlideSizeOnScreen16x9
  $s = $p.Slides.Add(1, 12)  # ppLayoutBlank
  $s.FollowMasterBackground = 0; $s.Background.Fill.ForeColor.RGB = (bgr 0x1F3A68)
  $t = $s.Shapes.AddTextbox(1, 60, 40, 700, 80); $t.TextFrame.TextRange.Text = 'Product launch 2025'
  $t.TextFrame.TextRange.Font.Name = 'Georgia'; $t.TextFrame.TextRange.Font.Size = 40; $t.TextFrame.TextRange.Font.Bold = -1; $t.TextFrame.TextRange.Font.Color.RGB = 0xFFFFFF
  $b = $s.Shapes.AddTextbox(1, 60, 150, 420, 300); $b.TextFrame.TextRange.Text = "Faster scanning`rBetter conversion`rEditable text"
  $b.TextFrame.TextRange.Font.Name = 'Calibri'; $b.TextFrame.TextRange.Font.Size = 24; $b.TextFrame.TextRange.Font.Color.RGB = 0xE0E0E0
  $b.TextFrame.TextRange.ParagraphFormat.Bullet.Visible = -1; $b.TextFrame.TextRange.ParagraphFormat.Bullet.Type = 1
  [void]$s.Shapes.AddPicture($pic, 0, -1, 520, 160, 400, 200)
  $s2 = $p.Slides.Add(2, 12)
  $h = $s2.Shapes.AddTextbox(1, 60, 30, 600, 60); $h.TextFrame.TextRange.Text = 'Figures'; $h.TextFrame.TextRange.Font.Name = 'Arial'; $h.TextFrame.TextRange.Font.Size = 32; $h.TextFrame.TextRange.Font.Color.RGB = (bgr 0x2E74B5)
  $tb = $s2.Shapes.AddTable(4, 3, 60, 120, 600, 200).Table
  $rows = @(@('Region', 'Q1', 'Q2'), @('North', '1,200', '1,350'), @('South', '980', '1,010'), @('East', '1,430', '1,600'))
  for ($r = 1; $r -le 4; $r++) { for ($c = 1; $c -le 3; $c++) { $tb.Cell($r, $c).Shape.TextFrame.TextRange.Text = $rows[$r - 1][$c - 1]; $tb.Cell($r, $c).Shape.TextFrame.TextRange.Font.Size = 18 } }
  $n = $s2.Shapes.AddTextbox(1, 700, 120, 500, 200); $n.TextFrame.TextRange.Text = 'Totals grow 12% year on year. Source: internal reporting.'
  $n.TextFrame.TextRange.Font.Name = 'Times New Roman'; $n.TextFrame.TextRange.Font.Size = 20; $n.TextFrame.TextRange.Font.Italic = -1
  $p.SaveAs("$out/pptx_launch.pptx"); $p.Close()
  # 2. 4:3 deck with a filled shape, bullets, an Arabic text box, a tinted second slide with a picture
  $p = $app.Presentations.Add(0)
  $p.PageSetup.SlideSize = 1  # ppSlideSizeOnScreen 4:3
  $s = $p.Slides.Add(1, 12)
  $sh = $s.Shapes.AddShape(5, 40, 40, 640, 90); $sh.Fill.ForeColor.RGB = (bgr 0x2E74B5); $sh.Line.Visible = 0
  $sh.TextFrame.TextRange.Text = 'Agenda'; $sh.TextFrame.TextRange.Font.Size = 36; $sh.TextFrame.TextRange.Font.Bold = -1; $sh.TextFrame.TextRange.Font.Color.RGB = 0xFFFFFF
  $b = $s.Shapes.AddTextbox(1, 60, 160, 600, 250); $b.TextFrame.TextRange.Text = "Welcome`rScanner demo`rConversion demo`rQuestions"
  $b.TextFrame.TextRange.Font.Name = 'Calibri'; $b.TextFrame.TextRange.Font.Size = 28; $b.TextFrame.TextRange.ParagraphFormat.Bullet.Visible = -1; $b.TextFrame.TextRange.ParagraphFormat.Bullet.Type = 1
  $a = $s.Shapes.AddTextbox(1, 60, 430, 600, 60); $a.TextFrame.TextRange.Text = 'جدول الأعمال باللغة العربية'; $a.TextFrame.TextRange.Font.Size = 24; $a.TextFrame.TextRange.ParagraphFormat.Alignment = 3
  $s2 = $p.Slides.Add(2, 12); $s2.FollowMasterBackground = 0; $s2.Background.Fill.ForeColor.RGB = (bgr 0xDEEAF6)
  $h = $s2.Shapes.AddTextbox(1, 40, 40, 640, 60); $h.TextFrame.TextRange.Text = 'Thank you'; $h.TextFrame.TextRange.Font.Name = 'Georgia'; $h.TextFrame.TextRange.Font.Size = 44; $h.TextFrame.TextRange.ParagraphFormat.Alignment = 2
  [void]$s2.Shapes.AddPicture($pic, 0, -1, 200, 150, 320, 160)
  $f = $s2.Shapes.AddTextbox(1, 40, 480, 640, 40); $f.TextFrame.TextRange.Text = 'PDF NOVA - fixture deck'; $f.TextFrame.TextRange.Font.Size = 12; $f.TextFrame.TextRange.Font.Color.RGB = 0x808080
  $p.SaveAs("$out/pptx_agenda.pptx"); $p.Close()
} finally { $app.Quit() }
Get-ChildItem "$out/*.pptx" | ForEach-Object { "$($_.Name) $($_.Length)" }
