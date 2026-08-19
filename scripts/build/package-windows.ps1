$ErrorActionPreference = 'Stop'

$Root = Resolve-Path (Join-Path $PSScriptRoot '../..')
$Package = Get-Content (Join-Path $Root 'package.json') | ConvertFrom-Json
$Version = $Package.version

Push-Location $Root
try {
    pnpm install --frozen-lockfile
    pnpm build

    $iscc = Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6/ISCC.exe'
    if (-not (Test-Path $iscc)) {
        throw 'Inno Setup 6 não encontrado. Instale-o antes de gerar o instalador.'
    }

    & $iscc 'installer/windows/agente_pessoal.iss'
    if ($LASTEXITCODE -ne 0) {
        throw "ISCC falhou com código $LASTEXITCODE"
    }

    $output = Join-Path $Root "installer/windows/output/agente_pessoal_setup_${Version}.exe"
    if (-not (Test-Path $output)) {
        throw "Artefato não encontrado: $output"
    }

    Write-Output "Instalador criado: $output"
}
finally {
    Pop-Location
}
