$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = Split-Path -Parent $PSScriptRoot
$csc = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { throw 'Compilador C# (.NET Framework 4.x) não encontrado.' }

$singleExe = Join-Path $root '.tools/build-single/EcoVille.exe'
if (-not (Test-Path $singleExe)) { throw 'EcoVille.exe portátil não encontrado em .tools/build-single/.' }

$ico = Join-Path $root 'tools/installer/EcoVille.ico'
$manifest = Join-Path $root 'tools/installer/app.manifest'
$guide = Join-Path $root 'tools/installer/Como-jogar.txt'
$stageDir = Join-Path $root '.tools/installer-stage'
$payloadZip = Join-Path $root '.tools/installer-payload.zip'

if (Test-Path $stageDir) { Remove-Item -Recurse -Force $stageDir }
New-Item -ItemType Directory -Force $stageDir | Out-Null

# 1. Compilar Desinstalar-EcoVille.exe (~15 KB)
$uninstallExe = Join-Path $stageDir 'Desinstalar-EcoVille.exe'
& $csc /nologo /target:winexe /optimize+ /utf8output `
    "/win32icon:$ico" "/win32manifest:$manifest" `
    /r:System.Windows.Forms.dll `
    "/out:$uninstallExe" `
    (Join-Path $root 'tools/installer/EcoVilleUninstall.cs')
if ($LASTEXITCODE -ne 0) { throw "Falha ao compilar desinstalador ($LASTEXITCODE)." }

# 2. Montar payload.zip (EcoVille.exe + Desinstalar-EcoVille.exe + Como-jogar.txt + EcoVille.ico)
Copy-Item $singleExe (Join-Path $stageDir 'EcoVille.exe') -Force
Copy-Item $guide (Join-Path $stageDir 'Como-jogar.txt') -Force
Copy-Item $ico (Join-Path $stageDir 'EcoVille.ico') -Force
if (Test-Path $payloadZip) { Remove-Item -Force $payloadZip }
[System.IO.Compression.ZipFile]::CreateFromDirectory($stageDir, $payloadZip, [System.IO.Compression.CompressionLevel]::Optimal, $false)

# 3. Compilar Instalar-EcoVille.exe (instalador gráfico Windows único com payload embutido)
$outDir = Join-Path $root 'apresentacao'
New-Item -ItemType Directory -Force $outDir | Out-Null
$installerExe = Join-Path $outDir 'Instalar-EcoVille.exe'
& $csc /nologo /target:winexe /optimize+ /utf8output `
    "/win32icon:$ico" "/win32manifest:$manifest" `
    "/resource:$payloadZip,payload.zip" `
    /r:System.Drawing.dll /r:System.Windows.Forms.dll /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll `
    "/out:$installerExe" `
    (Join-Path $root 'tools/installer/EcoVilleSetup.cs')
if ($LASTEXITCODE -ne 0) { throw "Falha ao compilar instalador ($LASTEXITCODE)." }

# 4. Disponibilizar também executável portátil direto em apresentacao/EcoVille.exe
$portableExe = Join-Path $outDir 'EcoVille.exe'
Copy-Item $singleExe $portableExe -Force

# 5. Gerar dois ZIPs compactos (~37 MB cada): um com o instalador e outro portátil
$zipInstStage = Join-Path $root '.tools/zip-inst-stage'
if (Test-Path $zipInstStage) { Remove-Item -Recurse -Force $zipInstStage }
New-Item -ItemType Directory -Force $zipInstStage | Out-Null
Copy-Item $installerExe (Join-Path $zipInstStage 'Instalar-EcoVille.exe') -Force
Copy-Item $guide (Join-Path $zipInstStage 'Como-jogar.txt') -Force
$zipInstPath = Join-Path $outDir 'EcoVille-Instalador.zip'
if (Test-Path $zipInstPath) { Remove-Item -Force $zipInstPath }
[System.IO.Compression.ZipFile]::CreateFromDirectory($zipInstStage, $zipInstPath, [System.IO.Compression.CompressionLevel]::Optimal, $false)

$zipPortStage = Join-Path $root '.tools/zip-port-stage'
if (Test-Path $zipPortStage) { Remove-Item -Recurse -Force $zipPortStage }
New-Item -ItemType Directory -Force $zipPortStage | Out-Null
Copy-Item $portableExe (Join-Path $zipPortStage 'EcoVille.exe') -Force
Copy-Item $guide (Join-Path $zipPortStage 'Como-jogar.txt') -Force
$zipPortPath = Join-Path $outDir 'EcoVille-Windows.zip'
if (Test-Path $zipPortPath) { Remove-Item -Force $zipPortPath }
[System.IO.Compression.ZipFile]::CreateFromDirectory($zipPortStage, $zipPortPath, [System.IO.Compression.CompressionLevel]::Optimal, $false)

Write-Output ("BUILD_RELEASE_OK")
Write-Output ("  Instalar-EcoVille.exe   = " + [math]::Round((Get-Item $installerExe).Length / 1MB, 2) + " MB")
Write-Output ("  EcoVille-Instalador.zip = " + [math]::Round((Get-Item $zipInstPath).Length / 1MB, 2) + " MB")
Write-Output ("  EcoVille.exe (portátil) = " + [math]::Round((Get-Item $portableExe).Length / 1MB, 2) + " MB")
Write-Output ("  EcoVille-Windows.zip    = " + [math]::Round((Get-Item $zipPortPath).Length / 1MB, 2) + " MB")
