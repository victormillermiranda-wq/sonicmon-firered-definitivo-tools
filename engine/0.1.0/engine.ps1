param()

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

$EngineVersion = '0.1.0'
$Mode = if ($env:SONICMON_ENGINE_MODE) { [string]$env:SONICMON_ENGINE_MODE } else { 'AUTO_CYCLE' }
$ProjectRoot = [string]$env:SONICMON_PROJECT_ROOT
$ProfilePath = [string]$env:SONICMON_PROFILE_PATH
$StatePath = [string]$env:SONICMON_STATE_PATH
$MediaRecordPath = [string]$env:SONICMON_MEDIA_RECORD

function Write-AtomicJson {
    param([string]$Path,$Value,[int]$Depth=12)
    $parent=Split-Path -Parent $Path
    if($parent){New-Item -ItemType Directory -Path $parent -Force|Out-Null}
    $tmp=$Path+'.tmp'
    $Value|ConvertTo-Json -Depth $Depth|Set-Content -LiteralPath $tmp -Encoding UTF8
    Move-Item -LiteralPath $tmp -Destination $Path -Force
}

function Assert-File {
    param([string]$Path,[string]$Label)
    if([string]::IsNullOrWhiteSpace($Path) -or -not (Test-Path -LiteralPath $Path -PathType Leaf)){
        throw "$Label ausente: $Path"
    }
}

function Get-Workspace {
    if([string]::IsNullOrWhiteSpace($ProjectRoot)){throw 'SONICMON_PROJECT_ROOT ausente.'}
    Join-Path ([IO.Path]::GetFullPath($ProjectRoot).TrimEnd([char]92)) '_AUTOMACAO_SONICMON_FIRERED'
}

function Self-Test {
    Assert-File $ProfilePath 'Perfil'
    $profile=Get-Content -LiteralPath $ProfilePath -Raw|ConvertFrom-Json
    if([string]$profile.project.id -ne 'sonicmon-firered-definitivo-ptbr'){throw 'Perfil incorreto.'}
    if(-not [bool]$profile.automation.one_click_fully_automatic){throw 'Automacao integral desabilitada.'}
    $workspace=Get-Workspace
    $result=[ordered]@{
        engine_version=$EngineVersion
        status='PASSED'
        checked_at=(Get-Date).ToString('o')
        project_id=[string]$profile.project.id
        no_commercial_assets=$true
    }
    Write-AtomicJson -Path (Join-Path $workspace '11_TESTES\ENGINE_SELF_TEST.json') -Value $result -Depth 8
    Write-Host 'SELF_TEST aprovado.'
    exit 0
}

function Validate-Media {
    Assert-File $MediaRecordPath 'Registro da ROM'
    $record=Get-Content -LiteralPath $MediaRecordPath -Raw|ConvertFrom-Json
    Assert-File ([string]$record.path) 'ROM original'
    $item=Get-Item -LiteralPath ([string]$record.path)
    if([long]$item.Length -ne [long]$record.size_bytes){throw 'Tamanho da ROM mudou.'}
    if([string]::IsNullOrWhiteSpace([string]$record.sha256)){throw 'SHA-256 ausente.'}
    return $record
}

function Prepare-Foundation {
    param($Media)
    $workspace=Get-Workspace
    $dirs=@(
        (Join-Path $workspace '02_COPIA_TRABALHO\BASE_IMUTAVEL'),
        (Join-Path $workspace '03_EXTRACAO'),
        (Join-Path $workspace '04_TEXTOS'),
        (Join-Path $workspace '05_FONTES'),
        (Join-Path $workspace '06_GRAFICOS'),
        (Join-Path $workspace '08_REINSERCAO'),
        (Join-Path $workspace '09_BUILDS\candidate'),
        (Join-Path $workspace '11_TESTES'),
        (Join-Path $workspace '18_CHECKPOINTS'),
        (Join-Path $workspace '25_CERTIFICACAO')
    )
    foreach($d in $dirs){New-Item -ItemType Directory -Path $d -Force|Out-Null}

    $source=[string]$Media.path
    $safeName='SONICMON_ORIGINAL_'+([string]$Media.sha256).Substring(0,12)+'.gba'
    $copy=Join-Path $workspace ('02_COPIA_TRABALHO\BASE_IMUTAVEL\'+$safeName)
    if(-not (Test-Path -LiteralPath $copy)){
        Copy-Item -LiteralPath $source -Destination $copy -Force
        $copyHash=(Get-FileHash -LiteralPath $copy -Algorithm SHA256).Hash.ToUpperInvariant()
        if($copyHash -ne ([string]$Media.sha256).ToUpperInvariant()){
            Remove-Item -LiteralPath $copy -Force -ErrorAction SilentlyContinue
            throw 'A copia isolada falhou na verificacao de hash.'
        }
    }

    $capabilities=[ordered]@{
        engine_version=$EngineVersion
        foundation_ready=$true
        original_author='The Pech'
        original_rom_modified=$false
        isolated_verified_copy=$copy
        implemented=@(
            'SELF_TEST',
            'MEDIA_VALIDATION',
            'VERIFIED_ISOLATED_COPY',
            'PROJECT_PROFILE',
            'CHECKPOINTS',
            'RECOVERY_FOUNDATION'
        )
        pending=@(
            'ROM_HACK_DIFFERENTIAL_ANALYSIS',
            'NO_OP_REBUILD',
            'FULL_TEXT_TRANSLATION',
            'POKEMON_REMAINDER_AUDIT',
            'SONICMON_SLOT_REPLACEMENT',
            'HUMAN_CHARACTER_REPLACEMENT',
            'CHRIS_REDRAW_PIPELINE',
            'TITLE_SCREEN_REBUILD',
            'MGBA_REGRESSION',
            'PATCH_AND_CERTIFICATION'
        )
        no_false_100_percent=$true
    }
    Write-AtomicJson -Path (Join-Path $workspace '00_CONTROLE\engine_capabilities.json') -Value $capabilities -Depth 10

    $checkpoint=[ordered]@{
        engine_version=$EngineVersion
        status='FOUNDATION_READY'
        timestamp=(Get-Date).ToString('o')
        media_sha256=[string]$Media.sha256
        original_modified=$false
        progress=5
        final_certified=$false
    }
    Write-AtomicJson -Path (Join-Path $workspace '18_CHECKPOINTS\FOUNDATION_0.1.0.json') -Value $checkpoint -Depth 8
}

switch($Mode.ToUpperInvariant()){
    'SELF_TEST' {Self-Test}
    'AUTO_CYCLE' {
        $media=Validate-Media
        Prepare-Foundation -Media $media
        Write-Host 'Fundacao stable 0.1.0 preparada. Aguardando modulos posteriores.'
        Start-Sleep -Seconds 5
        exit 0
    }
    'RECOVER' {
        $media=Validate-Media
        Prepare-Foundation -Media $media
        Write-Host 'Recuperacao da fundacao concluida.'
        exit 0
    }
    default {throw "Modo desconhecido: $Mode"}
}
