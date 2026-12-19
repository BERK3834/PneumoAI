param([Parameter(Mandatory=$true)][string]$KayitDosyasi)
$ErrorActionPreference='Stop'
$record=Get-Content -LiteralPath $KayitDosyasi -Raw -Encoding UTF8 | ConvertFrom-Json
foreach($name in @('Id','Tarih','Baslik','Yapilan','Dogrulama','AcikKalan','SonrakiAdim','DurumOzeti')) {
    if([string]::IsNullOrWhiteSpace([string]$record.$name)){throw "Eksik alan: $name"}
}
if($record.Id -notmatch '^[0-9A-Za-z_-]+$'){throw 'Id yalnız harf, sayı, alt çizgi ve tire içermeli.'}
$history=Join-Path $PSScriptRoot 'islem_gecmisi'
New-Item -ItemType Directory -Force -Path $history | Out-Null
$path=Join-Path $history ($record.Id+'.json')
if(Test-Path -LiteralPath $path){throw 'Bu işlem kaydı zaten var. Yeni bir Id kullanın.'}
$record | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $path -Encoding UTF8
$records=@(Get-ChildItem -LiteralPath $history -Filter *.json | Sort-Object Name | ForEach-Object {
    Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
})
function Format-Report($item) {
    return "# $($item.Baslik)`n`nTarih: $($item.Tarih)`n`n## Yapılan işlem`n`n$($item.Yapilan)`n`n## Doğrulama ve kanıt`n`n$($item.Dogrulama)`n`n## Açık kalanlar`n`n$($item.AcikKalan)`n`n## Sonraki adım`n`n$($item.SonrakiAdim)`n"
}
foreach($item in $records) {
    Format-Report $item | Set-Content -LiteralPath (Join-Path $history ($item.Id+'.md')) -Encoding UTF8
}
$latest=$records[-1]
Format-Report $latest | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'SON_ISLEM_RAPORU_TR.md') -Encoding UTF8
$overview=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'PROJE_TEMELI_TR.md') -Raw -Encoding UTF8
$body="# PneumoAI — Tüm süreç ve güncel durum`n`nSon kayıt: $($latest.Tarih)`n`n## Güncel durum`n`n$($latest.DurumOzeti)`n`n$overview`n`n## İşlem geçmişi`n"
foreach($item in $records){$body+="`n"+(Format-Report $item).Replace('# ','### ')}
$body | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'TUM_SUREC_VE_GUNCEL_DURUM_TR.md') -Encoding UTF8
Write-Output "Raporlar güncellendi. İşlem kaydı: $($record.Id); toplam kayıt: $($records.Count)"
