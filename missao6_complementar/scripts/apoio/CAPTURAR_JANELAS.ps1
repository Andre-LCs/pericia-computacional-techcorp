$Base = Split-Path -Parent $MyInvocation.MyCommand.Path
$Prints = Join-Path $Base "analise\prints"; New-Item -ItemType Directory -Force -Path $Prints | Out-Null
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing @"
using System; using System.Runtime.InteropServices; using System.Drawing; using System.Drawing.Imaging;
public class Cap2 {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
  public static void Save(IntPtr h, string p) {
    RECT r; GetWindowRect(h, out r); int w=r.R-r.L, hh=r.B-r.T;
    using (var b = new Bitmap(w, hh)) { using (var g = Graphics.FromImage(b)) { IntPtr dc=g.GetHdc(); PrintWindow(h, dc, 2); g.ReleaseHdc(dc); } b.Save(p, ImageFormat.Png); }
  }
}
"@
$log=@()
foreach($line in Get-Content (Join-Path $Base "cap_targets.txt")){
  if(-not $line.Trim()){continue}
  $t,$f = $line -split '\|'
  $p = Get-Process | Where-Object { $_.MainWindowTitle -like "*$t*" -and $_.MainWindowHandle -ne 0 } | Select-Object -First 1
  if($p){ [Cap2]::Save($p.MainWindowHandle,(Join-Path $Prints $f)); $log += "OK  $f <- $($p.MainWindowTitle)" } else { $log += "FALHA $t" }
}
$log | Out-File (Join-Path $Base "cap_resultado.txt") -Encoding utf8
