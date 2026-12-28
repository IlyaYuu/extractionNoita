$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$out = Split-Path -Parent $MyInvocation.MyCommand.Path

$pal = @{}
$pairs = 'o=14100f d=2b2d33 m=4a4e57 l=7a808b h=aeb5bd q=7a4d16 g=b57a22 G=e0a83a Y=ffe08a W=fff6d0 w=2e1d14 b=4a2f1e n=6e4629 t=946338 T=b98449 r=4d1a1c R=7d2a28 E=a8433a p=cbb98d P=e8dcb4 A=c25a12 O=f08a1c s=8a7a56 c=9a5f2c C=c4813c D=6b3f20 k=e3b877 x=d98c7c'
foreach ($kv in $pairs.Split(' ')) { $a = $kv.Split('='); $pal[[int][char]$a[0]] = [Drawing.ColorTranslator]::FromHtml('#' + $a[1]) }

function New-Img($w, $h) { New-Object Drawing.Bitmap ([int]$w), ([int]$h), ([Drawing.Imaging.PixelFormat]::Format32bppArgb) }
function Set-Rows($bmp, $x, $y, [string[]]$rows) {
  for ($j = 0; $j -lt $rows.Count; $j++) {
    for ($i = 0; $i -lt $rows[$j].Length; $i++) {
      $ch = $rows[$j][$i]
      if ($ch -ne '.') { $bmp.SetPixel($x + $i, $y + $j, $pal[[int]$ch]) }
    }
  }
}
function Save-Img($bmp, $name) { $bmp.Save((Join-Path $out $name), [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose() }

# ---- lanterns: chain from image y=$chainTop down to the body; body is 11x18, glass window 7x8 at (2,7)
$brass = @(
  '.....g.....',
  '....g.g....',
  '.....g.....',
  '....oGo....',
  '..ooGGgoo..',
  '.oGGGgggqo.',
  'oqqqqqqqqqo',
  '.gqqqqqqqo.',
  '.gqqqqqqqo.',
  '.gqqqqqqqo.',
  '.gqqqqqqqo.',
  '.gqqqqqqqo.',
  '.gqqqqqqqo.',
  '.gqqqqqqqo.',
  '.gqqqqqqqo.',
  'oGGggggqqqo',
  '.ooqqqqqoo.',
  '....oqo....')
$iron = @(
  '.....l.....',
  '....l.l....',
  '.....l.....',
  '....oho....',
  '...ohllo...',
  '..ohllmmo..',
  'ohllmmmmddo',
  '.lqqqqqqqd.',
  '.lqqqqqqqd.',
  '.lqqqqqqqd.',
  '.lqqqqqqqd.',
  '.lqqqqqqqd.',
  '.lqqqqqqqd.',
  '.lqqqqqqqd.',
  '.lqqqqqqqd.',
  'ohllmmmmddo',
  '..odddddo..',
  '.....m.....')
$lx  = 101,147,236,281,327
$chainTop = 64
$top = 115,112,117,113,116
$kind = 'iron','brass','brass','brass','iron'
for ($i = 0; $i -lt 5; $i++) {
  $body = $iron; $c1 = 'l'; $c2 = 'm'
  if ($kind[$i] -eq 'brass') { $body = $brass; $c1 = 's'; $c2 = 'q' }
  $chain = $top[$i] - $chainTop
  $b = New-Img 11 ($chain + 18)
  # chain: face-on ring (3x4) alternating with edge-on link, anchored at the bottom
  for ($y = 0; $y -lt $chain; $y++) {
    $k = ($chain - 1 - $y) % 6
    $row = switch ($k) { 0 {".....$c2....."} 1 {".....$c1....."} 2 {"....$c2.$c2...."} 3 {"....$c1.$c2...."} 4 {"....$c1.$c2...."} 5 {".....$c1....."} }
    Set-Rows $b 0 $y @($row)
  }
  Set-Rows $b 0 $chain $body
  Save-Img $b "base_lantern_$($i+1).png"
}

# ---- lantern glass with flame, 7x8, 4 frames; 3 rows = 3 flicker phases
$f0 = 'qqgGgqq','qggYggq','qgGYGgq','qgYWYgq','qGYWYGq','qgOWOgq','qqAOAqq','wqqbqqw'
$f1 = 'qqggGqq','qgggYgq','qgGGYgq','qggYWgq','qgYWYGq','qgOWOgq','qqAOAqq','wqqbqqw'
$f2 = 'qqgggqq','qgggggq','qggYggq','qgGWGgq','qGYWYGq','qGOWOGq','qqAOAqq','wqqbqqw'
$f3 = 'qqGggqq','qgYgggq','qgYGGgq','qgWYggq','qGYWYgq','qgOWOgq','qqAOAqq','wqqbqqw'
$frames = @($f0, $f1, $f2, $f3)
$orders = @(@(0,1,2,3), @(2,0,3,1), @(3,2,1,0))
$s = New-Img 28 24
for ($r = 0; $r -lt 3; $r++) { for ($i = 0; $i -lt 4; $i++) { Set-Rows $s ($i*7) ($r*8) $frames[$orders[$r][$i]] } }
Save-Img $s 'base_lantern_flame.png'

# ---- candle clusters: wax 10x9 (bottom aligned), flames 10x9 x 4 frames on top
$wax = @(
  @('..........',
    '..........',
    '..........',
    '....w.....',
    '....Pp....',
    '.w..Pp....',
    '.Pp.Pp..w.',
    '.ps.Pp.Pp.',
    'sppsppsppq'),
  @('..........',
    '..........',
    '..........',
    '..........',
    '..w.......',
    '..Pp...w..',
    '..Pp...Pp.',
    '..Pp.w.ps.',
    '.sppsPpppq'),
  @('..........',
    '..........',
    '..........',
    '......w...',
    '......Pp..',
    '.w....Pp..',
    '.Pp.w.Pp..',
    '.ps.PppsP.',
    'sppspsppsq'))
# wick x, wick tip row (first wax row) per candle
$wicks = @(
  @(@(4,3), @(1,5), @(8,6)),
  @(@(2,4), @(7,5), @(5,7)),
  @(@(6,3), @(1,5), @(4,6)))
$flame = @(
  @('.Y','.W','.O'),
  @('Y.','.W','.O'),
  @('..','.W','.O'),
  @('.Y','.W','.O'))
$sheet = New-Img 40 27
for ($c = 0; $c -lt 3; $c++) {
  $b = New-Img 10 9; Set-Rows $b 0 0 $wax[$c]; Save-Img $b "base_candles_$($c+1).png"
  for ($i = 0; $i -lt 4; $i++) {
    $n = 0
    foreach ($w in $wicks[$c]) {
      $fr = ($i + $n * 2 + $c) % 4; $n++
      $rows = $flame[$fr]
      Set-Rows $sheet ($i*10 + $w[0] - 1) ($c*9 + $w[1] - 3) $rows
    }
  }
}
Save-Img $sheet 'base_candle_flames.png'

# ---- rug 134x3, seen from the side, with fringe
$W = 134
$b = New-Img $W 3
for ($x = 0; $x -lt $W; $x++) {
  if ($x -lt 4 -or $x -ge $W - 4) {
    if ($x % 2 -eq 0) { Set-Rows $b $x 2 @('p') } else { Set-Rows $b $x 1 @('s','s') }
    continue
  }
  $e = [Math]::Min($x - 4, $W - 5 - $x)
  if ($e -lt 2) { $col = 'g','q','w' }
  elseif ($e -lt 4) { $col = 'R','r','w' }
  else {
    $m = ($x - 8) % 12
    $col = switch ($m) { 0 {'R','G','r'} 1 {'E','g','r'} 11 {'E','g','r'} 2 {'E','R','r'} 10 {'E','R','r'} 6 {'R','p','r'} default {'E','R','r'} }
  }
  Set-Rows $b $x 0 ([string[]]$col)
}
Save-Img $b 'base_rug.png'

# ---- shelf for the cat, 28x8
$b = New-Img 28 8
Set-Rows $b 0 0 @(
  'TTTTTTTTTTTTTTTTTTTTTTTTTTTT',
  'tttttntttttttttttnttttttttnn',
  'obbbbbbbbbbbbbbbbbbbbbbbbbbo',
  '..onnnnbo..........onnnnbo..',
  '..onnbbo...........obbnnbo..',
  '..onbo................onbo..',
  '..obo..................obo..',
  '..oo....................oo..')
Save-Img $b 'base_shelf.png'

# ---- sleeping cat 24x18, 4 frames (rest, inhale, full, exhale). Shelf top = row 13.
$rest = @(
  '........................',
  '........................',
  '........................',
  '........................',
  '....o...o...............',
  '...oCo.oCo...ooooo......',
  '...oCxoxCo.ooCCcCCoo....',
  '..oCCCCCCCoCDCCDCCDCo...',
  '..oCcCCCcCooCDCCDCCDCo..',
  '..oCooCooCCoCCDCCDCCDo..',
  '..okCCxCCkCocCCCCCCCCo..',
  '...okkokkkokkocCCCcDDo..',
  '....okkkkoCCCCCCCCDDo...',
  '.....ooooooooooooooCCo..',
  '...................oCDo.',
  '...................oCco.',
  '...................oDCo.',
  '....................oo..')
$inh = @(
  '........................',
  '........................',
  '........................',
  '........................',
  '....o...o...............',
  '...oCo.oCo...ooooo......',
  '...oCxoxCo.ooCCCCCoo....',
  '..oCCCCCCCooCDCCDCCDo...',
  '..oCcCCCcCoCCDCCDCCDCo..',
  '..oCooCooCCoCCDCCDCCDo..',
  '..okCCxCCkCocCCCCCCCCo..',
  '...okkokkkokkocCCCcDDo..',
  '....okkkkoCCCCCCCCDDo...',
  '.....ooooooooooooooCCo..',
  '...................oCDo.',
  '...................oCco.',
  '...................oDCo.',
  '....................oo..')
$full = @(
  '........................',
  '........................',
  '........................',
  '........................',
  '....o...o....ooooo......',
  '...oCo.oCo.ooCCCCCoo....',
  '...oCxoxCo.oCCCcCCCCo...',
  '..oCCCCCCCoCCDCCDCCDCo..',
  '..oCcCCCcCooCDCCDCCDCo..',
  '..oCooCooCCoCCCCCCCCDo..',
  '..okCCxCCkCocCCCCCCCCo..',
  '...okkokkkokkocCCCcDDo..',
  '....okkkkoCCCCCCCCDDo...',
  '.....ooooooooooooooCCo..',
  '...................oCDo.',
  '...................oCco.',
  '...................oDCo.',
  '....................oo..')
$s = New-Img 96 18
$cat = @($rest, $inh, $full, $inh)
for ($i = 0; $i -lt 4; $i++) { Set-Rows $s ($i*24) 0 $cat[$i] }
Save-Img $s 'base_cat.png'

# ---- sprite sheet xmls
$base = 'mods/extraction/files/'
function Write-Text($name, $text) {
  $p = Join-Path $out $name
  New-Item -ItemType Directory -Force (Split-Path -Parent $p) | Out-Null
  [IO.File]::WriteAllText($p, ($text -replace "`r?`n", "`n"), (New-Object Text.UTF8Encoding $false))
}
function Rect($name, $posx, $posy, $count, $w, $h, $wait) {
  " <RectAnimation name=`"$name`" pos_x=`"$posx`" pos_y=`"$posy`" frame_count=`"$count`" frame_width=`"$w`" frame_height=`"$h`" frame_wait=`"$wait`" frames_per_row=`"$count`" loop=`"1`" >`n </RectAnimation>"
}
function Write-Sheet($xml, $png, $def, $rects) {
  Write-Text $xml ("<Sprite filename=`"$base$png`" offset_x=`"0`" offset_y=`"0`" default_animation=`"$def`" >`n" + ($rects -join "`n") + "`n</Sprite>`n")
}
Write-Sheet 'base_lantern_flame.xml' 'base_lantern_flame.png' 'a' @((Rect 'a' 0 0 4 7 8 '0.11'), (Rect 'b' 0 8 4 7 8 '0.13'), (Rect 'c' 0 16 4 7 8 '0.095'))
Write-Sheet 'base_candle_flames.xml' 'base_candle_flames.png' 'c1' @((Rect 'c1' 0 0 4 10 9 '0.12'), (Rect 'c2' 0 9 4 10 9 '0.14'), (Rect 'c3' 0 18 4 10 9 '0.105'))
Write-Sheet 'base_cat.xml' 'base_cat.png' 'sleep' @((Rect 'sleep' 0 0 4 24 18 '0.55'))

# ---- entity (all positions are image pixels minus the anchor 256,216)
function Sprite($file, $ix, $iy, $z, $extra) {
  $dx = $ix - 256; $dy = $iy - 216
  "  <SpriteComponent image_file=`"$base$file`" offset_x=`"$(-$dx)`" offset_y=`"$(-$dy)`" z_index=`"$z`"$extra >`n  </SpriteComponent>"
}
function Anim($file, $anim, $z, $emissive) {
  "    <SpriteComponent image_file=`"$base$file`" offset_x=`"0`" offset_y=`"0`" rect_animation=`"$anim`" z_index=`"$z`" emissive=`"$emissive`" >`n    </SpriteComponent>"
}
function Child($ix, $iy, $parts) {
  "  <Entity>`n    <InheritTransformComponent>`n      <Transform position.x=`"$($ix-256)`" position.y=`"$($iy-216)`" ></Transform>`n    </InheritTransformComponent>`n" + ($parts -join "`n") + "`n  </Entity>"
}
function Light($ox, $oy, $radius, $r, $g, $b) {
  "    <LightComponent radius=`"$radius`" r=`"$r`" g=`"$g`" b=`"$b`" offset_x=`"$ox`" offset_y=`"$oy`" >`n    </LightComponent>"
}
function Emitter($mat, $p) {
  $a = [ordered]@{ emitted_material_name=$mat; create_real_particles='0'; emit_cosmetic_particles='1'; render_on_grid='1'; fade_based_on_lifetime='1'; collide_with_grid='1'; render_back='0'; 'gravity.x'='0'; 'gravity.y'='0'; count_min='1'; count_max='1'; is_emitting='1' }
  foreach ($k in $p.Keys) { $a[$k] = $p[$k] }
  "    <ParticleEmitterComponent`n" + (($a.Keys | ForEach-Object { "      $_=`"$($a[$_])`"" }) -join "`n") + " >`n    </ParticleEmitterComponent>"
}

$parts = @()
$parts += Sprite 'base_rug.png' 192 213 '1.6' ''
$parts += Sprite 'base_shelf.png' 313 164 '1.5' ''
for ($i = 0; $i -lt 5; $i++) { $parts += Sprite "base_lantern_$($i+1).png" ($lx[$i]-5) $chainTop '1.5' '' }
$cx = 101,236,327
for ($c = 0; $c -lt 3; $c++) { $parts += Sprite "base_candles_$($c+1).png" ($cx[$c]-5) 207 '1.5' '' }

$anims = 'a','b','c','a','b'
$anims[3] = 'c'; $anims[4] = 'a'
for ($i = 0; $i -lt 5; $i++) {
  $ember = Emitter 'spark_yellow' ([ordered]@{ 'offset.x'='3'; 'offset.y'='0'; x_pos_offset_min='-4'; x_pos_offset_max='4'; y_pos_offset_min='-2'; y_pos_offset_max='2'; x_vel_min='-5'; x_vel_max='5'; y_vel_min='-12'; y_vel_max='-4'; lifetime_min='0.5'; lifetime_max='1.2'; airflow_force='0.3'; airflow_time='0.3'; airflow_scale='0.1'; emission_interval_min_frames='50'; emission_interval_max_frames='110'; emission_chance='30' })
  $parts += Child ($lx[$i]-3) ($top[$i]+7) @((Anim 'base_lantern_flame.xml' $anims[$i] '1.4' '1'), (Light 3 4 72 255 170 90), $ember)
}
for ($c = 0; $c -lt 3; $c++) {
  $parts += Child ($cx[$c]-5) 207 @((Anim 'base_candle_flames.xml' "c$($c+1)" '1.4' '1'), (Light 5 3 28 255 160 70))
}
$parts += Child 315 151 @((Anim 'base_cat.xml' 'sleep' '1.4' '0'))
$parts += Child 256 140 @((Emitter 'spark_white' ([ordered]@{ color='ff807868'; x_pos_offset_min='-185'; x_pos_offset_max='185'; y_pos_offset_min='-45'; y_pos_offset_max='65'; x_vel_min='-4'; x_vel_max='4'; y_vel_min='-2'; y_vel_max='3'; lifetime_min='4'; lifetime_max='8'; airflow_force='0.2'; airflow_time='1'; airflow_scale='0.05'; emission_interval_min_frames='30'; emission_interval_max_frames='60' })))
$parts += Child 402 188 @((Emitter 'spark_purple' ([ordered]@{ 'area_circle_radius.min'='6'; 'area_circle_radius.max'='22'; x_vel_min='-3'; x_vel_max='3'; y_vel_min='-9'; y_vel_max='-2'; lifetime_min='1'; lifetime_max='2.5'; airflow_force='0.2'; airflow_time='1'; airflow_scale='0.05'; emission_interval_min_frames='20'; emission_interval_max_frames='40' })))

Write-Text 'entities/base_decor.xml' ("<Entity name=`"ex_base_decor`" tags=`"ex_base,ex_base_decor`" >`n`n" + ($parts -join "`n`n") + "`n`n</Entity>`n")

# ---- layout preview 512x282
$lay = New-Img 512 282
$g = [Drawing.Graphics]::FromImage($lay)
$g.Clear([Drawing.ColorTranslator]::FromHtml('#2a2622'))
$g.FillRectangle((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#14100f'))), 0, 216, 512, 66)
function Blit($name, $ix, $iy, $sx, $sy, $w, $h) {
  $im = [Drawing.Image]::FromFile((Join-Path $out $name))
  if (-not $w) { $w = $im.Width; $h = $im.Height; $sx = 0; $sy = 0 }
  $g.DrawImage($im, (New-Object Drawing.Rectangle $ix, $iy, $w, $h), $sx, $sy, $w, $h, [Drawing.GraphicsUnit]::Pixel)
  $im.Dispose()
}
Blit 'base_rug.png' 192 213
Blit 'base_shelf.png' 313 164
for ($i = 0; $i -lt 5; $i++) { Blit "base_lantern_$($i+1).png" ($lx[$i]-5) $chainTop; $row = 'abc'.IndexOf($anims[$i]); Blit 'base_lantern_flame.png' ($lx[$i]-3) ($top[$i]+7) 0 ($row*8) 7 8 }
for ($c = 0; $c -lt 3; $c++) { Blit "base_candles_$($c+1).png" ($cx[$c]-5) 207; Blit 'base_candle_flames.png' ($cx[$c]-5) 207 0 ($c*9) 10 9 }
Blit 'base_cat.png' 315 151 0 0 24 18
# grey boxes: station maximum extents (drawn last, stations are in front)
$br = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255, 90, 90, 90))
foreach ($st in @(@(78,42,46),@(124,42,46),@(170,42,46),@(214,42,46),@(258,42,46),@(304,42,46),@(350,42,46),@(402,60,58))) {
  $g.FillRectangle($br, [int]($st[0] - $st[1]/2 + 6), [int](216 - $st[2] + 8), [int]($st[1] - 12), [int]($st[2] - 8))
  $g.DrawRectangle((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(255,120,120,120))), [int]($st[0] - $st[1]/2), [int](216 - $st[2]), [int]($st[1]-1), [int]($st[2]-1))
}
$g.Dispose()
Save-Img $lay 'layout.png'
'ok'
