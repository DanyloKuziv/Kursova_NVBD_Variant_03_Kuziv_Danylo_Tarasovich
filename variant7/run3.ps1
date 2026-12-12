$p = 'C:\Users\user\Desktop\baz\Integration Services HR_ETL\Integration Services HR_ETL\Package1.dtsx'
$sw = [Diagnostics.Stopwatch]::StartNew()
& dtexec /F $p /Rep EW > C:\Users\user\Desktop\baz\run3.log 2>&1
$rc = $LASTEXITCODE
$q = @"
SET NOCOUNT ON;
SELECT 'DimEmp', COUNT(*), SUM(CASE WHEN IsCurrent=1 THEN 1 ELSE 0 END) FROM HRDW.dim.DimEmployee
UNION ALL SELECT 'bakEmp', COUNT(*), SUM(CASE WHEN IsCurrent=1 THEN 1 ELSE 0 END) FROM HRDW.bak.DimEmployee_20261212
UNION ALL SELECT 'DimDept', COUNT(*), SUM(CASE WHEN IsCurrent=1 THEN 1 ELSE 0 END) FROM HRDW.dim.DimDepartment
UNION ALL SELECT 'DimPos', COUNT(*), 0 FROM HRDW.dim.DimPosition
UNION ALL SELECT 'DimVT', COUNT(*), 0 FROM HRDW.dim.DimVacationType
UNION ALL SELECT 'DimTR', COUNT(*), 0 FROM HRDW.dim.DimTerminationReason
UNION ALL SELECT 'FactMove', COUNT(*), 0 FROM HRDW.fact.FactEmployeeMovement
UNION ALL SELECT 'bakMove', COUNT(*), 0 FROM HRDW.bak.FactEmployeeMovement_20261212
UNION ALL SELECT 'FactVac', COUNT(*), 0 FROM HRDW.fact.FactVacation
UNION ALL SELECT 'StgEmpChg', COUNT(*), 0 FROM HRDW.etl.StgDimEmployeeChg
UNION ALL SELECT 'StgDeptChg', COUNT(*), 0 FROM HRDW.etl.StgDimDepartmentChg
UNION ALL SELECT 'Audit', COUNT(*), 0 FROM HRDW.etl.TableRowAudit;
SELECT TOP 12 CAST(LogID AS varchar(10)) + ' ' + ISNULL(CAST(PackageName AS varchar(60)),'') + ' ' + ISNULL(CAST(Status AS varchar(20)),'') FROM HRDW.etl.PackageLog ORDER BY LogID DESC;
SELECT 'sysssislog', COUNT(*) FROM HRDW.dbo.sysssislog;
"@
$r = & sqlcmd -S .\LOCALHOST -E -W -h -1 -Q $q 2>&1 | Out-String
$err = (Get-Content C:\Users\user\Desktop\baz\run3.log | Select-String -Pattern '^Error:|DTExec:|Elapsed:' -Context 0,3 | Select-Object -First 6 | ForEach-Object { $_.Line + ' ' + ($_.Context.PostContext -join ' ') }) -join "`n"
("rc=$rc secs=" + [int]$sw.Elapsed.TotalSeconds + "`n" + $r + "`n" + $err) | Set-Clipboard
