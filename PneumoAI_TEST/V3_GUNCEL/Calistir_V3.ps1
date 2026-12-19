param(
    [ValidateSet('check','pilot','full')][string]$Mode='check',
    [ValidateSet('gpu','cpu')][string]$Device='gpu',
    [string]$V2='C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_kendim_20261205_153639_v2',
    [string]$V21='C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_kendim_20261211_185930',
    [string]$OutputBase='C:/Users/ASUS/Desktop/PneumoAI_Ciktilar'
)
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
if(-not (Get-Command matlab -ErrorAction SilentlyContinue)){throw 'MATLAB command not found. See README_TR.md.'}
function MatlabPath([string]$Value){return $Value.Replace('\','/').Replace("'","''")}
$stamp=Get-Date -Format 'yyyyMMdd_HHmmss_fff'
$test=Join-Path $OutputBase "v3_test_$stamp"
$preflight=Join-Path $OutputBase "v3_onkontrol_$stamp"
$output=Join-Path $OutputBase "v3_${Mode}_$stamp"
$v2Arg=MatlabPath $V2; $v21Arg=MatlabPath $V21
$preflightArg=MatlabPath $preflight; $outputArg=MatlabPath $output
if($Mode -eq 'check'){
    $testArg=MatlabPath $test
    & matlab -batch "run_v3_tests('$testArg')" -logfile "v3_test_$stamp.log"
    if($LASTEXITCODE -ne 0){throw 'Software tests failed. Read the test log.'}
}
& matlab -batch "run_v3_preflight('$v2Arg','$v21Arg','$preflightArg')" -logfile "v3_preflight_$stamp.log"
if($LASTEXITCODE -ne 0){throw 'Data/environment inspection failed. Read the preflight log.'}
$check=Get-Content -LiteralPath (Join-Path $preflight 'preflight.json') -Raw | ConvertFrom-Json
Write-Host "Preflight report: $preflight"
if($Mode -eq 'check'){
    Write-Host "CPU ready: $($check.CPUReady); GPU ready: $($check.GPUReady)"
    Write-Host 'No real-data training started. If setup is missing, read KURULUM_TR.md.'
    return
}
$ready=if($Device -eq 'gpu'){$check.GPUReady}else{$check.CPUReady}
if(-not $ready){throw 'Training prerequisites missing. Read preflight.json and KURULUM_TR.md. No training started.'}
& matlab -batch "run_v3('$v2Arg','$v21Arg','$outputArg','$Mode','$Device')" -logfile "v3_${Mode}_$stamp.log"
if($LASTEXITCODE -ne 0){throw 'Training failed. Completed candidate models remain in the new output folder.'}
Write-Host "COMPLETED: $output"
Write-Host "Open: $output/V3_GORSEL_RAPOR.html"
