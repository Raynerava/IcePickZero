param(
    [string]$Game = 'C:\Program Files (x86)\Steam\steamapps\common\PUKEY_GODDESS_SHOT_TRICK'
)
$ErrorActionPreference='Stop'
$name='zIcePickZero_999_P'
$project='PUKEY_GODDESS_SHOT_TRICK'
$paks=Join-Path $Game "$project\Content\Paks"
$source=Join-Path $paks "$project-Windows.utoc"
$retoc=Join-Path $PSScriptRoot 'work\retoc\retoc.exe'
$dest=Join-Path $PSScriptRoot "IcePickZero\$project\Content\Paks\~mods"
$stage=Join-Path $PSScriptRoot ('work\build-'+[guid]::NewGuid().ToString('N'))
$id='49cde19b8428216e00000001'
$asset='BP_SkillEffect_AddAlcoholMax'
function Invoke-RetocTool {
    & $retoc @args
    if ($LASTEXITCODE -ne 0) { throw "retoc failed ($LASTEXITCODE)" }
}
New-Item -ItemType Directory -Path "$stage\shell","$stage\check",$dest -Force | Out-Null
Invoke-RetocTool get $source $id "$stage\original.bin"
if ((Get-FileHash "$stage\original.bin").Hash -ne '6DCB91C85421A4D5388E877E5DD6F8019ACDF3562390EC8208BF09A0D583ED9F') {throw 'Unexpected effect asset. Review game update.'}
$users=@(Invoke-RetocTool list --path --store $source | Where-Object { $_.Contains('FPackageId(7935668568419585353)') })
if ($users.Count -ne 1 -or !$users[0].Contains('/DA_SkillItemV2_0003.uasset')) {throw 'The effect is not exclusive to Cool Off.'}
# Use retoc for container metadata only. Keep the original UE 5.8 Zen payload.
Invoke-RetocTool to-legacy $paks "$stage\legacy" -f $asset --no-shaders --no-script-objects --version UE5_7
Invoke-RetocTool to-zen "$stage\legacy" "$stage\shell\$name.utoc" --version UE5_7
Invoke-RetocTool unpack-raw "$stage\shell\$name.utoc" "$stage\raw"
$original=[IO.File]::ReadAllBytes("$stage\original.bin")
$offset=[BitConverter]::ToInt32($original,28)+8*10
# BCS_DrinkerStatusComponent.AddAlcoholMax(int) -> SetAlcoholMax(int).
# The card supplies -3/-2/-1/-1. The battle setter clamps each to zero.
if ([BitConverter]::ToUInt64($original,$offset) -ne 6585505547776112121L) {throw 'Unexpected function import'}
$patched=$original.Clone()
[BitConverter]::GetBytes([long]8839301740244783060).CopyTo($patched,$offset)
[IO.File]::WriteAllBytes("$stage\raw\chunks\$id",$patched)
Invoke-RetocTool pack-raw "$stage\raw" "$stage\check\$name.utoc"
Copy-Item -LiteralPath "$stage\shell\$name.pak" -Destination "$stage\check"
Invoke-RetocTool verify "$stage\check\$name.utoc"
Invoke-RetocTool get "$stage\check\$name.utoc" $id "$stage\readback.bin"
if ((Get-FileHash "$stage\readback.bin").Hash -ne (Get-FileHash "$stage\raw\chunks\$id").Hash) {throw 'Readback failed'}
$chunks=@(Invoke-RetocTool list --path "$stage\check\$name.utoc")
if ($chunks.Count -ne 2 -or !($chunks -match "/$asset.uasset")) {throw 'Unexpected package list'}
Copy-Item -LiteralPath "$paks\global.utoc","$paks\global.ucas" -Destination "$stage\check"
Invoke-RetocTool to-legacy "$stage\check" "$stage\inspect" -f $asset --no-shaders --no-script-objects --version UE5_7
$header=(Get-ChildItem "$stage\inspect" -Filter '*.uasset' -Recurse).FullName
$names=[Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($header)).Split([char]0)
if ($names -cnotcontains 'SetAlcoholMax' -or $names -ccontains 'AddAlcoholMax') {throw 'Unexpected resolved function'}
foreach ($ext in 'ucas','utoc','pak') {
    Copy-Item -LiteralPath "$stage\check\$name.$ext" -Destination $dest
}
Get-FileHash "$dest\$name.*"
Write-Output $stage
