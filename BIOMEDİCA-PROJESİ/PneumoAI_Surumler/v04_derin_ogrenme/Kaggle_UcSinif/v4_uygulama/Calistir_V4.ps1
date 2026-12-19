param([ValidateSet('app','check','masks','review')][string]$Mode='app',
 [string]$MaskFolder='C:/Users/ASUS/Documents/ChatGPT/BIOMEDİCA-PROJESİ/PneumoAI_Surumler/ortak/v31_masks_20261216')
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
function MatlabPath([string]$p){return $p.Replace('\','/').Replace("'","''")}
$root=MatlabPath $PSScriptRoot
if($Mode -eq 'check'){
 $stamp=Get-Date -Format 'yyyyMMdd_HHmmss_fff'
 $out="C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v4_check_$stamp"
 & matlab -batch "run_v4_tests('$out')" -logfile "v4_check_$stamp.log"
 if($LASTEXITCODE -ne 0){throw 'V4 test failed; read log.'}
 Write-Host "Output: $out"
}else{
 $mask=MatlabPath $MaskFolder
 $action=switch($Mode){'app'{'pneumo_app'} 'masks'{"annotate_masks_v31('$mask')"} 'review'{"review_masks_v4('$mask')"}}
 & matlab -desktop -r "cd('$root');$action;"
}
