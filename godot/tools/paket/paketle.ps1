# Godot'dan dışa aktarılan exe'yi kayıpsız küçültür.
# Kullanım: powershell -ExecutionPolicy Bypass -File godot\tools\paket\paketle.ps1 godot\build\Otomat.exe Otomat.exe
param([Parameter(Mandatory)][string]$Girdi, [Parameter(Mandatory)][string]$Cikti)
$ErrorActionPreference = 'Stop'
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"; $kaynak = Join-Path $PSScriptRoot 'Baslat.cs'
$g = (Resolve-Path $Girdi).Path; $c = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Cikti); if ($g -eq $c) { throw 'Girdi ve çıktı aynı dosya olamaz.' }
$d = Join-Path ([IO.Path]::GetTempPath()) ("otomat-paket-" + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory $d | Out-Null
try {
  Add-Type -AssemblyName System.Drawing
  $ico = [Drawing.Icon]::ExtractAssociatedIcon($g); $png = New-Object IO.MemoryStream; $ico.ToBitmap().Save($png, [Drawing.Imaging.ImageFormat]::Png); $p = $png.ToArray()
  $w = New-Object IO.BinaryWriter([IO.File]::Create("$d\s.ico")); foreach ($v in 0, 1, 1) { $w.Write([uint16]$v) }; foreach ($v in $ico.Width, $ico.Height, 0, 0) { $w.Write([byte]$v) }; $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$p.Length); $w.Write([uint32]22); $w.Write($p); $w.Close()
  & $csc /nologo /codepage:65001 /platform:x64 /target:exe "/out:$d\p.exe" /r:System.Windows.Forms.dll /r:System.Drawing.dll $kaynak; if ($LASTEXITCODE) { throw 'derleme' }
  $i = Start-Process "$d\p.exe" -ArgumentList '/paketle', "`"$g`"", "`"$d\oyun`"" -Wait -PassThru -WindowStyle Hidden; if ($i.ExitCode) { throw "sıkıştırma $($i.ExitCode)" }
  & $csc /nologo /codepage:65001 /optimize /platform:x64 /target:winexe "/win32icon:$d\s.ico" "/out:$d\Otomat.exe" "/resource:$d\oyun,oyun" /r:System.Windows.Forms.dll /r:System.Drawing.dll $kaynak; if ($LASTEXITCODE) { throw 'derleme' }
  Copy-Item "$d\Otomat.exe" $c -Force; "{0:N1} MB -> {1:N1} MB" -f ((Get-Item $g).Length / 1MB), ((Get-Item $c).Length / 1MB)
} finally { Remove-Item $d -Recurse -Force }
