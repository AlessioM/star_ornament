// Group render of the five variants. Imports exports/<name>_deployed.stl and _collapsed.stl
// (export them first, see README). show="deployed" or "both"
show="both";
V=[ // name, colour, outer radius
 ["mini_ruby","#c0392b",40], ["snow_six","#eef2f5",48], ["gold_spiral","#d4a937",56],
 ["ice_tower","#8fd3f4",50], ["grand_forest","#1f6b3a",72]];
function xpos(i)=i==0?0:xpos(i-1)+V[i-1][2]+V[i][2]+12;
mid=(xpos(len(V)-1))/2;
for(i=[0:len(V)-1]) translate([xpos(i)-mid,0,0]) color(V[i][1]) {
  import(str("../exports/",V[i][0],"_deployed.stl"));
  if(show=="both") translate([0,-2*V[i][2]-90,0]) import(str("../exports/",V[i][0],"_collapsed.stl"));
}
