using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;

public class L {
  public int W,H; public int[] p;
  public L(int w,int h){W=w;H=h;p=new int[w*h];}
  static int C(string s){ return unchecked((int)0xff000000)|Convert.ToInt32(s,16); }
  public void Px(int x,int y,string c){ if(x>=0&&y>=0&&x<W&&y<H) p[y*W+x]=C(c); }
  public void Clr(int x,int y){ if(x>=0&&y>=0&&x<W&&y<H) p[y*W+x]=0; }
  public bool On(int x,int y){ return x>=0&&y>=0&&x<W&&y<H&&p[y*W+x]!=0; }
  public void R(int x,int y,int w,int h,string c){ for(int j=0;j<h;j++)for(int i=0;i<w;i++)Px(x+i,y+j,c); }
  // box lit from above: top row light, bottom row dark
  public void B(int x,int y,int w,int h,string lt,string md,string dk){ R(x,y,w,h,md); R(x,y,w,1,lt); if(h>1)R(x,y+h-1,w,1,dk); }
  // pattern rows; map chars to colours
  public void M(int x,int y,string rows,params string[] map){
    var d=new Dictionary<char,string>(); foreach(var m in map) d[m[0]]=m.Substring(2);
    var r=rows.Split('/'); for(int j=0;j<r.Length;j++)for(int i=0;i<r[j].Length;i++){ string c; if(d.TryGetValue(r[j][i],out c)) Px(x+i,y+j,c); } }
  public void Line(int x0,int y0,int x1,int y1,string c){ int n=Math.Max(Math.Abs(x1-x0),Math.Abs(y1-y0)); if(n==0){Px(x0,y0,c);return;} for(int i=0;i<=n;i++)Px((int)Math.Floor(x0+(x1-x0)*(double)i/n+0.5),(int)Math.Floor(y0+(y1-y0)*(double)i/n+0.5),c); }
  // stamp a part onto this layer with a 1px dark outline around the part
  public void Add(L s){ int o=C("14100f");
    for(int y=0;y<H;y++)for(int x=0;x<W;x++) if(!s.On(x,y)&&(s.On(x-1,y)||s.On(x+1,y)||s.On(x,y-1)||s.On(x,y+1))) p[y*W+x]=o;
    for(int i=0;i<p.Length;i++) if(s.p[i]!=0) p[i]=s.p[i]; }
  public void Over(L s){ for(int i=0;i<p.Length;i++) if(s.p[i]!=0) p[i]=s.p[i]; }
  public L New(){ return new L(W,H); }
  public void Save(string path){
    int top=H,side=W; for(int y=0;y<H;y++)for(int x=0;x<W;x++)if(On(x,y)){ if(y<top)top=y; int s=Math.Min(x,W-1-x); if(s<side)side=s; }
    var b=new Bitmap(W-2*side,H-top,PixelFormat.Format32bppArgb);
    for(int y=0;y<b.Height;y++)for(int x=0;x<b.Width;x++){ int v=p[(y+top)*W+x+side]; b.SetPixel(x,y,v==0?Color.FromArgb(0,0,0,0):Color.FromArgb(v)); }
    b.Save(path,ImageFormat.Png); Console.WriteLine(System.IO.Path.GetFileName(path)+" "+b.Width+"x"+b.Height); b.Dispose(); }
}

public static partial class Art {
  // palette
  const string S0="1c1a17",S1="2a2620",S2="3a342a",M1="524936",M2="6b5f45",T1="8a7a56",T2="a99a6e",T3="c4b688";
  const string W0="2e1d14",W1="4a2f1e",W2="6e4629",W3="946338",W4="b98449",W5="d4a263";
  const string I0="2b2d33",I1="4a4e57",I2="7a808b",I3="aeb5bd",I4="dde2e6";
  const string G0="7a4d16",G1="b57a22",G2="e0a83a",G3="ffe08a";
  const string R0="4d1a1c",R1="7d2a28",R2="a8433a",R3="cc6a4c";
  const string U0="1d2b45",U1="2f4a73",U2="4f7aa8",U3="7fa8cc";
  const string P0="cbb98d",P1="e8dcb4",P2="a08c66";
  const string V0="3b1f5c",V1="6b3aa0",V2="a06be0",V3="dcb8ff";
  const string E0="1f4a35",E1="3c8f5a",E2="8fe0a0";
  const string OL="14100f";
}
