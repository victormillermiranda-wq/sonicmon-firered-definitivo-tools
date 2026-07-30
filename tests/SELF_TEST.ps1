$ErrorActionPreference='Stop'
$repo=Split-Path -Parent $PSScriptRoot
$engine=Join-Path $repo 'engine\0.1.0\engine.ps1'
$temp=Join-Path $env:TEMP ('SONICMON_TEST_'+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temp -Force|Out-Null
try{
  $profile=Join-Path $temp 'profile.json'
  '{"project":{"id":"sonicmon-firered-definitivo-ptbr"},"automation":{"one_click_fully_automatic":true}}'|Set-Content -LiteralPath $profile -Encoding UTF8
  $env:SONICMON_ENGINE_MODE='SELF_TEST'
  $env:SONICMON_PROJECT_ROOT=$temp
  $env:SONICMON_PROFILE_PATH=$profile
  $env:SONICMON_STATE_PATH=Join-Path $temp 'state.json'
  $env:SONICMON_MEDIA_RECORD=Join-Path $temp 'media.json'
  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $engine
  if($LASTEXITCODE -ne 0){throw "SELF_TEST falhou: $LASTEXITCODE"}
  Write-Host 'PACOTE VALIDADO.'
}finally{Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue}
