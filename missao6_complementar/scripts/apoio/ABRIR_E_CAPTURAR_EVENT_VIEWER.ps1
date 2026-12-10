$Base = Split-Path -Parent $MyInvocation.MyCommand.Path
Remove-Item (Join-Path $Base "exec_fim.txt") -ErrorAction SilentlyContinue
$Prints = Join-Path $Base "analise\prints"
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing @"
using System; using System.Runtime.InteropServices; using System.Drawing; using System.Drawing.Imaging;
public class Cap3 {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
  [DllImport("user32.dll")] public static extern IntPtr FindWindow(string c,string t);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h,int x,int y,int w,int hh,bool r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  public delegate bool EP(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EP f, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder sb, int n);
  public static IntPtr Find(string t) {
    IntPtr found = IntPtr.Zero;
    EnumWindows(delegate(IntPtr h, IntPtr l) {
      if (!IsWindowVisible(h)) return true;
      var sb = new System.Text.StringBuilder(256); GetWindowText(h, sb, 256);
      if (sb.ToString() == t) { RECT r; GetWindowRect(h, out r); if (r.R - r.L > 300) { found = h; return false; } }
      return true; }, IntPtr.Zero);
    return found;
  }
  public static void Save(IntPtr h, string p) {
    RECT r; GetWindowRect(h, out r); int w=r.R-r.L, hh=r.B-r.T;
    using (var b = new Bitmap(w, hh)) { using (var g = Graphics.FromImage(b)) { IntPtr dc=g.GetHdc(); PrintWindow(h, dc, 2); g.ReleaseHdc(dc); } b.Save(p, ImageFormat.Png); }
  }
}
"@
$view = Join-Path $env:ProgramData "Microsoft\Event Viewer\Views\view_techcorp.xml"
#Start-Process -FilePath "$env:windir\System32\mmc.exe" -ArgumentList "eventvwr.msc /v:`"$view`""
Start-Sleep -Seconds 10
$h=[Cap3]::Find("Visualizador de Eventos"); $p = if($h -ne [IntPtr]::Zero){ [pscustomobject]@{MainWindowHandle=$h;MainWindowTitle="Visualizador de Eventos"} } else { $null }
$log=@()
if($p){
  [Cap3]::ShowWindow($p.MainWindowHandle,1) | Out-Null
  [Cap3]::MoveWindow($p.MainWindowHandle,20,20,1100,760,$true) | Out-Null
  [Cap3]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
  Start-Sleep -Seconds 4
  $sc=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp=New-Object System.Drawing.Bitmap 1100,760
  $g=[System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen(20,20,0,0,$bmp.Size)
  $bmp.Save((Join-Path $Prints "12_event_viewer_corpsync.png"),[System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose();$bmp.Dispose()
  $log += "OK titulo: $($p.MainWindowTitle)"
} else { $log += "mmc sem janela" }
$log | Out-File (Join-Path $Base "exec_console6.txt") -Encoding utf8
