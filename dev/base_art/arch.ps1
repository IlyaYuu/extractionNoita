# Draws the base room: base.png (materials), base_visual.png (front colours), base_bg.png (back wall).
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$src = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class Arch {
  const int W = 512, H = 282;
  static bool[] air = new bool[W*H], solid = new bool[W*H], lining = new bool[W*H], accent = new bool[W*H];
  static float[] dist = new float[W*H];
  static int[] vis = new int[W*H], bg = new int[W*H];
  static Random R = new Random(7411);

  static int C(string h) { return unchecked((int)0xFF000000) | Convert.ToInt32(h, 16); }
  // stone ramp, dark to light (greenish brown)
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

  // ---------------- shape ----------------
  static double[][] Bays = { new double[]{54,192,64.5}, new double[]{192,326,63.5}, new double[]{326,458,64.5} };
  static double VaultY(double x) {
    foreach (var b in Bays) if (x >= b[0] && x < b[1]) {
      double a = b[0] + (b[0] > 60 ? 5 : 0), e = b[1] - (b[1] < 450 ? 5 : 0);
      double t = (x - (a+e)/2) / ((e-a)/2); t = Math.Min(1, Math.Abs(t));
      return 96 - (96 - b[2]) * Math.Pow(1 - Math.Pow(t, 2.2), 1/2.2);
    }
    return 96;
  }
  static bool AirShape(int x, int y) {
    if (x < 54 || x > 457 || y > 215) return false;
    if (y < (int)Math.Round(VaultY(x + 0.5))) return false;
    // ribs hanging between the bays, stepped
    foreach (int rx in new int[]{192,326}) {
      int d = x < rx ? rx - 1 - x : x - rx;
      if ((y < 93 && d < 10) || (y < 96 && d < 8) || (y < 99 && d < 5) || (y < 100 && d < 2)) return false;
    }
    int w = Math.Min(x - 54, 457 - x);
    if ((y >= 96 && y < 99 && w < 5) || (y >= 99 && y < 102 && w < 3)) return false;       // corbels
    if ((y >= 208 && y < 212 && w < 2) || (y >= 212 && w < 5)) return false;               // wall plinth
    return true;
  }

  // jittered-grid cells used for the rough outer stones
  static int[] cell = new int[W*H];
  const int CW = 15, CH = 11;
  static int CellAt(int x, int y, out int sx, out int sy) {
    int gy = y / CH; int best = int.MaxValue, id = 0; sx = sy = 0;
    for (int j = gy-1; j <= gy+1; j++) {
      int off = (j & 1) * (CW/2); int gx = (x - off + CW*4) / CW - 4;
      for (int i = gx-1; i <= gx+1; i++) {
        int px = i*CW + off + 2 + Hash(i,j,11)%(CW-4), py = j*CH + 2 + Hash(i,j,12)%(CH-4);
        int dx = x-px, dy = y-py; int d = dx*dx*2/3 + dy*dy;
        if (d < best) { best = d; id = (j+10)*100 + (i+10); sx = px; sy = py; }
      }
    }
    // merge some neighbours so stone sizes vary
    int mj = id/100 - 10, mi = id%100 - 10;
    if ((mi & 1) != 0 && Hash(mi,mj,13)%5 < 2) id -= 1;
    else if ((mj & 1) != 0 && Hash(mi,mj,14)%7 == 0) id = (mj+9)*100 + (mi+10);
    return id;
  }

  static void Shape() {
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) air[y*W+x] = AirShape(x,y);
    var edge = new List<int[]>();
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++)
      if (air[y*W+x] && (!IsAir(x-1,y) || !IsAir(x+1,y) || !IsAir(x,y-1) || !IsAir(x,y+1))) edge.Add(new int[]{x,y});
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
        double T = 22 + 20*VN(sx/41.0, sy/41.0, 3) + 9*VN(sx/13.0, sy/13.0, 4);
        keep[id] = d <= T;
      }
      int i = y*W+x;
      if (air[i]) continue;
      solid[i] = dist[i] <= 22.5 + 2.5*VN(x/5.0, y/5.0, 5) || (keep[id] && dist[i] < 48);
      if (x < 4 || y < 4 || x >= W-4 || y >= H-4) solid[i] = false;
      lining[i] = solid[i] && (dist[i] <= 11 || (y >= 216 && y <= 228 && x >= 48 && x <= 463));
    }
    // glowing altar stone accents
    foreach (int rx in new int[]{192,326}) Acc(rx-2, 95, 4, 2);
    foreach (int kx in new int[]{123,259,390}) Acc(kx-2, (int)Math.Round(VaultY(kx))-6, 4, 2);
    foreach (int fx in new int[]{60,192,326,452}) Acc(fx-3, 218, 6, 2);
  }
  static void Acc(int x, int y, int w, int h) { for (int j=y;j<y+h;j++) for (int i=x;i<x+w;i++) if (IsSolid(i,j)) accent[j*W+i] = true; }

  // ---------------- front layer ----------------
  static void VP(int x, int y, int c) { if (IsSolid(x,y)) vis[y*W+x] = c; }

  // ashlar layout: rows of varied height, blocks of varied width
  class Ashlar {
    public int[] rowTop = new int[H+40], rowH = new int[H+40];
    public int[,] left = new int[H+40, W], wid = new int[H+40, W];
    public Ashlar(int seed, int hmin, int hmax, int wmin, int wmax, int[] force) {
      var r = new Random(seed); int y = 0;
      while (y < H+20) {
        int h = r.Next(hmin, hmax+1);
        if (force != null) foreach (int f in force) if (f > y && f < y+h+3) h = f - y;
        for (int j = y; j < y+h && j < H+40; j++) { rowTop[j] = y; rowH[j] = h; }
        int x = -r.Next(wmax);
        while (x < W) { int w = r.Next(wmin, wmax+1); for (int i = Math.Max(0,x); i < x+w && i < W; i++) { left[y,i] = x; wid[y,i] = w; } x += w; }
        y += h;
      }
    }
    public void At(int x, int y, out int u, out int v, out int w, out int h, out int id) {
      int t = rowTop[y]; h = rowH[y]; v = y - t; int l = left[t,x]; w = wid[t,x]; u = x - l; id = Hash(l, t, 91);
    }
  }

  static void FrontStones() {
    var fine = new Ashlar(31, 6, 9, 8, 21, new int[]{216, 229});
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
      int i = y*W+x; if (!solid[i]) continue;
      if (lining[i]) {
        int u,v,w,h,id; fine.At(x,y,out u,out v,out w,out h,out id);
        int tone = 7 + id%3 + (VN(x/19.0,y/13.0,21) > 0.62 ? -1 : 0);
        if (v == h-1 || u == w-1) tone = 3;
        else if (v == 0) tone += 2;
        else if (u == 0) tone += 1;
        else if (v == h-2 || u == w-2) tone -= 1;
        else if (Hash(x,y,5)%11 == 0) tone -= 1;
        else if (Hash(x,y,6)%23 == 0) tone += 1;
        // chipped corners
        if ((u < 2 && v < 2 && id%5 == 0) || (u > w-4 && v > h-4 && id%7 == 1)) tone = 4;
        vis[i] = St(tone);
      } else {
        int c = cell[i];
        bool seamB = !IsSolid(x,y+1) || cell[i+W] != c, seamR = !IsSolid(x+1,y) || cell[i+1] != c;
        bool seamT = !IsSolid(x,y-1) || cell[i-W] != c, seamL = !IsSolid(x-1,y) || cell[i-1] != c;
        float d = dist[i];
        int tone = d < 17 ? 6 : d < 25 ? 5 : d < 33 ? 4 : d < 40 ? 3 : 2;
        int hc = Hash(c,0,77)%7; tone += hc < 3 ? 1 : hc == 3 ? -1 : 0;
        if (VN(x/8.0,y/6.0,78) > 0.7) tone -= 1;
        if (seamB || seamR) tone -= 3;
        else if (seamT) tone += 2;
        else if (seamL) tone += 1;
        else if ((IsSolid(x,y+2) && cell[i+2*W] != c)) tone -= 1;
        else if (Hash(x,y,8)%9 == 0) tone -= 1;
        else if (Hash(x,y,9)%19 == 0) tone += 1;
        if (tone < 1) tone = 1;
        vis[i] = St(tone);
      }
    }
  }

  // voussoir ring and mouldings following the vault
  static void Voussoirs() {
    for (int b = 0; b < 3; b++) {
      double xa = Bays[b][0], xb = Bays[b][1];
      var pts = new List<double[]>(); double s = 0, px = xa, py = VaultY(xa+0.01);
      for (double x = xa+0.01; x < xb; x += 0.2) { double y = VaultY(x); s += Math.Sqrt((x-px)*(x-px)+(y-py)*(y-py)); px=x; py=y; pts.Add(new double[]{x,y,s}); }
      double total = s, mid = total/2, step = 10.4;
      for (int y = 40; y < 101; y++) for (int x = (int)xa; x < (int)xb; x++) {
        int i = y*W+x; if (!solid[i]) continue;
        double best = 1e9, bs = 0; bool above = false;
        foreach (var p in pts) { double dx = p[0]-(x+0.5), dy = p[1]-(y+0.5), d = dx*dx+dy*dy; if (d < best) { best = d; bs = p[2]; above = dy > 0; } }
        double r = Math.Sqrt(best); if (!above || r > 13.5) continue;
        double o = bs - mid + step*50 + step/2; int k = (int)Math.Floor(o/step); double f = o - k*step;
        bool key = Math.Abs(bs-mid) < step/2;
        int tone = 8 + Hash(k,b,41)%3;
        if (r <= 1.2) tone = 4;
        else if (r <= 2.4) tone = 11;
        else if (r <= 3.4) tone = 5;
        else if (r <= 10) {
          if (f < 1.05) tone = 3;
          else if (r > 9) tone += 2;
          else if (f < 2.1) tone += 1;
          else if (f > step-1) tone -= 2;
          else if (r <= 4.4) tone -= 2;
          else if (Hash(x,y,43)%10 == 0) tone -= 1;
          if (key && f >= 1.05) tone = Math.Min(12, tone+1);
        }
        else if (r <= 11) tone = 3;
        else if (r <= 12.4) tone = 10 - (Hash((int)(bs/17),b,44)%3 == 0 ? 2 : 0);
        else tone = 4;
        VP(x,y,St(tone));
      }
      // keystone plate
      int cx = b == 0 ? 123 : b == 1 ? 259 : 390, ty = (int)Math.Round(VaultY(cx));
      for (int j = -11; j <= -2; j++) { int hw = 6 - (j + 11)/4;
        for (int q = -hw; q < hw; q++) VP(cx+q, ty+j, St(j == -11 || q == -hw ? 12 : (q == hw-1 || j == -2) ? 4 : 9)); }
    }
  }

  static void Ribs() {
    foreach (int rx in new int[]{192,326}) {
      for (int y = 76; y < 101; y++) {
        int hw = y < 80 ? 11 : y < 82 ? 9 : y < 93 ? 8 : y < 96 ? 8 : y < 99 ? 5 : 2;
        if (y >= 90 && y < 93) hw = 10;
        for (int q = -hw; q < hw; q++) {
          int x = rx + q;
          int tone = 8;
          if (y == 76 || y == 90) tone = 12; else if (y == 79 || y == 89 || y == 92) tone = 4; else if (y == 80 || y == 93) tone = 11;
          else if (q == -hw) tone = 11; else if (q == hw-1) tone = 4; else if (Hash(x,y,47)%9 == 0) tone = 7;
          if (!IsSolid(x,y+1)) tone = 4;
          VP(x,y,St(tone));
        }
      }
      // carved lozenge
      for (int j = -4; j <= 4; j++) for (int q = -4; q < 4; q++) {
        int ax = q < 0 ? -q-1 : q; int m = ax + Math.Abs(j);
        if (m == 4) VP(rx+q, 85+j, St(j < 0 ? 4 : 11));
        if (m <= 1) VP(rx+q, 85+j, GD[j < 0 ? 3 : 1]);
      }
    }
    // corbels on the end walls
    foreach (int side in new int[]{0,1}) for (int k = 0; k < 14; k++) for (int y = 94; y < 102; y++) {
      int x = side == 0 ? 45 + k : 466 - k; if (!IsSolid(x,y)) continue;
      VP(x,y,St(y == 94 || y == 99 ? 12 : y == 98 ? 4 : !IsSolid(x,y+1) ? 4 : 9));
    }
  }

  static string[][] Runes = {
    new string[]{"#.#","###",".#.",".#.","#.#"}, new string[]{"###","#..","###","..#","###"}, new string[]{".#.","#.#","###","#.#","#.#"},
    new string[]{"#..","##.","#.#","##.","#.."}, new string[]{"###",".#.","###",".#.","#.."}, new string[]{"#.#","#.#",".#.","#.#","###"},
    new string[]{".#.","###","#.#",".#.",".#."}, new string[]{"##.","..#",".#.","#..",".##"} };

  static void Floor() {
    for (int x = 40; x < 472; x++) {
      if (!IsSolid(x,216)) continue;
      bool walk = x >= 59 && x <= 452;
      // paving: light lip, joints every so often
      for (int y = 216; y <= 229; y++) {
        int tone;
        if (y == 216) tone = walk ? 13 : 10;
        else if (y == 217) tone = 11 - (Hash(x/3,y,51)%4 == 0 ? 1 : 0);
        else if (y == 218) tone = 8 + (Hash(x,y,52)%7 == 0 ? -1 : 0);
        else if (y == 219) tone = 3;
        else if (y == 220) tone = 10;
        else if (y <= 226) tone = 5 + (Hash(x,y,53)%13 == 0 ? 1 : 0);
        else if (y == 227) tone = 10;
        else if (y == 228) tone = 7;
        else tone = 2;
        VP(x,y,St(tone));
      }
    }
    var r = new Random(52);
    for (int x = 62; x < 452; x += r.Next(17,31)) { VP(x,216,St(9)); VP(x,217,St(5)); VP(x,218,St(3)); VP(x+1,217,St(12)); VP(x+1,218,St(10)); }
    // rune frieze
    int n = 0;
    for (int x = 66; x < 446; x += 8) {
      bool boss = Math.Abs(x+1-192) < 10 || Math.Abs(x+1-326) < 10 || Math.Abs(x+1-123) < 6 || Math.Abs(x+1-259) < 6 || Math.Abs(x+1-390) < 6;
      if (boss) continue;
      if (Hash(x,7,63)%11 == 0) { for (int j = 219; j <= 227; j++) for (int q = 0; q < 6; q++) VP(x+q,j,St(j==219 ? 3 : j==227 ? 2 : 6 + Hash(x+q,j,64)%2 - (q==0||q==5?3:0))); n++; continue; }
      var g = Runes[Hash(n++,0,61)%Runes.Length];
      bool gold = Hash(x,1,62)%9 == 0;
      for (int j = 0; j < 5; j++) for (int i = 0; i < 3; i++) if (g[j][i] == '#') {
        VP(x+i, 221+j, gold ? GD[2] : St(10)); if (j == 4 || g[j+1][i] != '#') VP(x+i, 222+j, St(2));
      }
    }
    foreach (int cx in new int[]{123,192,259,326,390}) {
      for (int j = 220; j <= 227; j++) for (int q = -6; q < 6; q++) VP(cx+q,j,St(j==220||q==-6 ? 11 : j==227||q==5 ? 3 : 8));
      for (int j = -2; j <= 2; j++) for (int q = -3; q < 3; q++) { int ax = q < 0 ? -q-1 : q; if (ax+Math.Abs(j) <= 2) VP(cx+q, 223+j, ax+Math.Abs(j)==2 ? St(3) : St(j<0?12:9)); }
    }
  }

  static void Cracks(int[] img, bool[] mask, int count, int seed, int x0, int y0, int x1, int y1, int dark, int lite) {
    var r = new Random(seed); int made = 0, tries = 0;
    while (made < count && tries++ < 9000) {
      int x = r.Next(x0,x1), y = r.Next(y0,y1); if (mask != null && !mask[y*W+x]) continue;
      int len = r.Next(5,14), dx = r.Next(2)*2-1;
      for (int k = 0; k < len; k++) {
        if (!In(x,y+1) || (mask != null && !mask[y*W+x+W])) break;
        img[y*W+x] = dark; if (lite != 0 && k > 0 && k < len-2) img[y*W+x+W] = lite;
        int m = r.Next(5); if (m < 2) x += dx; else if (m < 4) y++; else { x += dx; y++; }
      }
      made++;
    }
  }

  static void Moss() {
    var r = new Random(88);
    int[][] spots = { new int[]{57,216,22}, new int[]{150,216,9}, new int[]{196,216,7}, new int[]{447,216,20}, new int[]{300,216,6},
      new int[]{52,104,12}, new int[]{459,150,16}, new int[]{50,170,14}, new int[]{183,100,12}, new int[]{333,100,9}, new int[]{101,229,26}, new int[]{352,229,30},
      new int[]{96,74,10}, new int[]{428,72,12}, new int[]{34,226,14}, new int[]{478,110,14}, new int[]{230,246,18}, new int[]{300,48,14} };
    foreach (var s in spots) for (int k = 0; k < s[2]*5; k++) {
      int x = s[0] + (int)((r.NextDouble()+r.NextDouble()-1)*s[2]), y = s[1] + (int)((r.NextDouble()+r.NextDouble()-1)*4);
      if (!IsSolid(x,y)) continue;
      int t = IsAir(x,y-1) ? 3 + (r.Next(4)==0 ? 1 : 0) : 1 + r.Next(3);
      vis[y*W+x] = MS[t];
      if (r.Next(9) == 0) for (int d = 1; d < 2 + r.Next(4); d++) VP(x, y+d, MS[d < 2 ? 2 : 1]);
    }
  }

  static void Accents() {
    for (int y = 1; y < H; y++) for (int x = 0; x < W; x++) if (accent[y*W+x]) {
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

  static void WallStones() {
    var big = new Ashlar(101, 10, 16, 13, 32, new int[]{199});
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
      int i = y*W+x; if (!(air[i] || (solid[i] && dist[i] <= 4.5))) continue;
      int u,v,w,h,id; big.At(x,y,out u,out v,out w,out h,out id);
      // wobbly joints so no ruled grid shows
      int jy = y + (VN(x/9.0, y/23.0, 103) > 0.55 ? 1 : 0); int u2,v2,w2,h2,id2; big.At(x,Math.Min(H-1,jy),out u2,out v2,out w2,out h2,out id2);
      u=u2; v=v2; w=w2; h=h2; id=id2;
      int tone = 4 + (id%5 == 0 ? 1 : 0);
      if (id%7 == 2) tone = 3;
      if (VN(x/27.0, y/21.0, 104) > 0.64) tone -= 1;
      if (v == h-1 || u == w-1) tone = 2;
      else if (v == 0 && Hash(x/4,y,105)%5 != 0) tone += 1;
      else if (Hash(x,y,106)%13 == 0) tone -= 1;
      else if (Hash(x,y,107)%29 == 0) tone += 1;
      if ((u < 2 && v < 2 && id%3 == 0) || (u >= w-3 && v >= h-3 && id%4 == 1)) tone = 2;
      bg[i] = St(tone);
    }
    Cracks(bg, air, 26, 108, 56, 70, 456, 196, St(1), St(5));
  }

  // blind arch on the back wall: recess inside, ring of voussoirs
  static void BlindArch(int x0, int x1, int apex, int spring, int seed) {
    double cx = (x0+x1)/2.0, a = (x1-x0)/2.0, b = spring-apex;
    for (int y = apex-9; y < 200; y++) for (int x = x0-8; x < x1+8; x++) {
      if (!In(x,y) || bg[y*W+x] == 0) continue;
      double dx = x+0.5-cx, yy = Math.Min(0, y+0.5-spring);
      double e = Math.Pow(Math.Pow(Math.Abs(dx)/a, 2.3) + Math.Pow(-yy/b, 2.3), 1/2.3);
      double eo = Math.Pow(Math.Pow(Math.Abs(dx)/(a+7), 2.3) + Math.Pow(-yy/(b+7), 2.3), 1/2.3);
      if (e > 1 && eo <= 1 && y < spring) {
        double ang = Math.Atan2(-yy/b, dx/a); int k = (int)(ang/(Math.PI/15)); double f = ang/(Math.PI/15) - k;
        int tone = 5 + Hash(k,seed,111)%2;
        double e1 = Math.Pow(Math.Pow(Math.Abs(dx)/(a+1.3), 2.3) + Math.Pow(-yy/(b+1.3), 2.3), 1/2.3);
        double e6 = Math.Pow(Math.Pow(Math.Abs(dx)/(a+5.8), 2.3) + Math.Pow(-yy/(b+5.8), 2.3), 1/2.3);
        if (f < 0.13) tone = 2; else if (e1 <= 1) tone = 3; else if (e6 > 1) tone = 8; else if (Hash(x,y,112)%9 == 0) tone -= 1;
        P(x,y,St(tone));
      } else if (e <= 1) {
        double ei = Math.Pow(Math.Pow(Math.Abs(dx)/(a-4), 2.3) + Math.Pow(-yy/(b-4), 2.3), 1/2.3);
        if (ei > 1 && y < spring+2) bg[y*W+x] = Darken(bg[y*W+x], y < spring-b*0.4 ? 0.68 : 0.82);
        else bg[y*W+x] = Darken(bg[y*W+x], 0.92);
      }
    }
  }

  static void Pillar(int cx, int top) {
    // shaft
    for (int y = top+10; y < 204; y++) for (int q = -6; q < 6; q++) {
      int[] t = {9,8,7,6,4,7,6,4,6,5,4,2};
      int tone = t[q+6];
      if (Hash(cx+q,y,121)%11 == 0) tone -= 1;
      P(cx+q,y,St(tone));
    }
    // shaft joints
    var r = new Random(cx);
    for (int y = top+22; y < 196; y += r.Next(17,27)) { Box(cx-6,y,12,1,St(2)); Box(cx-6,y+1,11,1,St(8)); }
    Shade(cx+6, top+10, 3, 194-top, 0.72); Shade(cx-7, top+10, 1, 194-top, 0.8);
    // capital
    Bev(cx-11, top, 22, 4, St(8), St(11), St(3));
    Bev(cx-9, top+4, 18, 3, St(7), St(9), St(3));
    Box(cx-7, top+7, 14, 2, GD[1]); Box(cx-7, top+7, 14, 1, GD[2]);
    Box(cx-7, top+9, 14, 1, St(2));
    for (int q = -6; q < 6; q += 3) { P(cx+q, top+5, St(4)); P(cx+q, top+6, St(4)); }
    Shade(cx-9, top+10, 18, 2, 0.75);
    // base
    Bev(cx-8, 202, 16, 4, St(8), St(10), St(3));
    Bev(cx-10, 206, 20, 10, St(6), St(9), St(2));
    Box(cx-7, 209, 14, 4, St(4)); Box(cx-7, 213, 14, 1, St(8));
  }

  static void Planks(int x0, int y0, int x1, int y1, int seed) {
    var r = new Random(seed); int x = x0;
    while (x < x1) {
      int w = r.Next(5,10); if (x+w > x1) w = x1-x;
      int tone = 2 + r.Next(2); if (r.Next(7) == 0) tone = 4;
      int split = r.Next(3) == 0 ? r.Next(y0+20, y1-20) : -1;
      for (int y = y0; y < y1; y++) for (int i = 0; i < w; i++) {
        if (bg[y*W+x+i] == 0) continue;
        int t = tone;
        if (i == w-1) t = 0; else if (i == 0) t += 1;
        else if (VN((x+i)*0.9, y/11.0, seed) > 0.68) t -= 1;
        else if (Hash(x+i, y, seed)%31 == 0) t += 1;
        if (y == split) t = 0; else if (y == split+1) t += 1;
        P(x+i,y,WD[Cl(t,8)]);
      }
      if (w > 3 && y0 > 100 && r.Next(3) != 0) { P(x+w/2, y0+3, MT[3]); P(x+w/2, y0+4, WD[0]); P(x+w/2, y1-5, MT[3]); P(x+w/2, y1-4, WD[0]); }
      if (r.Next(3) == 0 && w > 4) { int ky = r.Next(y0+10, y1-12); Box(x+2,ky,2,3,WD[1]); P(x+2,ky,WD[0]); }
      x += w;
    }
  }

  static void Beam(int x0, int y0, int w, int h) {
    for (int y = y0; y < y0+h; y++) for (int x = x0; x < x0+w; x++) {
      int t = y == y0 ? 5 : y == y0+h-1 ? 1 : 3;
      if (t == 3 && VN(x/9.0, y*1.7, 131) > 0.66) t = 2;
      P(x,y,WD[t]);
    }
    for (int x = x0+3; x < x0+w-2; x += 23) { P(x,y0+h/2,MT[4]); P(x+1,y0+h/2,MT[2]); P(x,y0+h/2+1,WD[0]); }
    Shade(x0, y0+h, w, 2, 0.7);
  }

  static void Sprite(int x, int y, string[] rows, Dictionary<char,int> pal) {
    for (int j = 0; j < rows.Length; j++) for (int i = 0; i < rows[j].Length; i++) if (pal.ContainsKey(rows[j][i])) P(x+i, y+j, pal[rows[j][i]]);
  }
  // sprite with a drop shadow below-right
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

  static string[] Hammer = { "nMMMMMn","nmmmmmn",".nnwnn.","...w...","...W...","...w...","...W...","...w...","...w...","...v..." };
  static string[] Saw = { "..www.....","..w.w.....","..wwwW....","...mMMM...","...mmMMM..","....mmMMM.",".....mmMMk","......mmMM",".......mmM","........mm" };
  static string[] Tongs = { "M.....m","mM...mm",".mM.mm.","..mMm..","...n...","..mMm..",".mm.mm.",".m...m.",".m...m.",".mm.mm.",".m...m." };
  static string[] Axe = { "..nMM..","nMMMMw.","nmMMmw.","nmmm.W.",".nn..w.",".....W.",".....w.",".....w.",".....W.",".....w.",".....v." };
  static string[] Rope = { "...MM...","..wWWw..",".wW..Ww.","wW.ww.Ww","wW.w.wWw","wWw..wWw",".wWwwWw.","..wWWw..","....Ww..",".....Ww.","......w." };
  static string[] Pick = { "..mMMMMm..",".mM.wW.Mm.","mn..wW..nm","....wW....","....wW....","....wv....","....wW....","....wv....","....vv...." };

  static string[] Jar = { ".vv.",".PP.","GLGg","GGGg","gGGg",".gg." };
  static string[] JarB = { ".ww.",".tt.","cBBb","BccB","BBBb",".bb." };
  static string[] JarR = { "..v..",".qPq.",".RRr.","RPRrr","RRRrr",".rrr." };
  static string[] Flask = { "..v..","..P..","..U..",".UUu.","UUuuu",".uuu." };
  static string[] Pot = { "..ss..",".TttT.","..tt..",".TTts.","TTttss","TtttsS",".ttss.",".ssss." };
  static string[] Scroll = { "qPPPPPPPq","qPppppppq" ,"qqqqRqqqq" };
  static string[] ScrollEnds = { ".qq.qq.","qPPqPPq","qPvqPvq",".qq.qq.",".",  };
  static string[] Books = { "R.b.gg.","RPbtGgw","RRbBGgW","RPbBGgw","RRbtGgW","RRbBGgw","rrbbggv" };

  static void Shelf(int x, int y, int w) {
    Box(x, y, w, 1, WD[6]); Box(x, y+1, w, 1, WD[4]); Box(x, y+2, w, 1, WD[1]);
    Shade(x+1, y+3, w, 2, 0.66);
    foreach (int bx in new int[]{x+3, x+w-6}) { Box(bx,y+3,2,4,WD[3]); P(bx+2,y+3,WD[2]); P(bx+2,y+4,WD[2]); P(bx,y+6,WD[1]); P(bx+1,y+6,WD[1]); }
  }

  static void Emblem(int cx, int cy, int kind) {
    // small carved medallion
    for (int j = -8; j <= 8; j++) for (int i = -8; i <= 8; i++) {
      double d = Math.Sqrt(i*i+j*j);
      if (d <= 8.4) P(cx+i,cy+j,St(d > 7 ? (j < 0 ? 8 : 3) : d > 5.8 ? 6 : d > 4.8 ? (j < 0 ? 2 : 7) : 4));
    }
    var p = Pal(); p['#'] = St(9); p['o'] = GD[1];
    if (kind == 0) Sprite(cx-3, cy-3, new string[]{"#####..","#####..","..#....","..#..o.","..#.ooo","..#..o.","......."}, p);
    else Sprite(cx-3, cy-3, new string[]{"...o...",".#.o.#.","..###..","oo#.#oo","..###..",".#.o.#.","...o..."}, p);
  }

  static void Workshop() {
    BlindArch(75, 177, 82, 112, 1);
    var keepBg = (int[])bg.Clone();
    Planks(75, 84, 177, 199, 141);
    for (int y = 78; y < 112; y++) for (int x = 70; x < 184; x++) {
      double dx = x+0.5-126, yy = Math.Min(0, y+0.5-112);
      double e = Math.Pow(Math.Pow(Math.Abs(dx)/51.0, 2.3) + Math.Pow(-yy/30.0, 2.3), 1/2.3);
      if (e > 0.93) bg[y*W+x] = keepBg[y*W+x]; else if (e > 0.83) Shade(x,y,1,1,0.66); else Shade(x,y,1,1,0.88);
    }
    // a second low shelf with stock, seen between the stations
    Box(79,184,94,2,WD[5]); Box(79,186,94,1,WD[1]); Shade(80,187,94,2,0.66);
    Beam(70, 111, 112, 6);
    Beam(70, 160, 112, 4);
    foreach (int px in new int[]{75,128,174}) { for (int y=117;y<199;y++){ P(px,y,WD[4]); P(px+1,y,WD[3]); P(px+2,y,WD[1]);} Shade(px+3,117,2,82,0.75); }
    Emblem(126, 100, 0);
    // chain with a hook, coil of wire
    for (int y = 93; y < 109; y++) { P(96+(y%3==0?1:0), y, MT[y%3==0 ? 2 : 4]); P(156+(y%3==1?1:0), y, MT[y%3==1 ? 2 : 4]); }
    P(95,109,MT[4]); P(95,110,MT[3]); P(96,110,MT[3]); P(97,109,MT[3]); Box(154,108,6,2,MT[3]); Box(154,108,6,1,MT[4]);
    Shade(75, 117, 102, 5, 0.75);
    var p = Pal();
    // tool rail
    Box(80,123,45,3,WD[5]); Box(80,123,45,1,WD[6]); Box(80,125,45,1,WD[1]); Shade(81,126,45,2,0.66);
    foreach (int nx in new int[]{85,97,108,119}) { P(nx,124,MT[4]); P(nx,125,MT[3]); }
    Obj(82,126,Hammer,p); Obj(93,125,Saw,p); Obj(105,126,Tongs,p); Obj(115,125,Axe,p);
    Obj(83,142,Rope,p); Obj(97,143,Pick,p);
    // small parchment with a sketch
    Bev(111,141,14,15,PP[1],PP[2],PP[0]); Box(113,144,8,1,PP[0]); Box(113,147,10,1,PP[0]); Box(114,149,4,4,PP[0]); Box(115,150,2,2,PP[1]); P(118,141,MT[4]); P(118,142,RD[3]);
    // shelves
    Shelf(133,132,39); Shelf(133,150,39);
    Obj(135,126,Jar,p); Obj(141,126,JarR,p); Obj(148,126,Flask,p); Obj(156,129,Scroll,p); Obj(156,126,Scroll,p); Obj(167,126,JarB,p);
    Obj(135,143,Books,p); Obj(144,142,Pot,p); Obj(153,145,ScrollEnds,p); Obj(163,144,Jar,p);
    // lower shadow keeps stations readable
    Shade(75, 176, 102, 23, 0.85);
  }

  static void Banner(int x, int top, int[] col, int emblem) {
    int w = 16, len = 66;
    Beam(x-3, top-3, w+6, 3); Box(x-4,top-3,2,3,GD[2]); Box(x+w+2,top-3,2,3,GD[2]);
    for (int j = 0; j < len; j++) {
      for (int i = 0; i < w; i++) {
        int notch = j - (len-9); if (notch > 0 && Math.Abs(i*2+1-w) < notch*2) continue;
        double fold = Math.Sin((i + (j > 30 ? 1 : 0)) * 0.95);
        int t = fold > 0.6 ? 3 : fold < -0.55 ? 1 : 2;
        if (j < 2) t = 1;
        int c = col[t];
        if (i == 1 || i == w-2) c = t > 1 ? GD[1] : GD[0];
        if (j == 6 || j == len-13) c = GD[1];
        if (j > 45 && Hash(x+i,top+j,151)%37 == 0) c = col[0];
        if (j > len-4 && Hash(x+i,3,152)%4 == 0) continue;
        P(x+i, top+j, c); Shade(x+i+3, top+j+2, i > w-4 ? 1 : 0, 1, 0.7);
      }
    }
    var p = Pal(); p['#'] = GD[2]; p['+'] = GD[1];
    if (emblem == 0) Sprite(x+4, top+18, new string[]{"...##...","..#..#..",".#.++.#.","#.+##+.#",".#.++.#.","..#..#..","...##...","...++...","..++++..","...++..."}, p);
    else Sprite(x+4, top+18, new string[]{"#......#","##....##",".######.","..#++#..","...##...","..####..",".#.##.#.","...++...","...++...","..+..+.."}, p);
  }

  static void Hall() {
    BlindArch(230, 288, 80, 108, 2);
    int cx = 259, cy = 130;
    // round relief
    for (int j = -36; j <= 36; j++) for (int i = -36; i <= 36; i++) {
      double px = i+0.5, py = j+0.5, d = Math.Sqrt(px*px+py*py), ang = Math.Atan2(py,px);
      int x = cx+i, y = cy+j;
      if (d > 36) { continue; }
      bool up = py < -Math.Abs(px)*0.35;
      int tone;
      if (d > 34.5) tone = up ? 9 : 2;
      else if (d > 29) { double s = (ang+Math.PI)/(Math.PI/12); double f = s - Math.Floor(s); tone = 6 + Hash((int)s,0,161)%2; if (f < 0.1) tone = 2; else if (Math.Abs(f-0.55) < 0.14 && d > 30.5 && d < 33) tone = 3; else if (Math.Abs(f-0.72) < 0.07 && d > 30.5 && d < 33) tone = 8; }
      else if (d > 27.5) tone = up ? 2 : 8;
      else if (d > 25.5) tone = 5;
      else if (d > 24.3) tone = up ? 1 : 7;
      else tone = -1;
      if (tone >= 0) { P(x,y,St(tone)); continue; }
      // faded mural: dusk sky, sun, mountains, sunken door
      int c = py < -11 ? C("3b2b2c") : py < -2 ? C("4a302b") : py < 5 ? C("5a3d2c") : C("423529");
      double sun = Math.Sqrt((px-7)*(px-7)+(py+9)*(py+9));
      if (sun < 6) c = sun < 4 ? C("93763f") : C("7d5f36");
      else if (sun > 8 && sun < 13 && Math.Abs(Math.Sin(Math.Atan2(py+9,px-7)*5)) > 0.93) c = C("6e5133");
      double m1 = -8 + Math.Abs(px+8)*0.85 + VN(px/4.0,1,162)*3, m2 = 0 + Math.Abs(px-12)*0.7 + VN(px/3.0,2,163)*3;
      if (py > m1) c = py < m1+2 ? C("666047") : (px < -8 ? C("40433a") : C("33362f"));
      if (py > m2) c = py < m2+2 ? C("5c5a41") : (px < 12 ? C("393a2d") : C("2e3027"));
      if (py > 11 + VN(px/6.0,3,164)*3) c = C("4d4230");
      if (Math.Abs(px+8) < 4.5 && py > 4 && py < 14 && (py > 7 || Math.Abs(px+8) < 3)) c = C("1c1a17");
      if (Math.Abs(px+8) < 6 && py >= 2 && py < 4) c = C("6b5f45");
      if (py > 14 && Math.Abs(px+8 - (py-14)*0.8) < 2) c = C("6b5a3c");
      // little traveller with a wand
      if (Math.Abs(px-5) < 1.6 && py > 12 && py < 18) c = C("5b2c55");
      if (Math.Abs(px-5) < 1 && py > 9.6 && py <= 12) c = C("8a7a56");
      if (Math.Abs(px-8) < 0.8 && py > 10 && py < 17) c = C("a99a6e");
      if (Math.Abs(px-8) < 0.8 && py > 8 && py <= 10) c = C("a06be0");
      // flaking plaster
      if (VN((x)/5.0, (y)/4.0, 165) > 0.74) c = St(5);
      else if (Hash(x,y,166)%9 == 0) c = Darken(c, 0.8);
      if (d > 22.5 && up) c = Darken(c, 0.65);
      P(x,y,c);
    }
    // shadow cast by the ring, gems at the quarters
    for (int y = cy; y < cy+42; y++) for (int x = cx-36; x < cx+40; x++) { double d = Math.Sqrt((x-cx)*(x-cx)+(y-cy)*(y-cy)), d2 = Math.Sqrt((x-cx-2)*(x-cx-2)+(y-cy-3)*(y-cy-3)); if (d > 36 && d2 <= 36) Shade(x,y,1,1,0.68); }
    foreach (int[] g in new int[][]{ new int[]{0,-32}, new int[]{0,32}, new int[]{-32,0}, new int[]{32,0} }) {
      Bev(cx+g[0]-3, cy+g[1]-3, 6, 6, GD[1], GD[2], GD[0]); Box(cx+g[0]-1, cy+g[1]-1, 2, 2, GD[3]); }
    Cracks(bg, air, 3, 167, 232, 100, 286, 140, St(1), 0);
    Banner(204, 111, RD, 0);
    Banner(298, 111, BL, 1);
    // carved ledge under the relief
    Bev(235,170,48,4,St(7),St(10),St(2)); Shade(236,174,48,2,0.7);
    for (int x = 238; x < 280; x += 6) Bev(x,175,4,6,St(5),St(7),St(2));
  }

  static string[] Sack = { "....qq....","...pqqp...","....vv....","..pPPpq...",".pPPpppq..","pPPppppqq.","pPpppppqqq","pppppqpqqq","ppppppqqqq",".qqqqqqqq." };

  static void Crate(int x, int y, int w, int h) {
    Shade(x+2,y+2,w,h,0.66);
    Bev(x,y,w,h,WD[3],WD[5],WD[1]);
    Box(x+2,y+2,w-4,h-4,WD[2]);
    for (int k = 0; k < w-4; k++) { int yy = y+2 + k*(h-5)/Math.Max(1,w-5); P(x+2+k,yy,WD[4]); P(x+2+k,yy+1,WD[1]); }
    P(x+1,y+1,MT[3]); P(x+w-2,y+1,MT[3]); P(x+1,y+h-2,MT[3]); P(x+w-2,y+h-2,MT[3]);
  }

  static void Trade() {
    BlindArch(342, 436, 82, 114, 3);
    var p = Pal();
    // back boards behind the shelves
    Planks(335, 119, 368, 199, 171);
    Beam(332, 116, 40, 4);
    for (int y=120;y<199;y++){ P(334,y,WD[4]); P(335,y,WD[3]); P(336,y,WD[1]); P(367,y,WD[4]); P(368,y,WD[3]); P(369,y,WD[1]); }
    Shade(337,120,30,4,0.7);
    Shelf(335,137,35); Shelf(335,155,35);
    Obj(338,131,Jar,p); Obj(344,129,Pot,p); Obj(352,131,JarR,p); Obj(359,131,Flask,p);
    Obj(337,148,Books,p); Obj(346,152,Scroll,p); Obj(357,149,JarB,p); Obj(362,149,Jar,p);
    Crate(337,181,17,18); Crate(354,186,13,13); Crate(339,168,13,13);
    Obj(354,176,Sack,p); Obj(342,158,new string[]{".qq.",".vv.","pPpq","pppq","qqqq"},p);
    // striped awning
    for (int x = 331; x < 373; x++) {
      int k = (x-331)/6; int[] col = k%2 == 0 ? RD : PP; 
      int hang = 123 + (int)Math.Round(Math.Sin(((x-331)%6+0.5)/6.0*Math.PI)*3);
      for (int y = 116; y < hang; y++) {
        int c = k%2 == 0 ? RD[y < 118 ? 3 : y > hang-2 ? 1 : 2] : C(y < 118 ? "96845f" : y > hang-2 ? "57492f" : "776749");
        if ((x-331)%6 == 5) c = k%2 == 0 ? RD[1] : C("57492f");
        P(x,y,c);
      }
      Shade(x+1,hang,1,3,0.66);
    }
    // bundles hanging from a pole, sacks against the right wall
    Box(330,100,30,2,WD[4]); Box(330,102,30,1,WD[1]);
    foreach (int hx in new int[]{336,345,354}) { for (int y = 103; y < 106 + hx%3; y++) P(hx+1,y,PP[0]); Obj(hx-1,106+hx%3, hx == 345 ? new string[]{".qq.",".vv.","pPpq","pppq","qqqq"} : new string[]{".gg.","gGgg","G.gG",".g.g","g..g"}, p); }
    // small hanging shelf right of the plaque
    Shelf(424,143,20); Obj(426,137,Flask,p); Obj(432,135,Pot,p); Obj(439,137,JarB,p);
    for (int y = 128; y < 143; y++) { P(425,y,y%2==0?PP[0]:WD[4]); P(442,y,y%2==0?PP[0]:WD[4]); }
    Cracks(bg, air, 1, 182, 424, 160, 444, 180, St(1), St(5));
    
    // portal niche: carved rings around (402,190)
    int cx = 402, cy = 190;
    for (int y = cy-40; y < 216; y++) for (int x = cx-42; x < cx+42; x++) {
      double px = x+0.5-cx, py = y+0.5-cy, d = Math.Sqrt(px*px+py*py);
      if (d > 38) { double d2 = Math.Sqrt((px-2)*(px-2)+(py-3)*(py-3)); if (d2 <= 38 && py < 10) Shade(x,y,1,1,0.7); continue; }
      bool up = py < -Math.Abs(px)*0.3; double ang = Math.Atan2(py,px);
      int tone;
      if (d > 36.5) tone = up ? 9 : 3;
      else if (d > 31) { double s = (ang+Math.PI)/(Math.PI/11); double f = s - Math.Floor(s); tone = 6 + Hash((int)s,1,181)%2; if (f < 0.09) tone = 2; else if (Hash(x,y,182)%9 == 0) tone -= 1; }
      else if (d > 29.5) tone = 2;
      else if (d > 28) tone = up ? 3 : 8;
      else if (d > 23) tone = 4;
      else if (d > 21.5) tone = up ? 1 : 7;
      else tone = d > 17 ? 2 : 1;
      int c = St(tone);
      if (d < 17) c = d > 15.6 ? St(3) : C(d < 8 ? "1d1326" : "201923");
      P(x,y,c);
    }
    // rune notches in the middle ring, faint violet
    for (int k = 0; k < 14; k++) {
      double a = -Math.PI - 0.15 + k*(Math.PI+0.3)/13; int x = (int)Math.Floor(cx + Math.Cos(a)*25.6), y = (int)Math.Floor(cy + Math.Sin(a)*25.6);
      var g = Runes[(k*3+1)%Runes.Length];
      for (int j = 0; j < 4; j++) for (int i = 0; i < 3; i++) if (g[j][i] == '#') P(x-1+i, y-2+j, k%3 == 0 ? MG[2] : C("594273"));
    }
    // keystone with a violet gem
    Bev(cx-6,cy-41,12,11,St(8),St(11),St(2)); Bev(cx-3,cy-38,6,6,MG[1],MG[2],MG[0]); Box(cx-1,cy-36,2,2,MG[3]); P(cx-1,cy-36,MG[4]);
    // plaque above the niche
    Bev(384,120,36,16,St(5),St(8),St(2)); Bev(386,122,32,12,St(3),St(2),St(6));
    for (int k = 0; k < 5; k++) { var g = Runes[(k*5+2)%Runes.Length]; for (int j = 0; j < 5; j++) for (int i = 0; i < 3; i++) if (g[j][i] == '#') P(390+k*5+i, 125+j, k == 2 ? MG[2] : St(8)); }
    foreach (int hx in new int[]{387,415}) { for (int y = 111; y < 120; y++) P(hx + (y%2), y, MT[y%2 == 0 ? 3 : 2]); P(hx,120,MT[4]); }
    Emblem(389, 99, 1);
    Shade(337, 178, 32, 21, 0.85);
  }

  static void Wainscot() {
    // low panelled band along the whole floor, broken where pillars and niche stand
    var r = new Random(191);
    for (int x = 54; x < 458; ) {
      int w = r.Next(15,31);
      for (int i = 0; i < w && x+i < 458; i++) {
        int gx = x+i; if (Math.Abs(gx+0.5-402) < 37) continue;
        for (int y = 198; y < 216; y++) {
          int tone = y == 198 ? 9 : y == 199 ? 7 : y == 200 ? 3 : y == 201 ? 2 : 5 + (w%2);
          if (y > 201) { if (i == 0 || y == 215) tone = 2; else if (i == 1 || y == 202) tone += 2; else if (Hash(gx,y,192)%11 == 0) tone -= 1;
            if (w > 20 && i > 4 && i < w-5 && y >= 206 && y <= 211) tone = y == 206 ? 3 : y == 211 ? 7 : 4; }
          P(gx,y,St(tone));
        }
      }
      x += w;
    }
  }

  static void BackWall() {
    WallStones();
    Workshop(); Hall(); Trade();
    Wainscot();
    Pillar(60, 102); Pillar(192, 100); Pillar(326, 100); Pillar(452, 102);
    // end walls beyond the outer pillars
    Shade(50,60,4,170,0.8); Shade(458,60,4,170,0.8);
    // damp streaks and moss on the wall
    var r = new Random(201);
    int[][] spots = { new int[]{68,197,9}, new int[]{184,196,8}, new int[]{318,197,7}, new int[]{445,160,8}, new int[]{340,92,8}, new int[]{205,92,6}, new int[]{440,214,8}, new int[]{62,110,6} };
    foreach (var s in spots) for (int k = 0; k < s[2]*6; k++) {
      int x = s[0] + (int)((r.NextDouble()+r.NextDouble()-1)*s[2]), y = s[1] + (int)((r.NextDouble()+r.NextDouble()-1)*4);
      P(x,y,MS[r.Next(3)]); if (r.Next(10) == 0) for (int d = 1; d < 3 + r.Next(6); d++) P(x,y+d,MS[d < 3 ? 1 : 0]);
    }
    // contact shadow under the vault, in hard steps
    for (int y = 1; y < 216; y++) for (int x = 1; x < W-1; x++) {
      if (!air[y*W+x]) continue;
      int k = 1; while (k <= 9 && air[(y-k)*W+x]) k++;
      if (k <= 3) Shade(x,y,1,1,0.55); else if (k <= 6) Shade(x,y,1,1,0.72); else if (k <= 9) Shade(x,y,1,1,0.87);
    }
    // thin roots creeping down from the vault
    int[][] roots = { new int[]{68,18}, new int[]{72,10}, new int[]{181,14}, new int[]{213,19}, new int[]{218,9}, new int[]{311,12}, new int[]{341,8}, new int[]{443,24}, new int[]{438,13} };
    foreach (var t in roots) { int x = t[0], y = (int)Math.Round(VaultY(x+0.5)); for (int k = 0; k < t[1]; k++) { P(x,y+k,WD[k < t[1]/2 ? 3 : 4]); if (r.Next(3)==0) x += r.Next(2)*2-1; if (r.Next(4)==0) P(x+(r.Next(2)*2-1), y+k, MS[2+r.Next(2)]); } }
    // never let anything but cracks go near black
    for (int i = 0; i < W*H; i++) if (bg[i] != 0) { int c = bg[i]; int lum = (((c>>16)&255)*30 + ((c>>8)&255)*59 + (c&255)*11)/100; if (lum < 25) bg[i] = lum < 19 ? C("1c1a17") : c; }
  }

  // ---------------- output ----------------
  static void Save(int[] px, string path) {
    var b = new Bitmap(W,H,PixelFormat.Format32bppArgb);
    var d = b.LockBits(new Rectangle(0,0,W,H), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    Marshal.Copy(px,0,d.Scan0,W*H); b.UnlockBits(d); b.Save(path, ImageFormat.Png); b.Dispose();
  }
  static int[] Load(string path, out int w, out int h) {
    using (var b = new Bitmap(path)) {
      w = b.Width; h = b.Height; var px = new int[w*h];
      var d = b.LockBits(new Rectangle(0,0,w,h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      Marshal.Copy(d.Scan0,px,0,w*h); b.UnlockBits(d); return px;
    }
  }

  public static void Run(string dir) {
    Shape();
    var mat = new int[W*H];
    for (int i = 0; i < W*H; i++) mat[i] = air[i] ? C("000042") : !solid[i] ? 0 : accent[i] ? C("FFC931") : lining[i] ? C("786C42") : C("B07E13");
    FrontStones();
    Voussoirs(); Ribs(); Floor();
    Cracks(vis, null, 0, 0, 0,0,1,1,0,0);
    var rough = new bool[W*H]; for (int i = 0; i < W*H; i++) rough[i] = solid[i] && !lining[i] && dist[i] < 34;
    Cracks(vis, rough, 40, 212, 12, 20, 500, 262, St(2), St(8));
    Cracks(vis, lining, 22, 211, 40, 56, 470, 232, St(3), St(10));
    Moss(); Accents();
    BackWall();
    Save(mat, dir + "/base.png"); Save(vis, dir + "/base_visual.png"); Save(bg, dir + "/base_bg.png");
    var comp = new int[W*H];
    for (int i = 0; i < W*H; i++) comp[i] = vis[i] != 0 ? vis[i] : bg[i] != 0 && air[i] ? bg[i] : C("2a2622");
    Save(comp, dir + "/comp.png");
    // station silhouettes + player, for judging readability only
    int[][] st = { new int[]{78,38,34}, new int[]{124,36,30}, new int[]{170,38,40}, new int[]{214,30,44}, new int[]{258,30,44}, new int[]{304,24,36}, new int[]{350,34,42}, new int[]{402,56,56}, new int[]{232,12,20} };
    foreach (var s in st) for (int y = 216-s[2]; y < 216; y++) for (int x = s[0]-s[1]/2; x < s[0]+s[1]/2; x++) comp[y*W+x] = C(y == 216-s[2] ? "cbb98d" : "8a6a48");
    Save(comp, dir + "/comp_mock.png");
  }

  public static void Verify(string dir) {
    int w,h,w2,h2,w3,h3;
    var m = Load(dir+"/base.png", out w, out h); var v = Load(dir+"/base_visual.png", out w2, out h2); var g = Load(dir+"/base_bg.png", out w3, out h3);
    Console.WriteLine("sizes: base {0}x{1}, visual {2}x{3}, bg {4}x{5}", w,h,w2,h2,w3,h3);
    var cols = new SortedDictionary<string,int>();
    foreach (int c in m) { string k = c.ToString("X8"); if (!cols.ContainsKey(k)) cols[k]=0; cols[k]++; }
    foreach (var kv in cols) Console.WriteLine("base colour {0}: {1}", kv.Key, kv.Value);
    int A = C("000042");
    int inSolid = 0; for (int y=110;y<=215;y++) for (int x=60;x<=452;x++) if (m[y*W+x] != A) inSolid++;
    Console.WriteLine("non-air pixels in x60..452 y110..215: " + inSolid);
    int f216 = 0, f215 = 0; for (int x=60;x<=452;x++) { if (m[216*W+x] != A && m[216*W+x] != 0) f216++; if (m[215*W+x] == A) f215++; }
    Console.WriteLine("floor: row216 solid {0}/393, row215 air {1}/393", f216, f215);
    var seen = new bool[W*H]; var q = new Queue<int>(); q.Enqueue(200*W+256); seen[200*W+256]=true; bool leak = false; int n = 0;
    while (q.Count > 0) { int i = q.Dequeue(); n++; int x=i%W, y=i/W; if (x==0||y==0||x==W-1||y==H-1) { leak = true; continue; }
      foreach (int j in new int[]{i-1,i+1,i-W,i+W}) { if (m[j]==0) leak = true; else if (m[j]==A && !seen[j]) { seen[j]=true; q.Enqueue(j); } } }
    int totalAir = 0, above = 0; for (int i=0;i<W*H;i++) if (m[i]==A) { totalAir++; if (i/W < 56) above++; }
    Console.WriteLine("flood: {0} of {1} air reached, touches transparent/border: {2}", n, totalAir, leak);
    double min = 1e9; var tr = new List<int>(); for (int i=0;i<W*H;i++) if (m[i]==0) tr.Add(i);
    int minAirY = 999;
    for (int i=0;i<W*H;i++) if (m[i]==A) { int x=i%W,y=i/W; if (y<minAirY) minAirY=y;
      if (!(m[i-1]!=A || m[i+1]!=A || m[i-W]!=A || m[i+W]!=A)) continue;
      foreach (int t in tr) { double dx=t%W-x, dy=t/W-y, d=dx*dx+dy*dy; if (d<min) min=d; } }
    Console.WriteLine("min shell thickness (air edge to nearest transparent, minus 1): {0:F1}", Math.Sqrt(min)-1);
    Console.WriteLine("air above y56: {0}; highest air row: {1}", above, minAirY);
    int noBg = 0, mism = 0, alpha = 0; double sum = 0; int low = 0;
    for (int i=0;i<W*H;i++) {
      if (m[i]==A) { if ((g[i]>>24 & 255) != 255) noBg++; int c=g[i]; double l = ((c>>16&255)*0.299 + (c>>8&255)*0.587 + (c&255)*0.114); sum += l; if (l < 25) low++; }
      bool sol = m[i]!=0 && m[i]!=A; bool vo = (v[i]>>24&255)==255; if (sol != vo) mism++;
      foreach (int c in new int[]{v[i],g[i]}) { int a = c>>24&255; if (a!=0 && a!=255) alpha++; }
    }
    Console.WriteLine("air pixels without opaque bg: {0}; visual/solid mismatches: {1}; partial alpha pixels: {2}", noBg, mism, alpha);
    Console.WriteLine("bg average brightness under air: {0:F1}; under 25: {1:F2}%", sum/totalAir, 100.0*low/totalAir);
    double vs=0; int vn=0; for (int i=0;i<W*H;i++) if (v[i]!=0) { int c=v[i]; vs += (c>>16&255)*0.299 + (c>>8&255)*0.587 + (c&255)*0.114; vn++; }
    Console.WriteLine("visual average brightness: {0:F1}", vs/vn);
  }
}
'@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing
$dir = $PSScriptRoot -replace '\\','/'
[Arch]::Run($dir)
[Arch]::Verify($dir)
