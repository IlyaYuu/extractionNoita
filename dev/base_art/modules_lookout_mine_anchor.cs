using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;

public class L {
  public int W,H; public int[] p;
  public L(int w,int h){W=w;H=h;p=new int[w*h];}
  public static int C(string s){ return unchecked((int)0xff000000)|Convert.ToInt32(s,16); }
  public void Px(int x,int y,string c){ if(x>=0&&y>=0&&x<W&&y<H) p[y*W+x]=C(c); }
  public void Clr(int x,int y){ if(x>=0&&y>=0&&x<W&&y<H) p[y*W+x]=0; }
  public bool On(int x,int y){ return x>=0&&y>=0&&x<W&&y<H&&p[y*W+x]!=0; }
  public void R(int x,int y,int w,int h,string c){ for(int j=0;j<h;j++)for(int i=0;i<w;i++)Px(x+i,y+j,c); }
  public void B(int x,int y,int w,int h,string lt,string md,string dk){ R(x,y,w,h,md); R(x,y,w,1,lt); if(h>1)R(x,y+h-1,w,1,dk); }
  public void M(int x,int y,string rows,params string[] map){
    var d=new Dictionary<char,string>(); foreach(var m in map) d[m[0]]=m.Substring(2);
    var r=rows.Split('/'); for(int j=0;j<r.Length;j++)for(int i=0;i<r[j].Length;i++){ string c; if(d.TryGetValue(r[j][i],out c)) Px(x+i,y+j,c); } }
  public void Line(int x0,int y0,int x1,int y1,string c){ int n=Math.Max(Math.Abs(x1-x0),Math.Abs(y1-y0)); if(n==0){Px(x0,y0,c);return;} for(int i=0;i<=n;i++)Px((int)Math.Floor(x0+(x1-x0)*(double)i/n+0.5),(int)Math.Floor(y0+(y1-y0)*(double)i/n+0.5),c); }
  public void Ell(double cx,double cy,double rx,double ry,string c){ for(int y=0;y<H;y++)for(int x=0;x<W;x++){ double a=(x-cx)/rx,b=(y-cy)/ry; if(a*a+b*b<=1.0) Px(x,y,c);} }
  public void Add(L s){ int o=C("14100f");
    for(int y=0;y<H;y++)for(int x=0;x<W;x++) if(!s.On(x,y)&&(s.On(x-1,y)||s.On(x+1,y)||s.On(x,y-1)||s.On(x,y+1))) p[y*W+x]=o;
    for(int i=0;i<p.Length;i++) if(s.p[i]!=0) p[i]=s.p[i]; }
  public void Over(L s){ for(int i=0;i<p.Length;i++) if(s.p[i]!=0) p[i]=s.p[i]; }
  public L New(){ return new L(W,H); }
  public void Dim(double r,double g,double b){ int o=C("14100f"); for(int i=0;i<p.Length;i++){ int v=p[i]; if(v==0||v==o) continue;
      int R_=(int)(((v>>16)&255)*r), G_=(int)(((v>>8)&255)*g), B_=(int)((v&255)*b); p[i]=unchecked((int)0xff000000)|(R_<<16)|(G_<<8)|B_; } }
  public void Save(string path){
    var bm=new Bitmap(W,H,PixelFormat.Format32bppArgb);
    for(int y=0;y<H;y++)for(int x=0;x<W;x++){ int v=p[y*W+x]; bm.SetPixel(x,y,v==0?Color.FromArgb(0,0,0,0):Color.FromArgb(v)); }
    bm.Save(path,ImageFormat.Png); bm.Dispose(); }
}

public static class Art {
  const string S0="1c1a17",S1="2a2620",S2="3a342a",M1="524936",M2="6b5f45",T1="8a7a56",T2="a99a6e",T3="c4b688";
  const string W0="2e1d14",W1="4a2f1e",W2="6e4629",W3="946338",W4="b98449",W5="d4a263";
  const string I0="2b2d33",I1="4a4e57",I2="7a808b",I3="aeb5bd",I4="dde2e6";
  const string G0="7a4d16",G1="b57a22",G2="e0a83a",G3="ffe08a";
  const string R0="4d1a1c",R1="7d2a28",R2="a8433a",R3="cc6a4c";
  const string U0="1d2b45",U1="2f4a73",U2="4f7aa8",U3="7fa8cc",U4="c4e4f4";
  const string P0="cbb98d",P1="e8dcb4",P2="a08c66";
  const string V0="3b1f5c",V1="6b3aa0",V2="a06be0",V3="dcb8ff";
  const string OL="14100f", FL="e87a2a", WH="fff6d0";

  static L c;
  static L N(){ return c.New(); }
  static void A(L a){ c.Add(a); }
  static void O(L a){ c.Over(a); }

  public static void All(string d){
    for(int lv=0;lv<4;lv++){
      c=new L(58,62); Lookout(lv); if(lv==0)c.Dim(0.84,0.83,0.83); c.Save(d+"/hm_lookout_"+lv+".png");
      c=new L(58,62); Mine(lv);    if(lv==0)c.Dim(0.84,0.83,0.83); c.Save(d+"/hm_mine_"+lv+".png");
      c=new L(58,62); Anchor(lv);  if(lv==0)c.Dim(0.84,0.83,0.83); c.Save(d+"/hm_anchor_"+lv+".png");
    }
  }

  // ---------- shared bits ----------
  static void Candle(int x,int baseY,int h){
    var a=N(); a.R(x,baseY-h,2,h,P1); a.R(x+1,baseY-h+1,1,h-1,P0); a.R(x-1,baseY,4,1,G2); A(a);
    a=N(); a.M(x,baseY-h-4,".y/yw/oo","y:"+G3,"w:"+WH,"o:"+FL); O(a); c.Px(x,baseY-h-1,OL);
  }
  static void Lantern(int x,int y){ // x,y = top-left of 7x10
    var a=N(); a.M(x,y,"..iii../.i...i./iIIIIIi/.gyyyg./.gywyg./.gyyyg./.goyog./iIIIIIi/.iiiii.",
      "i:"+I1,"I:"+I2,"g:"+G1,"y:"+G3,"w:"+WH,"o:"+FL); A(a);
  }
  // sign on a post with a pictogram board 15x12
  static void Sign(int x,int y,string pict,params string[] map){
    var a=N(); a.R(x+6,y+11,3,61-(y+11)-0,W2); a.R(x+6,y+11,1,61-(y+11),W3); a.R(x+8,y+11,1,61-(y+11),W1); a.R(x+6,61,3,1,OL); A(a);
    a=N(); a.B(x,y,15,12,W4,W3,W1); a.R(x+1,y+1,13,10,P0); a.R(x+1,y+1,13,1,P1); a.R(x+1,y+10,13,1,P2); A(a);
    a=N(); a.M(x+2,y+2,pict,map); O(a);
  }
  static void Planks(int x,int w){ // stack of three boards on the floor
    var a=N(); a.B(x,58,w,3,W3,W2,W1); A(a);
    a=N(); a.B(x+2,55,w-3,2,W4,W3,W2); A(a);
    a=N(); a.B(x+1,52,w-5,2,W3,W2,W1); A(a);
    c.Px(x+2,59,I3); c.Px(x+w-3,59,I3);
  }
  static void Crate(int x,int y,int w,int h){
    var a=N(); a.B(x,y,w,h,W4,W2,W1); a.R(x,y,2,h,W3); a.R(x+w-2,y,2,h,W1); a.R(x,y,w,2,W3); a.R(x,y,w,1,W4); a.R(x,y+h-2,w,1,W3); A(a);
    a=N(); a.Line(x+2,y+h-3,x+w-3,y+2,W3); O(a);
  }
  static void Scroll(int x,int y,int w){ // rolled drawing
    var a=N(); a.B(x,y,w,4,P1,P0,P2); a.R(x+w/2-1,y,2,4,R2); a.Px(x+w/2-1,y,R3); A(a);
    a=N(); a.R(x,y+1,1,2,P2); a.Px(x+w-1,y+1,W2); O(a);
  }
  static void Drape(int[] top,int x,string lt,string md,string dk){ // cloth heap: top[i] = y of the upper edge of column i
    var a=N();
    for(int i=0;i<top.Length;i++){ int t=top[i]; a.R(x+i,t,1,61-t,md); a.Px(x+i,t,lt); a.Px(x+i,t+1,lt); }
    for(int i=3;i<top.Length-2;i+=6){ a.R(x+i,top[i]+4,1,61-(top[i]+4),dk); a.R(x+i+1,top[i]+7,1,Math.Max(0,61-(top[i]+7)),lt); }
    for(int i=0;i<top.Length;i++){ a.Px(x+i,60,dk); if(i%5==2) a.Clr(x+i,60); }
    A(a);
  }

  // ---------- LOOKOUT ----------
  static void Table(int x,int w){ // map table: top at y=45, map hanging over the front
    var a=N(); a.B(x+2,48,4,13,W3,W2,W1); a.R(x+2,49,1,11,W3); a.B(x+w-6,48,4,13,W3,W2,W1); a.R(x+w-6,49,1,11,W3); A(a);
    a=N(); a.B(x+6,55,w-12,2,W2,W1,W0); A(a);
    a=N(); a.B(x,45,w,4,W5,W3,W1); a.R(x,47,w,1,W2); A(a);
  }
  static void Cloth(int x,int w,int h){ // синяя скатерть разведчика с гербом-глазом
    var a=N(); a.R(x,46,w,2,U3); a.R(x,48,w,h-2,U1); a.R(x,48,1,h-2,U2); a.R(x+w-1,48,1,h-2,U0); a.R(x,46+h-2,w,1,G2);
    for(int i=0;i<w;i+=2) a.Px(x+i,46+h-1,U1); A(a);
    a=N(); a.R(x,48,w,1,G1); int m=x+w/2; a.M(m-4,50,"..ggggg../.gg.G.gg./g..GGG..g/.gg.G.gg./..ggggg..","g:"+G2,"G:"+G3); O(a);
  }
  static void Compass(int x,int y){ // 7x6, sits with bottom at y+5
    var a=N(); a.M(x,y,"..ggg../.gPPPg./gPPrPPg/gPPkPPg/.gPiPg./..GGG..","g:"+G2,"G:"+G1,"P:"+P1,"r:"+R2,"k:"+OL,"i:"+I1); A(a); c.Px(x+2,y,G3); c.Px(x+1,y+1,G3);
  }
  static void PropMap(int x,int y,int w,int h){ // framed map leaning on the table
    var a=N(); a.R(x,y,w,h,P0); a.R(x,y,w,1,P1); a.R(x,y+h-1,w,1,P2); a.R(x-1,y-1,w+2,2,W4); a.R(x-1,y+h-1,w+2,2,W2); A(a);
    a=N(); a.Line(x+2,y+h-3,x+5,y+3,U2); a.Px(x+6,y+3,U2);
    for(int i=0;i<w-9;i+=2) a.Px(x+5+i,y+h-4-(i%4)/2-i/3,R1);
    a.M(x+w-5,y+2,"r.r/.r./r.r","r:"+R2); a.M(x+w/2,y+h-5,".t./ttt","t:"+M2); O(a);
  }
  static void NotesBoard(int x,int y){ // post with pinned notes, x..x+15
    var a=N(); a.B(x+1,y,3,61-y,W3,W2,W1); a.B(x+13,y,3,61-y,W2,W1,W0); A(a);
    a=N(); a.B(x,y+2,17,18,W3,W1,W0); a.R(x,y+2,17,2,W3); a.R(x,y+2,17,1,W4); A(a);
    a=N(); a.R(x+2,y+5,7,9,P1); a.R(x+2,y+13,7,1,P2); A(a);
    a=N(); a.R(x+10,y+7,5,7,P0); a.R(x+10,y+7,5,1,P1); A(a);
    a=N(); a.R(x+3,y+7,4,1,W2); a.R(x+3,y+9,5,1,W2); a.R(x+3,y+11,3,1,W2); a.Px(x+5,y+5,R2); a.Px(x+12,y+7,R2);
    a.M(x+11,y+9,".k./kkk/.k.","k:"+W2); a.Line(x+6,y+13,x+11,y+17,R2); a.R(x+10,y+16,4,3,P0); a.Px(x+11,y+16,U2); O(a);
  }
  static void Spyglass(int tx,int ty){ // tripod head at (tx,ty); tube points up-right
    var a=N(); a.Line(tx,ty+2,tx-5,60,W3); a.Line(tx+1,ty+2,tx-4,60,W2); a.Line(tx+1,ty+2,tx+5,60,W2); a.Line(tx+2,ty+2,tx+6,60,W1); a.R(tx,ty+3,2,60-(ty+3),W1); A(a);
    a=N(); a.R(tx-1,ty,4,3,I2); a.R(tx-1,ty,4,1,I3); A(a);
    // tube
    a=N();
    for(int i=0;i<15;i++){ int x=tx-6+i, y=ty-1-(i*7)/14; int th=i<4?3:(i<10?4:5); int y0=y-th/2-1;
      for(int k=0;k<th;k++) a.Px(x,y0+k, k==0?G3:(k==th-1?G0:(k==1?G2:G1)));
      if(i==4||i==9) for(int k=0;k<th;k++) a.Px(x,y0+k,k==0?G1:G0); }
    A(a);
    a=N(); a.R(tx+9,ty-11,2,6,G1); a.R(tx+9,ty-11,2,1,G3); a.Px(tx+10,ty-9,U3); a.Px(tx+10,ty-8,U2); a.R(tx-8,ty-1,2,2,I1); A(a);
  }
  static void Flag(int x,int h,string lt,string dk){
    var a=N(); a.R(x,43-h,1,h,I4); a.R(x+1,43-h,3,1,lt); a.R(x+1,44-h,4,1,lt); a.R(x+1,45-h,2,1,dk); A(a);
  }

  static void Lookout(int lv){
    if(lv==0){
      Sign(2,34,".........../...kkkkk.../.kkPuuuPkk./kPPuukuuPPk/.kkPuuuPkk./...kkkkk.../..........","k:"+W0,"P:"+P1,"u:"+U2);
      // covered map table
      Drape(new int[]{50,47,45,45,44,44,43,43,44,44,43,41,40,40,41,43,45,45,45,46,48,51},19,M2,M1,S2);
      var a=N(); a.Line(45,45,40,60,W3); a.Line(46,45,48,60,W2); a.Line(47,45,54,60,W1); A(a);
      a=N(); a.R(44,42,5,3,I2); a.R(44,42,5,1,I3); A(a);
      Scroll(27,39,13);
      Planks(15,19); Crate(34,52,10,9);
      a=N(); a.M(37,48,".ggg./gPPPg/gPrPg/.ggg.","g:"+G1,"P:"+P0,"r:"+R2); A(a);
      return;
    }
    if(lv==1){
      Table(12,35);
      PropMap(21,32,17,12);
      Cloth(20,19,11);
      Compass(13,39);
      Candle(42,44,7);
      var a=N(); a.B(37,42,5,3,P1,P0,P2); a.Px(37,43,P2); A(a);
      return;
    }
    if(lv==2){
      NotesBoard(3,20);
      Table(8,35);
      PropMap(21,32,17,12);
      Cloth(16,19,11);
      Compass(10,39);
      Candle(39,44,3);
      Spyglass(45,35);
      return;
    }
    // level 3
    {
      NotesBoard(2,8);
      Spyglass(45,34);
      Table(4,39);
      Cloth(13,21,13);
      // большая карта на столешнице
      var a=N(); a.R(5,42,37,3,P0); a.R(6,42,35,1,P1); a.Px(9,43,U2); a.Px(10,43,U2); a.Px(11,44,U2); a.Px(16,44,R1); a.Px(18,43,R1); a.Px(33,44,R1); a.Px(35,43,R1); a.Px(37,43,M2); a.Px(38,43,M2); A(a);
      // латунная подставка
      a=N(); a.B(22,40,13,3,G3,G2,G0); A(a);
      a=N(); a.R(26,32,5,8,G1); a.R(26,32,1,8,G2); a.R(30,32,1,8,G0); a.R(25,35,7,2,G2); a.R(25,35,7,1,G3); A(a);
      a=N(); a.M(20,29,"gg.............gg/.gGg.........gGg./..gGGgg...ggGGg../....gGGGGGGGg....","g:"+G1,"G:"+G2); A(a);
      // шар
      a=N(); a.Ell(28,19,10,10,U1); a.Ell(27.4,18.4,8.8,8.8,U2); a.Ell(26,17,5.6,5.6,U3); a.Ell(24.6,15.4,2.6,2.4,U4); A(a);
      a=N(); a.R(23,14,2,2,"ffffff"); a.M(27,19,"...a.../..aaa../.aawaa./..aaa../...a...","a:"+U3,"w:"+U4); a.Px(33,21,U3); a.Px(24,24,U3); a.Px(32,14,U3); O(a);
      // латунное кольцо: спереди поверх стекла, сзади только по краям
      a=N();
      for(int i=0;i<200;i++){ double t=i*Math.PI/100; double x=28+13.5*Math.Cos(t), y=19+4.2*Math.Sin(t); y+= -(x-28)*0.18;
        if(Math.Sin(t)>=-0.05){ a.Px((int)Math.Round(x),(int)Math.Round(y),G3); a.Px((int)Math.Round(x),(int)Math.Round(y)+1,G1); }
        else { double dx=x-28,dy=y-19; if(dx*dx+dy*dy>112){ a.Px((int)Math.Round(x),(int)Math.Round(y),G1); } } }
      A(a);
      a=N(); a.M(27,5,".g./gGg/.g.","g:"+G2,"G:"+G3); a.R(28,8,1,1,G1); A(a);
      a=N(); a.M(40,9,".u./uwu/.u.","u:"+U2,"w:"+U4); a.Px(14,12,U3); a.Px(17,25,U2); a.Px(43,17,U3); O(a);
      // флажки на карте
      Flag(8,8,R3,R1); Flag(16,10,G3,G1);
      Candle(39,41,5);
      Lantern(47,49);
    }
  }

  // ---------- MINE ----------
  static void Rails(){
    var a=N(); for(int x=4;x<52;x+=7) a.B(x,59,5,2,W3,W1,W0); A(a);
    a=N(); a.R(2,58,54,1,I3); a.R(2,59,54,1,I1); A(a);
  }
  static void Nugget(int x,int y){ var a=N(); a.M(x,y,".hg./hGGg/gggd","h:"+G3,"G:"+G2,"g:"+G1,"d:"+G0); A(a); }
  static void Rock(int x,int y,bool gold){ var a=N(); a.M(x,y,".tt../tTTt./tmmmm/.mmm.","t:"+T1,"T:"+T2,"m:"+M2); A(a);
    if(gold){ c.Px(x+2,y+2,G3); c.Px(x+3,y+2,G2); c.Px(x+1,y+1,G2);} }
  static void Cart(int x,int bot,int gold){ // 22 wide, wheels end at row bot
    int y=bot-14;
    // load
    Rock(x+2,y-3,gold>0); Rock(x+13,y-2,gold>1); Rock(x+8,y-5,gold>0);
    if(gold>1){ Nugget(x+5,y-2); Nugget(x+13,y-4); }
    var a=N();
    for(int j=0;j<9;j++){ int inset=j/3; a.R(x+inset,y+j,22-2*inset,1,j<2?I3:(j<5?I2:I1)); }
    A(a);
    a=N(); a.R(x,y+2,22,1,I0); a.R(x+4,y+3,2,6,I1); a.R(x+16,y+3,2,6,I0); a.Px(x+4,y+4,I4); a.Px(x+16,y+4,I3); a.Px(x+10,y+5,I4); a.R(x+1,y,6,1,I4); O(a);
    foreach(int wx in new int[]{x+3,x+13}){ a=N(); a.M(wx,bot-5,".iii./iIIIi/iIkIi/iIIIi/.iii.","i:"+I1,"I:"+I2,"k:"+OL); A(a); c.Px(wx+1,bot-4,I4); }
  }
  static void Pick(int hx,int hy,int fx,int fy){ // handle from head (hx,hy) down to (fx,fy)
    var a=N(); a.Line(hx,hy,fx,fy,W4); a.Line(hx+1,hy,fx+1,fy,W2); A(a);
    a=N(); a.M(hx-5,hy-3,"....hhhh...../..hhIIIIhh.../.hII.ii..IIh./hI...ii....Ih/I...........i","h:"+I4,"I:"+I2,"i:"+I1); A(a);
  }
  static void GoldHeap(int x,int w,int h){ // triangular pile on the floor
    var a=N(); for(int j=0;j<h;j++){ int ww=w-(h-1-j)*(w-3)/Math.Max(1,h-1); a.R(x+(w-ww)/2,61-h+j,ww,1,G1); } a.R(x,60,w,1,G0); A(a);
    var r=new Random(x*31+h);
    for(int j=1;j<h;j+=2) for(int i=(j%4==1?0:2);i<w-2;i+=4){ int px=x+i,py=61-h+j; if(c.p[py*58+px]!=L.C(OL)&&c.p[py*58+px+1]!=L.C(OL)&&c.On(px,py)){ c.Px(px,py,r.Next(3)==0?G3:G2); c.Px(px+1,py,G2); c.Px(px+1,py+1>60?60:py+1,G0); } }
    c.Px(x+w/2,61-h,G3);
  }
  static void Post(int x,int top){ var a=N(); a.R(x,top,4,61-top,W2); a.R(x,top,1,61-top,W3); a.R(x+3,top,1,61-top,W1); a.R(x,top,4,1,W4); A(a); }
  static void Beam(int x,int y,int w){ var a=N(); a.B(x,y,w,4,W4,W3,W1); A(a); c.Px(x+2,y+1,I3); c.Px(x+w-3,y+1,I3); }
  static void Brace(int x0,int y0,int x1,int y1){ var a=N(); a.Line(x0,y0,x1,y1,W3); a.Line(x0,y0+1,x1,y1+1,W2); a.Line(x0,y0+2,x1,y1+2,W1); A(a); }

  static void Mine(int lv){
    if(lv==0){
      Sign(39,34,"..kkkkkkk../.kkkkkkkkk./kk...w...kk/k....w....k/.....w...../.....w...../.....w.....","k:"+I0,"w:"+W1);
      Planks(3,20);
      // вагонетка под тканью: снизу видны кузов и колёса
      var a=N(); for(int j=0;j<7;j++) a.R(17+j/3,50+j,19-2*(j/3),1,j<2?I2:I1); a.R(20,52,2,5,I2); a.R(31,52,2,5,I0); a.Px(20,53,I3); A(a);
      foreach(int wx in new int[]{19,29}){ a=N(); a.M(wx,56,".iii./iIIIi/iIkIi/iIIIi/.iii.","i:"+I1,"I:"+I2,"k:"+OL); A(a); }
      a=N(); int[] top={47,45,43,42,41,41,40,39,38,38,39,40,40,39,39,40,41,42,43,45,47};
      for(int i=0;i<top.Length;i++){ int bot=51+((i%6==2||i%6==3)?2:(i%6==4?1:0)); a.R(16+i,top[i],1,bot-top[i],M2); a.R(16+i,top[i],1,2,M1); a.Px(16+i,top[i],T1); a.Px(16+i,bot-1,S2); if(i%6==5) a.R(16+i,top[i]+3,1,bot-top[i]-3,S2); } A(a);
      Pick(10,42,15,55);
      Scroll(5,48,11);
      Rock(43,57,false); Rock(36,57,false);
      return;
    }
    if(lv==1){
      Cart(14,60,1);
      Pick(43,40,37,59);
      Rock(5,57,true); Rock(45,57,false); Rock(8,54,false);
      return;
    }
    if(lv==2){
      Post(7,24); Post(47,24);
      Brace(10,31,18,24); Brace(47,31,39,24);
      Beam(4,21,50);
      // winch drum on the beam posts
      var a=N(); a.B(11,33,36,5,W4,W2,W0); A(a);
      a=N(); for(int x=24;x<35;x+=2){ a.R(x,32,1,7,P0); a.Px(x,32,P1); a.R(x+1,32,1,7,P2); } A(a);
      a=N(); a.R(51,34,3,2,I1); A(a); a=N(); a.R(53,34,2,9,I2); a.R(53,34,2,1,I4); a.R(52,42,4,2,W3); A(a);
      a=N(); a.R(28,39,2,5,P0); a.M(26,44,"iiii./..iI./.iiI./iI...","i:"+I2,"I:"+I3); A(a);
      Rails();
      Cart(15,59,2);
      Rock(46,54,true); Nugget(3,55); GoldHeap(2,9,4); Nugget(42,55);
      return;
    }
    // level 3: tall headframe with a wheel
    {
      Brace(8,50,21,14); Brace(49,50,36,14);
      Post(8,22); Post(46,22);
      Beam(5,19,48);
      var a=N(); a.B(18,13,4,6,W4,W2,W1); a.B(36,13,4,6,W4,W2,W1); A(a);
      // wheel
      a=N(); for(int y=0;y<62;y++)for(int x=0;x<58;x++){ double dx=x-29,dy=y-11,r=Math.Sqrt(dx*dx+dy*dy);
          if(r<=10.3&&r>7.4) a.Px(x,y,dy<-5?I3:(dy<3?I2:I1)); }
      a.Line(29,3,29,19,I1); a.Line(21,11,37,11,I1); a.Line(24,6,34,16,I1); a.Line(34,6,24,16,I1); A(a);
      a=N(); a.Ell(29,11,2.6,2.6,G2); a.Px(28,10,G3); a.Px(29,11,G0); A(a);
      // chain and bucket on the right of the wheel
      a=N(); for(int y=12;y<32;y++){ a.Px(38,y,(y%3==0)?I1:I4); if(y%3==1)a.Px(39,y,I3); } O(a);
      a=N(); a.Line(34,35,38,31,I2); a.Line(38,31,42,35,I2); O(a);
      Nugget(34,32); Nugget(39,32); Nugget(37,31);
      a=N(); a.R(33,35,12,9,W3); a.R(33,35,12,1,W5); a.R(34,43,10,1,W1); a.R(36,36,1,7,W2); a.R(40,36,1,7,W2); a.R(33,37,12,2,I2); a.R(33,37,12,1,I3); a.R(34,41,10,1,I1); A(a);
      // lantern on the left
      a=N(); a.R(15,23,1,4,I2); O(a); Lantern(12,27);
      Rails();
      Cart(8,59,2);
      GoldHeap(34,22,11);
      GoldHeap(2,10,6);
      Nugget(30,57);
      a=N(); a.Px(52,45,WH); a.M(50,43,"..y../..y../yywyy/..y../..y..","y:"+G3,"w:"+WH); a.Px(4,52,WH); a.Px(36,28,G3); O(a);
    }
  }

  // ---------- ANCHOR ----------
  static void Plinth(int x,int w,int y){ // stone slab from y down to the floor
    var a=N(); a.B(x+2,y,w-4,4,T3,T2,M2); A(a);
    a=N(); a.B(x,y+4,w,61-(y+4)-1,T1,M2,M1); a.R(x,60,w,1,M1); for(int i=x+7;i<x+w-3;i+=9){ a.R(i,y+5,1,61-(y+6)-1,M1); a.R(i+1,y+5,1,61-(y+6)-1,T1); } A(a);
  }
  static void Obelisk(int cx,int top,int bot,int hw){ // tapered stone with pyramid tip
    var a=N(); int H_=bot-top;
    for(int y=top;y<bot;y++){ int j=y-top; int w=j<hw? j : hw+(j*2)/Math.Max(1,H_);
      for(int i=-w;i<=w+1;i++){ string col = i<-w+2? T2 : (i>w-1? M1 : (i<=0? T1 : M2)); if(j<hw) col = i<=0? T3 : T1; a.Px(cx+i,y,col); } }
    a.R(cx-hw,top+hw,2*hw+2,1,M2);
    A(a);
  }
  static void Rune(int x,int y,string rows){ var a=N(); a.M(x-1,y-1,"oooooo",("o:"+V0)); var r=rows.Split('/'); a=N(); a.R(x-1,y-1,6,r.Length+2,V0); a.M(x,y,rows,"V:"+V3,"v:"+V2); O(a); }
  static void Chain(int x0,int y0,int x1,int y1,int sag){ // row of links
    var a=N(); int n=Math.Max(Math.Abs(x1-x0),Math.Abs(y1-y0));
    for(int i=0;i<=n;i++){ double t=(double)i/n; int x=(int)Math.Round(x0+(x1-x0)*t), y=(int)Math.Round(y0+(y1-y0)*t+sag*4*t*(1-t));
      if(i%3==2) a.Px(x,y,I1); else { a.Px(x,y,i%3==0?I4:I3); a.Px(x,y+1,I2); } }
    A(a);
  }
  static void Peg(int x){ var a=N(); a.M(x-2,56,".III./I...I/.III./..i../iiiii","I:"+I3,"i:"+I1); A(a); }
  static void Crystal(int cx,int top,int h,int hw){
    var a=N();
    for(int j=0;j<h;j++){ int up=j, down=h-1-j; int w=Math.Min(hw,Math.Min(up*hw/Math.Max(1,hw+1)+0, down*hw/Math.Max(1,hw+2)+0));
      if(j>0&&j<h-1&&w<1) w=1;
      for(int i=-w;i<=w;i++){ string col = i<-w/3? V2 : (i<=w/3? V1 : V0); if(j<h/2) col = i<-w/3? V3 : (i<=w/3? V2 : V1);
        a.Px(cx+i,top+j,col); } }
    a.Line(cx-hw/3,top+2,cx-hw/3,top+h-4,V3); a.Px(cx-hw/2,top+h/2-2,"ffffff"); a.Px(cx-hw/2,top+h/2-1,"ffffff");
    A(a);
  }

  static void Anchor(int lv){
    if(lv==0){
      Sign(3,34,".....w...../....w.w..../.....w...../..wwwwwww../w....w....w/ww...w...ww/.wwwwwwwww.","w:"+V0);
      // uncut stone block, covered top part of the obelisk lying behind
      Drape(new int[]{52,48,46,45,44,42,39,37,36,37,39,42,45,47,49,52},20,M2,M1,S2);
      var a=N(); a.B(37,49,14,12,T1,M2,M1); a.R(37,50,2,10,T1); a.Line(44,50,46,54,M1); a.Line(46,54,45,57,M1); A(a);
      a=N(); a.M(40,53,".v./v.v/.v./.v.","v:"+V1); O(a);
      // coil of chain
      Chain(36,45,50,46,2);
      a=N(); a.M(21,55,".IIIIII./I.iiii.I/IiI..IiI/I.iiii.I/.IIIIII.","I:"+I2,"i:"+I1); A(a);
      Planks(29,11);
      Scroll(28,48,11);
      a=N(); a.R(52,52,2,9,W3); A(a); a=N(); a.B(50,49,6,4,I3,I2,I1); A(a);
      return;
    }
    if(lv==1){
      Plinth(15,28,53);
      Obelisk(28,29,53,6);
      Rune(27,39,".VV./V..V/.VV./.V../.VVV");
      Peg(9); Chain(22,44,9,56,2); Peg(48); Chain(35,44,48,56,2);
      var a=N(); a.M(20,42,".II./I..I/.ii.","I:"+I3,"i:"+I2); A(a); a=N(); a.M(33,42,".II./I..I/.ii.","I:"+I3,"i:"+I2); A(a);
      a=N(); a.Px(21,32,V2); a.Px(37,37,V3); a.Px(35,28,V1); O(a);
      return;
    }
    if(lv==2){
      Plinth(9,40,53);
      Obelisk(28,13,53,7);
      Rune(27,23,".VV./V..V/.VV./.V../.VVV");
      Rune(27,42,"V..V/.VV./.VV./V..V");
      // metal ring around the obelisk
      var a=N();
      for(int i=0;i<240;i++){ double t=i*Math.PI/120; int x=(int)Math.Round(28.5+14*Math.Cos(t)), y=(int)Math.Round(33+4*Math.Sin(t));
        if(Math.Sin(t)>=0){ a.Px(x,y,I4); a.Px(x,y+1,I2); a.Px(x,y+2,I1);} else if(x<20||x>37){ a.Px(x,y,I2); a.Px(x,y+1,I1);} }
      A(a);
      a=N(); a.Px(28,37,V3); a.Px(29,37,V3); a.Px(19,36,V3); a.Px(38,36,V3); O(a);
      Peg(4); Chain(15,36,4,56,3);
      Peg(53); Chain(42,36,53,56,3);
      Crystal(14,41,13,4); Crystal(43,41,13,4);
      a=N(); a.Px(16,20,V2); a.Px(41,17,V3); a.Px(38,9,V1); a.Px(20,11,V3); O(a);
      return;
    }
    // level 3
    {
      Plinth(3,52,53);
      // rune circle on the plinth, seen at a slant
      var a=N();
      for(int i=0;i<160;i++){ double t=i*Math.PI/80; int x=(int)Math.Round(28+15*Math.Cos(t)), y=(int)Math.Round(54+2.2*Math.Sin(t)); a.Px(x,y,(i%20<10)?V3:V2); }
      O(a);
      a=N(); for(int x=8;x<51;x+=6){ a.M(x,57,(x%4==0)?"v.v/.v./v.v":".v./vvv/.v.","v:"+V2); } O(a);
      // the old stone stays as the emitter under the crystal
      Obelisk(28,42,54,4);
      a=N(); a.M(27,48,"VV/vv/VV","V:"+V3,"v:"+V2); O(a);
      // pillars
      foreach(int px in new int[]{5,44}){
        a=N(); a.R(px,17,9,36,M2); a.R(px,17,2,36,T2); a.R(px+2,17,3,36,T1); a.R(px+8,17,1,36,M1); A(a);
        a=N(); a.B(px-1,50,11,4,T2,T1,M1); A(a);
        a=N(); a.B(px-1,14,11,4,T3,T2,M2); A(a);
        a=N(); a.M(px+1,7,"...T.../..TTt../.TTTtt./TTTTttt","T:"+T3,"t:"+T1); A(a);
        a=N(); a.R(px+2,21,6,26,V0);
        a.M(px+3,22,".VV./V..V/.VV./..../V.V./.V../V.V./..../VVVV/.V../..V./..../.vv./v..v/.vv.","V:"+V3,"v:"+V2); O(a);
        a=N(); a.M(px+3,3,".w./vWv/.v.","w:"+V3,"v:"+V2,"W:"+"ffffff"); A(a);
      }
      Chain(14,19,25,25,2); Chain(43,19,32,25,2);
      Chain(14,45,25,34,2); Chain(43,45,32,34,2);
      Crystal(28,7,33,7);
      // sparks between the tip of the stone and the crystal
      a=N(); a.Px(28,40,V3); a.Px(29,41,V3); a.Px(27,40,V2); a.Px(19,12,V3); a.Px(38,10,V2); a.Px(40,30,V3); a.Px(17,31,V2); a.Px(36,4,V3); a.Px(20,4,V1); O(a);
    }
  }
}
