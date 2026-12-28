# Draws the hideout wing and carves the doorway into the base picture. Deterministic.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$src = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class Wing {
  const int W = 512, H = 282, JW = 1100;
  static bool[] air = new bool[W*H], solid = new bool[W*H], lining = new bool[W*H], accent = new bool[W*H];
  static float[] dist = new float[W*H];
  static int[] mat = new int[W*H], vis = new int[W*H], bg = new int[W*H];
  static int C(string h) { return unchecked((int)0xFF000000) | Convert.ToInt32(h, 16); }
  static int[] S = { C("14100f"), C("1c1a17"), C("2a2620"), C("332f27"), C("3a342a"), C("443d2e"), C("524936"),
                     C("5f553d"), C("6b5f45"), C("7b6d4e"), C("8a7a56"), C("998960"), C("a99a6e"), C("bfae7e") };
  static int[] WD = { C("1f130d"), C("2e1d14"), C("3b2619"), C("4a2f1e"), C("5c3a24"), C("6e4629"), C("946338"), C("b98449") };
  static int[] GD = { C("4a2f10"), C("7a4d16"), C("b57a22"), C("e0a83a"), C("ffe08a") };
  static int[] RD = { C("2e1112"), C("4d1a1c"), C("662224"), C("7d2a28"), C("a8433a") };
  static int[] BL = { C("141c2c"), C("1d2b45"), C("263b5e"), C("2f4a73"), C("4f7aa8") };
  static int[] MT = { C("1a1b1f"), C("2b2d33"), C("3a3d45"), C("4a4e57"), C("7a808b"), C("aeb5bd") };
  static int[] PP = { C("6d6048"), C("96845f"), C("cbb98d"), C("e8dcb4") };
  static int[] MG = { C("241334"), C("3b1f5c"), C("6b3aa0"), C("a06be0"), C("dcb8ff") };
  static int[] GN = { C("1f4a35"), C("2e6b45"), C("3c8f5a"), C("8fe0a0") };
  static int[] MS = { C("222a18"), C("2f3b20"), C("41522a"), C("566a33"), C("71853f") };
  static int[] BR = { C("231712"), C("36251c"), C("443025"), C("52392a"), C("614432"), C("75543c") };
  static int AIR = C("000042"), ROCK = C("B07E13"), LINE = C("786C42"), ACC = C("FFC931");

  static int Cl(int v, int n) { return v < 0 ? 0 : (v >= n ? n-1 : v); }
  static int St(int i) { return S[Cl(i, S.Length)]; }
  static int Hash(int x, int y, int s) { unchecked { int h = x*374761393 + y*668265263 + s*1442695041; h = (h ^ (h >> 13)) * 1274126177; return (h ^ (h >> 16)) & 0x7fffffff; } }
  static double VN(double x, double y, int s) {
    int ix = (int)Math.Floor(x), iy = (int)Math.Floor(y); double fx = x-ix, fy = y-iy;
    fx = fx*fx*(3-2*fx); fy = fy*fy*(3-2*fy);
    double a = (Hash(ix,iy,s)%1000)/999.0, b = (Hash(ix+1,iy,s)%1000)/999.0, c = (Hash(ix,iy+1,s)%1000)/999.0, d = (Hash(ix+1,iy+1,s)%1000)/999.0;
    return (a+(b-a)*fx)*(1-fy) + (c+(d-c)*fx)*fy;
  }
  static bool In(int x, int y) { return x>=0 && y>=0 && x<W && y<H; }
  static bool IsAir(int x, int y) { return In(x,y) && air[y*W+x]; }
  static bool IsSolid(int x, int y) { return In(x,y) && solid[y*W+x]; }

  // ---------------- corridor, in joined coordinates J (wing x = J, base x = J-512) ----------------
  static bool CorAir(int J, int y) { return J >= 452 && J <= 512+60 && y >= 176 && y <= 215; }
  static int Top(int J) { double d = Math.Abs(J-512)/60.0; return 87 - (int)(11*VN(J/13.0, 0.5, 301) + 4*VN(J/5.0, 1.5, 305) - 8*Math.Min(1,d)); }
  static int Bot(int J) { return 246 + (int)(9*VN(J/9.0, 3.5, 302)); }
  static double CorDist(int J, int y) {
    int dx = J < 452 ? 452-J : J > 572 ? J-572 : 0, dy = y < 176 ? 176-y : y > 215 ? y-215 : 0;
    return Math.Sqrt(dx*dx+dy*dy);
  }

  // ---------------- shape ----------------
  static int[,] CP = { {55,100},{60,92},{68,77},{80,68},{92,65},{106,68},{118,73},{124,76},{130,70},{142,63},{157,60},{172,63},{184,70},{190,74},{198,66},{210,63},{222,71},{236,62},{256,66},{272,60},{288,70},{304,63},{322,66},{338,73},{352,63},{372,60},{388,66},{404,61},{420,68},{436,71},{446,84},{455,97} };
  static int Ceil(int x) {
    double y = 100;
    for (int k = 0; k < CP.GetLength(0)-1; k++) if (x >= CP[k,0] && x <= CP[k+1,0]) { y = CP[k,1] + (CP[k+1,1]-CP[k,1]) * (double)(x-CP[k,0]) / (CP[k+1,0]-CP[k,0]); break; }
    if (x > 194 && x < 450) { y += (VN(x/5.0, 1.5, 9) - 0.5) * 6; if (VN(x/2.0, 7.5, 10) > 0.83) y += 2; }
    return Math.Max(58, (int)Math.Round(y));
  }
  static bool AirShape(int x, int y) {
    if (CorAir(x,y)) return true;
    if (x < 55 || x > 455 || y > 215 || y < Ceil(x)) return false;
    // ragged side walls above head height
    if (y < 170 && (x - 55 < (int)(3*VN(y/7.0, 2.5, 12)) || 455 - x < (int)(3*VN(y/7.0, 8.5, 13)))) return false;
    return true;
  }

  static int[] cell = new int[W*H];
  const int CW = 15, CH = 11;
  static int CellAt(int x, int y, out int sx, out int sy) {
    int gy = y / CH; int best = int.MaxValue, id = 0; sx = sy = 0;
    for (int j = gy-1; j <= gy+1; j++) {
      int off = (j & 1) * (CW/2); int gx = (x - off + CW*4) / CW - 4;
      for (int i = gx-1; i <= gx+1; i++) {
        int px = i*CW + off + 2 + Hash(i,j,11)%(CW-4), py = j*CH + 2 + Hash(i,j,12)%(CH-4);
        int dx = x-px, dy = y-py; int d = dx*dx*2/3 + dy*dy;
        if (d < best) { best = d; id = (j+10)*1000 + (i+10); sx = px; sy = py; }
      }
    }
    int mj = id/1000 - 10, mi = id%1000 - 10;
    if ((mi & 1) != 0 && Hash(mi,mj,13)%5 < 2) id -= 1;
    else if ((mj & 1) != 0 && Hash(mi,mj,14)%7 == 0) id = (mj+9)*1000 + (mi+10);
    return id;
  }
  static int Cell(int x, int y) { int a, b; return CellAt(x,y,out a,out b); }

  static bool Band(int J, int y) { return J >= 452 && J <= 587 && y >= Top(J) && y <= Bot(J); }
  // ragged outer columns next to the seam
  static bool Trim(int J, int y) { int d = J < 512 ? 511-J : J-512; return d < 7*VN(y/8.0, J < 512 ? 1.5 : 5.5, 303); }

  static void Shape() {
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) air[y*W+x] = AirShape(x,y);
    var edge = new List<int[]>();
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++)
      if (air[y*W+x] && (!IsAir(x-1,y) || (x < W-1 && !IsAir(x+1,y)) || !IsAir(x,y-1) || !IsAir(x,y+1))) edge.Add(new int[]{x,y});
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
      if (air[y*W+x]) continue;
      int best = int.MaxValue;
      foreach (var p in edge) { int dx = p[0]-x, dy = p[1]-y, d = dx*dx+dy*dy; if (d < best) best = d; }
      dist[y*W+x] = (float)Math.Sqrt(best);
    }
    var keep = new Dictionary<int,bool>();
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
      int sx, sy; int id = CellAt(x,y,out sx,out sy); cell[y*W+x] = id;
      if (!keep.ContainsKey(id)) {
        double d = 1000; if (In(sx,sy)) d = air[sy*W+sx] ? 0 : dist[sy*W+sx];
        double T = 22 + 20*VN(sx/31.0, sy/31.0, 3) + 9*VN(sx/11.0, sy/11.0, 4);
        keep[id] = d <= T;
      }
      int i = y*W+x;
      if (air[i]) continue;
      bool s = dist[i] <= 22.5 + 2.5*VN(x/5.0, y/5.0, 5) || (keep[id] && dist[i] < 48);
      if (x < 4 || y < 4 || y >= H-4) s = false;
      if (x >= 505 && (y < Top(x) || y > Bot(x)) && Trim(x,y)) s = false;
      if (Band(x,y)) s = true;
      solid[i] = s;
      bool masonry = VN(x/34.0, y/27.0, 61) < 0.56 || (x < 190 && y < 100);
      lining[i] = s && ((dist[i] <= 10 && (masonry || (y > 205 && y < 232))) || (y >= 216 && y <= 229 && x >= 48) || (x >= 452 && CorDist(x,y) <= 11));
    }
    foreach (int fx in new int[]{60,124,190,256,322,388,450}) Acc(fx-2, 218, 4, 2);
    
  }
  static void Acc(int x, int y, int w, int h) { for (int j=y;j<y+h;j++) for (int i=x;i<x+w;i++) if (IsSolid(i,j)) accent[j*W+i] = true; }

  // ---------------- front layer ----------------
  static void VP(int x, int y, int c) { if (IsSolid(x,y)) vis[y*W+x] = c; }

  class Ashlar {
    int[] rowTop = new int[H+40], rowH = new int[H+40];
    int[,] left = new int[H+40, JW], wid = new int[H+40, JW];
    public Ashlar(int seed, int hmin, int hmax, int wmin, int wmax, int[] force) {
      var r = new Random(seed); int y = 0;
      while (y < H+20) {
        int h = r.Next(hmin, hmax+1);
        if (force != null) foreach (int f in force) if (f > y && f < y+h+3) h = f - y;
        for (int j = y; j < y+h && j < H+40; j++) { rowTop[j] = y; rowH[j] = h; }
        int x = -r.Next(wmax);
        while (x < JW) { int w = r.Next(wmin, wmax+1); for (int i = Math.Max(0,x); i < x+w && i < JW; i++) { left[y,i] = x; wid[y,i] = w; } x += w; }
        y += h;
      }
    }
    public void At(int x, int y, out int u, out int v, out int w, out int h, out int id) {
      int t = rowTop[y]; h = rowH[y]; v = y - t; int l = left[t,x]; w = wid[t,x]; u = x - l; id = Hash(l, t, 91);
    }
  }
  static Ashlar fine = new Ashlar(331, 6, 9, 8, 19, new int[]{164, 176, 216, 229});

  static int LiningTone(int J, int y) {
    int u,v,w,h,id; fine.At(J,y,out u,out v,out w,out h,out id);
    int tone = 6 + id%3 + (VN(J/17.0,y/11.0,21) > 0.6 ? -1 : 0);
    if (v == h-1 || u == w-1) tone = 3;
    else if (v == 0) tone += 2;
    else if (u == 0) tone += 1;
    else if (v == h-2 || u == w-2) tone -= 1;
    else if (Hash(J,y,5)%9 == 0) tone -= 1;
    else if (Hash(J,y,6)%23 == 0) tone += 1;
    if ((u < 3 && v < 3 && u+v < 3 && id%3 == 0) || (u > w-4 && v > h-4 && id%4 == 1)) tone = 3;
    return tone;
  }
  // rough dug rock; seam flags come from the neighbouring cells so it is a pure function of (J,y)
  static int RockTone(int J, int y, float d) {
    int c = Cell(J,y);
    bool seamB = Cell(J,y+1) != c, seamR = Cell(J+1,y) != c, seamT = Cell(J,y-1) != c, seamL = J > 0 && Cell(J-1,y) != c;
    int tone = d < 16 ? 6 : d < 24 ? 5 : d < 32 ? 4 : d < 39 ? 3 : 2;
    int hc = Hash(c,0,77)%7; tone += hc < 3 ? 1 : hc == 3 ? -1 : 0;
    if (VN(J/6.0,y/5.0,78) > 0.66) tone -= 1;
    if (seamB || seamR) tone -= 3;
    else if (seamT) tone += 2;
    else if (seamL) tone += 1;
    else if (Cell(J,y+2) != c) tone -= 1;
    else if (Hash(J,y,8)%7 == 0) tone -= 1;
    else if (Hash(J,y,9)%15 == 0) tone += 1;
    return Math.Max(1,tone);
  }

  static void FrontStones() {
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
      int i = y*W+x; if (!solid[i]) continue;
      if (lining[i]) vis[i] = St(LiningTone(x,y));
      else {
        float d = dist[i]; int tone = RockTone(x,y,d);
        // freshly dug edge
        if (d < 1.5) tone = IsAir(x,y-1) ? 11 : IsAir(x,y+1) ? 3 : 8;
        else if (d < 2.5 && IsAir(x,y+2)) tone = Math.Max(2, tone-2);
        vis[i] = St(tone);
      }
    }
  }

  static void Bricks(int cx, int cy, int rx, int ry, int seed) {
    for (int y = cy-ry-4; y <= cy+ry+4; y++) for (int x = cx-rx-6; x <= cx+rx+6; x++) {
      if (!IsSolid(x,y) || (y >= 216 && y <= 229)) continue;
      int row = y/5; int bx = x + (row%2)*5; int k = bx/10;
      double px = (k*10+5 - (row%2)*5 - cx) / (double)rx, py = (row*5+2 - cy) / (double)ry;
      if (px*px+py*py + (VN(x/4.0,y/3.0,seed+7)-0.5)*0.9 > 0.9 + (Hash(k,row,seed)%5-2)*0.22) continue;
      int t = 3 + Hash(k,row,seed+1)%2;
      if (y%5 == 4 || bx%10 == 9) t = 1; else if (y%5 == 0) t += 1; else if (Hash(x,y,seed+2)%8 == 0) t -= 1;
      vis[y*W+x] = BR[Cl(t,6)];
    }
  }

  static void Seam(double x0, double y0, double x1, double y1, double th, int seed, bool gold) {
    int n = (int)(Math.Abs(x1-x0) + Math.Abs(y1-y0));
    for (int k = 0; k <= n; k++) {
      double t = (double)k/n, x = x0+(x1-x0)*t, y = y0+(y1-y0)*t + (VN(k/7.0, 0.5, seed)-0.5)*9;
      double r = th*(0.35 + VN(k/5.0, 2.5, seed+1)) * Math.Sin(Math.Min(1,Math.Max(0.12,t))*Math.PI*0.9+0.15);
      for (int j = (int)-r-1; j <= r+1; j++) for (int i = -1; i <= 1; i++) {
        int px = (int)x+i, py = (int)y+j;
        if (Math.Abs(j) > r || !IsSolid(px,py) || lining[py*W+px] || dist[py*W+px] > 27) continue;
        int h = Hash(px,py,seed+2)%17;
        if (Math.Abs(j) > r-1.5 && h%3 != 0) continue;
        vis[py*W+px] = h == 0 ? MT[3] : h < 3 ? St(4) : (j < -r+2 ? C("2b2d33") : h < 10 ? C("1c1a17") : C("2a2620"));
        if (gold && Hash(px/2,py/2,seed+3)%19 == 0) vis[py*W+px] = GD[(px+py)%2 == 0 ? 3 : 2];
        else if (gold && h == 1) vis[py*W+px] = GD[1];
      }
    }
  }

  static string[][] Runes = {
    new string[]{"#.#","###",".#.",".#.","#.#"}, new string[]{"###","#..","###","..#","###"}, new string[]{".#.","#.#","###","#.#","#.#"},
    new string[]{"#..","##.","#.#","##.","#.."}, new string[]{"###",".#.","###",".#.","#.."}, new string[]{"#.#","#.#",".#.","#.#","###"},
    new string[]{".#.","###","#.#",".#.",".#."}, new string[]{"##.","..#",".#.","#..",".##"} };
  static int[] Plots = { 92,157,222,290,355,420 };

  // paving lip and rune frieze, identical on both sides of the seam
  static int FloorColour(int J, int y) {
    int tone;
    if (y == 216) tone = 13;
    else if (y == 217) tone = 11 - (Hash(J/3,y,51)%4 == 0 ? 1 : 0);
    else if (y == 218) tone = 8 + (Hash(J,y,52)%7 == 0 ? -1 : 0);
    else if (y == 219) tone = 3;
    else if (y == 220) tone = 10;
    else if (y <= 226) tone = 5 + (Hash(J,y,53)%13 == 0 ? 1 : 0);
    else if (y == 227) tone = 10;
    else if (y == 228) tone = 7;
    else tone = 2;
    int c = St(tone);
    // joints
    int cellJ = J/23, jx = cellJ*23 + 4 + Hash(cellJ,0,54)%14;
    if (J == jx) { if (y == 216) c = St(9); if (y == 217) c = St(5); if (y == 218) c = St(3); }
    if (J == jx+1) { if (y == 217) c = St(12); if (y == 218) c = St(10); }
    // runes every 8 px, phase of the hall
    int k = (J+6)/8, i = J - (k*8-6), j = y-221;
    var g = Runes[Hash(k,0,61)%Runes.Length]; bool gold = Hash(k,1,62)%9 == 0;
    if (i >= 0 && i < 3) {
      if (j >= 0 && j < 5 && g[j][i] == '#') c = gold ? GD[2] : St(10);
      else if (j >= 1 && j < 6 && g[j-1][i] == '#') c = St(2);
    }
    return c;
  }

  static void Floor() {
    for (int x = 48; x < W; x++) for (int y = 216; y <= 229; y++) if (IsSolid(x,y)) vis[y*W+x] = FloorColour(x,y);
    // machine plots: big dressed slabs with iron brackets and an emblem in place of the runes
    for (int p = 0; p < 6; p++) {
      int cx = Plots[p], x0 = cx-27, x1 = cx+27;
      for (int x = x0; x < x1; x++) {
        int u = x-x0;
        VP(x,216,St(12)); VP(x,217,St(u%18==17 ? 4 : 9)); VP(x,218,St(u%18==17 ? 3 : u%18==0 ? 11 : 7));
        for (int y = 220; y <= 227; y++) VP(x,y,St(y==220 ? 8 : y==227 ? 3 : (Hash(x,y,66)%11==0 ? 3 : 4)));
      }
      foreach (int ex in new int[]{x0, x1-4}) { for (int q = 0; q < 4; q++) VP(ex+q,216,MT[5]); for (int q=0;q<4;q++) VP(ex+q,217,MT[3]); for (int y=218;y<=227;y++) { VP(ex+(ex==x0?0:3),y,MT[3]); VP(ex+(ex==x0?1:2),y,MT[1]); } VP(ex+1,221,MT[4]); VP(ex+2,225,MT[4]); }
      string[] ic =
        p == 0 ? new string[]{"..###..",".#...#.","#..#..#","#.###.#","#..#..#",".#...#.","..###.."} :
        p == 1 ? new string[]{".####..","#...##.","...#.##","..#...#",".#.....","#......"} :
        p == 2 ? new string[]{".......","..###..",".#.#.#.","#.###.#",".#.#.#.","..###..","......."} :
        p == 3 ? new string[]{".......","##...##","#.#.#.#","#..#..#","#..#..#","###.###","......."} :
        p == 4 ? new string[]{".......","######.",".#####.","...##..","..####.",".######","......."} :
                 new string[]{"..###..","...#...","...#...","..#.#..",".#...#.",".#####.","..###.."};
      for (int j = 0; j < ic.Length; j++) for (int i = 0; i < ic[j].Length; i++) if (ic[j][i] == '#') { VP(cx-3+i,220+j, p==5 ? MG[3] : GD[2]); if (j+1 >= ic.Length || ic[j+1][i] != '#') VP(cx-3+i,221+j,St(1)); }
    }
  }

  // one flat relieving arch over the whole corridor, a pure function of (J,y)
  static int ArchPixel(int J, int y) {
    double px = J+0.5-511, py = y+0.5-253, d = Math.Sqrt(px*px+py*py), a = Math.Atan2(px,-py);
    if (y >= 176 || Math.Abs(px) > 62 || d < 87 || d > 101) return 0;
    double step = 0.098, o = a/step + 0.5 + 20; int k = (int)Math.Floor(o); double f = (o-k)*step*d; bool key = k == 20;
    int tone = 8 + Hash(k,3,401)%3;
    if (d > 99.5) tone = 3; else if (d > 98.3) tone = 11; else if (d > 97) tone = 4;
    else if (f < 1.1) tone = 3; else if (d > 95.6) tone += 2; else if (f < 2.2) tone += 1; else if (d < 88.6) tone -= 3; else if (Hash(J,y,402)%10 == 0) tone -= 1;
    if (key && d <= 97 && f >= 1.1) tone = Math.Min(12,tone+1);
    if (key && d > 90 && d < 95 && Math.Abs(px-0) + Math.Abs(d-92.5) < 3.2) return Math.Abs(px)+Math.Abs(d-92.5) < 1.6 ? GD[3] : GD[1];
    return St(tone);
  }
  static void Stubs() {
    // ends of the ceiling timbers, with an iron strap
    foreach (int sx in new int[]{124,190,256,322,388}) {
      int cy = Ceil(sx);
      for (int y = cy-9; y <= Ceil(sx)+1; y++) for (int x = sx-7; x < sx+7; x++) {
        if (!IsSolid(x,y)) continue;
        int t = y == cy-9 ? 6 : (IsAir(x,y+1) ? 1 : y > cy-4 ? 3 : 4);
        if (x == sx-7) t = 6; if (x == sx+6) t = 1;
        if (t > 2 && VN(x*1.3, y/2.0, 77) > 0.68) t -= 1;
        vis[y*W+x] = WD[t];
        if (Math.Abs(x+0.5-sx) < 2) vis[y*W+x] = MT[y == cy-9 ? 4 : x < sx ? 3 : 1];
      }
      VP(sx-1,cy-6,MT[5]);
    }
    // posts shoring the side walls
    foreach (int px in new int[]{47}) for (int y = 96; y < 176; y++) for (int q = 0; q < 6; q++) {
      int x = px+q; if (!IsSolid(x,y)) continue;
      
      int t = q == 0 ? 6 : q == 5 ? 1 : (VN(x*1.7, y/9.0, 79) > 0.6 ? 3 : 4);
      if (y % 31 == 4) t = 1;
      vis[y*W+x] = WD[t];
      if (y % 31 == 8 || y % 31 == 9) vis[y*W+x] = MT[y%31 == 8 ? 4 : 2];
    }
  }

  static void Cracks(int[] img, bool[] mask, int count, int seed, int x0, int y0, int x1, int y1, int dark, int lite) {
    var r = new Random(seed); int made = 0, tries = 0;
    while (made < count && tries++ < 9000) {
      int x = r.Next(x0,x1), y = r.Next(y0,y1); if (mask != null && !mask[y*W+x]) continue;
      int len = r.Next(5,14), dx = r.Next(2)*2-1;
      for (int k = 0; k < len; k++) {
        if (!In(x,y+1) || x < 1 || x > 494 || (mask != null && !mask[y*W+x+W])) break;
        img[y*W+x] = dark; if (lite != 0 && k > 0 && k < len-2) img[y*W+x+W] = lite;
        int m = r.Next(5); if (m < 2) x += dx; else if (m < 4) y++; else { x += dx; y++; }
      }
      made++;
    }
  }

  static void Moss(int[][] spots, int seed) {
    var r = new Random(seed);
    foreach (var s in spots) for (int k = 0; k < s[2]*5; k++) {
      int x = s[0] + (int)((r.NextDouble()+r.NextDouble()-1)*s[2]), y = s[1] + (int)((r.NextDouble()+r.NextDouble()-1)*4);
      if (!IsSolid(x,y) || x > 494) continue;
      int t = IsAir(x,y-1) ? 3 + (r.Next(4)==0 ? 1 : 0) : 1 + r.Next(3);
      vis[y*W+x] = MS[t];
      if (r.Next(9) == 0) for (int d = 1; d < 2 + r.Next(4); d++) VP(x, y+d, MS[d < 2 ? 2 : 1]);
    }
  }

  static void Accents() {
    for (int y = 1; y < H; y++) for (int x = 1; x < W; x++) if (accent[y*W+x]) {
      vis[y*W+x] = !accent[(y-1)*W+x] ? GD[4] : GD[3];
      if (!accent[y*W+x-1]) vis[y*W+x] = GD[2];
    }
  }

  // ---------------- back wall ----------------
  static void P(int x, int y, int c) { if (In(x,y) && bg[y*W+x] != 0) bg[y*W+x] = c; }
  static void Box(int x0, int y0, int w, int h, int c) { for (int y=y0;y<y0+h;y++) for (int x=x0;x<x0+w;x++) P(x,y,c); }
  static void Bev(int x0, int y0, int w, int h, int mid, int hi, int lo) { Box(x0,y0,w,h,mid); Box(x0,y0,w,1,hi); Box(x0,y0,1,h,hi); Box(x0,y0+h-1,w,1,lo); Box(x0+w-1,y0,1,h,lo); }
  static int Darken(int c, double k) { int r = (c>>16)&255, g = (c>>8)&255, b = c&255; return unchecked((int)0xFF000000) | ((int)(r*k)<<16) | ((int)(g*k)<<8) | (int)(b*k); }
  static void Shade(int x0, int y0, int w, int h, double k) { for (int y=y0;y<y0+h;y++) for (int x=x0;x<x0+w;x++) if (In(x,y) && bg[y*W+x] != 0) bg[y*W+x] = Darken(bg[y*W+x], k); }
  static void Disc(double cx, double cy, double r, int c) { for (int y=(int)(cy-r)-1;y<=cy+r+1;y++) for (int x=(int)(cx-r)-1;x<=cx+r+1;x++) if ((x+0.5-cx)*(x+0.5-cx)+(y+0.5-cy)*(y+0.5-cy) <= r*r) P(x,y,c); }
  static void Line(double x0, double y0, double x1, double y1, int c) { int n = (int)Math.Max(Math.Abs(x1-x0), Math.Abs(y1-y0))+1; for (int k=0;k<=n;k++) P((int)Math.Round(x0+(x1-x0)*k/n), (int)Math.Round(y0+(y1-y0)*k/n), c); }

  static Ashlar big = new Ashlar(401, 9, 15, 12, 28, new int[]{199});

  static void WallStones() {
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
      int i = y*W+x; if (!(air[i] || (solid[i] && dist[i] <= 4.5))) continue;
      double rough = VN(x/26.0, y/19.0, 111) + 0.25*VN(x/7.0, y/7.0, 112) + (x > 200 ? 0.08 : -0.1);
      int tone;
      if (rough > 0.68) {
        // bare rock where the masonry has fallen
        int c = Cell(x,y);
        tone = 3 + (Hash(c,0,113)%3 == 0 ? 1 : 0);
        if (Cell(x,y+1) != c || Cell(x+1,y) != c) tone = 1;
        else if (Cell(x,y-1) != c) tone = 5;
        else if (Cell(x-1,y) != c) tone += 1;
        else if (Cell(x,y+3) != c) tone -= 1;
        else if (Hash(x,y,114)%9 == 0) tone -= 1;
      } else {
        int u,v,w,h,id; big.At(x,y,out u,out v,out w,out h,out id);
        tone = 4 + (id%4 == 0 ? 1 : 0); if (id%7 == 2) tone = 3;
        if (v == h-1 || u == w-1) tone = 2;
        else if (v == 0 && Hash(x/4,y,105)%5 != 0) tone += 1;
        else if (Hash(x,y,106)%11 == 0) tone -= 1;
        else if (Hash(x,y,107)%27 == 0) tone += 1;
        if ((u < 3 && v < 3 && id%3 == 0) || (u >= w-4 && v >= h-3 && id%3 == 1)) tone = 2;
        if (rough > 0.64) tone = 2;
      }
      bg[i] = St(tone);
    }
    Cracks(bg, air, 34, 108, 56, 70, 454, 146, St(1), St(5));
  }

  static void BgBricks(int cx, int cy, int rx, int ry, int seed) {
    for (int y = cy-ry-4; y <= cy+ry+4; y++) for (int x = cx-rx-6; x <= cx+rx+6; x++) {
      int row = y/5; int bx = x + (row%2)*5; int k = bx/10;
      double px = (k*10+5 - (row%2)*5 - cx) / (double)rx, py = (row*5+2 - cy) / (double)ry;
      if (px*px+py*py > 1 + (Hash(k,row,seed)%5-2)*0.15) continue;
      int t = 2 + (Hash(k,row,seed+1)%3 == 0 ? 1 : 0);
      if (y%5 == 4 || bx%10 == 9) t = 1; else if (y%5 == 0) t += 1;
      P(x,y,BR[t]);
    }
  }

  // quiet, darker wall behind each machine
  static void Calm() {
    foreach (int cx in Plots) for (int y = 154; y < 216; y++) for (int x = cx-31; x < cx+31; x++) {
      int u,v,w,h,id; big.At(x+177,y,out u,out v,out w,out h,out id);
      int c = id%5 == 0 ? C("37322a") : id%7 == 1 ? C("2f2b24") : C("332f27");
      if (v == h-1 || u == w-1) c = C("2a2620");
      else if (v == 0 && Hash(x/5,y,121)%3 != 0) c = C("3a342a");
      else if (Hash(x,y,122)%31 == 0) c = C("2a2620");
      if ((u < 2 && v < 2 && id%2 == 0) || (u > w-4 && v > h-4 && id%3 == 0)) c = C("2a2620");
      // patches of bare dug rock
      if (VN(x/17.0,y/13.0,123) > 0.7) {
        int q = Cell(x,y); c = Hash(q,0,124)%2 == 0 ? C("302c25") : C("35302a");
        if (Cell(x,y+1) != q || Cell(x+1,y) != q) c = C("26231e"); else if (Cell(x,y-1) != q) c = C("3a342a");
      }
      if (y < 158) c = Darken(c, 0.82);
      if (y >= 204) c = Darken(c, y >= 212 ? 0.88 : 0.95);
      P(x,y,c);
    }
    // faint chalk notes of the owner above each plot
    int ch = C("514a3a");
    for (int p = 0; p < 6; p++) {
      int cx = Plots[p], y = 161;
      var g = Runes[(p*3+2)%Runes.Length]; var g2 = Runes[(p*5+1)%Runes.Length];
      for (int j = 0; j < 5; j++) for (int i = 0; i < 3; i++) { if (g[j][i] == '#') P(cx-6+i,y+j,ch); if (g2[j][i] == '#') P(cx+3+i,y+j,ch); }
      for (int i = -8; i <= 8; i++) if (Hash(i,p,125)%5 != 0) P(cx+i,y+7,ch);
    }
    // sagging cables tacked under the header
    int[] ends = {60,121,187,253,319,385,449};
    for (int k = 0; k < 6; k += 1) if (k != 1 && k != 4) for (int x = ends[k]+3; x < ends[k+1]; x++) { double t = (x-ends[k])/(double)(ends[k+1]-ends[k]); P(x, 154 + (int)(Math.Sin(t*Math.PI)*(4+k%3*2)), C("1c1a17")); }
  }

  static void Timber(int x0, int y0, int w, int h, int seed, bool vertical) {
    for (int y = y0; y < y0+h; y++) for (int x = x0; x < x0+w; x++) {
      int t = 3;
      if (vertical) { if (x == x0) t = 5; else if (x == x0+w-1) t = 1; else if (VN(x*1.9, y/10.0, seed) > 0.63) t = 2; else if (Hash(x,y,seed)%29 == 0) t = 4; }
      else { if (y == y0) t = 5; else if (y == y0+h-1) t = 1; else if (VN(x/10.0, y*1.9, seed) > 0.63) t = 2; else if (Hash(x,y,seed)%29 == 0) t = 4; }
      P(x,y,WD[t]);
    }
  }
  static void Bolt(int x, int y) { P(x,y,MT[4]); P(x+1,y,MT[2]); P(x,y+1,MT[2]); P(x+1,y+1,WD[0]); }

  static void Frame() {
    // header beam carrying the upper wall, posts between the plots
    Timber(56, 147, 400, 6, 131, false); Shade(56,153,400,2,0.66);
    foreach (int px in new int[]{124,190,256,322,388}) {
      Shade(px+3,153,3,63,0.72);
      Timber(px-3, 153, 6, 63, px, true);
      for (int k = 0; k < 9; k++) { Box(px-12+k, 161-k, 2, 3, WD[3]); P(px-12+k,161-k,WD[5]); Box(px+10-k, 161-k, 2, 3, WD[2]); P(px+11-k,161-k,WD[4]); }
      Box(px-4,147,8,6,MT[2]); Box(px-4,147,8,1,MT[3]); Bolt(px-3,149); Bolt(px+1,149);
      Box(px-4,210,8,6,St(5)); Box(px-4,210,8,1,St(8));
    }
    foreach (int px in new int[]{56,449}) { Timber(px, 92, 7, px > 400 ? 84 : 124, px, true); Shade(px+7,153,2,23,0.7); Bolt(px+2,149); Bolt(px+2,108); }
    foreach (int nx in new int[]{75,108,157,224,286,357,421}) Bolt(nx,149);
  }

  static void Sprite(int x, int y, string[] rows, Dictionary<char,int> pal) {
    for (int j = 0; j < rows.Length; j++) for (int i = 0; i < rows[j].Length; i++) if (pal.ContainsKey(rows[j][i])) P(x+i, y+j, pal[rows[j][i]]);
  }
  static void Obj(int x, int y, string[] rows, Dictionary<char,int> pal) {
    for (int j = 0; j < rows.Length; j++) for (int i = 0; i < rows[j].Length; i++) if (pal.ContainsKey(rows[j][i])) Shade(x+i+2, y+j+2, 1, 1, 0.66);
    Sprite(x,y,rows,pal);
  }
  static Dictionary<char,int> Pal() {
    var d = new Dictionary<char,int>();
    d['w']=WD[4]; d['W']=WD[6]; d['v']=WD[2]; d['m']=MT[3]; d['M']=MT[4]; d['n']=MT[2]; d['k']=C("14100f");
    d['r']=RD[2]; d['R']=RD[3]; d['g']=GN[1]; d['G']=GN[2]; d['L']=GN[3]; d['b']=BL[2]; d['B']=BL[3]; d['c']=BL[4];
    d['p']=PP[1]; d['P']=PP[2]; d['q']=PP[0]; d['y']=GD[1]; d['Y']=GD[2]; d['t']=C("7b6d4e"); d['T']=C("998960"); d['s']=C("5f553d"); d['u']=MG[2]; d['U']=MG[3];
    return d;
  }
  static string[] Saw = { "..www.....","..w.w.....","..wwwW....","...mMMM...","...mmMMM..","....mmMMM.",".....mmMMk","......mmMM",".......mmM","........mm" };
  static string[] Tongs = { "M.....m","mM...mm",".mM.mm.","..mMm..","...n...","..mMm..",".mm.mm.",".m...m.",".m...m.",".mm.mm.",".m...m." };
  static string[] Pick = { "..mMMMMm..",".mM.wW.Mm.","mn..wW..nm","....wW....","....wW....","....wv....","....wW....","....wv....","....vv...." };
  static string[] Rope = { "...MM...","..wWWw..",".wW..Ww.","wW.ww.Ww","wW.w.wWw","wWw..wWw",".wWwwWw.","..wWWw..","....Ww..",".....Ww.","......w." };
  static string[] Hammer = { "nMMMMMn","nmmmmmn",".nnwnn.","...w...","...W...","...w...","...W...","...w...","...w...","...v..." };
  static string[] Jar = { ".vv.",".PP.","GLGg","GGGg","gGGg",".gg." };
  static string[] JarB = { ".ww.",".tt.","cBBb","BccB","BBBb",".bb." };
  static string[] JarR = { "..v..",".qPq.",".RRr.","RPRrr","RRRrr",".rrr." };
  static string[] Flask = { "..v..","..P..","..U..",".UUu.","UUuuu",".uuu." };
  static string[] Scroll = { "qPPPPPPPq","qPppppppq" ,"qqqqRqqqq" };
  static string[] Sack = { "....qq....","...pqqp...","....vv....","..pPPpq...",".pPPpppq..","pPPppppqq.","pPpppppqqq","pppppqpqqq","ppppppqqqq",".qqqqqqqq." };
  static string[] Skull = { ".PPPP.","PPPPPp","PkPkPp","PPqPPp",".qkqk.",".q.q.." };

  static void Shelf(int x, int y, int w) {
    Box(x, y, w, 1, WD[6]); Box(x, y+1, w, 1, WD[4]); Box(x, y+2, w, 1, WD[1]);
    Shade(x+1, y+3, w, 2, 0.66);
    foreach (int bx in new int[]{x+3, x+w-6}) { Box(bx,y+3,2,4,WD[3]); P(bx+2,y+3,WD[2]); P(bx+2,y+4,WD[2]); P(bx,y+6,WD[1]); }
  }
  static void Books(int x0, int x1, int floor, int seed) {
    var r = new Random(seed); int x = x0;
    int[][] cols = { RD, BL, GN, WD };
    while (x < x1-2) {
      int w = r.Next(2,5), h = r.Next(8,13); var c = cols[r.Next(4)]; int i = c.Length > 5 ? 3 : 1;
      if (r.Next(9) == 0) { x += r.Next(2,5); continue; }
      if (r.Next(11) == 0 && x+9 < x1) { // flat stack
        for (int k = 0; k < 3; k++) { Box(x+k%2, floor-3-k*3, 8, 2, cols[(k+1)%3][2]); Box(x+k%2, floor-1-k*3, 8, 1, PP[0]); }
        x += 10; continue; }
      Box(x, floor-h, w, h, c[i+1]); Box(x+w-1, floor-h, 1, h, c[i]); Box(x, floor-h, w, 1, c[i+2 < c.Length ? i+2 : i+1]);
      Box(x, floor-h+2, w-1, 1, r.Next(3) == 0 ? GD[2] : PP[0]); if (r.Next(2) == 0) Box(x, floor-3, w-1, 1, PP[0]);
      x += w;
    }
  }

  static void Chain(int x, int y0, int y1) { for (int y = y0; y < y1; y++) P(x + (y%3==0 ? 1 : 0), y, MT[y%3==0 ? 2 : 4]); }

  // ---- upper wall, plot by plot
  static void PortalRunes() {
    int cx = 92, cy = 111;
    for (int y = cy-33; y <= cy+33; y++) for (int x = cx-33; x <= cx+33; x++) {
      double px = x+0.5-cx, py = y+0.5-cy, d = Math.Sqrt(px*px+py*py), ang = Math.Atan2(py,px);
      bool up = py < -Math.Abs(px)*0.35;
      if (d > 31) { if (Math.Sqrt((px-2)*(px-2)+(py-3)*(py-3)) <= 31 && y < 146) Shade(x,y,1,1,0.68); continue; }
      int tone;
      if (d > 29.5) tone = up ? 9 : 2;
      else if (d > 22) { double s = (ang+Math.PI)/(Math.PI/8); double f = s-Math.Floor(s); tone = 5 + Hash((int)s,0,161)%2; if (f < 0.09) tone = 2; else if (Hash(x,y,162)%11 == 0) tone -= 1; }
      else if (d > 20.5) tone = up ? 2 : 8;
      else if (d > 15) tone = 3;
      else if (d > 13.6) tone = up ? 1 : 7;
      else tone = 2;
      P(x,y,St(tone));
    }
    for (int k = 0; k < 12; k++) {
      double a = k*Math.PI/6 + Math.PI/12; int x = (int)Math.Floor(cx+Math.Cos(a)*25.8), y = (int)Math.Floor(cy+Math.Sin(a)*25.8);
      var g = Runes[(k*5+1)%Runes.Length];
      for (int j = 0; j < 5; j++) for (int i = 0; i < 3; i++) if (g[j][i] == '#') P(x-1+i, y-2+j, k%4 == 1 ? MG[3] : C("76579c"));
    }
    // star in the middle, partly worn
    for (int k = 0; k < 8; k++) { double a = -Math.PI/2 + k*Math.PI/4, b = a + Math.PI/2; Line(cx+Math.Cos(a)*13, cy+Math.Sin(a)*13, cx+Math.Cos(b)*13, cy+Math.Sin(b)*13, C("594273")); }
    Box(cx-2,cy-2,4,4,MG[1]); Box(cx-1,cy-1,2,2,MG[2]);
    // chips out of the ring
    foreach (int[] q in new int[][]{ new int[]{-27,-9,4}, new int[]{19,23,5} }) Disc(cx+q[0], cy+q[1], q[2], St(2));
    // cable from the ring down into the header
    for (int y = 137; y < 147; y++) { P(68+(y<141?1:0), y, MT[1]); P(116-(y<141?1:0), y, MT[1]); }
    Line(72,129,69,137,MT[1]); Line(112,129,115,137,MT[1]);
  }

  static void Mine() {
    int cx = 157, cy = 103;
    // ore seam crossing the wall
    for (int k = 0; k < 190; k++) {
      double t = k/190.0; int x = 160 + (int)(34*t), y = 146 - (int)(72*t) + (int)((VN(k/13.0,0.5,171)-0.5)*14);
      int r = 3 + (int)(3*VN(k/9.0,3.5,172));
      for (int j = -r; j <= r; j++) { int h = Hash(x,y+j,173)%23; P(x,y+j, j == -r ? St(5) : j == r ? St(2) : h == 0 ? GD[3] : h < 3 ? GD[2] : h == 3 ? C("8a5038") : h < 8 ? St(2) : C("1c1a17")); }
    }
    // large gear of the winch
    for (int y = cy-27; y <= cy+27; y++) for (int x = cx-27; x <= cx+27; x++) {
      double px = x+0.5-cx, py = y+0.5-cy, d = Math.Sqrt(px*px+py*py), ang = Math.Atan2(py,px);
      double s = (ang+Math.PI)/(Math.PI/7); double f = s-Math.Floor(s);
      double R = f < 0.55 ? 25 : 20.5;
      if (d > R) continue;
      bool up = px+py < 0;
      bool hole = d > 7 && d < 15.5 && Math.Abs(Math.Sin(ang*2)) > 0.38;
      if (hole) { if (d > 14 && !up) P(x,y,MT[3]); else Shade(x,y,1,1,0.6); continue; }
      int c = MT[2];
      if (d > R-1.4) c = up ? MT[4] : MT[0];
      else if (d > 16 && d < 17.3) c = up ? MT[1] : MT[3];
      else if (Hash(x,y,174)%7 == 0) c = C("4a3020");
      else if (Hash(x,y,175)%13 == 0) c = MT[3];
      P(x,y,c);
    }
    for (int k = 0; k < 6; k++) Bolt((int)(cx+Math.Cos(k*Math.PI/3+0.5)*18.5)-1, (int)(cy+Math.Sin(k*Math.PI/3+0.5)*18.5)-1);
    Disc(cx,cy,5.5,MT[0]); Disc(cx-0.4,cy-0.4,4.5,GD[1]); Disc(cx-1,cy-1,2.5,GD[2]); P(cx-2,cy-2,GD[3]);
    // rope and bucket
    for (int y = cy; y < 131; y++) P(cx+16, y, y%2==0 ? PP[0] : WD[4]);
    Obj(cx+10, 131, new string[]{"..mmmmmmm..",".M.......m.","MMMMMMMMMMm","wWWwWWwWWwv",".WwvWwvWwv.",".mmmmmmmmm.","..wwvwwvv..","..vvvvvvv.."}, Pal());
    // mine cart with ore on the header
    Obj(143, 135, new string[]{"....Y..t.......","..tsTYTsst.y...",".sssTsYssTsss..","MMMMMMMMMMMMMMm","mwwwwnwwwwnwwwm",".mwwwnwwwwnwwm.",".mmmmnmmmmnmmm.","..nnnnnnnnnnn..","..kMMk...kMMk..","..MmmM...MmmM..","...kk.....kk..."}, Pal());
    Box(130,146,56,1,MT[4]); for (int x = 132; x < 186; x += 7) Box(x,146,2,1,WD[1]);
  }

  static void Lookout() {
    // pinned map
    int x0 = 197, y0 = 88, w = 50, h = 34;
    Shade(x0+2,y0+3,w,h,0.6);
    for (int y = y0; y < y0+h; y++) for (int x = x0; x < x0+w; x++) {
      int e = Math.Min(Math.Min(x-x0, x0+w-1-x), Math.Min(y-y0, y0+h-1-y));
      if (e == 0 && Hash(x/2,y/2,191)%4 == 0) continue;
      double n = VN(x/9.0, y/8.0, 192) + 0.4*VN(x/4.0,y/4.0,193);
      int c = n > 0.82 ? C("8c7a55") : n > 0.62 ? C("9d8a62") : C("96845f");
      if (n > 0.8 && n < 0.86) c = C("5f553d");
      if (e <= 1) c = C("776749");
      if (Math.Abs(y - (y0+22 + Math.Sin(x/5.0)*4)) < 0.8) c = BL[3];
      P(x,y,c);
    }
    for (int k = 0; k < 9; k++) if (k%3 != 2) Line(x0+6+k*3.6, y0+27-k*2.3 + (k%2)*2, x0+8+k*3.6, y0+26-k*2.3 + (k%2)*2, RD[3]);
    Line(236,92,240,96,RD[4]); Line(240,92,236,96,RD[4]);
    Box(204,96,3,3,WD[3]); P(205,95,WD[3]); Box(214,108,3,2,GN[0]); Box(222,99,2,2,St(5)); Box(228,113,4,2,St(5));
    foreach (int[] p in new int[][]{ new int[]{x0+1,y0+1}, new int[]{x0+w-3,y0+1}, new int[]{x0+1,y0+h-3} }) { Box(p[0],p[1],2,2,MT[4]); P(p[0]+1,p[1]+1,MT[1]); }
    // shelf with the spyglass
    Shelf(197,137,52);
    Obj(200,126,new string[]{"............yY..","........mMMyYYYy","....yYMMMMMMmYYy",".yYYyYYmmmmm.yy.","yYYmyymm........","yy.mm..W........",".....W.wW.......","....W..w.W......","...W...w..W.....","..W....w...W....",".W.....v....v..."}, Pal());
    Obj(220,131,Scroll,Pal()); Obj(222,128,Scroll,Pal()); Obj(234,131,JarB,Pal()); Obj(241,131,Jar,Pal());
    // compass rose carved above
    for (int k = 0; k < 8; k++) { double a = k*Math.PI/4; double L = k%2 == 0 ? 8 : 4.5; Line(222, 79, 222+Math.Cos(a)*L, 79+Math.Sin(a)*L, St(k >= 4 ? 9 : 7)); }
    Box(221,78,3,3,GD[1]); P(221,78,GD[2]);
  }

  static void Mural() {
    int cx = 262, cy = 107;
    for (int y = cy-25; y <= cy+27; y++) for (int x = cx-17; x <= cx+10; x++) {
      double px = x+0.5-cx, py = y+0.5-cy;
      double e = Math.Sqrt(px*px/260 + py*py/620) + (VN(x/5.0,y/5.0,201)-0.5)*0.7;
      if (e > 1) continue;
      int c = py < -6 ? C("46332f") : py < 6 ? C("58402f") : C("40412f");
      double halo = Math.Sqrt((px+4)*(px+4)+(py+10)*(py+10));
      if (halo < 7 && halo > 5) c = C("8a6a35");
      if (halo < 4) c = C("8f7b58");
      if (py > -6 && py < 14 && Math.Abs(px+4) < 3 + (py+6)*0.28) c = (px+4) < 0 ? C("5d2a27") : C("4c2224");
      if (py > -3 && py < 9 && Math.Abs(px+4) < 1) c = C("8a6a35");
      if (Math.Abs(px-4) < 0.8 && py > -16 && py < 12) c = C("7b6d4e");
      if (Math.Sqrt((px-4)*(px-4)+(py+17)*(py+17)) < 2.6) c = C("6b4a86");
      if (py > 14) c = Hash(x/3,y/2,202)%3 == 0 ? C("4d4230") : C("3b3a2a");
      if (VN(x/3.5,y/4.0,203) > 0.72) c = St(5);
      else if (Hash(x,y,204)%9 == 0) c = Darken(c,0.8);
      if (e > 0.88) c = St(px+py < 0 ? 7 : 2);
      P(x,y,c);
    }
  }

  static void Scriptorium() {
    int x0 = 273, x1 = 313, y0 = 90;
    Shade(x0+2,y0+3,x1-x0+2,56,0.62);
    Box(x0,y0,x1-x0,57,WD[1]);
    for (int x = x0; x < x1; x += 6) Box(x,y0,1,57,WD[0]);
    Books(x0+3, x1-3, 108, 211); Books(x0+3, x1-3, 126, 212); Books(x0+3, x1-16, 144, 213);
    Obj(x1-15,141,Scroll,Pal()); Obj(x1-12,138,Scroll,Pal());
    foreach (int y in new int[]{108,126,144}) { Box(x0,y,x1-x0,1,WD[6]); Box(x0,y+1,x1-x0,1,WD[4]); Box(x0,y+2,x1-x0,1,WD[1]); Shade(x0+3,y+3,x1-x0-6,2,0.6); }
    Timber(x0-2,y0-2,4,59,215,true); Timber(x1-2,y0-2,4,59,216,true); Timber(x0-4,y0-5,x1-x0+8,4,217,false);
    Obj(277,y0-11,Skull,Pal()); Obj(298,y0-11,JarR,Pal()); Obj(305,y0-11,Flask,Pal());
    // quill rack and pinned page beside the case
    Bev(316,112,11,14,PP[1],PP[2],PP[0]); for (int k = 0; k < 4; k++) Box(318,115+k*3,6+(k%2),1,PP[0]); P(321,112,RD[4]);
  }

  static void Forge() {
    int cx = 355;
    // coal and ore in the wall above
    for (int k = 0; k < 90; k++) {
      int x = 326 + k*56/90, y = 74 + (int)(12*VN(k/17.0,0.5,221)) + k/9; int r = 1 + (int)(4*VN(k/8.0,2.5,222));
      for (int j = -r; j <= r; j++) P(x,y+j, j == -r ? St(5) : Hash(x/2,(y+j)/2,223)%13 == 0 ? GD[2] : Hash(x,y+j,224)%19 == 0 ? MT[3] : C("1c1a17"));
    }
    // chimney and hood
    for (int y = 60; y < 147; y++) {
      int hw = y < 112 ? 9 : y < 132 ? 9 + (int)((y-112)*0.8) : 25;
      if (y >= 141) hw = 27;
      for (int q = -hw; q < hw; q++) {
        int x = cx+q;
        int row = y/5, bx = q + 100 + (row%2)*4; int t = 2 + (Hash(bx/8,row,225)%3 == 0 ? 1 : 0);
        if (y%5 == 4 || bx%8 == 7) t = 1; else if (y%5 == 0) t += 1;
        int c = BR[t];
        if (q < -hw+2) c = BR[4]; if (q >= hw-3) c = BR[1];
        if (y >= 141) c = y == 141 ? MT[4] : y == 146 ? MT[0] : MT[2];
        P(x,y,c);
      }
      if (y > 90) Shade(cx+hw,y,3,1,0.66);
    }
    for (int x = cx-24; x < cx+27; x += 8) Bolt(x,143);
    Box(cx-11,108,22,3,MT[2]); Box(cx-11,108,22,1,MT[4]); Box(cx-11,76,22,3,MT[2]); Box(cx-11,76,22,1,MT[4]);
    Box(cx-20,147,40,1,C("7a4020")); Box(cx-14,148,28,1,C("5a3020"));
    // furnace mouth emblem, dull ember glow
    Disc(cx,128,7,MT[1]); Disc(cx,128,5.5,C("3a1a12")); Box(cx-3,129,6,3,C("7a3018")); Box(cx-2,130,3,2,C("a85a22")); for (int q = -4; q <= 4; q+=3) Box(cx+q,123,1,11,MT[3]);
    Chain(325,80,128); Obj(321,128,Tongs,Pal());
    Obj(374,118,Hammer,Pal()); P(377,116,MT[5]); P(377,117,MT[3]);
  }

  static void Duct() {
    // air duct from the chimney to the wing's doorway
    int y0 = 82;
    for (int x = 364; x < 456; x++) for (int j = 0; j < 8; j++) {
      int t = j == 0 ? 4 : j == 1 ? 3 : j < 6 ? 2 : j == 6 ? 1 : 0;
      int c = MT[t]; if (j > 1 && j < 6 && Hash(x,j,231)%9 == 0) c = C("4a3020");
      if ((x-364)%19 == 0) c = MT[j < 2 ? 5 : 3]; if ((x-364)%19 == 1) c = MT[0];
      P(x,y0+j,c);
    }
    Shade(365,90,91,3,0.68);
    foreach (int x in new int[]{371,441}) { Chain(x,64,y0); }
    // louvred outlet
    Bev(434,90,14,9,MT[2],MT[4],MT[0]); for (int k = 0; k < 3; k++) { Box(436,92+k*2,10,1,MT[0]); }
    // pipe from the outlet down to the header
    for (int y = 99; y < 147; y++) { P(445,y,MT[4]); P(446,y,MT[3]); P(447,y,MT[2]); P(448,y,MT[0]); if (y%24 == 2) { Box(444,y,6,3,MT[3]); Box(444,y,6,1,MT[5]); } }
    Disc(446.5,122,4.5,RD[1]); Disc(446.5,122,3.5,RD[3]); Disc(446.5,122,2,MT[1]); P(446,121,MT[4]);
  }

  static void Alchemy() {
    int cx = 420, cy = 114;
    for (int y = cy-25; y <= cy+25; y++) for (int x = cx-25; x <= cx+25; x++) {
      double px = x+0.5-cx, py = y+0.5-cy, d = Math.Sqrt(px*px+py*py), ang = Math.Atan2(py,px);
      bool up = py < -Math.Abs(px)*0.35;
      if (d > 23) { if (Math.Sqrt((px-2)*(px-2)+(py-3)*(py-3)) <= 23) Shade(x,y,1,1,0.68); continue; }
      if (d > 21.5) { P(x,y,St(up ? 10 : 2)); continue; }
      if (d > 16.5) { double s = (ang+Math.PI)/(Math.PI/6); double f = s-Math.Floor(s); int tone = 7 + Hash((int)s,0,241)%2; if (f < 0.09) tone = 3; P(x,y,St(tone)); continue; }
      if (d > 15) { P(x,y,St(up ? 2 : 9)); continue; }
      // night sky lit violet
      double n = d/15 + (VN(x/4.0,y/4.0,242)-0.5)*0.35;
      int c = n < 0.35 ? MG[3] : n < 0.62 ? MG[2] : n < 0.9 ? MG[1] : MG[0];
      if (Hash(x,y,243)%29 == 0) c = MG[4];
      // tracery: eight-pointed star of lead
      double a8 = Math.Abs(((ang/(Math.PI/4))%1+1.5)%1 - 0.5);
      double edge = 6 + 9*Math.Max(0, 1 - a8*2.6);
      if (Math.Abs(d-edge) < 0.8 || Math.Abs(d-4.5) < 0.6) c = MT[0];
      if (d < 3) c = d < 1.6 ? C("ffffff") : MG[4];
      P(x,y,c);
    }
    // violet light on the surrounding stones
    for (int y = cy-32; y <= cy+32; y++) for (int x = cx-32; x <= cx+32; x++) {
      if (!In(x,y) || bg[y*W+x] == 0 || y >= 147) continue;
      double d = Math.Sqrt((x-cx)*(x-cx)+(y-cy)*(y-cy)); if (d <= 23 || d > 31) continue;
      if (d > 27 && (x+y)%2 == 0) continue;
      int c = bg[y*W+x]; int r = (c>>16)&255, g = (c>>8)&255, b = c&255;
      bg[y*W+x] = unchecked((int)0xFF000000) | (Math.Min(255,r+9)<<16) | (g<<8) | Math.Min(255,b+22);
    }
    // herbs drying on a cord
    for (int x = 392; x < 449; x++) P(x, 70 + 18 + (int)(Math.Sin((x-392)/57.0*Math.PI)*4) + 6, PP[0]);
    int[] hx = {394,400,441,446};
    for (int k = 0; k < 4; k++) { int y = 95 + (k == 1 || k == 2 ? 2 : 0); var r = new Random(250+k); for (int j = 0; j < 14; j++) { int w = j < 3 ? 0 : 1 + j/5; for (int i = -w; i <= w; i++) if (j < 3 || r.Next(3) != 0) P(hx[k]+i, y+j, j < 3 ? PP[0] : k == 2 ? (j > 10 ? RD[3] : MS[2+r.Next(2)]) : MS[2+r.Next(3)]); } }
    // bench shelf with glassware and a tube from it up to the window frame
    Shelf(392,140,51);
    Obj(396,134,Flask,Pal()); Obj(404,134,Jar,Pal()); Obj(428,134,JarR,Pal()); Obj(436,134,JarB,Pal());
    Line(398,133,398,127,C("7a808b")); Line(398,127,405,125,C("7a808b")); Line(405,125,405,133,C("5f7f70"));
    for (int k = 0; k < 3; k++) { int x = 411 + k*4; Box(x,132,3,1,C("8fa6a0")); Box(x-1,133,1,5,C("5f7f70")); Box(x+3,133,1,5,C("5f7f70")); if (k < 2) Box(x+3,138,2,1,C("5f7f70")); Box(x,135,3,3,GN[2]); P(x,135,GN[3]); }
    Line(422,132,426,130,C("7a808b")); Line(426,130,429,134,C("7a808b")); Box(410,139,14,1,MT[3]);
  }

  static void Tools() {
    Timber(116,118,18,3,251,false);
    Obj(122,121,Saw,Pal()); 
    Obj(64,126,Pick,Pal()); Box(68,124,3,2,MT[4]);
  }

  static void Crate(int x, int y, int w, int h) {
    Shade(x+2,y+2,w,h,0.66);
    Bev(x,y,w,h,WD[2],WD[4],WD[0]);
    Box(x+2,y+2,w-4,h-4,WD[1]);
    for (int k = 0; k < w-4; k++) { int yy = y+2 + k*(h-5)/Math.Max(1,w-5); P(x+2+k,yy,WD[3]); P(x+2+k,yy+1,WD[0]); }
    P(x+1,y+1,MT[3]); P(x+w-2,y+1,MT[2]);
  }

  static void Clutter() {
    // low, dim things in the gaps between plots
    Crate(116,201,15,15); Crate(119,190,11,11);
    Crate(249,203,14,13);
    Obj(315,206,Sack,Pal()); Crate(382,200,14,16);
    Obj(184,206,Sack,Pal());
    Shade(112,186,24,30,0.85); Shade(245,200,22,16,0.85); Shade(310,202,20,14,0.8); Shade(379,197,20,19,0.85); Shade(180,203,20,13,0.8);
    // mouse hole
    for (int y = 207; y < 216; y++) for (int x = 134; x < 147; x++) { double px = x+0.5-140, py = y+0.5-213; if (py > 0 ? Math.Abs(px) < 5 : px*px+py*py < 25) P(x,y,C("14100f")); else if (py > 0 ? Math.Abs(px) < 6.5 : px*px+py*py < 42) P(x,y,St(py < 0 ? 7 : 5)); }
  }

  static void CorridorBg() {
    for (int y = 156; y < 232; y++) for (int x = 456; x < W; x++) if (bg[y*W+x] != 0) bg[y*W+x] = CorBg(x,y);
    // door frame where the corridor leaves the room
    Timber(451,156,5,60,452,true); Bolt(452,178); Bolt(452,208);
  }
  // back wall of the corridor, a pure function of (J,y) so both pictures agree at the seam
  static int CorBg(int J, int y) {
    int u,v,w,h,id; big.At(J,y,out u,out v,out w,out h,out id);
    int tone = 4 + (id%5 == 0 ? 1 : 0); if (id%7 == 2) tone = 3;
    if (v == h-1 || u == w-1) tone = 2; else if (v == 0 && Hash(J/4,y,105)%5 != 0) tone += 1; else if (Hash(J,y,106)%11 == 0) tone -= 1;
    int c = St(tone);
    int[] posts = { 467, 499, 551 };
    foreach (int p in posts) {
      int q = J - p;
      if (q >= -2 && q <= 2) c = WD[q == -2 ? 5 : q == 2 ? 1 : (VN(J*1.9, y/9.0, 261) > 0.6 ? 2 : 3)];
      else if (q == 3 || q == 4) c = Darken(c, 0.7);
      int aq = Math.Abs(q);
      if (aq > 2 && aq < 10 && y - 180 >= 9-aq && y - 180 < 12-aq) c = WD[y-180 == 9-aq ? 4 : 2];
    }
    if (y >= 176 && y < 180) c = WD[y == 176 ? 5 : y == 179 ? 1 : (VN(J/9.0, y*1.9, 262) > 0.6 ? 2 : 3)];
    else if (y >= 180 && y < 183) c = Darken(c, 0.62);
    else if (y >= 183 && y < 187) c = Darken(c, 0.8);
    if (y >= 177 && y < 179) foreach (int p in posts) if (J == p || J == p+1) c = MT[y == 177 && J == p ? 4 : 2];
    if (y >= 208) c = Darken(c, y >= 213 ? 0.8 : 0.9);
    return c;
  }

  static void Finish() {
    var r = new Random(271);
    int[][] spots = { new int[]{66,212,8}, new int[]{198,196,4}, new int[]{340,66,8}, new int[]{64,84,8}, new int[]{443,140,8}, new int[]{252,70,7}, new int[]{122,82,6} };
    foreach (var s in spots) for (int k = 0; k < s[2]*6; k++) {
      int x = s[0] + (int)((r.NextDouble()+r.NextDouble()-1)*s[2]), y = s[1] + (int)((r.NextDouble()+r.NextDouble()-1)*4);
      P(x,y,MS[r.Next(3)]); if (r.Next(10) == 0) for (int d = 1; d < 3 + r.Next(6); d++) P(x,y+d,MS[d < 3 ? 1 : 0]);
    }
    for (int y = 1; y < 216; y++) for (int x = 1; x < 456; x++) {
      if (!air[y*W+x]) continue;
      int k = 1; while (k <= 9 && air[(y-k)*W+x]) k++;
      if (k <= 3) Shade(x,y,1,1,0.55); else if (k <= 6) Shade(x,y,1,1,0.72); else if (k <= 9) Shade(x,y,1,1,0.87);
    }
    // roots like cables, hanging from the broken roof
    int[][] roots = { new int[]{70,26}, new int[]{74,14}, new int[]{139,12}, new int[]{177,9}, new int[]{204,30}, new int[]{208,17}, new int[]{243,21}, new int[]{279,26}, new int[]{283,12}, new int[]{340,17}, new int[]{399,13}, new int[]{443,30}, new int[]{438,16} };
    foreach (var t in roots) { int x = t[0], y = Ceil(x); for (int k = 0; k < t[1]; k++) { P(x,y+k,WD[k < t[1]/2 ? 3 : 5]); if (k < t[1]/3) P(x+1,y+k,WD[2]); if (r.Next(3)==0) x += r.Next(2)*2-1; if (r.Next(4)==0) P(x+(r.Next(2)*2-1), y+k, MS[2+r.Next(2)]); } }
    for (int i = 0; i < W*H; i++) if (bg[i] != 0) { int c = bg[i]; int lum = (((c>>16)&255)*30 + ((c>>8)&255)*59 + (c&255)*11)/100; if (lum < 25) bg[i] = lum < 19 ? C("1c1a17") : c; }
  }

  static void BackWall() {
    WallStones();
    BgBricks(160,76,30,11,281); BgBricks(330,118,16,22,282); BgBricks(96,70,22,9,283); BgBricks(445,130,12,18,284);
    PortalRunes(); Mine(); Lookout(); Mural(); Scriptorium(); Duct(); Forge(); Alchemy(); Tools();
    Calm(); Frame(); Clutter();
    CorridorBg();
    Finish();
  }

  // ---------------- io ----------------
  static void Save(int[] px, int w, int h, string path) {
    var b = new Bitmap(w,h,PixelFormat.Format32bppArgb);
    var d = b.LockBits(new Rectangle(0,0,w,h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    Marshal.Copy(px,0,d.Scan0,w*h); b.UnlockBits(d); b.Save(path, ImageFormat.Png); b.Dispose();
  }
  static int[] Load(string path, out int w, out int h) {
    using (var b = new Bitmap(path)) {
      w = b.Width; h = b.Height; var px = new int[w*h];
      var d = b.LockBits(new Rectangle(0,0,w,h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      Marshal.Copy(d.Scan0,px,0,w*h); b.UnlockBits(d); return px;
    }
  }
  static int[] L(string p) { int w,h; return Load(p, out w, out h); }

  // ---------------- doorway in the base picture ----------------
  static void Base(string arch, string dir) {
    var m = L(arch+"/base.png"); var v = L(arch+"/base_visual.png"); var g = L(arch+"/base_bg.png");
    var om = (int[])m.Clone();
    for (int y = 0; y < H; y++) for (int x = 0; x <= 75; x++) {
      int i = y*W+x, J = x+512;
      if (CorAir(J,y)) {
        bool was = om[i] == AIR;
        m[i] = AIR; v[i] = 0;
        if (x < 54) g[i] = CorBg(J,y); else if (!was || g[i] == 0) g[i] = x < 58 ? St(x == 54 ? 8 : x == 57 ? 3 : 6) : CorBg(J,y);
        continue;
      }
      if (om[i] == AIR) continue;
      bool sol = om[i] != 0, fresh = false;
      if (x < 22 && (y < Top(J) || y > Bot(J)) && Trim(J,y)) { m[i] = 0; v[i] = 0; g[i] = 0; continue; }
      if (Band(J,y)) { if (!sol) fresh = true; sol = true; }
      if (!sol) continue;
      double dc = CorDist(J,y);
      bool lin = dc <= 11 || (y >= 216 && y <= 229);
      // columns at the seam are redrawn so both pictures use one texture
      bool seam = x < 8 + 16*VN(y/7.0, 2.5, 304) && y >= Top(J)-3 && y <= Bot(J)+3;
      if (lin) { m[i] = LINE; v[i] = (y >= 216 && y <= 229) ? FloorColour(J,y) : St(LiningTone(J,y)); }
      else if (fresh || seam) { m[i] = ROCK; v[i] = St(RockTone(J,y,(float)dc)); }
      else continue;
      // back wall behind the thin edge of the shell
      g[i] = dc <= 4.5 ? CorBg(J, Math.Max(176, Math.Min(215,y))) : (x < 40 ? 0 : g[i]);
    }
    var keepV = vis; var keepS = solid; vis = v; var s = new bool[W*H]; for (int i = 0; i < W*H; i++) s[i] = m[i] != 0 && m[i] != AIR; solid = s;
    for (int y = 140; y < 176; y++) for (int x = 0; x <= 62; x++) { int c = ArchPixel(x+512,y); if (c != 0 && s[y*W+x]) { v[y*W+x] = c; m[y*W+x] = LINE; } }
    Moss(new int[][]{ new int[]{30,216,14}, new int[]{57,216,10}, new int[]{34,150,8} }, 290);
    vis = keepV; solid = keepS;
    Save(m,W,H,dir+"/base.png"); Save(v,W,H,dir+"/base_visual.png"); Save(g,W,H,dir+"/base_bg.png");
  }

  public static void Run(string dir, string arch) {
    Shape();
    for (int i = 0; i < W*H; i++) mat[i] = air[i] ? AIR : !solid[i] ? 0 : accent[i] ? ACC : lining[i] ? LINE : ROCK;
    FrontStones();
    Floor();
    Bricks(50,128,11,20,321); Bricks(214,48,24,11,322); Bricks(338,50,18,9,323); Bricks(468,110,13,17,324); Bricks(262,240,22,9,325); Bricks(108,48,15,8,326);
    Seam(320,46,404,40,6,331,true); Seam(326,240,398,250,7,335,true); Seam(128,244,200,236,6,339,true);
    var rough = new bool[W*H]; for (int i = 0; i < W*H; i++) rough[i] = solid[i] && !lining[i] && dist[i] < 34;
    Cracks(vis, rough, 46, 212, 12, 20, 494, 262, St(2), St(8));
    Cracks(vis, lining, 36, 211, 40, 44, 494, 232, St(3), St(10));
    Stubs();
    for (int y = 140; y < 176; y++) for (int x = 448; x < W; x++) { int c = ArchPixel(x,y); if (c != 0 && IsSolid(x,y)) { vis[y*W+x] = c; mat[y*W+x] = LINE; } }
    Moss(new int[][]{ new int[]{60,216,18}, new int[]{198,216,7}, new int[]{386,216,8}, new int[]{449,216,12}, new int[]{56,104,10}, new int[]{150,232,24}, new int[]{300,229,20}, new int[]{448,100,9}, new int[]{232,62,9} }, 88);
    Accents();
    BackWall();
    Save(mat,W,H,dir+"/wing.png"); Save(vis,W,H,dir+"/wing_visual.png"); Save(bg,W,H,dir+"/wing_bg.png");
    Base(arch, dir);
  }

  static void Blit(int[] dst, int dw, int dh, string png, int left, int top, int fx, int fy, int fw, int fh) {
    int w,h; var s = Load(png, out w, out h); if (fw == 0) { fw = w; fh = h; }
    for (int y = 0; y < fh; y++) for (int x = 0; x < fw; x++) { int c = s[(fy+y)*w+fx+x]; int X = left+x, Y = top+y; if ((c>>24&255) == 255 && X>=0 && Y>=0 && X<dw && Y<dh) dst[Y*dw+X] = c; }
  }

  public static void Comp(string dir, string decor) {
    var comp = new int[1024*H];
    foreach (int side in new int[]{0,1}) {
      string n = side == 0 ? "wing" : "base";
      var m = L(dir+"/"+n+".png"); var v = L(dir+"/"+n+"_visual.png"); var g = L(dir+"/"+n+"_bg.png");
      for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { int i = y*W+x; comp[y*1024+x+side*512] = v[i] != 0 ? v[i] : (g[i] != 0 && m[i] == AIR) ? g[i] : C("12100e"); }
    }
    Save(comp,1024,H,dir+"/comp_clean.png");
    int[] lx = {124,190,256,322,388}; int[] fdy = {58,55,60,56,59};
    for (int k = 0; k < 5; k++) { int top = Ceil(lx[k]) - 2; Blit(comp,1024,H,decor+"/base_lantern_"+(k+1)+".png", lx[k]-5, top,0,0,0,0); Blit(comp,1024,H,decor+"/base_lantern_flame.png", lx[k]-3, top+fdy[k],0,(k%3)*8,7,8); }
    Blit(comp,1024,H,dir+"/hide_lamp.png",476,176,0,0,0,0); Blit(comp,1024,H,decor+"/base_lantern_flame.png",477,181,0,0,7,8);
    Blit(comp,1024,H,dir+"/hide_mouse.png",134,206,32,0,16,10);
    Save(comp,1024,H,dir+"/comp.png");
    // machine and player silhouettes, to judge readability only
    foreach (int cx in Plots) for (int y = 154; y < 216; y++) for (int x = cx-29; x < cx+29; x++) {
      bool edge = y == 154 || x == cx-29 || x == cx+28;
      bool body = y > 172 && Math.Abs(x-cx) < 22;
      if (body) comp[y*1024+x] = C(y == 173 ? "cbb98d" : (y > 205 ? "6e4629" : "8a6a48")); else if (edge && (x+y)%3 == 0) comp[y*1024+x] = C("cbb98d");
    }
    for (int y = 196; y < 216; y++) for (int x = 506; x < 518; x++) comp[y*1024+x] = C("8fe0a0");
    Save(comp,1024,H,dir+"/comp_mock.png");
  }
}
'@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing
$dir = $PSScriptRoot -replace '\\','/'
$sp = ($dir -replace '/stage2/A1$','')

# ---- small sprites of the wing
function New-Art($path, $frames, $pal) {
  $h = $frames[0].Count; $w = $frames[0][0].Length
  $b = [Drawing.Bitmap]::new($w * $frames.Count, $h)
  for ($f = 0; $f -lt $frames.Count; $f++) { for ($y = 0; $y -lt $h; $y++) { for ($x = 0; $x -lt $w; $x++) {
    $k = [string]$frames[$f][$y][$x]
    if ($k -cne '.') { $b.SetPixel($f * $w + $x, $y, [Drawing.ColorTranslator]::FromHtml('#' + $pal[[int][char]$k])) } } } }
  $b.Save($path); $b.Dispose()
}
$lp = @{}; foreach ($kv in @(@('k','14100f'),@('n','2b2d33'),@('m','4a4e57'),@('M','7a808b'),@('A','aeb5bd'),@('a','7a4d16'),@('y','b57a22'),@('w','4a2f1e'))) { $lp[[int][char]$kv[0]] = $kv[1] }
New-Art "$dir/hide_lamp.png" (,@('...kMk...','....m....','....M....','..kMAMk..','.kMmmmnk.','.MaaaaaM.','.maaaaam.','.maaaaan.','.maaaaan.','.maaaaan.','.maaaaan.','.maaaaan.','.kMmmmnk.','...knk...')) $lp
$mp = @{}; foreach ($kv in @(@('g','6d6048'),@('G','96845f'),@('k','14100f'),@('p','a8433a'),@('P','cbb98d'),@('w','e8dcb4'),@('d','524936'))) { $mp[[int][char]$kv[0]] = $kv[1] }
$e = '................'
$f1 = @($e,$e,$e,$e,$e,'.....w..........','................','................',$e,$e)
$f2 = @($e,$e,$e,$e,'......gg........','.....gGGg.......','....PGwkGg......','...pGGGGGg......','.....PPgg.......',$e)
$f3 = @($e,$e,$e,'.......gg.......','......gPpg......','....gGGgg.......','...GwkGGGg......','.pPGGGGGGg......','..w.PGGggg......','....P..P........')
$f4 = @($e,$e,$e,'.......gg.......','......gPpg......','....gGGgg.......','...GwkGGGg......','..PGGGGGGg......','.p.wPGGggg......','....P..P........')
New-Art "$dir/hide_mouse.png" @($f1,$f2,$f3,$f4) $mp

[Wing]::Run($dir, "$sp/stage/arch")
[Wing]::Comp($dir, "$sp/stage/decor")
