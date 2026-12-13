# Tạo file âm thanh cho mọi câu/từ trong hub/lessons.json bằng giọng Windows đã cài.
# Mini (tiếng Trung): Microsoft Huihui (nữ). Minh (tiếng Hàn): Microsoft Heami, hạ cao độ cho trầm hơn.
# Chạy lại mỗi khi thêm bài mới: chỉ tạo file cho câu chưa có.
param([string]$Root = (Split-Path $PSScriptRoot -Parent))
Add-Type -AssemblyName System.Speech
$hub = Join-Path $Root 'hub'
$outDir = Join-Path $hub 'audio'
New-Item -ItemType Directory -Force $outDir | Out-Null
$manPath = Join-Path $outDir 'manifest.json'
$man = @{}
if (Test-Path $manPath) { (Get-Content $manPath -Raw -Encoding UTF8 | ConvertFrom-Json).PSObject.Properties | % { $man[$_.Name] = $_.Value } }

$lessons = Get-Content (Join-Path $hub 'lessons.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$items = New-Object System.Collections.Generic.List[object]
function Add-Item($lang, $text) { if ($text) { $items.Add(@($lang, $text)) } }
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
        if ($p.drill.type -eq 'ending') { Add-Item $g ('저는 ' + $x.n + $x.ans + '.') }
        else { Add-Item $g ((@($x.tiles) -join '') + '。') }
      }
    }
  }
  foreach ($v in $l.video) { if ($v.beats -isnot [string]) { foreach ($b in $v.beats) { foreach ($s in $b.say) { Add-Item $s.lang $s.text } } } }
  foreach ($b in $l.bridge) { Add-Item 'zh' $b.han; Add-Item 'ko' $b.ko }
}

$voice = @{ ko = 'Microsoft Heami Desktop'; zh = 'Microsoft Huihui Desktop' }
$xmlLang = @{ ko = 'ko-KR'; zh = 'zh-CN' }
$pitch = @{ ko = '-25%'; zh = '+0%' }
$fmt = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(22050, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)
$n = 0
foreach ($it in $items) {
  $lang = $it[0]; $text = $it[1]; $key = "$lang|$text"
  if ($man.ContainsKey($key) -and (Test-Path (Join-Path $hub $man[$key]))) { continue }
  $i = 1; while (Test-Path (Join-Path $outDir ("{0}-{1:D4}.wav" -f $lang, $i))) { $i++ }
  $name = "{0}-{1:D4}.wav" -f $lang, $i
  $s = New-Object System.Speech.Synthesis.SpeechSynthesizer
  $s.SetOutputToWaveFile((Join-Path $outDir $name), $fmt)
  $t = [System.Security.SecurityElement]::Escape($text)
  $ssml = "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='$($xmlLang[$lang])'><voice name='$($voice[$lang])'><prosody pitch='$($pitch[$lang])'>$t</prosody></voice></speak>"
  $s.SpeakSsml($ssml); $s.Dispose()
  $man[$key] = "audio/$name"; $n++
}
$man | ConvertTo-Json | Set-Content $manPath -Encoding UTF8
"Đã tạo $n file mới; tổng $($man.Count) mục."
