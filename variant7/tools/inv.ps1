$r = "C:\Users\user\nvbd\Kursova_NVBD_Variant_07"
$o = @()
$o += "== TREE =="
Get-ChildItem $r -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\(bin|obj|\.vs|\.git)\\' } | ForEach-Object { $o += ("{0,10} {1:yyyy-MM-dd HH:mm} {2}" -f $_.Length, $_.LastWriteTime, $_.FullName.Substring($r.Length)) }
$o += "== VIDEOS =="
Get-ChildItem C:\Users\user -Recurse -File -Include *.mp4,*.mkv,*.mov,*.avi,*.wmv,*.webm -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-3) } | ForEach-Object { $o += ("{0,12} {1:yyyy-MM-dd HH:mm} {2}" -f $_.Length, $_.LastWriteTime, $_.FullName) }
$o += "== DOCS =="
Get-ChildItem C:\Users\user\Desktop,C:\Users\user\Documents,C:\Users\user\Downloads,$r -Recurse -File -Include *.docx,*.pdf,*.md -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-2) } | ForEach-Object { $o += ("{0,10} {1:yyyy-MM-dd HH:mm} {2}" -f $_.Length, $_.LastWriteTime, $_.FullName) }
$o += "== GIT =="
Push-Location $r; $o += (git remote -v 2>&1 | Out-String); $o += (git log --oneline -15 2>&1 | Out-String); $o += (git status -s 2>&1 | Select-Object -First 30 | Out-String); Pop-Location
$o -join "`r`n" | Set-Clipboard
"DONE"
