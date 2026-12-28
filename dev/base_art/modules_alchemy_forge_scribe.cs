using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;

public class L {
  public int W,H; public int[] p;
  public L(int w,int h){W=w;H=h;p=new int[w*h];}
  static int C(string s){ return unchecked((int)0xff000000)|Convert.ToInt32(s,16); }
  public void Px(int x,int y,string c){ if(x>=0&&y>=0&&x<W&&y<H) p[y*W+x]=C(c); }
  public bool On(int x,int y){ return x>=0&&y>=0&&x<W&&y<H&&p[y*W+x]!=0; }
  public void R(int x,int y,int w,int h,string c){ for(int j=0;j<h;j++)for(int i=0;i<w;i++)Px(x+i,y+j,c); }
  public void B(int x,int y,int w,int h,string lt,string md,string dk){ R(x,y,w,h,md); R(x,y,w,1,lt); if(h>1)R(x,y+h-1,w,1,dk); }
  public void M(int x,int y,string rows,params string[] map){
    var d=new Dictionary<char,string>(); foreach(var m in map) d[m[0]]=m.Substring(2);
    var r=rows.Split('/'); for(int j=0;j<r.Length;j++)for(int i=0;i<r[j].Length;i++){ string c; if(d.TryGetValue(r[j][i],out c)) Px(x+i,y+j,c); } }
  public void Line(int x0,int y0,int x1,int y1,string c){ int n=Math.Max(Math.Abs(x1-x0),Math.Abs(y1-y0)); if(n==0){Px(x0,y0,c);return;} for(int i=0;i<=n;i++)Px((int)Math.Floor(x0+(x1-x0)*(double)i/n+0.5),(int)Math.Floor(y0+(y1-y0)*(double)i/n+0.5),c); }
  public void Add(L s){ int o=C("14100f");
    for(int y=0;y<H;y++)for(int x=0;x<W;x++) if(!s.On(x,y)&&(s.On(x-1,y)||s.On(x+1,y)||s.On(x,y-1)||s.On(x,y+1))) p[y*W+x]=o;
    for(int i=0;i<p.Length;i++) if(s.p[i]!=0) p[i]=s.p[i]; }
  public void Over(L s){ for(int i=0;i<p.Length;i++) if(s.p[i]!=0) p[i]=s.p[i]; }
  public void Save(string path){
    int lo=W,hi=-1; for(int y=0;y<H;y++)for(int x=0;x<W;x++)if(On(x,y)){ if(x<lo)lo=x; if(x>hi)hi=x; }
    int sh=(W-(hi-lo+1))/2-lo;
    var b=new Bitmap(W,H,PixelFormat.Format32bppArgb);
    for(int y=0;y<H;y++)for(int x=0;x<W;x++){ int sx=x-sh; int v=(sx>=0&&sx<W)?p[y*W+sx]:0; b.SetPixel(x,y,v==0?Color.FromArgb(0,0,0,0):Color.FromArgb(v)); }
    b.Save(path,ImageFormat.Png); b.Dispose(); Console.WriteLine(System.IO.Path.GetFileName(path)+" width "+(hi-lo+1)+" shift "+sh); }
}

// Part: draw on a fresh layer, stamp with outline when disposed
public sealed class P : IDisposable { public L a; L c; bool o; public P(L c,bool outline){this.c=c;o=outline;a=new L(c.W,c.H);} public void Dispose(){ if(o)c.Add(a); else c.Over(a);} }

public static class Art {
  const string OL="14100f",S0="1c1a17",S1="2a2620",S2="3a342a",M1="524936",M2="6b5f45",T1="8a7a56",T2="a99a6e",T3="c4b688";
  const string W0="2e1d14",W1="4a2f1e",W2="6e4629",W3="946338",W4="b98449",W5="d4a263";
  const string I0="2b2d33",I1="4a4e57",I2="7a808b",I3="aeb5bd",I4="dde2e6";
  const string G0="7a4d16",G1="b57a22",G2="e0a83a",G3="ffe08a",WH="fff6d0",OR="e87a2a";
  const string R0="4d1a1c",R1="7d2a28",R2="a8433a",R3="cc6a4c";
  const string U0="1d2b45",U1="2f4a73",U2="4f7aa8",U3="7fa8cc";
  const string PA="cbb98d",PB="e8dcb4",PD="a08c66";
  const string V0="3b1f5c",V1="6b3aa0",V2="a06be0",V3="dcb8ff";
  const string E0="1f4a35",E1="3c8f5a",E2="8fe0a0",E3="d6ffd9";
  // copper
  const string C0="5a2a1a",C1="8c4526",C2="b86534",C3="de8c4c",C4="ffc083";
  // muted cloth for plots
  const string K0="39332b",K1="575043",K2="756d59",K3="8d846c";

  static void Dim(L c){ for(int i=0;i<c.p.Length;i++){ int v=c.p[i]; if(v==0) continue; int r=(v>>16)&255,g=(v>>8)&255,b=v&255; if(r<=25) continue;
      c.p[i]=unchecked((int)0xff000000)|((int)(r*0.82)<<16)|((int)(g*0.82)<<8)|(int)(b*0.84); } }
  static P Part(L c){ return new P(c,true); }
  static P Glow(L c){ return new P(c,false); }

  public static void All(string d){
    for(int i=0;i<4;i++){
      var a=new L(58,62); Alchemy(a,i); if(i==0)Dim(a); a.Save(d+"/hm_alchemy_"+i+".png");
      var f=new L(58,62); Forge(f,i); if(i==0)Dim(f); f.Save(d+"/hm_forge_"+i+".png");
      var s=new L(58,62); Scribe(s,i); if(i==0)Dim(s); s.Save(d+"/hm_scribe_"+i+".png");
    }
  }

  // ---------- shared plot props (level 0) ----------
  // signpost with a board 17x13; returns nothing, pictogram drawn by caller at (x+2,y+2)
  static void Sign(L c,int x,int y){
    using(var p=Part(c)){ p.a.R(x+7,y+12,3,61-(y+12),W2); p.a.R(x+9,y+12,1,61-(y+12),W1); }
    using(var p=Part(c)){ p.a.B(x,y,17,13,W3,W2,W1); p.a.R(x+2,y+2,13,9,W0); p.a.Px(x+1,y+1,I2); p.a.Px(x+15,y+1,I2); }
  }
  static void Crate(L c,int x,int y,int w,int h){
    using(var p=Part(c)){ p.a.B(x,y,w,h,W3,W2,W0); p.a.R(x,y+1,1,h-2,W3); p.a.R(x+w-1,y+1,1,h-2,W1);
      p.a.R(x+2,y+2,w-4,h-4,W1); p.a.Line(x+2,y+h-3,x+w-3,y+2,W2); p.a.R(x+2,y+2,w-4,1,W0); }
  }
  // stack of loose planks, staggered
  static void Planks(L c,int x,int w){
    int[] off={0,2,-1};
    for(int i=0;i<3;i++) using(var p=Part(c)){ int y=58-i*3; int px=x+off[i]; int pw=w-(i==2?3:0); p.a.B(px,y,pw,3,W3,W2,W1); p.a.R(px,y,2,3,W4); p.a.Px(px+pw-3,y+1,I1); }
  }
  // rolled drawing, lying
  static void Roll(L c,int x,int y){
    using(var p=Part(c)){ p.a.R(x+1,y,9,4,PD); p.a.R(x+1,y,9,1,PA); p.a.R(x+1,y+3,9,1,W3); p.a.R(x,y,2,4,PA); p.a.Px(x,y+1,W2); p.a.Px(x,y+2,W1); p.a.R(x+5,y,2,4,R1); p.a.Px(x+5,y,R2); }
  }
  // canvas tarp over parts: smooth lumpy top lit from above, two long folds, rope
  static void Cloth(L c,int x,int[] top){
    int w=top.Length; const string CD="2c3446",CM="46536c",CL="5d6b86",CH="8592ab";
    using(var p=Part(c)){
      for(int i=0;i<w;i++){ int y0=61-top[i]; p.a.R(x+i,y0,1,61-y0,CM); p.a.Px(x+i,y0,CH); p.a.Px(x+i,y0+1,CL); p.a.Px(x+i,60,CD); if(i>=w-4) p.a.R(x+i,y0+2,1,59-y0,CD); }
      int a=w/4,b=2*w/3;
      p.a.Line(x+a+2,61-top[a+2]+3,x+a-1,59,CD); p.a.Line(x+a+1,61-top[a+1]+3,x+a-2,59,CL);
      p.a.Line(x+b,61-top[b]+3,x+b+2,59,CD); p.a.Line(x+b-1,61-top[b-1]+3,x+b+1,59,CL);
      for(int i=1;i<w-1;i++){ p.a.Px(x+i,53,W1); }
      p.a.R(x+w/2-1,52,3,3,W2); p.a.Px(x+w/2,52,W4); p.a.Px(x+w/2-1,55,W1); p.a.Px(x+w/2-2,56,W1); p.a.Px(x+w/2+1,55,W1); p.a.Px(x+w/2+1,56,W1);
    }
  }
  // wooden stake with a red rag marking the plot
  static void Stake(L c,int x){ using(var p=Part(c)){ p.a.R(x,52,2,9,W3); p.a.R(x+1,52,1,9,W1); p.a.R(x,52,2,2,R2); } }
  // ---------- ALCHEMY ----------
  static void Table(L c,int x,int w){
    using(var p=Part(c)){ p.a.R(x+4,54,w-8,2,W1); p.a.R(x+4,54,w-8,1,W2); }
    foreach(int lx in new int[]{x+2,x+w-6}) using(var p=Part(c)){ p.a.R(lx,48,4,13,W2); p.a.R(lx,48,1,13,W3); p.a.R(lx+3,48,1,13,W1); p.a.R(lx,48,4,1,W0); }
    using(var p=Part(c)){ p.a.B(x,44,w,4,W5,W3,W1); p.a.R(x,45,w,1,W4); p.a.Px(x+2,46,I3); p.a.Px(x+w-3,46,I3); p.a.Px(x+w/3,46,W2); p.a.Px(x+w/3+1,46,W2); p.a.Px(x+2*w/3,46,W1); }
  }
  // small bottle 5x8, bottom at y+7
  static void Bottle(L c,int x,int y,string lt,string md,string dk){
    using(var p=Part(c)){ p.a.M(x,y,".ccc./..g../..g../.lmm./llmmm/lmmmd/mmmdd/.ddd.","c:"+W4,"g:"+I3,"l:"+lt,"m:"+md,"d:"+dk); p.a.Px(x+1,y+4,WH); }
  }
  static void Mortar(L c,int x){
    using(var p=Part(c)){ p.a.Line(x+6,33,x+10,29,I3); p.a.Line(x+5,34,x+9,30,I2); p.a.R(x+9,28,3,2,I4); }
    using(var p=Part(c)){ p.a.M(x,36,"TTTTTTTTTT/.tttttttm./.tttttttm./..tttttm../...mmmm.../..tttttm..","T:"+T3,"t:"+T1,"m:"+M2); p.a.R(x+2,36,6,1,E1); p.a.Px(x+3,36,E2); p.a.Px(x+1,37,T2); p.a.Px(x+2,38,T2); }
  }
  static void Burner(L c,int x){ // tripod 11 wide, ring at 36
    using(var p=Part(c)){ p.a.B(x+3,42,5,2,G2,G1,G0); p.a.R(x+4,40,3,2,I2); }
    using(var p=Glow(c)){ p.a.M(x+3,37,".yy../yWWy./oWWo.",  "y:"+G3,"W:"+WH,"o:"+OR); }
    using(var p=Part(c)){ p.a.Line(x+1,37,x-1,43,I2); p.a.Line(x+9,37,x+11,43,I1); p.a.R(x,36,11,1,I3); }
  }  static void BigFlask(L c,int x,int y,string lt,string md,string dk){ // round bottom 11x13
    using(var p=Part(c)){ p.a.M(x,y,"...ggggg.../....g.g..../....g.g..../....g.g..../...g...g.../..g.....g../.LLLLLLLLL./.mmmmmmmmm./.mmmmmmmmd./..mmmmmdd../...ddddd...","g:"+I3,"L:"+lt,"m:"+md,"d:"+dk);
      p.a.R(x+5,y+1,1,4,S2); p.a.R(x+4,y+4,3,2,S2); p.a.R(x+3,y+5,5,1,S2); p.a.Px(x+2,y+7,WH); p.a.Px(x+2,y+8,lt); p.a.Px(x+3,y+5,I4); }
  }
  static void Still(L c){ // copper pot on the left of the table
    using(var p=Part(c)){ p.a.B(5,41,13,3,I2,I1,I0); p.a.Px(8,42,OR); p.a.Px(9,42,G3); p.a.Px(10,42,OR); p.a.Px(13,42,OR); p.a.Px(14,42,G3); }
    using(var p=Part(c)){ // pot
      p.a.R(6,31,11,1,C3); p.a.R(5,32,13,1,C3); p.a.R(4,33,15,6,C2); p.a.R(5,39,13,1,C1); p.a.R(6,40,11,1,C0);
      p.a.R(6,33,2,5,C3); p.a.Px(7,33,C4); p.a.Px(7,34,C4); p.a.R(16,33,3,6,C1); p.a.R(18,34,1,4,C0);
      p.a.R(4,36,15,1,C0); for(int i=6;i<18;i+=3) p.a.Px(i,36,G3); }
    using(var p=Part(c)){ // helm
      p.a.R(9,23,5,1,C4); p.a.R(8,24,7,1,C3); p.a.R(7,25,9,3,C2); p.a.R(8,28,7,2,C2); p.a.R(7,30,9,1,C3);
      p.a.Px(8,25,C4); p.a.Px(8,26,C3); p.a.R(14,25,2,3,C1); p.a.R(13,28,2,2,C1); p.a.R(10,22,3,1,G2); p.a.Px(11,21,G3); }
  }

  static void Alchemy(L c,int lv){
    if(lv==0){
      Sign(c,3,35);
      using(var p=Glow(c)){ p.a.M(9,37,"..ggg../...g.../...g.../..g.g../.gLLLg./gLLLLLg/gLLLLLg/.ggggg.","g:"+PA,"L:"+E1); }
      Crate(c,41,50,13,11);
      Planks(c,22,17);
      // copper swan neck peeking out from under the tarp
      using(var p=Part(c)){ p.a.R(32,39,9,3,C2); p.a.R(32,39,9,1,C4); p.a.R(38,42,3,7,C2); p.a.R(40,42,1,7,C1); p.a.R(32,42,3,6,C2); p.a.R(32,42,1,6,C3); }
      Cloth(c,26,new int[]{3,6,9,11,12,13,13,14,14,15,15,15,14,13,10,6,3});
      Roll(c,43,45);
      BigFlask(c,18,39,E1,E0,E0);
      return; }
    if(lv==1){
      Table(c,9,40);
      // tripod burner with a flask of green brew
      Burner(c,16);
      BigFlask(c,16,24,E2,E1,E0);
      Mortar(c,33);
      Roll(c,22,50);
      using(var p=Glow(c)){ p.a.Px(20,22,E2); p.a.Px(22,21,E1); }
      return; }
    if(lv==2){
      Table(c,3,52);
      Crate(c,11,51,13,10);
      Still(c);
      // swan neck and coil down into a receiver
      using(var p=Part(c)){ p.a.R(14,24,8,2,C3); p.a.R(14,25,8,1,C1); p.a.R(21,24,2,6,C2); }
      for(int k=0;k<3;k++) using(var p=Part(c)){ int y=29+k*3; p.a.R(20,y,7,1,C4); p.a.R(19,y+1,2,1,C2); p.a.R(26,y+1,3,1,C1); p.a.R(21,y+1,5,1,C0); }
      using(var p=Part(c)){ p.a.R(26,38,7,1,C3); p.a.R(32,35,2,3,C2); }
      BigFlask(c,28,33,V3,V2,V1);
      Bottle(c,40,36,U3,U2,U1); Bottle(c,47,36,R3,R2,R1);
      // little rack above the right side
      foreach(int x in new int[]{38,52}) using(var p=Part(c)){ p.a.R(x,22,2,22,W2); p.a.R(x,22,1,22,W3); }
      using(var p=Part(c)){ p.a.B(37,30,18,2,W4,W3,W1); }
      Bottle(c,40,22,E2,E1,E0); Bottle(c,47,22,G3,G2,G1);
      using(var p=Glow(c)){ p.a.Px(33,29,V3); p.a.Px(34,26,V2); p.a.Px(32,23,V2); }
      return; }
    // level 3
    Table(c,2,54);
    Crate(c,10,51,13,10);
    // glowing keg under the table
    using(var p=Part(c)){ p.a.B(36,50,11,11,W4,W2,W0); p.a.R(36,52,11,1,I2); p.a.R(36,58,11,1,I1); p.a.R(39,54,5,3,E1); p.a.Px(40,54,E2); p.a.Px(41,54,E2); }
    // back frame with the potion shelf
    foreach(int x in new int[]{3,26}) using(var p=Part(c)){ p.a.R(x,8,2,36,W2); p.a.R(x,8,1,36,W3); p.a.Px(x,7,G3); p.a.Px(x+1,7,G2); }
    using(var p=Part(c)){ p.a.B(2,16,28,2,W5,W3,W1); }
    Bottle(c,6,8,R3,R2,R1); Bottle(c,12,8,U3,U2,U1); Bottle(c,18,8,V3,V2,V1);
    using(var p=Part(c)){ p.a.M(24,11,".c./.g./lmm/mmd/mmd","c:"+W4,"g:"+I3,"l:"+G3,"m:"+G2,"d:"+G1); }
    Still(c);
    // pipe from the still helm to the column
    using(var p=Part(c)){ p.a.R(14,24,19,2,C3); p.a.R(14,25,19,1,C1); p.a.R(21,23,2,4,G2); p.a.Px(21,23,G3); }
    for(int k=0;k<3;k++) using(var p=Part(c)){ int y=29+k*3; p.a.R(21,y,7,1,C4); p.a.R(20,y+1,2,1,C2); p.a.R(27,y+1,3,1,C1); p.a.R(22,y+1,5,1,C0); }
    using(var p=Part(c)){ p.a.R(24,26,2,3,C2); }
    BigFlask(c,23,33,V3,V2,V1);
    // tall glass column
    using(var p=Part(c)){ p.a.B(33,40,17,4,G3,G1,G0); }
    using(var p=Part(c)){ p.a.R(36,9,11,31,E0); p.a.R(36,9,11,4,S2); p.a.R(36,13,11,27,E1); p.a.R(38,13,7,27,E1); p.a.R(39,15,5,23,E2); p.a.R(36,13,11,1,E3); p.a.R(46,14,1,26,E0); p.a.R(45,30,1,10,E0);
      p.a.R(37,10,1,29,I4); p.a.Px(37,11,WH); p.a.R(38,16,1,9,E3);
      p.a.Px(41,18,E3); p.a.Px(42,19,E3); p.a.Px(43,25,E3); p.a.Px(40,29,E3); p.a.Px(41,29,E3); p.a.Px(40,30,E3); p.a.Px(41,30,E1); p.a.Px(43,34,E3); p.a.Px(40,37,E3); }
    using(var p=Part(c)){ p.a.B(35,24,13,2,G3,G1,G0); }
    using(var p=Part(c)){ p.a.B(34,6,15,3,G3,G2,G0); p.a.R(37,4,9,2,G1); p.a.R(37,4,9,1,G2); p.a.R(40,2,3,2,G2); p.a.Px(40,2,G3); }
    // side tube with drip flask
    using(var p=Part(c)){ p.a.R(49,7,4,1,C3); p.a.R(52,8,2,27,C2); p.a.R(52,8,1,27,C3); }
    Bottle(c,50,36,E3,E2,E1);
    // brass gauge on the column
    using(var p=Part(c)){ p.a.M(30,13,".ggg./gPPPg/gPPPg/gPPPg/.ggg.","g:"+G2,"P:"+PB); p.a.Px(31,13,G3); p.a.Px(32,15,OL); p.a.Px(33,14,R2); }
    using(var p=Part(c)){ p.a.R(31,18,1,6,C2); }
    using(var p=Glow(c)){ p.a.Px(32,3,E2); p.a.Px(31,6,E1); p.a.Px(52,2,E2); p.a.Px(29,3,E1); p.a.Px(50,4,E3); }
  }

  // ---------- FORGE ----------
  static void Anvil(L c,int x){ // stump + anvil, 19 wide, top at 42
    using(var p=Part(c)){ p.a.B(x+4,52,11,9,W4,W2,W0); p.a.R(x+4,53,1,8,W3); p.a.R(x+14,53,1,8,W1); p.a.R(x+6,55,1,5,W1); p.a.R(x+11,54,1,4,W1); p.a.R(x+5,52,9,1,W5); p.a.R(x+4,57,11,1,I1); }
    using(var p=Part(c)){ p.a.M(x,43,
      "..hhhhhhhhhhhhhhhhh/hhmmmmmmmmmmmmmmmmm/.mmmmmmmmmmmmmmmmd/...ddmmmmmmmmmdd.../......mmmmmmm....../......dmmmmmd....../....hhmmmmmmmhh..../....dddddddddddd...","h:"+I4,"m:"+I2,"d:"+I1); p.a.R(x+2,43,17,1,I4); }
  }
  static void Key(L c,int x,int y,bool gold){ // 5x10
    using(var p=Part(c)){ p.a.M(x,y,".hhh./h...g/g...g/.ggg./..g../..g../..gg./..g../..ggg","h:"+(gold?G3:I4),"g:"+(gold?G2:I2)); }
  }
  static void Gear(L c,int x,int y){ // 11x11 brass cog with dark hub
    using(var p=Part(c)){ p.a.M(x,y,"....hhh..../.h..hgg..g./..hhggggg../..hggdggg../hhgg...gggg/hggd...dggd/hggg...gggd/..ggggggd../..gggdggd../.g..gdd..d./....ddd....","h:"+G2,"g:"+G1,"d:"+G0); p.a.R(x+4,y+4,3,3,I1); p.a.Px(x+4,y+4,I3); }
  }  static void Brazier(L c,int x){ // 14 wide
    foreach(int lx in new int[]{x+2,x+10}) using(var p=Part(c)){ p.a.R(lx,53,2,8,I1); p.a.R(lx,53,1,8,I2); }
    using(var p=Part(c)){ p.a.R(x,47,14,2,I3); p.a.R(x+1,49,12,3,I1); p.a.R(x+2,52,10,1,I0); p.a.Px(x+4,50,OR); p.a.Px(x+7,50,G3); p.a.Px(x+10,50,OR); }
    using(var p=Glow(c)){ p.a.M(x+1,38,"......o...../..o...o...../..oo.oyo..o./.oyo.oyyo.o./.oyyoyWyyoo./ooyWyWWWyyoo/royyWWWWWyor/rroyyyyyyorr/rrrrooorrrrr","o:"+OR,"y:"+G3,"W:"+WH,"r:"+R2); }
  }
  static void Bricks(L c,int x,int y,int w,int h,string lt,string md,string mortar){
    using(var p=Part(c)){
      p.a.R(x,y,w,h,md); 
      for(int j=0;j<h;j++){ int row=j/4; if(j%4==3) p.a.R(x,y+j,w,1,mortar); else { if(j%4==0) p.a.R(x,y+j,w,1,lt); for(int i=(row%2==0?5:1);i<w;i+=8) p.a.R(x+i,y+j,1,1,mortar); } }
      p.a.R(x+w-2,y,2,h,mortar);
    }
  }
  // arched fire mouth, width w, bottom at y1
  static void Mouth(L c,int x,int y,int w,int h){
    using(var p=Part(c)){ p.a.R(x+2,y,w-4,1,S0); p.a.R(x+1,y+1,w-2,1,S0); p.a.R(x,y+2,w,h-2,S0); }
    using(var p=Glow(c)){
      int by=y+h-1;
      p.a.R(x+1,by-1,w-2,2,R2); p.a.R(x+2,by-3,w-4,2,OR);
      for(int i=2;i<w-2;i++){ int k=(i*7)%5; p.a.R(x+i,by-4-k,1,k+2,OR); if(k>1) p.a.R(x+i,by-2-k,1,k,G3); }
      p.a.R(x+w/2-2,by-3,4,2,WH);
      for(int i=1;i<w-1;i+=3) p.a.Px(x+i,by,I0); }
  }

  static void Forge(L c,int lv){
    if(lv==0){
      Sign(c,38,35);
      using(var p=Glow(c)){ p.a.M(41,38,".yyy......./y...y....../y...yyyyyy/y...y..y.y/.yyy...y.y","y:"+G1); p.a.M(41,38,".yyy......./y........../......yyyyy","y:"+G2); }
      // anvil waiting under a cloth
      using(var p=Part(c)){ p.a.R(3,46,10,2,I2); p.a.R(3,46,10,1,I4); p.a.R(7,48,6,2,I1); }
      Cloth(c,7,new int[]{4,8,12,14,16,17,17,17,16,16,15,15,14,12,9,6,3});
      Stake(c,2);
      // pile of bricks for the furnace
      int[][] br={new[]{24,57},new[]{31,57},new[]{38,57},new[]{27,53},new[]{34,53},new[]{30,49}};
      foreach(var b in br) using(var p=Part(c)){ p.a.B(b[0],b[1],6,4,"96604a","744436","4e2c24"); }
      Planks(c,43,11);
      // hammer leaning on the bricks
      using(var p=Part(c)){ p.a.Line(21,60,24,47,W3); p.a.Line(22,60,25,47,W2); }
      using(var p=Part(c)){ p.a.B(21,44,9,4,I3,I2,I1); }
      Roll(c,30,44);
      return; }
    if(lv==1){
      // post with a hook and one key
      using(var p=Part(c)){ p.a.R(27,24,3,37,W2); p.a.R(27,24,1,37,W3); p.a.R(29,24,1,37,W1); }
      using(var p=Part(c)){ p.a.R(18,26,14,2,W3); p.a.R(18,26,14,1,W4); p.a.Px(20,29,I3); p.a.Px(20,30,I3); }
      Key(c,18,31,true);
      Anvil(c,7);
      Brazier(c,35);
      using(var p=Part(c)){ p.a.Line(4,59,8,51,W3); p.a.Line(5,59,9,51,W2); }
      using(var p=Part(c)){ p.a.M(5,48,"..hh./.hmmm/mmmmd/.mdd./..d..","h:"+I4,"m:"+I2,"d:"+I1); }
      return; }
    if(lv==2){
      // key rail on two posts
      using(var p=Part(c)){ p.a.R(4,18,2,43,W2); p.a.R(4,18,1,43,W3); }
      using(var p=Part(c)){ p.a.B(3,19,26,3,W4,W3,W1); }
      Key(c,7,23,true); Key(c,14,23,false);
      // tongs hanging
      using(var p=Part(c)){ p.a.Line(21,23,25,30,I2); p.a.Line(25,23,21,30,I3); p.a.Line(21,30,22,35,I3); p.a.Line(25,30,24,35,I2); p.a.Px(23,26,OL); p.a.Px(23,27,I4); }      // furnace with a hood
      using(var p=Part(c)){ p.a.R(36,16,11,8,"744436"); p.a.R(36,16,11,1,"96604a"); p.a.R(45,16,2,8,"4e2c24"); p.a.R(36,20,11,1,"4e2c24"); }
      using(var p=Part(c)){ p.a.B(34,13,15,3,T3,T1,M2); }
      using(var p=Part(c)){ p.a.R(34,24,15,1,"96604a"); p.a.R(32,25,19,2,"96604a"); p.a.R(31,27,21,2,"744436"); p.a.R(31,27,21,1,"96604a"); }
      Bricks(c,31,29,21,29,"96604a","744436","4e2c24");
      using(var p=Part(c)){ p.a.B(29,58,25,3,T2,T1,M1); }
      Mouth(c,35,37,13,15);
      using(var p=Part(c)){ p.a.B(33,52,17,3,T3,T1,M2); }
      // bellows on a stand: wedge of pleated leather between two boards, nozzle into the furnace
      using(var p=Part(c)){ p.a.R(25,49,2,12,W2); p.a.R(22,59,8,2,W1); }
      using(var p=Part(c)){ p.a.R(30,45,3,2,I3); p.a.R(30,46,3,1,I1); }
      using(var p=Part(c)){ for(int i=0;i<9;i++){ int x=22+i, top=40+i/2, bot=52-i/2;
          p.a.R(x,top,1,bot-top+1,(i%3==2)?R0:(i%3==0?R2:R1)); p.a.R(x,top,1,2,W4); p.a.R(x,bot-1,1,2,W3); p.a.Px(x,top+1,W2); } 
        p.a.Px(23,41,I4); }
      using(var p=Part(c)){ p.a.R(20,40,2,2,W5); p.a.R(20,51,2,2,W3); }
      Anvil(c,2);
      // hot key blank on the anvil
      using(var p=Part(c)){ p.a.R(8,40,8,1,G3); p.a.R(8,41,2,1,OR); p.a.R(13,41,3,1,OR); p.a.Px(7,40,WH); }
      using(var p=Glow(c)){ p.a.Px(18,37,G3); p.a.Px(20,39,OR); p.a.Px(12,36,OR); }
      return; }
    // level 3: chimney first
    using(var p=Part(c)){ p.a.R(36,4,12,22,"744436"); for(int y=6;y<26;y+=4){ p.a.R(36,y,12,1,"4e2c24"); for(int x=((y/4)%2==0?39:43);x<48;x+=8) p.a.R(x,y-3,1,3,"4e2c24"); } p.a.R(36,4,1,22,"96604a"); p.a.R(46,4,2,22,"4e2c24"); }
    using(var p=Part(c)){ p.a.B(34,2,16,3,T3,T1,M2); }
    using(var p=Part(c)){ p.a.B(35,13,14,2,G3,G1,G0); }
    // key rack board with golden keys
    using(var p=Part(c)){ p.a.R(3,13,28,19,W1); p.a.R(3,13,28,1,W2); p.a.R(13,14,1,18,W0); p.a.R(22,14,1,18,W0); }
    using(var p=Part(c)){ p.a.B(2,9,30,4,G3,G2,G0); p.a.Px(5,11,G0); p.a.Px(16,11,R2); p.a.Px(17,11,R2); p.a.Px(28,11,G0); }
    Key(c,6,16,true); Key(c,14,18,true); Key(c,23,16,true);
    using(var p=Part(c)){ p.a.R(2,32,30,2,W3); p.a.R(2,32,30,1,W4); }
    // furnace body
    using(var p=Part(c)){ p.a.R(33,23,19,2,T2); p.a.R(31,25,23,3,T1); p.a.R(31,25,23,1,T3); }
    Bricks(c,30,29,25,29,"96604a","744436","4e2c24");
    using(var p=Part(c)){ p.a.B(30,29,25,3,G3,G2,G0); for(int x=33;x<54;x+=5) p.a.Px(x,30,G0); }
    using(var p=Part(c)){ p.a.B(27,57,29,4,T2,T1,M1); p.a.R(36,58,1,3,M2); p.a.R(46,58,1,3,M2); }
    Mouth(c,35,36,16,17);
    using(var p=Part(c)){ p.a.M(29,49,"..h.h../.hgggg./hgg.ggg/.g...g./hgg.ggd/.ggggd./..g.d..","h:"+G3,"g:"+G2,"d:"+G1); }
    using(var p=Part(c)){ p.a.B(33,53,20,3,T3,T1,M2); }
    Gear(c,44,16);
    // crucible on an arm with molten gold, pouring
    using(var p=Part(c)){ p.a.R(22,41,12,2,I2); p.a.R(22,41,12,1,I3); }
    using(var p=Part(c)){ p.a.R(17,39,11,2,I3); p.a.R(18,41,9,4,I1); p.a.R(19,45,7,2,I1); p.a.R(20,47,5,1,I0); p.a.R(19,41,1,4,I2); p.a.R(25,41,2,4,I0); p.a.R(20,43,5,1,OR); p.a.Px(22,43,G3); }
    using(var p=Glow(c)){ p.a.R(18,38,9,2,G3); p.a.R(20,37,5,1,G3); p.a.R(20,38,4,1,WH); p.a.Px(18,39,OR); p.a.Px(26,39,OR); p.a.Px(18,35,OR); p.a.Px(23,34,G3); p.a.Px(27,36,OR); }
    Anvil(c,2);
    using(var p=Part(c)){ p.a.R(7,40,9,1,WH); p.a.R(7,41,2,1,G2); p.a.R(12,41,4,1,G2); p.a.Px(14,41,G3); }
  }

  // ---------- SCRIBE ----------
  static void Candle(L c,int x,int y,int h){ // wax from y to y+h-1
    using(var p=Part(c)){ p.a.R(x,y,2,h,PB); p.a.R(x+1,y+1,1,h-1,PA); p.a.R(x-1,y+h,4,1,G2); }
    using(var p=Glow(c)){ p.a.M(x,y-5,".y/yy/yw/oo","y:"+G3,"w:"+WH,"o:"+OR); p.a.Px(x,y-1,OL); }
  }
  static void Quill(L c,int x,int y){ // inkwell at bottom, feather up-right; 9x13
    using(var p=Part(c)){ p.a.M(x+3,y,"...hh/..hhs/.hhss/.hss./hhs../hs.../s..../s....","h:"+PB,"s:"+PD); }
    using(var p=Part(c)){ p.a.M(x,y+8,".ggg./lmmmd/lmmmd/mmmdd","g:"+I3,"l:"+U3,"m:"+U1,"d:"+U0); }
  }
  static void Desk(L c,int x,int w){ // slanted writing desk: top edge around y 42
    foreach(int lx in new int[]{x+2,x+w-6}) using(var p=Part(c)){ p.a.R(lx,49,4,12,W2); p.a.R(lx,49,1,12,W3); p.a.R(lx+3,49,1,12,W1); }
    using(var p=Part(c)){ p.a.R(x+6,56,w-12,2,W1); p.a.R(x+6,56,w-12,1,W2); }
    using(var p=Part(c)){ p.a.B(x+1,45,w-2,7,W3,W2,W0); p.a.R(x+w/2-5,47,10,3,W1); p.a.R(x+w/2-1,48,2,1,G2); }
    using(var p=Part(c)){ p.a.B(x,42,w,3,W5,W4,W1); }
  }
  static void Scroll(L c,int x){ // on desk, hanging over the front
    using(var p=Part(c)){ p.a.R(x+1,40,11,4,PB); p.a.R(x+2,44,9,9,PA); p.a.R(x+2,44,9,1,PD); p.a.R(x+1,53,11,2,PB); p.a.R(x+1,54,11,1,PD); p.a.Px(x+1,53,W2); p.a.Px(x+11,53,W2);
      p.a.R(x+3,41,6,1,PD); p.a.R(x+4,46,5,1,W2); p.a.R(x+4,48,6,1,W2); p.a.R(x+4,50,3,1,W2); p.a.Px(x+9,51,R2); p.a.Px(x+8,51,R2); }
  }
  static void Card(L c,int x,int y,string bg,string fg){ // 7x10 spell card
    using(var p=Part(c)){ p.a.R(x,y,7,10,PA); p.a.R(x,y,7,1,PB); p.a.R(x+1,y+1,5,8,bg); p.a.M(x+1,y+2,"..f../.fff./ffWff/.fff./..f..","f:"+fg,"W:"+WH); }
  }
  static void Book(L c,int x,int y){ // open glowing book 17x7
    using(var p=Part(c)){ p.a.M(x,y,".PPPPPP...PPPPPP./PPPPPPPP.PPPPPPPP/PaaaaaPPsPbbbbbPP/PPPPPPPPsPPPPPPPP/PaaaPPPPsPPbbbbPP/ddddddddsdddddddd/VVVVVVVVVVVVVVVVV","P:"+PB,"a:"+V1,"b:"+V1,"s:"+PD,"d:"+PD,"V:"+V0); p.a.Px(x+8,y+1,PD); }
  }
  static void Books(L c,int x,int bottom,int n,int seed){ // row of spines standing on 'bottom'
    string[][] cols={new[]{R2,R1},new[]{U2,U1},new[]{E1,E0},new[]{V2,V1},new[]{G2,G0},new[]{W4,W2}};
    var rnd=new Random(seed); int cx=x;
    using(var p=Part(c)){ while(cx<x+n){ int w=2+rnd.Next(2); if(cx+w>x+n) w=x+n-cx; int h=5+rnd.Next(3); var k=cols[rnd.Next(cols.Length)]; p.a.R(cx,bottom-h+1,w,h,k[1]); p.a.R(cx,bottom-h+1,1,h,k[0]); p.a.R(cx,bottom-h+2,w,1,k[0]); cx+=w; } }
  }

  static void Scribe(L c,int lv){
    if(lv==0){
      Sign(c,21,35);
      using(var p=Glow(c)){ p.a.M(24,37,".........hh/.......hhhh/.....hhhhh./....hhshh../...hhshh.../...hshh..../...s......./..s......../.s.........","h:"+PA,"s:"+PD); }
      // books waiting in a stack
      int[] by={57,54,51}; string[][] bc={new[]{"7d2a28","4d1a1c"},new[]{"2f4a73","1d2b45"},new[]{"6e4629","4a2f1e"}};
      for(int i=0;i<3;i++) using(var p=Part(c)){ int bx=4+(i%2)*2; p.a.R(bx,by[i],13-i,4,bc[i][0]); p.a.R(bx,by[i]+1,12-i,2,PD); p.a.R(bx,by[i]+3,13-i,1,bc[i][1]); }
      using(var p=Part(c)){ p.a.R(50,45,3,9,W3); p.a.R(50,45,1,9,W4); }
      Cloth(c,35,new int[]{4,8,11,13,14,15,15,15,14,14,13,13,12,11,9,6,3});
      Planks(c,16,19);
      Roll(c,5,46);
      using(var p=Part(c)){ p.a.M(29,48,".g./lmd/mmd","g:"+I2,"l:"+U2,"m:"+U1,"d:"+U0); p.a.Line(31,47,34,44,PA); }
      return; }
    if(lv==1){
      Desk(c,11,36);
      Scroll(c,19);
      Candle(c,14,32,9);
      Quill(c,34,30);
      return; }
    if(lv==2){
      // small shelf on the right
      foreach(int x in new int[]{37,53}) using(var p=Part(c)){ p.a.R(x,14,2,47,W2); p.a.R(x,14,1,47,W3); }
      using(var p=Part(c)){ p.a.B(36,13,20,3,W5,W3,W1); }
      Books(c,40,23,12,3);
      using(var p=Part(c)){ p.a.B(36,24,20,2,W4,W3,W1); }
      Card(c,40,27,V0,V3); Card(c,47,29,R0,G3);
      Desk(c,3,38);
      Scroll(c,7);
      Book(c,17,35);
      Candle(c,6,30,10);
      Quill(c,31,30);
      using(var p=Glow(c)){ p.a.Px(21,32,V3); p.a.Px(25,29,V2); p.a.Px(29,32,V3); p.a.Px(24,25,V1); p.a.Px(30,27,V2); p.a.Px(19,28,V2); }
      return; }
    // level 3: tall bookcase behind, right side
    using(var p=Part(c)){ p.a.R(34,7,21,54,W1); p.a.R(36,9,17,50,W0); p.a.R(34,7,2,54,W2); p.a.R(34,7,1,54,W3); p.a.R(53,7,2,54,W1); }
    Books(c,37,18,15,11); Books(c,37,30,15,5); Books(c,37,42,15,8); Books(c,37,55,15,2);
    foreach(int y in new int[]{19,31,43,56}) using(var p=Part(c)){ p.a.R(36,y,17,2,W3); p.a.R(36,y,17,1,W4); }
    using(var p=Part(c)){ p.a.B(33,4,23,3,G3,G1,G0); p.a.R(36,2,17,2,W3); p.a.R(36,2,17,1,W4); }
    // big lectern desk
    using(var p=Part(c)){ p.a.B(6,57,30,4,T2,T1,M1); }
    using(var p=Part(c)){ p.a.R(12,45,18,12,W2); p.a.R(12,45,2,12,W3); p.a.R(28,45,2,12,W1); p.a.R(16,45,10,12,V0); p.a.R(16,45,10,1,G2); p.a.R(16,55,10,1,G2); p.a.M(18,47,"..V../.VvV./V.W.V/.VvV./..V../..v..","V:"+V2,"v:"+V1,"W:"+V3); }
    using(var p=Part(c)){ p.a.B(4,42,34,3,W5,W4,W1); p.a.R(4,42,2,3,G2); p.a.R(36,42,2,3,G1); }
    Book(c,13,35);
    Candle(c,6,29,12);
    Quill(c,29,30);
    // ink vessels at the foot
    using(var p=Part(c)){ p.a.M(3,53,".gg./.gg./lmmd/lmmd/lmmd/mmdd/.dd.","g:"+I3,"l:"+V3,"m:"+V2,"d:"+V1); }
    // floating card with glow
    using(var p=Part(c)){ p.a.R(16,10,11,16,G2); p.a.R(16,10,11,1,G3); p.a.R(16,25,11,1,G0); p.a.R(17,11,9,14,V0); p.a.R(18,12,7,12,V1);
      p.a.M(18,13,"...V.../...V.../..VWV../VVWWWVV/..VWV../...V.../...V.../......./.V.V.V.","V:"+V3,"W:"+WH); }
    using(var p=Glow(c)){ 
      // halo sparks and rays
      p.a.R(13,13,1,9,V2); p.a.R(29,13,1,9,V2); p.a.R(11,16,1,3,V1); p.a.R(31,16,1,3,V1); p.a.R(19,7,5,1,V2); p.a.R(20,28,3,1,V2);
      p.a.Px(14,8,V3); p.a.Px(29,7,V3); p.a.Px(13,26,V2); p.a.Px(29,27,V3); p.a.Px(21,31,V3); p.a.Px(18,33,V2); p.a.Px(24,32,V1); }
    // runes drifting on the left
    using(var p=Glow(c)){ p.a.M(5,4,"V.V/.V./V.V/.V.","V:"+V2); p.a.M(3,15,"VVV/..V/.V./V..","V:"+V3); p.a.M(8,21,".V./VVV/.V./.V.","V:"+V2); }
  }
}
