using System;
using System.Collections.Generic;
public static partial class Art {
  public static void All(string d){ Bench(d); Stash(d); Merge(d); Upgrade(d); Perks(d); Orb(d); Trader(d); Orders(d); Portal(d); }

  static void Bench(string d){
    var c=new L(42,40);
    var a=c.New();
    a.B(3,7,3,32,W3,W2,W1); a.R(3,8,1,30,W3); a.B(36,7,3,32,W3,W2,W1); a.R(36,8,1,30,W3); c.Add(a);
    a=c.New(); a.B(1,4,40,4,W4,W3,W1); a.R(1,6,40,1,W2); a.Px(4,6,I3); a.Px(37,6,I3); c.Add(a);
    // hanging tools: saw, hammer, tongs
    a=c.New(); a.R(9,9,3,3,W3); a.Px(10,10,OL); a.M(8,12,"llm/llm./Llm/.lm/Llm/.lm/Llm/..m","L:"+I4,"l:"+I3,"m:"+I1); c.Add(a);
    a=c.New(); a.R(20,9,2,9,W4); a.R(21,9,1,9,W2); a.B(17,10,8,4,I4,I2,I0); c.Add(a);
    a=c.New(); a.R(29,9,2,4,W4); a.R(30,9,1,4,W2); a.R(28,13,4,1,G2); a.R(29,14,2,2,I3); a.R(30,14,1,2,I2); c.Add(a);
    // lower shelf with box and bottle
    a=c.New(); a.B(5,33,32,2,W2,W1,W0); c.Add(a);
    a=c.New(); a.B(11,29,9,4,I3,I1,I0); a.Px(15,30,G2); a.Px(15,31,G0); c.Add(a);
    a=c.New(); a.M(24,27,".c./.g./GGG/GeG/eee/eee","c:"+W4,"g:"+E2,"G:"+E1,"e:"+E0); c.Add(a);
    a=c.New(); a.B(4,28,4,11,W3,W2,W1); a.R(4,28,1,11,W3); c.Add(a);
    a=c.New(); a.B(34,28,4,11,W3,W2,W1); a.R(34,28,1,11,W3); c.Add(a);
    // thick table top
    a=c.New(); a.B(1,25,40,5,W5,W3,W1); a.R(1,26,40,1,W4); a.R(1,28,40,1,W2);
    a.Px(8,27,W2); a.Px(9,27,W2); a.Px(21,27,W2); a.R(14,28,1,1,W1); a.R(27,27,1,2,W1); a.Px(3,27,I3); a.Px(38,27,I3); c.Add(a);
    // wand rest on the left
    a=c.New(); a.B(6,22,4,3,W3,W2,W1); c.Add(a);
    // the wand, held level between rest and vice
    a=c.New(); a.R(6,19,28,1,W5); a.R(6,20,28,1,W2); a.R(10,19,1,2,G2); a.R(12,19,1,2,G2); a.Px(10,19,G3); a.Px(12,19,G3); c.Add(a);
    a=c.New(); a.M(3,17,".V./VWWv/VWVv/.v.","V:"+V2,"W:"+V3,"v:"+V1); c.Add(a);
    a=c.New(); a.Px(2,15,V3); a.Px(8,16,V2); a.Px(5,14,V1); c.Over(a);
    // vice: one U-shaped iron body gripping the wand, screw with T handle
    a=c.New(); a.M(26,16,"hhh...hhh/mmm...mmm/.mm...mm./.mm...mm./.mm...mm./.mmmmmmm./.mmmkmmm./mmmmmmmmm/ddddddddd","h:"+I4,"m:"+I2,"d:"+I0,"k:"+I4);
    a.R(27,18,1,5,I3); a.R(33,18,1,5,I3); c.Add(a);
    a=c.New(); a.R(35,22,3,1,I3); a.R(38,19,2,7,I2); a.Px(38,19,I4); a.Px(39,25,I1); c.Add(a);
    c.Save(d+"/st_bench.png");
  }


  static void Stash(string d){
    var c=new L(42,32);
    var a=c.New();
    // main chest: domed lid
    a.R(14,4,18,1,W5); a.R(12,5,22,1,W4); a.R(11,6,24,2,W3); a.R(10,8,26,5,W2); a.R(11,8,24,1,W3); a.R(10,11,26,1,W1); a.R(10,12,26,1,W3);
    a.R(10,13,26,1,OL);
    a.R(10,14,26,17,W2); a.R(10,14,26,1,W3); a.R(10,19,26,1,W1); a.R(10,20,26,1,W3); a.R(10,25,26,1,W1); a.R(10,26,26,1,W3); a.R(10,30,26,1,W0);
    c.Add(a);
    a=c.New();
    foreach(int x in new int[]{13,30}){ a.R(x,5,3,26,I1); a.R(x,5,1,25,I2); a.R(x,4,3,1,I3); a.R(x,14,3,1,I3); a.Px(x+1,8,I4); a.Px(x+1,17,I4); a.Px(x+1,23,I4); a.Px(x+1,13,OL); }
    a.R(10,29,26,2,I1); a.R(10,29,26,1,I2); a.Px(11,29,I4); a.Px(34,29,I4); a.Px(23,29,I4);
    a.R(10,12,26,1,I2);
    c.Over(a);
    a=c.New(); a.M(20,10,".hhhh./hGGGGg/GGGGGg/GGkkGg/GGkkGg/GGGkGg/GGGGGg/.gggg.","h:"+G3,"G:"+G2,"g:"+G1,"k:"+OL); c.Add(a);
    a=c.New(); a.Px(21,11,"fff6d0"); c.Over(a);
    // small box on the right with coins on top
    a=c.New(); a.B(34,22,7,9,W5,W3,W1); a.R(34,24,7,1,W1); a.R(34,22,1,9,W4); a.R(36,22,2,9,I1); a.R(36,22,2,1,I3); a.Px(37,26,G2); c.Add(a);
    a=c.New(); a.M(34,18,"..gg./.gGGg/.gggg/gGGgg","g:"+G1,"G:"+G3); c.Add(a);
    // rolled blanket lying on the floor, strapped
    a=c.New(); a.R(3,23,11,8,R2); a.R(3,23,11,1,R3); a.R(3,28,11,2,R1); a.R(3,30,11,1,R0); c.Add(a);
    a=c.New(); a.R(6,23,2,8,W3); a.R(6,23,2,1,W5); a.R(11,23,2,8,W3); a.R(11,23,2,1,W5); a.Px(6,26,G3); a.Px(11,26,G3); c.Over(a);
    a=c.New(); a.M(1,23,".PP./PddP/PdPP/PdPd/PdPd/PPPd/PddP/.PP.","P:"+P0,"d:"+R1); c.Add(a);
    c.Save(d+"/st_stash.png");
  }


  static void Merge(string d){
    var c=new L(42,44);
    var a=c.New();
    // stone hearth: two courses of blocks
    a.B(6,35,9,4,T2,T1,M1); a.B(27,35,9,4,T2,T1,M1);
    c.Add(a);
    a=c.New(); a.B(5,39,7,4,T1,M2,M1); c.Add(a);
    a=c.New(); a.B(30,39,7,4,T1,M2,M1); c.Add(a);
    a=c.New(); a.R(13,37,16,6,S0); c.Add(a);
    a=c.New(); a.B(14,41,14,2,W3,W2,W1); c.Add(a);
    a=c.New(); a.M(14,36,"....o......o../..o.yo..o.oy../..oyyo.oyooyo./.royyyooyyyyor/.rooyyyyyooorr","o:"+"e87a2a","y:"+G3,"r:"+R2); c.Over(a);
    // cauldron body
    a=c.New();
    a.R(10,23,22,2,I1); a.R(9,25,24,6,I1); a.R(10,31,22,2,I1); a.R(12,33,18,1,I0); a.R(14,34,14,1,I0);
    a.R(9,30,24,1,I0); a.R(10,31,22,2,I0); a.R(12,32,18,1,I0);
    a.R(11,24,2,6,I2); a.Px(12,25,I3); a.Px(12,26,I3); a.R(10,27,1,3,I2); a.R(29,26,2,4,I0);
    a.R(15,29,12,1,I2); a.Px(16,29,I3); a.Px(21,29,I3); a.Px(26,29,I3);
    c.Add(a);
    // rim
    a=c.New(); a.B(7,19,28,4,I3,I2,I1); a.R(8,19,6,1,I4); c.Add(a);
    // handles
    a=c.New(); a.M(5,23,"II/I./I./II","I:"+I2); a.M(35,23,"II/.I/.I/II","I:"+I1); c.Add(a);
    // liquid with bulging surface and drips
    a=c.New(); a.R(10,19,22,2,V2); a.R(12,18,18,1,V2); a.R(15,17,5,1,V2); a.R(23,17,4,1,V2); a.R(10,20,22,1,V1);
    a.R(13,18,5,1,V3); a.R(24,18,3,1,V3); a.Px(16,17,V3); a.Px(21,19,V3);
    a.R(14,23,1,3,V2); a.Px(14,26,V3); a.R(26,23,1,1,V2); c.Over(a);
    // bubbles
    a=c.New(); a.M(20,13,".V./V.V/.v.","V:"+V3,"v:"+V2); a.Px(17,14,V2); a.Px(25,15,V3); c.Over(a);
    // two spell cards tilting into the brew
    a=c.New(); a.M(5,4,"pppppp..../PPPPPPp.../pBBBBPp.../.pBVBBPp../.pBVVVBPp./..pBBVBPp./..pBBBBPp./...pPPPPPp/...ppppppp","p:"+P2,"P:"+P1,"B:"+V0,"V:"+V3); c.Add(a);
    a=c.New(); a.M(27,2,"....pppppp/...pPPPPPP/...pPBBBBp/..pPBByBp./..pPByoBp./.pPBBoBp../.pPBBBBp../pPPPPPp.../pppppp....","p:"+P2,"P:"+P1,"B:"+R0,"y:"+G3,"o:"+"e87a2a"); c.Add(a);
    // trails
    a=c.New(); a.Px(13,13,V2); a.Px(14,15,V3); a.Px(29,11,V2); a.Px(28,14,V3); a.Px(27,16,V2); a.Px(33,13,V1); c.Over(a);
    c.Save(d+"/st_merge.png");
  }

  static void Upgrade(string d){
    var c=new L(42,34);
    var a=c.New();
    // step
    a.B(5,30,32,3,T2,M2,M1); a.Px(13,31,M1); a.Px(29,31,M1); c.Add(a);
    // body
    a=c.New(); a.B(9,19,24,11,T1,M2,M1); a.R(9,20,1,9,T1); a.R(32,20,1,9,M1);
    a.R(9,24,24,1,M1); a.Px(15,22,M1); a.Px(15,23,M1); a.Px(27,26,M1); a.Px(27,27,M1); a.Px(13,27,T1); a.Px(29,22,T1); c.Add(a);
    // top slab
    a=c.New(); a.B(5,16,32,3,T3,T2,M2); c.Add(a);
    // red cloth draped over the front with gold trim and a heart emblem
    a=c.New(); a.R(13,16,16,1,R3); a.R(13,17,16,2,R2); a.R(14,19,14,7,R1); a.R(14,19,1,7,R2); a.R(27,19,1,7,R0);
    a.R(14,26,14,1,G2); a.M(14,27,"R.RR.RR..RR.R.","R:"+R1);
    a.R(13,18,16,1,G1); a.M(18,20,"gg.gg/GGGGG/.GGG./..g..","g:"+G3,"G:"+G2); c.Add(a);
    // candles: two tall ones at the ends
    foreach(int x in new int[]{6,34}){
      a=c.New(); a.R(x,8,2,8,P1); a.R(x+1,9,1,7,P0); a.Px(x,11,P0); a.R(x-1,15,4,1,G2); c.Add(a);
      a=c.New(); a.M(x,3,".y/yy/yw/oo","y:"+G3,"w:"+"fff6d0","o:"+"e87a2a"); c.Over(a); c.Px(x,7,OL); }
    foreach(int x in new int[]{10,30}){
      a=c.New(); a.R(x,13,2,3,P1); a.R(x+1,14,1,2,P0); c.Add(a);
      a=c.New(); a.Px(x,11,G3); a.Px(x,12,"e87a2a"); c.Over(a); }
    c.Save(d+"/st_upgrade.png");
  }

  // optional replacement for the vanilla perk.png placeholder
  static void Orb(string d){
    var c=new L(16,16); var a=c.New();
    a.M(1,1,"....vvvvvv..../..vvVVVVVVvv../.vVVXXXXVVVVv./.vVXWWXVVVVVv./vVVXWWXVVVVVVv/vVVXXXVVVVVVVv/vVVVVVVVVVVVVv/vVVVVVVVVVVVvv/vVVVVVVVVVVVvv/vvVVVVVVVVVvvd/.vvVVVVVVVvvd./.dvvvVVVvvvdd./..ddvvvvvvdd../....dddddd....","d:"+V0,"v:"+V1,"V:"+V2,"X:"+V3,"W:"+"ffffff");
    a.M(5,6,"..gg../.gGGg./gGGGGg/.gGGg./..gg..","g:"+V3,"G:"+"ffffff"); c.Add(a);
    c.Save(d+"/st_perk_orb.png");
  }

  static void Perks(string d){
    var c=new L(34,38);
    var a=c.New();
    a.B(5,34,24,3,T1,M2,M1); a.Px(13,35,M1); a.Px(22,35,M1); c.Add(a);
    a=c.New(); a.B(8,31,18,3,T2,T1,M1); c.Add(a);
    // fluted column
    a=c.New(); a.R(11,19,12,12,M2); a.R(11,19,2,12,T1); a.R(21,19,2,12,M1); a.R(14,19,1,12,M1); a.R(19,19,1,12,M1);
    a.B(10,29,14,2,T2,T1,M1); c.Add(a);
    // capital bowl
    a=c.New(); a.R(7,15,20,2,T2); a.R(7,15,20,1,T3); a.R(8,17,18,1,T1); a.R(10,18,14,1,M2); c.Add(a);
    // two curved stone claws embracing the orb
    a=c.New(); a.M(3,3,"...h/..hh/.hhs/.hs./hhs./hhs./hhs./hhs./.hhs/.hhs/..hhs./...hsss","h:"+T2,"s:"+M2); c.Add(a);
    a=c.New(); a.M(27,3,"h.../hh../shh./.sh./.hhs/.hhs/.hhs/.hhs/hhs./hhs./hhs./ss..","h:"+T1,"s:"+M1); c.Add(a);
    a=c.New(); a.Px(6,3,V3); a.Px(27,3,V3); a.Px(5,4,V2); a.Px(28,4,V2); c.Over(a);
    // glowing rune plate
    a=c.New(); a.R(15,20,4,9,V0); a.M(15,20,".VV./V..V/.VV./..V./.V../VVVV/..../.vv./....","V:"+V3,"v:"+V2); c.Over(a);
    a=c.New(); a.Px(10,16,V2); a.Px(16,16,V3); a.Px(17,16,V3); a.Px(23,16,V2); a.Px(8,35,V2); a.Px(9,35,V2); a.Px(24,35,V2); a.Px(25,35,V2); a.Px(16,35,V1); a.Px(17,35,V1); c.Over(a);
    c.Save(d+"/st_perks.png");
  }


  static void Trader(string d){
    var c=new L(42,40);
    var a=c.New();
    a.B(2,8,3,31,W3,W2,W1); a.R(2,9,1,29,W3); c.Add(a);
    a=c.New(); a.B(37,8,3,31,W3,W2,W1); a.R(37,9,1,29,W3); c.Add(a);
    // awning: sloped canvas with red / cream stripes and scalloped edge
    a=c.New();
    for(int y=1;y<=10;y++){ int ins = y<8 ? Math.Max(0,(8-y)/2+1) : 1;
      for(int x=ins;x<42-ins;x++){ int k=((int)Math.Floor((x-21)*(1.0+(10-y)*0.04)+100*5+2.5)/5)%2; string col;
        if(k==0) col = y<=2?R3:(y<=6?R2:R1); else col = y<=2?P1:(y<=6?P0:P2); a.Px(x,y,col); } }
    for(int x=1;x<41;x++){ int m=(x-1)%5; int k=((x+1)/5)%2; if(m>=1&&m<=3) a.Px(x,11,((x-1)/5)%2==0?R1:P2); if(m==2) a.Px(x,12,((x-1)/5)%2==0?R0:P2); }
    a.R(1,7,40,1,OL);
    c.Add(a);
    // hanging lantern from the left of the awning
    a=c.New(); a.R(8,12,1,3,I2); a.M(6,15,".III./IyyyI/IyWyI/IoyoI/.III.","I:"+I1,"y:"+G3,"W:"+"fff6d0","o:"+G2); c.Add(a);
    // hanging herbs on the right
    a=c.New(); a.R(34,12,1,3,P2); a.M(32,15,".eEe./eEEEe/.EeE./.e.e.","e:"+E0,"E:"+E1); c.Add(a);
    c.Save(d+"/st_trader.png");

    c=new L(42,20);
    // counter, 10 px high
    a=c.New(); a.B(2,11,38,8,W3,W2,W0);
    for(int x=8;x<38;x+=7){ a.R(x,12,1,6,W1); a.R(x+1,12,1,6,W3); }
    c.Add(a);
    a=c.New(); a.B(1,9,40,3,W5,W4,W2); c.Add(a);
    // cloth hanging on the front
    a=c.New(); a.R(15,12,12,4,U1); a.R(15,12,12,1,U0); a.R(15,15,12,1,G2); a.M(15,16,"b.bb.bb.bb.b","b:"+U1); a.M(19,13,".gg./gGGg","g:"+G1,"G:"+G3); c.Add(a);
    // goods: potions on the left, coins and pouch on the right
    a=c.New(); a.M(3,2,".c./.i./iri/rRr/rRr/rrr/ddd","c:"+W4,"i:"+I3,"r:"+R2,"R:"+R3,"d:"+R0); c.Add(a);
    a=c.New(); a.M(8,4,".c./.i./iei/eEe/ddd","c:"+W4,"i:"+I3,"e:"+E1,"E:"+E2,"d:"+E0); c.Add(a);
    a=c.New(); a.M(30,6,".GG/gGGg/ggg","g:"+G1,"G:"+G3); a.M(30,6,".G./GGG/ggg","g:"+G1,"G:"+G3); c.Add(a);
    a=c.New(); a.M(35,3,".p.p./..s../.PPP./PPPPP/PPPPp/.ppp.","P:"+W4,"p:"+W2,"s:"+G2); c.Add(a);
    c.Save(d+"/st_trader_front.png");
  }

  static void Orders(string d){
    var c=new L(42,42);
    var a=c.New(); a.B(5,8,3,33,W3,W2,W1); a.R(5,9,1,31,W3); c.Add(a);
    a=c.New(); a.B(34,8,3,33,W3,W2,W1); a.R(34,9,1,31,W3); c.Add(a);
    // feet
    a=c.New(); a.B(3,38,7,3,W3,W2,W0); c.Add(a);
    a=c.New(); a.B(32,38,7,3,W3,W2,W0); c.Add(a);
    // board
    a=c.New(); a.R(3,9,36,22,W1); a.R(3,9,36,1,W4); a.R(3,10,36,1,W3); a.R(3,30,36,1,W0); a.R(3,9,1,22,W3);
    a.R(5,12,32,17,"5a3a24"); a.R(5,12,32,1,W0); a.R(5,20,32,1,W1);
    c.Add(a);
    // little shingled roof
    a=c.New(); a.R(5,3,32,1,T2); a.R(3,4,36,2,T1); a.R(1,6,40,2,M2); a.R(1,8,40,1,M1);
    for(int x=4;x<40;x+=5){ a.Px(x,6,M1); a.Px(x,7,M1); a.Px(x+2,4,M2); a.Px(x+2,5,M2); }
    a.R(5,3,32,1,T3); c.Add(a);
    // notes
    a=c.New(); a.B(7,13,9,12,P1,P0,P2); a.R(7,13,9,8,P1); a.R(9,16,5,1,W2); a.R(9,18,4,1,W2); a.R(9,20,5,1,W2); c.Add(a); c.Px(11,13,R2); c.Px(11,14,R0);
    a=c.New(); a.B(18,14,8,8,P1,P0,P2); a.M(19,15,".kkkk./kkkkkk/k.kk.k/kkkkkk/.k.k..","k:"+W1); c.Add(a); c.Px(22,14,I4);
    a=c.New(); a.B(28,12,8,11,P1,P1,P2); a.R(30,15,4,1,W2); a.R(30,17,4,1,W2); a.R(30,19,3,1,W2); c.Add(a); c.Px(31,12,R2); c.Px(31,13,R0);
    a=c.New(); a.B(17,23,9,5,P0,P0,P2); a.R(19,25,5,1,W2); c.Add(a);
    // wax seal with ribbon tails on the large note
    a=c.New(); a.M(10,22,".rrr./rRRrd/rRhRd/rrrdd/.ddd./.r.r./.r.r./.d.d.","r:"+R2,"R:"+R3,"d:"+R1,"h:"+G3); c.Add(a);
    a=c.New(); a.M(30,24,".rr./rRRd/.dd.","r:"+R2,"R:"+R3,"d:"+R1); c.Add(a);
    c.Save(d+"/st_orders.png");
  }

  static void Portal(string d){
    int W=54,H=54; var c=new L(W,H); double cx=27, cy=H-26;
    // ring of voussoir stones
    var a=c.New(); double Ri=18.0, Ro=24.0;
    for(int y=0;y<H;y++)for(int x=0;x<W;x++){
      double dx=x+0.5-cx, dy=y+0.5-cy, r=Math.Sqrt(dx*dx+dy*dy);
      if(r<Ri||r>Ro) continue; if(y>=H-6) continue;
      double ang=Math.Atan2(dx,-dy)*180/Math.PI; double seg=Math.Floor((ang+180+15)/30);
      double frac=(ang+180+15)/30-seg; double up=-dy/r; // 1 = top
      string col = up>0.45?T1:(up>-0.35?M2:M1);
      if(r>Ro-1.3) col = up>0.35?T3:(up>-0.35?T1:M1);
      else if(r<Ri+1.2) col = up>0.35?M1:(up>-0.35?T1:T2);
      if(frac*r*Math.PI/6<1.0) col = up>0?M1:S2;
      a.Px(x,y,col); }
    c.Add(a);
    // keystone
    a=c.New(); a.R(23,(int)cy-26,8,2,T3); a.R(24,(int)cy-24,6,6,T1); a.R(24,(int)cy-24,1,6,T2); a.R(29,(int)cy-24,1,6,M2); c.Add(a);
    a=c.New(); a.M(25,(int)cy-23,".VV./VWWV/VWWV/.VV.","V:"+V2,"W:"+V3); c.Over(a);
    // runes on the stones
    string[] runes={"V.V/.V./.V.","VV./.V./.VV",".V./VVV/V.V","V../VVV/..V"};
    double[] angs={-120,-85,-52,-22,22,52,85,120}; int i=0;
    a=c.New();
    foreach(double g in angs){ double t=g*Math.PI/180; int rx=(int)Math.Floor(cx+Math.Sin(t)*20.5-1.5+0.5), ry=(int)Math.Floor(cy-Math.Cos(t)*20.5-1.5+0.5);
      a.M(rx,ry,runes[i%4],"V:"+V3); i++; }
    c.Over(a);
    // steps: inner circle bottom is 9 px above floor
    a=c.New(); a.B(9,H-8,36,3,T2,M2,M1); a.Px(18,H-7,M1); a.Px(36,H-7,M1); c.Add(a);
    a=c.New(); a.B(3,H-4,48,3,T2,T1,M1); a.Px(12,H-3,M2); a.Px(27,H-3,M2); a.Px(41,H-3,M2); c.Add(a);
    a=c.New(); a.R(20,H-8,14,1,V2); a.R(24,H-8,6,1,V3); c.Over(a);
    // cracks and moss on the old stones
    a=c.New(); a.M(8,(int)cy-13,"m./mm/.m","m:"+"4f6b34"); a.M(41,(int)cy-17,"mm./.mm","m:"+"4f6b34"); a.M(4,(int)cy+3,"m/m","m:"+"3f5a2c");
    a.Px(13,(int)cy-19,M1); a.Px(14,(int)cy-18,M1); a.Px(44,(int)cy+4,S2); a.Px(45,(int)cy+5,S2); a.Px(46,(int)cy+5,S2);
    for(int k=0;k<a.p.Length;k++) if(a.p[k]!=0 && (c.p[k]==0||c.p[k]==unchecked((int)0xff14100f))) a.p[k]=0;
    c.Over(a);
    // side plinth stones with crystals
    foreach(int x in new int[]{3,45}){ a=c.New(); a.B(x,H-10,6,6,T2,M2,M1); c.Add(a);
      a=c.New(); a.M(x+1,H-17,".WV./.WV./WVVv/WVVv/WVVv/.Vv./....","W:"+V3,"V:"+V2,"v:"+V1); c.Add(a); }
    c.Save(d+"/st_portal.png");
  }
}
