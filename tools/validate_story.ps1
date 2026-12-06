param([string]$Root)
# Проверка сценария, повторяющая логику GameController: ссылки, ресурсы,
# достижимость узлов и обход всех комбинаций выборов до финала.
$story = [IO.File]::ReadAllText((Join-Path $Root 'data\story.json'), [Text.Encoding]::UTF8) | ConvertFrom-Json
$nodes = @{}; $story.nodes.PSObject.Properties | ForEach-Object { $nodes[$_.Name] = $_.Value }
$locs = @{}; $story.locations.PSObject.Properties | ForEach-Object { $locs[$_.Name] = $_.Value }
$errors = 0; $missingAssets = @{}
function Test-Asset($rel) { if ($rel -and -not (Test-Path (Join-Path $Root "assets\$rel"))) { $script:missingAssets[$rel] = 1 } }
foreach ($l in $locs.Values) { Test-Asset $l.background; Test-Asset $l.music }
foreach ($c in $story.characters.PSObject.Properties) { Test-Asset $c.Value.sprite }
foreach ($id in $nodes.Keys) {
  $n = $nodes[$id]; $targets = @()
  if ($n.next) { $targets += $n.next }
  if ($n.choices) { $targets += $n.choices | ForEach-Object { $_.next } }
  if ($n.branch) { $targets += $n.branch.cases.PSObject.Properties | ForEach-Object { $_.Value }; $targets += $n.branch.default }
  foreach ($t in $targets) { if (-not $nodes.ContainsKey($t)) { "BROKEN LINK: $id -> $t"; $errors++ } }
  if (-not ($n.end -or $n.next -or $n.choices -or $n.branch)) { "DEAD END: $id"; $errors++ }
  if ($n.location -and -not $locs.ContainsKey($n.location)) { "UNKNOWN LOCATION: $id"; $errors++ }
  Test-Asset $n.background; Test-Asset $n.music; Test-Asset $n.sfx
}
# Обход всех путей
$visited = @{}; $endings = 0; $playable = @{}
function Walk($id, $flags, $loc, $depth) {
  if ($depth -gt 400) { "LOOP suspected at $id"; $script:errors++; return }
  while ($true) {
    $n = $script:nodes[$id]; $script:visited[$id] = 1
    if ($n.set) { foreach ($p in $n.set.PSObject.Properties) { $flags[$p.Name] = $p.Value } }
    if ($n.branch) { $v = $flags[$n.branch.flag]; $c = $n.branch.cases.PSObject.Properties[[string]$v]; $id = if ($c) { $c.Value } else { $n.branch.default }; continue }
    if ($n.location) { $loc = $n.location; if ($script:locs[$loc].playable) { $script:playable[$loc] = 1 } }
    if ($n.end) { $script:endings++; return }
    if ($n.choices) { foreach ($ch in $n.choices) { $f2 = $flags.Clone(); if ($ch.set) { foreach ($p in $ch.set.PSObject.Properties) { $f2[$p.Name] = $p.Value } }; Walk $ch.next $f2 $loc ($depth+1) }; return }
    $id = $n.next; $depth++
  }
}
Walk $story.meta.start @{} '' 0
$unreached = $nodes.Keys | Where-Object { -not $visited.ContainsKey($_) }
"Nodes: $($nodes.Count); reached: $($visited.Count); unreachable: $($unreached -join ', ')"
"Paths to ending: $endings; playable locations visited: $($playable.Keys -join ', ')"
"Missing assets (handled at runtime, need real files): "; $missingAssets.Keys | Sort-Object | ForEach-Object { "  $_" }
"Errors: $errors"
