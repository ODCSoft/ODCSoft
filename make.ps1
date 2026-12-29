# Draws the ODCSoft pictures: avatar.png, banner.svg and achievements.svg. Text becomes shapes, as GitHub loads no fonts.
param($fonts, $out)
Add-Type -AssemblyName System.Drawing
$inv = [Globalization.CultureInfo]::InvariantCulture; $utf = New-Object Text.UTF8Encoding($false)
$pc = New-Object Drawing.Text.PrivateFontCollection; $pc.AddFontFile("$fonts\allDone.ttf"); $brand = $pc.Families[0]
$pp = New-Object Drawing.Text.PrivateFontCollection; $pp.AddFontFile("$fonts\Poppins-SemiBold.ttf"); $body = $pp.Families[0]
function N($v) { ([math]::Round($v, 1)).ToString($inv) }
# Shape of a text whose capitals are centred on $y. $side: 0 starts at $x, 1 ends there. Gives the shape and its right edge.
function Write-Shape($text, $family, $size, $x, $y, $side, $fill) {
  $style = if ($family.IsStyleAvailable('Regular')) { 0 } else { 1 }
  $zero = New-Object Drawing.PointF 0, 0; $fmt = [Drawing.StringFormat]::GenericTypographic
  $g = New-Object Drawing.Drawing2D.GraphicsPath; $g.AddString($text, $family, $style, [single]$size, $zero, $fmt)
  $h = New-Object Drawing.Drawing2D.GraphicsPath; $h.AddString('H', $family, $style, [single]$size, $zero, $fmt)
  $r = $g.GetBounds(); $c = $h.GetBounds()
  $dx = if ($side) { $x - $r.Right } else { $x - $r.Left }; $dy = $y - $c.Top - $c.Height / 2
  $pts = $g.PathPoints; $ty = $g.PathTypes; $s = New-Object Text.StringBuilder; $i = 0
  while ($i -lt $pts.Count) {
    $k = $ty[$i] -band 7
    if ($k -eq 3) { [void]$s.Append('C'); for ($j = 0; $j -lt 3; $j++) { [void]$s.Append("$(N ($pts[$i+$j].X+$dx)) $(N ($pts[$i+$j].Y+$dy)) ") }; $i += 2 }
    else { [void]$s.Append($(if ($k -eq 0) { 'M' } else { 'L' }) + "$(N ($pts[$i].X+$dx)) $(N ($pts[$i].Y+$dy))") }
    if ($ty[$i] -band 128) { [void]$s.Append('Z') }
    $i++
  }
  @{ svg = "<path fill=`"$fill`" d=`"$s`"/>"; right = $r.Right + $dx }
}
$tile = @(90,0,470,0,560,90,560,470,470,560,90,560,0,470,0,90)
# O, D and C, each 100 wide and 136 high: outline, then hole
$letterO = @(20,0,80,0,100,20,100,116,80,136,20,136,0,116,0,20); $holeO = @(34,27,66,27,73,34,73,102,66,109,34,109,27,102,27,34)
$letterD = @(0,0,68,0,100,32,100,104,68,136,0,136); $holeD = @(27,27,57,27,73,43,73,93,57,109,27,109)
$letterC = @(20,0,80,0,100,20,100,48,73,48,73,34,66,27,34,27,27,34,27,102,34,109,66,109,73,102,73,88,100,88,100,116,80,136,20,136,0,116,0,20)
$tick = @(230,435,470,195,400,125,230,295,160,225,90,295)
function Poly($a, $k, $x, $y, $fill, $more = '') {
  $t = for ($i = 0; $i -lt $a.Count; $i += 2) { "$(N ($a[$i]*$k+$x)),$(N ($a[$i+1]*$k+$y))" }
  "<polygon fill=`"$fill`" $more points=`"$($t -join ' ')`"/>"
}
$bg = '#0C0C0E'; $blue = '#5B8CFF'; $orange = '#FF9F1C'; $white = '#F5F5F8'; $grey = '#9A9AA5'; $line = '#2A2A30'

# avatar
$n = 1000; $b = New-Object Drawing.Bitmap $n, $n; $g = [Drawing.Graphics]::FromImage($b)
$g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.Clear([Drawing.ColorTranslator]::FromHtml($bg))
$z = 2.55; $left = (1000 - 328 * $z) / 2; $top = (1000 - 136 * $z) / 2
foreach ($q in @($letterO, 0, $white), @($holeO, 0, $bg), @($letterD, 114, $blue), @($holeD, 114, $bg), @($letterC, 228, $orange)) {
  $pts = for ($i = 0; $i -lt $q[0].Count; $i += 2) { New-Object Drawing.PointF (($q[0][$i] + $q[1]) * $z + $left), ($q[0][$i+1] * $z + $top) }
  $g.FillPolygon((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($q[2]))), [Drawing.PointF[]]$pts)
}
$g.Dispose(); $b.Save("$out\avatar.png")

# banner: its bar fills up, and turns blue at 100%
$css = '<style>.f{transform-origin:0 0;animation:f 2.6s cubic-bezier(.4,0,.2,1) both}.o{animation:o 2.6s linear both}@keyframes f{from{transform:scaleX(0)}}@keyframes o{0%,92%{fill:#FF9F1C}100%{fill:#5B8CFF}}@media (prefers-reduced-motion:reduce){.f,.o{animation:none}}</style>'
$soft = Write-Shape 'Soft' $brand 192 444 152 0 $white
$s = "<svg xmlns=`"http://www.w3.org/2000/svg`" viewBox=`"0 0 1200 330`" role=`"img`" aria-label=`"ODCSoft`">$css<rect width=`"1200`" height=`"330`" fill=`"$bg`"/>"
$s += (Poly $letterO 1 80 84 $white) + (Poly $holeO 1 80 84 $bg) + (Poly $letterD 1 194 84 $blue) + (Poly $holeD 1 194 84 $bg) + (Poly $letterC 1 308 84 $orange) + $soft.svg
$s += "<rect x=`"80`" y=`"276`" width=`"1040`" height=`"18`" fill=`"$line`"/><g transform=`"translate(80 276)`"><g class=`"f`"><rect class=`"o`" width=`"1040`" height=`"18`" fill=`"$blue`"/></g></g></svg>"
[IO.File]::WriteAllText("$out\banner.svg", $s, $utf)

# achievements: name, description, date when unlocked
$rows = @(
  @('Hello, world', 'Published a first repository', '23 Dec 2026'),
  @('Shipped it', 'Released allDone 1.0.0', '25 Dec 2026'),
  @('On a roll', 'Five releases in five days', '29 Dec 2026'),
  @('Librarian', 'Build a database of every game with achievements', ''),
  @('Player two', 'Help people find partners for co-op achievements', '')
)
$got = @($rows | ? { $_[2] }).Count; $all = $rows.Count; $high = 146 + $all * 108
$s = "<svg xmlns=`"http://www.w3.org/2000/svg`" viewBox=`"0 0 1200 $high`" role=`"img`" aria-label=`"ODCSoft achievements, $got of $all unlocked`"><rect width=`"1200`" height=`"$high`" fill=`"$bg`"/>"
$s += (Write-Shape 'Achievements' $brand 50 40 52 0 $white).svg + (Write-Shape "$got of $all unlocked" $body 26 1160 52 1 $grey).svg
$s += "<rect x=`"40`" y=`"96`" width=`"1120`" height=`"12`" fill=`"$line`"/><rect x=`"40`" y=`"96`" width=`"$(N (1120*$got/$all))`" height=`"12`" fill=`"$orange`"/>"
$y = 132
foreach ($r in $rows) {
  $on = [bool]$r[2]; $dim = if ($on) { $grey } else { '#80808C' }
  $s += "<rect x=`"41`" y=`"$($y+1)`" width=`"1118`" height=`"92`" fill=`"#17171A`" stroke=`"$line`" stroke-width=`"2`"/>"
  if ($on) { $s += "<rect x=`"40`" y=`"$y`" width=`"8`" height=`"94`" fill=`"$blue`"/>" + (Poly $tile 0.1 70 ($y + 19) $blue) + (Poly $tick 0.1 70 ($y + 19) $bg) }
  else { $s += Poly $tile 0.096 71 ($y + 20) 'none' 'stroke="#55555F" stroke-width="3"' }
  $s += (Write-Shape $r[0] $body 28 152 ($y + 31) 0 $(if ($on) { $white } else { $grey })).svg + (Write-Shape $r[1] $body 22 152 ($y + 66) 0 $dim).svg
  $s += (Write-Shape $(if ($on) { $r[2] } else { 'Locked' }) $body 22 1132 ($y + 47) 1 $dim).svg
  $y += 108
}
[IO.File]::WriteAllText("$out\achievements.svg", "$s</svg>", $utf)
