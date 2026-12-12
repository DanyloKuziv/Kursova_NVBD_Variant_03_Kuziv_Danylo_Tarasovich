$dir = 'C:\Users\user\Desktop\baz\Integration Services HR_ETL\Integration Services HR_ETL'
$cur = Join-Path $dir 'Package1.dtsx'
$new = 'C:\Users\user\Desktop\baz\Package1_new.dtsx'
$hash = (Get-FileHash $new -Algorithm SHA256).Hash.Substring(0,16).ToLower()
if (-not (Test-Path 'C:\Users\user\Desktop\baz\Package1_prev_2050.dtsx')) { Copy-Item $cur 'C:\Users\user\Desktop\baz\Package1_prev_2050.dtsx' }
$old = [IO.File]::ReadAllText($cur)
$txt = [IO.File]::ReadAllText($new)
$m = [regex]::Match($old, '(?s)<ScriptProject\b.*?</ScriptProject>')
if (-not $m.Success) { "hash=$hash NO_SCRIPT_IN_OLD" | Set-Clipboard; exit }
$cnt = ([regex]::Matches($txt, '<ScriptProject\b[^>]*/>')).Count
$out = [regex]::Replace($txt, '<ScriptProject\b[^>]*/>', [System.Text.RegularExpressions.MatchEvaluator]{ param($x) $m.Value })
[IO.File]::WriteAllText($cur, $out, (New-Object System.Text.UTF8Encoding($false)))
"hash=$hash script_len=$($m.Length) placeholders=$cnt out_len=$((Get-Item $cur).Length)" | Set-Clipboard
$v = & dtexec /F $cur /Validate /Rep E 2>&1 | Out-String
$vres = ($v -split "`n" | Where-Object { $_ -match 'Description|DTExec' } | Select-Object -First 8) -join "`n"
"$(Get-Clipboard)`nVALIDATE: $vres" | Set-Content C:\Users\user\Desktop\baz\step1.txt
if ($v -match 'DTSER_SUCCESS') {
  & powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\user\Desktop\baz\run3.ps1
  "$(Get-Content C:\Users\user\Desktop\baz\step1.txt -Raw)`n$(Get-Clipboard -Raw)" | Set-Clipboard
} else { Get-Content C:\Users\user\Desktop\baz\step1.txt -Raw | Set-Clipboard }
