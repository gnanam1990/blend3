param([string]$Work = $PSScriptRoot)
$ErrorActionPreference = "Stop"
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
Import-Module (Join-Path $vs 'Common7/Tools/Microsoft.VisualStudio.DevShell.dll')
Enter-VsDevShell -VsInstallPath $vs -SkipAutomaticLocation -DevCmdArguments '-arch=x64 -host_arch=x64' | Out-Null
$source = Join-Path $Work 'stockfish15/src'
$obj = Join-Path $Work 'cpp-objects'
New-Item -Force -ItemType Directory $obj | Out-Null
Push-Location $obj
try {
  & lib.exe /nologo /machine:x64 "/def:$Work/julia984_eval.def" /name:julia984_eval.dll /out:julia984_eval.lib
  if($LASTEXITCODE){throw 'Import library failed'}
  $flags = @('/nologo','/O2','/GL','/Ob3','/MT','/EHsc','/std:c++17','/arch:AVX2','/DNDEBUG','/DUSE_POPCNT','/DUSE_PEXT','/DNNUE_EMBEDDING_OFF','/c')
  $srcs = @(Get-ChildItem "$source/*.cpp" | Where-Object { $_.Name -notin @('evaluate.cpp','misc.cpp') } | ForEach-Object FullName)
  $srcs += (Join-Path $source 'syzygy/tbprobe.cpp')
  & cl.exe @flags /MP8 @srcs
  if($LASTEXITCODE){throw 'Common compilation failed'}
  & cl.exe @flags /DJULIA_CLASSICAL_BLEND "$source/evaluate.cpp" "$source/misc.cpp"
  if ($LASTEXITCODE) { throw 'Evaluation compilation failed' }
  $objects = @(Get-ChildItem '*.obj' | ForEach-Object FullName)
  & link.exe /nologo /LTCG /opt:ref /opt:icf "/out:$Work/blend3.exe" @objects julia984_eval.lib advapi32.lib
  if ($LASTEXITCODE) { throw 'Link failed' }
} finally { Pop-Location }
