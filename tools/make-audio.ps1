# Tạo file âm thanh cho mọi câu/từ trong hub/lessons.json bằng giọng Windows đã cài.
# Mini (tiếng Trung): Microsoft Huihui (nữ).
# Minh (tiếng Hàn): Windows không có giọng nam tiếng Hàn, nên dùng Heami đọc nhanh hơn rồi ghi tần số mẫu thấp hơn
# (phát chậm lại 0,76 lần): hạ cả cao độ lẫn âm sắc xuống vùng giọng nam (~130 Hz) mà độ dài câu gần như giữ nguyên.
# Đổi cách tạo giọng thì đặt -Redo ko để tạo lại toàn bộ file của ngôn ngữ đó.
# Chạy lại mỗi khi thêm bài mới: chỉ tạo file cho câu chưa có.
param([string]$Root = (Split-Path $PSScriptRoot -Parent), [string[]]$Redo = @())
Add-Type -AssemblyName System.Speech
. (Join-Path $PSScriptRoot 'to-m4a.ps1')   # nén WAV → M4A (AAC 32 kbps), nhỏ hơn ~10 lần
$hub = Join-Path $Root 'hub'
$outDir = Join-Path $hub 'audio'
New-Item -ItemType Directory -Force $outDir | Out-Null
$manPath = Join-Path $outDir 'manifest.json'
$man = @{}
if (Test-Path $manPath) { (Get-Content $manPath -Raw -Encoding UTF8 | ConvertFrom-Json).PSObject.Properties | % { $man[$_.Name] = $_.Value } }

$lessons = Get-Content (Join-Path $hub 'lessons.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$items = New-Object System.Collections.Generic.List[object]
function Add-Item($lang, $text, $style = '') { if ($text) { $items.Add(@($lang, $text, $style)) } }
Add-Item 'ko' '안녕하세요. 저는 민이에요.'
Add-Item 'zh' '大家好，我叫Mini。'
foreach ($l in @($lessons)) {
  foreach ($g in 'ko','zh') {
    foreach ($x in $l.$g.lines) { Add-Item $g $x.t }
    foreach ($x in $l.$g.vocab) { Add-Item $g $x.w }
    foreach ($x in $l.$g.core) { Add-Item $g $x.w }
    foreach ($x in $l.$g.extra) { Add-Item $g (($x.w -split ' ')[0]) }
    foreach ($x in $l.$g.say) { Add-Item $g $x.t }
    if ($l.$g.tones) { foreach ($x in $l.$g.tones.items) { Add-Item $g $x.c } }
    $p = $l.$g.pattern
    if ($p) {
      foreach ($x in $p.examples) { Add-Item $g $x.t }
      foreach ($x in $p.drill.items) {
        if ($x.s) { Add-Item $g $x.s }
        elseif ($p.drill.type -eq 'ending') { $pre = if ($null -ne $x.pre) { $x.pre } else { '저는 ' }; $post = if ($null -ne $x.post) { $x.post } else { '.' }; Add-Item $g ($pre + $x.n + $x.ans + $post) }
        else { Add-Item $g ((@($x.tiles) -join '') + '。') }
      }
    }
  }
  foreach ($v in $l.video) { if ($v.beats -isnot [string]) { foreach ($b in $v.beats) { foreach ($s in $b.say) { Add-Item $s.lang $s.text } } } }
  foreach ($b in $l.bridge) { Add-Item 'zh' $b.han; Add-Item 'ko' $b.ko }
}

# Câu mèo Mochi nói khi bấm vào mèo: giọng cao, nhí nhảnh, không hạ giọng như Minh.
foreach ($x in @(@('ko','야옹'),@('ko','고양이'),@('ko','배고파요'),@('zh','喵'),@('zh','猫'),@('zh','我饿了'))) { Add-Item $x[0] $x[1] 'cat' }

# Khoá phiên dịch (hub/interp.json): thuật ngữ và câu số liệu tiếng Anh, giọng nam (Henrik).
$ipPath = Join-Path $hub 'interp.json'
if (Test-Path $ipPath) {
  $ipd = Get-Content $ipPath -Raw -Encoding UTF8 | ConvertFrom-Json
  foreach ($s in $ipd.sets) { foreach ($t in $s.terms) { Add-Item 'en' $t.en } }
  foreach ($x in $ipd.numbers) { if ($x.from -eq 'en') { Add-Item 'en' $x.src } }
}

$voice = @{ ko = 'Microsoft Heami Desktop'; zh = 'Microsoft Huihui Desktop'; en = 'Microsoft David Desktop' }
$xmlLang = @{ ko = 'ko-KR'; zh = 'zh-CN'; en = 'en-US' }
$pitch = @{ ko = '-20%'; zh = '+0%'; en = '+0%' }
$rate = @{ ko = '+30%'; zh = '+0%'; en = '+0%' }
$slow = @{ ko = 0.76; zh = 1; en = 1 }   # hệ số phát chậm (đổi tần số mẫu trong header WAV)
if ($Redo.Count) { $man['_v'] = [int]$man['_v'] + 1 }   # đổi số phiên bản để máy người dùng tải lại file mới
foreach ($lg in $Redo) {
  foreach ($k in @($man.Keys)) { if ($k.StartsWith("$lg|")) { $man.Remove($k) } }
  Get-ChildItem $outDir -Filter "$lg-*.*" | Remove-Item -Force
}
$fmt = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(22050, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)
$n = 0
foreach ($it in $items) {
  $lang = $it[0]; $text = $it[1]; $cat = $it[2] -eq 'cat'; $key = "$lang|$text"
  if ($man.ContainsKey($key) -and (Test-Path (Join-Path $hub $man[$key]))) { continue }
  $i = 1; while ((Test-Path (Join-Path $outDir ("{0}-{1:D4}.wav" -f $lang, $i))) -or (Test-Path (Join-Path $outDir ("{0}-{1:D4}.m4a" -f $lang, $i)))) { $i++ }
  $name = "{0}-{1:D4}.wav" -f $lang, $i
  $s = New-Object System.Speech.Synthesis.SpeechSynthesizer
  $s.SetOutputToWaveFile((Join-Path $outDir $name), $fmt)
  $t = [System.Security.SecurityElement]::Escape($text)
  $ssml = "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='$($xmlLang[$lang])'><voice name='$($voice[$lang])'><prosody pitch='$(if ($cat) {'+30%'} else {$pitch[$lang]})' rate='$(if ($cat) {'+0%'} else {$rate[$lang]})'>$t</prosody></voice></speak>"
  $s.SpeakSsml($ssml); $s.Dispose()
  if (-not $cat -and $slow[$lang] -ne 1) {
    $f = Join-Path $outDir $name; $b = [IO.File]::ReadAllBytes($f); $sr = [int](22050 * $slow[$lang])
    [BitConverter]::GetBytes($sr).CopyTo($b, 24); [BitConverter]::GetBytes($sr * 2).CopyTo($b, 28); [IO.File]::WriteAllBytes($f, $b)
  }
  $wav = Join-Path $outDir $name; $m4a = [IO.Path]::ChangeExtension($wav, '.m4a')
  ConvertTo-M4a $wav $m4a; Remove-Item $wav -Force
  $man[$key] = "audio/" + (Split-Path $m4a -Leaf); $n++
}
# File WAV cũ (trước khi có bước nén): nén sang M4A, đổi số phiên bản để máy người dùng tải file mới.
$conv = 0
foreach ($k in @($man.Keys)) {
  if ($k -eq '_v' -or -not ($man[$k] -like '*.wav')) { continue }
  $wav = Join-Path $hub $man[$k]; if (-not (Test-Path $wav)) { continue }
  $m4a = [IO.Path]::ChangeExtension($wav, '.m4a'); ConvertTo-M4a $wav $m4a; Remove-Item $wav -Force
  $man[$k] = [IO.Path]::ChangeExtension($man[$k], '.m4a'); $conv++
}
if ($conv) { $man['_v'] = [int]$man['_v'] + 1; "Đã nén $conv file WAV cũ sang M4A." }
$man | ConvertTo-Json | Set-Content $manPath -Encoding UTF8
"Đã tạo $n file mới; tổng $($man.Count) mục."
