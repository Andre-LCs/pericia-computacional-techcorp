# Verificacao / analise do Caso TechCorp - executa APOS RODAR_TUDO.bat (como Administrador)
$ErrorActionPreference = "Continue"
$Base   = Split-Path -Parent $MyInvocation.MyCommand.Path
$Out    = Join-Path $Base "analise"
$Prints = Join-Path $Out "prints"
New-Item -ItemType Directory -Force -Path $Out,$Prints | Out-Null
$Root   = "C:\LabForensic\Caso_TechCorp"
$Nova   = Join-Path $Root "Nova_Evidencia"
$Copia  = Join-Path $Base "LabForensic_copia\Caso_TechCorp"
function Save($name,$text){ $text | Out-File -FilePath (Join-Path $Out $name) -Encoding utf8 }

Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing @"
using System; using System.Runtime.InteropServices; using System.Drawing; using System.Drawing.Imaging;
public class Cap {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
  public static void Save(IntPtr h, string p) {
    RECT r; GetWindowRect(h, out r); int w=r.R-r.L, hh=r.B-r.T;
    using (var b = new Bitmap(w, hh)) { using (var g = Graphics.FromImage(b)) { IntPtr dc=g.GetHdc(); PrintWindow(h, dc, 2); g.ReleaseHdc(dc); } b.Save(p, ImageFormat.Png); }
  }
}
"@
function Snap($titlePart,$file){
  $p = Get-Process | Where-Object { $_.MainWindowTitle -like "*$titlePart*" -and $_.MainWindowHandle -ne 0 } | Select-Object -First 1
  if($p){ [Cap]::Save($p.MainWindowHandle,(Join-Path $Prints $file)); "print salvo: $file ($($p.MainWindowTitle))" } else { "janela '$titlePart' nao encontrada" }
}

# ---------- 0. Ambiente
Save "00_ambiente.txt" ((Get-ComputerInfo | Select-Object WindowsProductName,WindowsVersion,OsBuildNumber,CsName | Format-List | Out-String) + "PowerShell: $($PSVersionTable.PSVersion)`r`nUsuario: $(whoami)`r`nData: $(Get-Date -Format o)`r`nAdmin: $(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))")

# ---------- 1. Integridade: C:\LabForensic atual x copia feita logo apos a geracao
$cmp = Get-ChildItem $Copia -Recurse -File | ForEach-Object {
  $rel = $_.FullName.Substring($Copia.Length+1)
  $cur = Join-Path $Root $rel
  [pscustomobject]@{ Arquivo=$rel; HashCopia=(Get-FileHash $_.FullName -Algorithm SHA256).Hash; HashAtual= $(if(Test-Path $cur){(Get-FileHash $cur -Algorithm SHA256).Hash}else{"AUSENTE"}) }
}
$cmp | ForEach-Object { $_ | Add-Member Status $(if($_.HashCopia -eq $_.HashAtual){"IGUAL"}else{"DIFERENTE"}) -PassThru } | Export-Csv (Join-Path $Out "01_integridade_antes_depois.csv") -NoTypeInformation -Encoding UTF8

# ---------- 2. Inventario + SHA256 + MD5 (Missao 6)
Get-ChildItem $Nova -Recurse -File | ForEach-Object {
  [pscustomobject]@{ Arquivo=$_.FullName; Tamanho=$_.Length; SHA256=(Get-FileHash $_.FullName -Algorithm SHA256).Hash; MD5=(Get-FileHash $_.FullName -Algorithm MD5).Hash; Modificado=$_.LastWriteTime.ToString("s"); Criado=$_.CreationTime.ToString("s") }
} | Export-Csv (Join-Path $Out "02_inventario_missao6.csv") -NoTypeInformation -Encoding UTF8

# ---------- 3. Busca de URLs / indicadores
Get-ChildItem $Root -Recurse -File -Include *.txt,*.csv,*.json,*.cfg,*.log,*.c,*.ps1,*.py | Select-String -Pattern "http://","https://","evil","hacker","CorpSync" |
  Select-Object @{n='Arquivo';e={$_.Path.Substring($Root.Length+1)}},LineNumber,@{n='Linha';e={$_.Line.Trim()}} | Export-Csv (Join-Path $Out "03_busca_urls_indicadores.csv") -NoTypeInformation -Encoding UTF8

# ---------- 4. Strings do executavel (analise estatica)
$exe = Join-Path $Nova "Executaveis\TechCorp_Sync_Diagnostic.exe"
if(Test-Path $exe){
  $bytes = [IO.File]::ReadAllBytes($exe)
  $asc = [Text.Encoding]::ASCII.GetString($bytes)
  $uni = [Text.Encoding]::Unicode.GetString($bytes)
  $a = [regex]::Matches($asc,'[\x20-\x7E]{6,}') | ForEach-Object { $_.Value }
  $u = [regex]::Matches($uni,'[\x20-\x7E]{6,}') | ForEach-Object { $_.Value }
  Save "04_strings_exe.txt" (@("# ASCII") + $a + @("# UTF-16") + $u)
  Save "04_strings_exe_indicadores.txt" ((@($a)+@($u)) | Where-Object { $_ -match 'http|evil|hacker|DNS|CorpSync|Network|User-Agent|Simulation|SIMULA|192\.|198\.|203\.' } | Sort-Object -Unique)
  $pe = [BitConverter]::ToUInt32($bytes,0x3C); $ts=[BitConverter]::ToUInt32($bytes,$pe+8)
  Save "04_pe_info.txt" ("Tamanho: $($bytes.Length)`r`nPE TimeDateStamp: " + ([DateTimeOffset]::FromUnixTimeSeconds($ts).UtcDateTime.ToString('o')) + "`r`n" + ([Reflection.AssemblyName]::GetAssemblyName($exe) | Out-String))
}

# ---------- 5. Metadados EXIF das imagens
$ex = foreach($img in Get-ChildItem (Join-Path $Nova "Imagens") -File){
  $im = [System.Drawing.Image]::FromFile($img.FullName)
  $props = foreach($pi in $im.PropertyItems){ $v = try{ [Text.Encoding]::ASCII.GetString($pi.Value).Trim([char]0) }catch{""}; "{0:X4}={1}" -f $pi.Id,$v }
  [pscustomobject]@{ Arquivo=$img.Name; Largura=$im.Width; Altura=$im.Height; Tamanho=$img.Length; Props=($props -join " | "); Modificado=$img.LastWriteTime.ToString("s") }
  $im.Dispose()
}
$ex | Export-Csv (Join-Path $Out "05_exif_imagens.csv") -NoTypeInformation -Encoding UTF8

# ---------- 6. Execucao dinamica controlada (uma unica vez) com print da janela
$dyn = @()
if(Test-Path $exe){
  $dyn += "Execucao: $(Get-Date -Format o)"
  $cmdline = "/c title TechCorp_Diagnostic_Console & (ping -n 14 127.0.0.1 >nul) | `"$exe`""
  $proc = Start-Process -FilePath "conhost.exe" -ArgumentList "cmd.exe $cmdline" -PassThru
  Start-Sleep -Seconds 6
  $dyn += Snap "TechCorp_Diagnostic_Console" "06_execucao_diagnostico.png"
  Start-Sleep -Seconds 12
  $dyn += "Fim: $(Get-Date -Format o)"
}
Save "06_execucao_dinamica.txt" $dyn
Copy-Item (Join-Path $Nova "Logs\*") $Out -ErrorAction SilentlyContinue -Recurse -Destination (New-Item -ItemType Directory -Force -Path (Join-Path $Out "logs_pos_execucao"))

# ---------- 7. Event Viewer (Application) - eventos do caso
$ev = Get-WinEvent -LogName Application -MaxEvents 2000 -ErrorAction SilentlyContinue | Where-Object { $_.Message -like '*CorpSync_Service*' -or $_.ProviderName -eq 'CorpSync_Service' }
$ev | Select-Object TimeCreated,Id,ProviderName,LevelDisplayName,Message | Export-Csv (Join-Path $Out "07_eventos_application.csv") -NoTypeInformation -Encoding UTF8
Save "07_eventos_resumo.txt" (($ev | Select-Object TimeCreated,Id,ProviderName,LevelDisplayName,@{n='Msg';e={$_.Message}} | Format-List | Out-String))

# ---------- 8. PCAP controlado com pktmon (loopback 127.0.0.1:8080)
$net = Join-Path $Root "Network"; $log=@()
$py = (Get-Command python -ErrorAction SilentlyContinue).Source; if(-not $py){ $c="C:\Python314\python.exe"; if(Test-Path $c){$py=$c} }
$etl = Join-Path $net "PktMon.etl"; $pcap = Join-Path $net "C2_Traffic_Capture.pcapng"
$log += "python: $py"
if($py -and (Get-Command pktmon.exe -ErrorAction SilentlyContinue)){
  $log += (& pktmon.exe stop 2>&1 | Out-String); $log += (& pktmon.exe filter remove 2>&1 | Out-String)
  $log += (& pktmon.exe filter add LAB -p 8080 2>&1 | Out-String)
  $log += (& pktmon.exe start --capture --comp all --pkt-size 0 --file-name $etl 2>&1 | Out-String)
  $srv = Start-Process -FilePath $py -ArgumentList "`"$net\lab_server.py`"" -WindowStyle Hidden -PassThru
  Start-Sleep -Seconds 2
  $log += (& powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$net\generate_lab_http.ps1" 2>&1 | Out-String)
  Start-Sleep -Seconds 2
  $log += (& pktmon.exe stop 2>&1 | Out-String)
  if(-not $srv.HasExited){ Stop-Process -Id $srv.Id -Force }
  $log += (& pktmon.exe etl2pcap $etl --out $pcap 2>&1 | Out-String)
  $log += (& pktmon.exe filter remove 2>&1 | Out-String)
} else { $log += "pktmon ou python indisponivel" }
if(Test-Path $pcap){ $log += "PCAP: $pcap $((Get-Item $pcap).Length) bytes SHA256 $((Get-FileHash $pcap).Hash)" }
Save "08_pcap_log.txt" $log

"CONCLUIDO" | Out-File (Join-Path $Out "FIM.txt")
