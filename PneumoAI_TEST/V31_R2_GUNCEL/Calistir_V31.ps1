param([ValidateSet('check','prepare','pilot','full')][string]$Mode='check',
 [ValidateSet('gpu','cpu')][string]$Device='gpu',[string]$Masks='',
 [string]$OutputBase='C:/Users/ASUS/Desktop/PneumoAI_Ciktilar')
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
$stamp=Get-Date -Format 'yyyyMMdd_HHmmss_fff'
$out=(Join-Path $OutputBase "v31_${Mode}_$stamp").Replace('\','/').Replace("'","''")
$maskArg=$Masks.Replace('\','/').Replace("'","''")
if($Mode -eq 'check'){
 & matlab -batch "run_v31_tests" -logfile "v31_tests_$stamp.log"
 if($LASTEXITCODE -ne 0){throw 'Tests failed. Read log.'}
}
& matlab -batch "c=p31.defaults;c.Masks='$maskArg';run_v31('$Mode','$out',c,'$Device');" -logfile "v31_${Mode}_$stamp.log"
if($LASTEXITCODE -ne 0){throw 'V3.1 failed. Read log; old data preserved.'}
Write-Host "Output: $out"
