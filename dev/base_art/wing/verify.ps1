$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class V {
  const int W=512,H=282,J=1024;
  static int[] L(string p) { using (var b = new Bitmap(p)) { Console.WriteLine("size {0}: {1}x{2}", System.IO.Path.GetFileName(p), b.Width, b.Height); var a = new int[b.Width*b.Height];
    var d = b.LockBits(new Rectangle(0,0,b.Width,b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb); Marshal.Copy(d.Scan0,a,0,a.Length); b.UnlockBits(d); return a; } }
  static int[] Join(int[] a, int[] b) { var r = new int[J*H]; for (int y=0;y<H;y++) { Array.Copy(a,y*W,r,y*J,W); Array.Copy(b,y*W,r,y*J+W,W); } return r; }
  static double Lum(int c) { return (c>>16&255)*0.299 + (c>>8&255)*0.587 + (c&255)*0.114; }
  public static void Run(string dir, string arch) {
    int A = unchecked((int)0xFF000042);
    string[] n = { "", "_visual", "_bg" }; var w = new int[3][]; var b = new int[3][]; var o = new int[3][];
    for (int k=0;k<3;k++) { w[k]=L(dir+"/wing"+n[k]+".png"); b[k]=L(dir+"/base"+n[k]+".png"); o[k]=L(arch+"/base"+n[k]+".png"); }
    foreach (var p in new[]{new{N="wing",M=w[0]}, new{N="base",M=b[0]}}) { var h = new SortedDictionary<string,int>(); foreach (int c in p.M) { var s=c.ToString("X8"); if(!h.ContainsKey(s)) h[s]=0; h[s]++; }
      var t = new List<string>(); foreach (var kv in h) t.Add(kv.Key+"="+kv.Value); Console.WriteLine("{0} material colours ({1}): {2}", p.N, h.Count, string.Join(" ", t.ToArray())); }
    var m = Join(w[0],b[0]); var v = Join(w[1],b[1]); var g = Join(w[2],b[2]);
    int fs=0, fa=0, tot=0; for (int x=60;x<=964;x++) { tot++; int c=m[216*J+x]; if (c!=0 && c!=A) fs++; if (m[215*J+x]==A) fa++; }
    Console.WriteLine("floor joined x60..964 (wing 60..511 + base 0..452): row216 solid {0}/{2}, row215 air {1}/{2}", fs, fa, tot);
    int bad=0; for (int y=110;y<=215;y++) for (int x=60;x<=452;x++) if (w[0][y*W+x]!=A) bad++; Console.WriteLine("wing non-air in x60..452 y110..215: {0}", bad);
    int cbad=0; for (int y=176;y<=215;y++) for (int x=452;x<=572;x++) if (m[y*J+x]!=A) cbad++; Console.WriteLine("corridor joined x452..572 y176..215 non-air: {0}", cbad);
    var seen = new bool[J*H]; var q = new Queue<int>(); int start = 200*J+256; seen[start]=true; q.Enqueue(start); int reach=0; bool tr=false, br=false;
    while (q.Count>0) { int i=q.Dequeue(); reach++; int x=i%J,y=i/J; if (x==0||y==0||x==J-1||y==H-1) { br=true; continue; }
      foreach (int j in new int[]{i-1,i+1,i-J,i+J}) { if (m[j]==0) tr=true; else if (m[j]==A && !seen[j]) { seen[j]=true; q.Enqueue(j); } } }
    int air=0, hi=0, top=999; for (int i=0;i<J*H;i++) if (m[i]==A) { air++; if (i/J<56) hi++; top=Math.Min(top,i/J); }
    Console.WriteLine("flood: reached {0} of {1} air; touches transparent: {2}; touches outer border: {3}", reach, air, tr, br);
    Console.WriteLine("air above y56: {0}; highest air row: {1}", hi, top);
    var trans = new List<int>(); for (int i=0;i<J*H;i++) if (m[i]==0) { int x=i%J,y=i/J; bool e=false; if (x>0&&m[i-1]!=0) e=true; if (x<J-1&&m[i+1]!=0) e=true; if (y>0&&m[i-J]!=0) e=true; if (y<H-1&&m[i+J]!=0) e=true; if (e) trans.Add(i); }
    double min=1e9; for (int i=0;i<J*H;i++) if (m[i]==A) { int x=i%J,y=i/J; if (x>0 && x<J-1 && m[i-1]==A && m[i+1]==A && m[i-J]==A && m[i+J]==A) continue;
      min = Math.Min(min, Math.Min(Math.Min(x, J-1-x), Math.Min(y,H-1-y)));
      foreach (int t in trans) { double dx=t%J-x, dy=t/J-y, d=Math.Sqrt(dx*dx+dy*dy)-1; if (d<min) min=d; } }
    Console.WriteLine("minimum shell thickness (joined): {0:F1} px", min);
    int noBg=0, mis=0, pa=0; for (int i=0;i<J*H;i++) { if (m[i]==A && (g[i]>>24&255)!=255) noBg++; bool sol=m[i]!=0&&m[i]!=A; if (sol != ((v[i]>>24&255)==255)) mis++; foreach (int c in new int[]{v[i],g[i]}) { int a=c>>24&255; if (a!=0&&a!=255) pa++; } }
    Console.WriteLine("air without opaque bg: {0}; visual/solid mismatches: {1}; partial alpha: {2}", noBg, mis, pa);
    foreach (var p in new[]{new{N="wing",M=w[0],G=w[2]}, new{N="base",M=b[0],G=b[2]}}) { double s=0; int c=0, low=0; for (int i=0;i<W*H;i++) if (p.M[i]==A) { double l=Lum(p.G[i]); s+=l; c++; if (l<25) low++; } Console.WriteLine("{0} bg average brightness under air: {1:F1}; under 25: {2:F2}%", p.N, s/c, 100.0*low/c); }
    { double s=0; int c=0; for (int y=154;y<216;y++) foreach (int cx in new int[]{92,157,222,290,355,420}) for (int x=cx-29;x<cx+29;x++) { s+=Lum(w[2][y*W+x]); c++; } Console.WriteLine("wing bg behind plots average brightness: {0:F1}", s/c); }
    for (int k=0;k<3;k++) { int diff=0, ch=0; for (int y=0;y<H;y++) for (int x=0;x<W;x++) if (b[k][y*W+x]!=o[k][y*W+x]) { if (x>75) diff++; else ch++; } Console.WriteLine("base{0}: pixels changed at x>75: {1}; changed at x<=75: {2}", n[k], diff, ch); }
    int sm=0; var mm = new List<int>(); for (int y=0;y<H;y++) if (w[0][y*W+511]!=b[0][y*W]) { sm++; mm.Add(y); }
    Console.WriteLine("seam: material rows differing wing x511 / base x0: {0} [{1}]", sm, string.Join(",", mm.ConvertAll(i=>i.ToString()).ToArray()));
  }
}
'@
$dir = $PSScriptRoot -replace '\\','/'; $sp = $dir -replace '/stage2/A1$',''
[V]::Run($dir, "$sp/stage/arch")
foreach ($n in 'hide_decor.xml','hide_mouse.xml') {
  [xml]$x = Get-Content -Raw "$dir/$n"
  $refs = [regex]::Matches((Get-Content -Raw "$dir/$n"), 'mods/extraction/files/([\w\.]+)') | % { $_.Groups[1].Value } | Sort-Object -Unique
  $missing = @($refs | ? { -not (Test-Path "$dir/$_") -and -not (Test-Path "$sp/stage/decor/$_") })
  "$n parses; referenced: $($refs -join ', '); missing: $($missing.Count) $($missing -join ',')"
}
