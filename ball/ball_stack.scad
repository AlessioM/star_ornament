// Stacked telescoping ball ornament (v3), dimensions in millimetres.
//
// The ball is two telescopes that share the equator ring: the top half (rings that rise) is
// printed standing on the bottom half (rings that drop), each top ring on its matching bottom
// ring with a one-layer air gap between them. After printing, pull the cap away from the
// bottom pole once to break the two halves apart along that gap, then hang it by the star.
//
// Every ring locks only to the ring right next to it in the print, with full 360-degree lips
// (an inward lip on the outer ring catches an outward lip on the inner ring), the same lock
// that held on the 3-ring test print and on the outer pair of the 9-ring print.
//
// lock = "lip":   gravity holds it open; lay it down or push to collapse it.
// lock = "click": three small bumps per joint that each lip snaps past at the end of its
//                 travel, so the ball clicks open, stays rigid, and needs a firm push to
//                 collapse.
//
// Print with 0.2 mm layers (the release gap is one layer), no supports.

/* [Overall] */
// Rings on each side of the equator (total rings = 2 x this + 1)
rings_per_side=6; // [1:1:10]
// Equator radius (to the star points, or of the circle)
ball_radius=45; // [20:1:100]
// Ball height relative to its width
squash=0.93; // [0.6:0.01:1.2]
shape="circle"; // [circle, star]
star_points=10; // [5:1:14]
valley_ratio=0.88; // [0.6:0.01:0.95]
lock="lip"; // [lip, click]
view="print"; // [print, deployed]
cut_away=false;
ball_color="#c0392b"; // color
ring_colors=false;
/* [Rings] */
wall_width=2; // [1.2:0.1:4]
// Wall of the equator ring at its waist; it is thick so that the equator is tall enough to
// hold ring 1 of both halves (0: automatic, the thinnest that works)
equator_wall=0; // [0:0.1:10]
// Wall left at the thin far edge of each ring's band
min_edge=1.2; // [0.6:0.1:3]
clearance=0.4; // [0.2:0.05:1]
// Air gap between the two halves (one layer)
release_gap=0.2; // [0.1:0.05:0.4]
/* [Lock] */
lip_depth=2; // [1:0.1:3]
// Vertical face of the outward lip on each inner ring
lip_height=0.8; // [0.4:0.1:2]
// Vertical face of the inward collar on each outer ring (longer = less wobble)
collar_height=2.5; // [0.6:0.1:6]
// click: how far each bump reaches into the path of the lip
click_depth=0.3; // [0.1:0.05:0.8]
click_count=3; // [2:1:6]
click_width=8; // [3:0.5:15]
/* [Poles] */
// Radius of the flat at the top pole (under the star)
top_pole_radius=8; // [3:0.5:30]
// Radius of the flat at the bottom pole, the print foot (0: automatic, the smallest that
// leaves the top cap, printed standing on the bottom pole, room to rise)
bottom_pole_radius=0; // [0:0.5:30]
hollow_poles=true;
pole_shell=2; // [1.2:0.1:4]
/* [Hanging star] */
eye_radius=7; // [3:0.5:15]
eye_hole_radius=1.8; // [0.7:0.1:4]
eye_thickness=3; // [1:0.5:6]
/* [Quality] */
slice=0.3; // [0.1:0.05:1]
circle_segments=96; // [24:4:256]

/* [Hidden] */
s=rings_per_side; c=clearance; L=lip_depth; lh=lip_height; ch=collar_height; W=wall_width;
g=release_gap; K=star_points; me=min_edge;
CLICK=lock=="click";
assert(L>c+0.4, "lip_depth must exceed clearance by at least 0.4 mm");
// Unit shape with inradius INR (distance to the edges); circles use a fine polygon
SP=shape=="star"
 ? [for(i=[0:2*K-1]) let(a=90+i*180/K, r=i%2==0?1:valley_ratio) [r*cos(a),r*sin(a)]]
 : [for(i=[0:circle_segments-1]) let(a=i*360/circle_segments) [cos(a),sin(a)]];
INR=let(p=SP[0],q=SP[1]) abs(p[0]*q[1]-p[1]*q[0])/norm(q-p);
function shape_at(rho)=[for(p=SP) p*rho/INR];
rE=ball_radius*INR;
Rz=ball_radius*squash;
function sph(z)=rE*sqrt(max(0,1-pow(z/Rz,2)));
function zsph(r)=Rz*sqrt(max(0,1-pow(r/rE,2)));

sleeve=ch+lh+L-c;  // overlap of deployed neighbours
// Click bumps, measured from the outer ring's far end (u): when deployed, the inner ring's end
// face sits at u = sleeve, so its lip's outer corner is there. Each bump's 45-degree holding
// face meets the lip's corner just past that, after a ramp the lip snaps over.
bump_crest=sleeve+click_depth+0.4;       // far edge of the bump's flat crest
bump_ramp=2*(c+click_depth);             // entry ramp length
bump_zone=bump_crest+bump_ramp;          // how far from the far end the bumps reach
// Room each lip needs between where it is printed and where it locks: it must start clear of
// the bumps it will snap past (j: the inner ring of the pair)
function margin(j)=CLICK&&j<s?bump_zone-sleeve+0.3:0.3;

// Equator wall: thick enough that the equator is tall enough to hold ring 1 of both halves
function rise1(ew)=let(e0=zsph(rE-ew+me), z1=zsph(rE-ew-L-c-W+me)) 3*e0-z1-2*sleeve-g;
EW=equator_wall>0?equator_wall:let(ok=[for(w=[2:0.1:10]) if(s==1||rise1(w)>=margin(1)+0.3) w]) len(ok)>0?ok[0]:10;

// Radii: ring 0 is the equator, rings 1..s go toward the poles on both sides
function RO(j)=j==0?rE:RI(j-1)-L-c;
function RI(j)=j==0?rE-EW:j==s?0:RO(j)-W;
// Far end of each ring (unsigned height)
function ZE(j,sd=1)=j==s?zsph(sd>0?top_pole_radius:BPR):zsph(RI(j)+me);
E0=ZE(0);
function H(j,sd=1)=j==0?2*E0:ZE(j,sd)-ZE(j-1)+sleeve;
function ZB(j)=ZE(j-1)-sleeve;  // deployed bottom of top ring j (mirrored for bottom ring j)

// Travel: each top ring rises, each bottom ring drops this far to its locked place
function rise(j)=A(j)-H(j,-1);
function A(j)=j==1?2*E0-sleeve-g:H(j-1,1)-sleeve+H(j-1,-1);
function drop(j)=H(j,-1)-sleeve;
function rsph(z)=rE*sqrt(max(0,1-pow(z/Rz,2)));
// Bottom flat: the bottom pole is printed with its sides no flatter than 45 degrees, so its flat
// must be wide enough to reach full width before the lip; and the pole must be short enough
// for the top cap printed on it to have room to rise
function bpr_ok(r)=zsph(r)<=A(s)-margin(s)+ZE(s-1)-sleeve && r+zsph(r)-ZE(s-1)>=RO(s)+0.5;
BPR=bottom_pole_radius>0?bottom_pole_radius:
 let(ok=[for(r=[top_pole_radius:0.25:RO(s)-1]) if(bpr_ok(r)) r]) len(ok)>0?ok[0]:RO(s)-1;

for(j=[0:s]) echo(str("ring ",j==0?"equator":str(j),": outer ",round(RO(j)*10)/10,
 ", inner ",round(RI(j)*10)/10,", height ",round(H(j)*10)/10,j==s?str(" (top), ",round(H(j,-1)*10)/10," (bottom)"):"",
 j>0?str(", top ring rises ",round(rise(j)*10)/10):""));
echo(str("Equator wall ",EW," mm"));
echo(str("Ball: ",round(2*ball_radius)," mm wide, ",round(ZE(s,1)+ZE(s,-1))," mm tall (",
 round(ZE(s,1)+ZE(s,-1)+eye_radius*1.6)," with the star); print height ",
 round(max(concat([H(0)],[for(j=[1:s]) H(j,1)+H(j,-1)+g]))),
 " mm; ",2*s+1," rings; bottom flat ",round(2*BPR)," mm across"));

for(j=[1:s]) {
 assert(RO(j)>0 && (j==s || RI(j)>2), str("Ball too small for ",s," rings per side: raise ball_radius or lower rings_per_side"));
 assert(max(top_pole_radius,BPR)<RO(s)-1, str("The pole flats (",top_pole_radius,", ",BPR,") must be smaller than the innermost ring: raise ball_radius or rings_per_side"));
 assert(ZB(j)>0, str("Ring ",j," starts below the equator: lower collar_height or raise ball_radius"));
 assert(rise(j)>=margin(j), str("Ring ",j," of the top half has no room to rise (",rise(j),
  " < ",margin(j),"): raise equator_wall, lower rings_per_side or collar_height"));
 if(j==s) assert(BPR+ZE(s,-1)-ZE(s-1)>=RO(s)+0.3, "The bottom pole cannot reach its lip at 45 degrees: raise bottom_pole_radius (or set it to 0)");
 assert(drop(j)>=margin(j), str("Ring ",j," of the bottom half is too short for its lips: raise ball_radius or lower rings_per_side"));
}

function qsort(a)=len(a)<=1?a:let(p=a[floor(len(a)/2)])
 concat(qsort([for(x=a) if(x<p) x]),[for(x=a) if(x==p) x],qsort([for(x=a) if(x>p) x]));
function dedupe(a)=[for(i=[0:len(a)-1]) if(i==0||a[i]-a[i-1]>1e-4) a[i]];

module stack(prof) {
 N=len(SP); nl=len(prof);
 pts=[for(l=prof) for(p=SP) [p[0]*l[0]/INR,p[1]*l[0]/INR,l[1]]];
 faces=concat([[for(k=[0:N-1]) k]],[[for(k=[N-1:-1:0]) (nl-1)*N+k]],
  [for(l=[0:nl-2]) for(k=[0:N-1]) [l*N+k,(l+1)*N+k,(l+1)*N+(k+1)%N,l*N+(k+1)%N]]);
 polyhedron(pts,faces,convexity=6);
}
module strips(angles,w,z0,z1) for(a=angles) rotate([0,0,a]) translate([0,-w/2,z0]) cube([2*ball_radius,w,z1-z0]);

// sd = +1: top ring (rises), -1: bottom ring (drops); the equator (j = 0) spans both
function zd(j,sd,z)=j==0?z-E0:sd>0?ZB(j)+z:z-ZE(j,sd);
// Outward lip on rings 1..s at the end facing the equator
function olip(j,sd,z)=j==0?0:let(u=sd>0?z:H(j,sd)-z) u<=lh?L:u<lh+L?L-(u-lh):0;
// Inward collar at the far end of rings 0..s-1 (both ends for the equator)
function ilip1(u)=u<=ch?L:u<ch+L?L-(u-ch):0;  // u = distance from the far end
function ilip(j,sd,z)=j==s?0:j==0?max(ilip1(z),ilip1(H(0)-z)):sd>0?ilip1(H(j,sd)-z):ilip1(z);
function base_r(j,sd,z)=let(d=zd(j,sd,z), r0=sph(zd(j,sd,0)))
 (d>=0||(j>0&&sd>0)) ? min(RO(j),sph(d)) : min(RO(j),sph(d),r0+z);
function outer(j,sd,z)=max(0.3,base_r(j,sd,z))+olip(j,sd,z);
function inner(j,sd,z)=RI(j)-ilip(j,sd,z);
function zs(j,sd)=let(h=H(j,sd), ns=ceil(h/slice))
 dedupe(qsort(concat([for(i=[0:ns]) h*i/ns],
  [for(z=[lh,lh+L,h-lh,h-lh-L,ch,ch+L,h-ch,h-ch-L]) if(z>0&&z<h) z])));

module ring_body(j,sd) {
 Z=zs(j,sd);
 difference() {
  stack([for(z=Z) [outer(j,sd,z),z]]);
  if(j<s) stack(concat([[inner(j,sd,0),-1]],[for(z=Z) [inner(j,sd,z),z]],[[inner(j,sd,H(j,sd)),H(j,sd)+1]]));
  if(j==s && hollow_poles) pole_hollow(j,sd);
 }
}
// Closed hollow inside the pole pieces: pole_shell inside the outer face, floor of pole_shell,
// and a roof that never narrows faster than 45 degrees, so it prints without supports
function hollow_r(z,Z,O)=min([for(i=[0:len(Z)-1]) if(Z[i]>=z-1e-6) O[i]-pole_shell+(Z[i]-z)]);
module pole_hollow(j,sd) {
 Z=[for(z=zs(j,sd)) if(z>=pole_shell) z]; O=[for(z=Z) base_r(j,sd,z)];
 R=[for(z=Z) hollow_r(z,Z,O)];
 k=let(idx=[for(i=[0:len(R)-1]) if(R[i]<=0.05) i]) len(idx)>0?idx[0]:len(R);
 if(k>1) {
  apex=Z[k-1]+R[k-1];
  stack(concat([for(i=[0:k-1]) [R[i],Z[i]]],[[0.01,min(apex,H(j,sd)-pole_shell)]]));
 }
}
// Click bumps on the inner face of ring j (catching ring j+1), at its far end(s)
CLICK_ANG=[for(i=[0:click_count-1]) 90+i*360/click_count];
module bumps_at(j,sd,far_is_top) {
 h=H(j,sd); r=RI(j); p=c+click_depth;
 // profile against u (distance from the far end): wall, 45 degree holding face, crest, ramp, wall
 prof=[[r+0.01,-1],[r+0.01,bump_crest-0.3-p],[r-p,bump_crest-0.3],[r-p,bump_crest],
  [r+0.01,bump_crest+bump_ramp],[r+0.01,bump_zone+1]];
 intersection() {
  strips(CLICK_ANG,click_width,-1,h+1);
  difference() {
   translate([0,0,far_is_top?h-bump_zone:0]) linear_extrude(bump_zone) polygon(shape_at(r+0.5));
   stack([for(q=far_is_top?[for(i=[len(prof)-1:-1:0]) prof[i]]:prof) [q[0],far_is_top?h-q[1]:q[1]]]);
  }
 }
}
// (none on the pair that holds the cap, which carries the least and has the least travel)
module bumps(j,sd) if(CLICK && j<s-1) {
 if(j==0) { bumps_at(0,1,true); bumps_at(0,1,false); }
 else bumps_at(j,sd,sd>0);
}
module eye(j) {
 star_eye=[for(i=[0:9]) let(a=90+i*36, r=i%2==0?eye_radius:eye_radius*0.5) [r*cos(a),r*sin(a)]];
 translate([0,0,H(j,1)+eye_radius*0.55]) rotate([90,0,0]) linear_extrude(eye_thickness,center=true)
  difference() { polygon(star_eye); translate([0,eye_radius*0.2]) circle(eye_hole_radius,$fn=24); }
}
PALETTE=["#c0392b","#e67e22","#f1c40f","#2ecc71","#1abc9c","#3498db","#9b59b6","#e84393","#ecf0f1","#95a5a6"];
module ring(j,sd) color(ring_colors?PALETTE[(j*2+(sd>0?0:1))%len(PALETTE)]:ball_color) union() {
 ring_body(j,sd); bumps(j,sd);
 if(j==s && sd>0) eye(j);
}
// Where each ring sits: in the print, or deployed
function place(j,sd)=view=="deployed"
 ? (j==0?-E0:sd>0?ZB(j):-ZE(j,sd))
 : (j==0||sd<0?0:H(j,-1)+g);
module ornament() {
 translate([0,0,place(0,1)]) ring(0,1);
 for(j=[1:s]) for(sd=[1,-1]) translate([0,0,place(j,sd)]) ring(j,sd);
}

// --- top level ---
if(cut_away) difference() { ornament(); translate([-2*ball_radius,0,-3*ball_radius]) cube(6*ball_radius); }
else ornament();
