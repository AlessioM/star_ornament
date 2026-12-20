// Alternating telescoping star ball ornament, shelf lock (v3), dimensions in millimetres.
//
// v3 changes against v2 (which fell apart on the 9-ring print: only the outer pair, whose
// rings are neighbours in the print, held):
// - Guide ribs: each tab now runs tab_tip (default 4 mm) along the inner ring's body, so the
//   inner ring is held centred and straight over that length instead of pivoting on a 1.8 mm
//   tab tip with a ring pitch of free space around it.
// - Flatter catch: the faces where lips meet tabs slope at catch_angle (default 30 degrees from
//   horizontal) instead of 45, so a pull pushes the lips inward with about half the force.
//   Only the last lip_depth - clearance mm of each tab is that flat, which prints as a short
//   overhang.
// Print it collapsed, flat on the bed, without supports. Hang it by the star and pull down on
// the outer ring: the rings numbered 1..n from the inside out spread into a ball, odd rings
// rising and even rings dropping (n=5: 1 3 5 4 2 from top to bottom).
//
// How the lock works: rings that touch when deployed (k and k+2) have ring k+1 between them in
// the print. The outer ring of each such pair carries tabs that reach inward across ring k+1,
// through notches in it, and catch a lip on the inner ring. Ring k+1 moves the other way while
// deploying, so its notches slide off the tabs. The same tabs in the notches stop each ring from
// sliding out the wrong side. Rising rings catch tabs at the top of their partner, dropping rings
// catch tabs at the bottom. All catching surfaces are at 45 degrees.
//
// Radii are measured from the centre to the star's edges (the star scales without changing
// shape, so an inset of d is a uniform gap of d all round).

/* [Overall] */
// Rings, counted from the inside out (odd: the outermost ring is the equator)
ring_count=9; // [3:2:15]
// Equator radius to the star points
ball_radius=56; // [20:1:100]
// Ball height relative to its width (1 = as tall as the star points are wide)
squash=0.93; // [0.6:0.01:1.2]
star_points=10; // [5:1:14]
valley_ratio=0.88; // [0.6:0.01:0.95]
view="collapsed"; // [collapsed, deployed]
cut_away=false; // Cut the model in half to show the lock
ball_color="#c0392b"; // color
// Give each ring its own colour (preview only)
ring_colors=false;
/* [Rings] */
// Wall of each ring at its widest
wall_width=2; // [1.2:0.1:4]
// Wall left at the thin far edge of each ring's visible band
min_edge=1.2; // [0.6:0.1:3]
clearance=0.4; // [0.2:0.05:1]
/* [Lock] */
// How far the lip on each inner ring reaches out under its partner's tabs
lip_depth=2; // [0.6:0.1:2.5]
// Height of the vertical face of each lip
lip_height=0.8; // [0.4:0.1:2]
// Tabs per locked pair (a divisor of 2 x star_points keeps them on star faces)
tab_count=5; // [2:1:10]
tab_width=6; // [2:0.5:8]
// Length of each tab's tip along the inner ring (the guide)
tab_tip=4; // [0.8:0.1:8]
// Slope of the catching faces from horizontal (45 = v2)
catch_angle=30; // [10:1:45]
// Extra room above each tab inside its notch (the notch roof is a short bridge)
notch_clearance=0.5; // [0.2:0.05:1.5]
// Depth of the innermost dropping ring's stop tabs into the top cap
cap_stop=1.2; // [0.6:0.1:3]
/* [Top cap] */
// Hollow the top cap from below (saves print time and filament)
hollow_cap=false;
// Wall left around the hollow
cap_shell=2.0; // [1.2:0.1:5]
/* [Hanging star] */
eye_radius=7; // [3:0.5:15]
eye_hole_radius=1.8; // [0.7:0.1:4]
eye_thickness=3; // [1:0.5:6]
/* [Quality] */
// Vertical resolution of the curved faces
slice=0.3; // [0.1:0.05:1]

/* [Hidden] */
n=ring_count; c=clearance; L=lip_depth; lh=lip_height; W=wall_width; K=star_points;
assert(n%2==1 && n>=3, "ring_count must be odd and at least 3");
assert(L>c+0.3, "lip_depth must exceed clearance by at least 0.3 mm for the lips to catch");
// Unit star (tip radius 1) and its inradius: distance from the centre to the star's edges
SP=[for(i=[0:2*K-1]) let(a=90+i*180/K, r=i%2==0?1:valley_ratio) [r*cos(a),r*sin(a)]];
INR=let(p=SP[0],q=SP[1]) abs(p[0]*q[1]-p[1]*q[0])/norm(q-p);
function star_at(rho)=[for(p=SP) p*rho/INR];
// Ball: edge radius rE at the equator, half height Rz
rE=ball_radius*INR;
Rz=ball_radius*squash;
function sph(z)=rE*sqrt(max(0,1-pow(z/Rz,2)));
function zsph(r)=Rz*sqrt(max(0,1-pow(r/rE,2)));
// Overlap of deployed neighbours (where lips meet tabs)
TA=tan(catch_angle);
sleeve=lh+(L-c)*TA+tab_tip;
// Ring m = 0 (outermost, equator) .. n-1 (innermost, top cap); ring number k = n - m.
// Even m rise, odd m drop.
pitch=W+L+c;
function RO(m)=rE-m*pitch;                    // outer (widest) radius
function RI(m)=m==n-1?0:RO(m+1)+L+c;          // vertical sliding inner face (0: solid cap)
function ZE(m)=m==n-1?Rz:zsph(RI(m)+min_edge); // far end of the visible band (unsigned)
function zprev(m)=m<=2?ZE(0):ZE(m-2);          // where the previous ring on this side ends
function rises(m)=m%2==0;
// Vertical extent in deployed coordinates
function ZLO(m)=m==0?-ZE(0):rises(m)?zprev(m)-sleeve:-ZE(m);
function ZHI(m)=m==0?ZE(0):rises(m)?ZE(m):-zprev(m)+sleeve;
function H(m)=ZHI(m)-ZLO(m);
// Tabs. U: at the top of even ring j, catching ring j+2. D: at the bottom of ring 0 (catching
// ring 1) and of odd ring j (catching j+2, or for the innermost dropping ring, stopping the cap).
function has_U(m)=rises(m)&&m+2<n;
function has_D(m)=m==0||(!rises(m)&&m+1<n);
function tipU(m)=RO(m+2)+c;
function tipD(m)=m==0?RO(1)+c:m+2<n?RO(m+2)+c:RO(m+1)-cap_stop;
// Tab profile: from the tip, (L - c) at catch_angle, then 45 degrees out to the ring
function tabL(t)=t+L-c;
function hU(m)=RI(m)-tabL(tipU(m))+(L-c)*TA+tab_tip;
function hD(m)=RI(m)-tabL(tipD(m))+(L-c)*TA+tab_tip;
U_ANG=[for(i=[0:tab_count-1]) 90+90/K+i*360/tab_count];
D_ANG=[for(a=U_ANG) a+180/tab_count];
// Notches: odd ring j (j>0) carries ring j-1's U tabs; even ring j>0 carries ring j-1's D tabs
// The tab faces slope at 45 degrees. The flat notch floor (odd m) or roof (even m) is set
// notch_clearance away from the tab where it crosses ring m's outer edge at that height: RO(m),
// or RO(m)+lip_depth if the floor or roof is level with ring m's lip.
function notch_top_z(m)=let(z0=H(m-1)-hU(m-1)+L+c-notch_clearance) z0<=H(m)-lh-L?z0:z0-L;  // odd m: notch from here up
function notch_bot_z(m)=let(z0=hD(m-1)-L-c+notch_clearance) z0>=lh+L?z0:z0+L;             // even m>0: notch from bed up to here

for(m=[0:n-1]) echo(str("ring ",n-m,": ",m==0?"equator":rises(m)?"rises":"drops",
 ", outer ",round(RO(m)*10)/10,", inner ",round(RI(m)*10)/10,", height ",round(H(m)*10)/10,
 ", deployed ",round(ZLO(m)*10)/10," .. ",round(ZHI(m)*10)/10));
echo(str("Ball: ",round(2*ball_radius)," mm across the points, ",round(ZHI(n-1)-ZLO(n-2))," mm tall (",
 round(ZHI(n-1)-ZLO(n-2)+eye_radius*1.6)," with the star); print height ",round(max([for(m=[0:n-1]) H(m)])),
 " mm; bottom opening ",round(2*RI(n-2)*10)/10," mm"));

// Checks: every ring has room for its lips, tabs and notches
keep=1.2;
for(m=[0:n-1]) {
 assert(RO(m)>0 && (m==n-1 || RI(m)>2), str("Ball too small for ",n," rings: raise ball_radius or lower ring_count"));
 assert(H(m)>sleeve+0.5, str("Ring ",n-m," is too short: raise ball_radius or lower ring_count"));
 if(has_U(m)) assert(H(m)-hU(m)>=0, str("Ring ",n-m," is too short for its top tabs: raise ball_radius or lower ring_count"));
 if(has_D(m)) assert(hD(m)<=H(m)-keep, str("Ring ",n-m," is too short for its bottom tabs"));
 if(m>0 && !rises(m)) assert(notch_top_z(m)>=keep, str("Ring ",n-m," would be cut through by its notches: raise ball_radius or lower ring_count"));
 if(m>0 && rises(m)) assert(H(m)-notch_bot_z(m)>=keep, str("Ring ",n-m," would be cut through by its notches: raise ball_radius or lower ring_count"));
}

function qsort(a)=len(a)<=1?a:let(p=a[floor(len(a)/2)])
 concat(qsort([for(x=a) if(x<p) x]),[for(x=a) if(x==p) x],qsort([for(x=a) if(x>p) x]));
function dedupe(a)=[for(i=[0:len(a)-1]) if(i==0||a[i]-a[i-1]>1e-4) a[i]];

// Solid star frustum stack through the profile [[rho,z],...] (z ascending)
module star_stack(prof) {
 N=len(SP); nl=len(prof);
 pts=[for(l=prof) for(p=SP) [p[0]*l[0]/INR,p[1]*l[0]/INR,l[1]]];
 faces=concat([[for(j=[0:N-1]) j]],[[for(j=[N-1:-1:0]) (nl-1)*N+j]],
  [for(l=[0:nl-2]) for(j=[0:N-1]) [l*N+j,(l+1)*N+j,(l+1)*N+(j+1)%N,l*N+(j+1)%N]]);
 polyhedron(pts,faces,convexity=6);
}
module prism(rho,z0,z1) translate([0,0,z0]) linear_extrude(z1-z0) polygon(star_at(rho));
module strips(angles,w,z0,z1) for(a=angles) rotate([0,0,a]) translate([0,-w/2,z0]) cube([2*ball_radius,w,z1-z0]);

// Outer radius of ring m at local height z (0 = ring bottom)
function lip(m,z)=m==0?0:rises(m)
 ?(z<=lh?L:z<lh+L*TA?L-(z-lh)/TA:0)
 :(z>=H(m)-lh?L:z>H(m)-lh-L*TA?L-(H(m)-lh-z)/TA:0);
function outer(m,z)=let(zd=z+ZLO(m), rc=sph(ZLO(m)))
 max(0.3,(rises(m)&&(m>0||zd>=0)) ? min(RO(m),sph(zd)) : min(RO(m),sph(zd),rc+z)) + lip(m,z);
function zs(m)=let(h=H(m), ns=ceil(h/slice))
 dedupe(qsort(concat([for(i=[0:ns]) h*i/ns],[for(z=[lh,lh+L*TA,h-lh,h-lh-L*TA]) if(z>0&&z<h) z])));

module ring_body(m) {
 h=H(m);
 difference() {
  star_stack([for(z=zs(m)) [outer(m,z),z]]);
  if(m<n-1) prism(RI(m),-1,h+1);
  if(m==n-1 && hollow_cap) cap_hollow();
 }
}
// Hollow inside the top cap, open at the bottom: cap_shell inside the outer face, and never
// narrowing faster than 45 degrees going up, so its ceiling prints without supports.
// Radius at z: the smallest of (outer - cap_shell) at any height y >= z, plus (y - z).
function hollow_r(z,Z,O)=min([for(i=[0:len(Z)-1]) if(Z[i]>=z-1e-6) O[i]-cap_shell+(Z[i]-z)]);
module cap_hollow() {
 m=n-1; Z=zs(m); O=[for(z=Z) outer(m,z)-lip(m,z)];
 R=[for(z=Z) hollow_r(z,Z,O)];
 k=let(idx=[for(i=[0:len(R)-1]) if(R[i]<=0.05) i]) len(idx)>0?idx[0]:len(R); // samples below the apex
 if(k>1) {
  apex=Z[k-1]+R[k-1];            // where the 45-degree roof closes
  star_stack(concat([[R[0],-1]],[for(i=[0:k-1]) [R[i],Z[i]]],[[0.01,min(apex,Z[len(Z)-1]-cap_shell)]]));
 }
}
module tabs(m) {
 h=H(m);
 if(has_U(m)) let(z0=h-hU(m), t=tipU(m)) intersection() {
  strips(U_ANG,tab_width,z0-1,h+1);
  difference() {
   prism(RI(m)+min_edge/2,z0,h);
   let(tl=tabL(t), z1=z0+RI(m)-tl) star_stack([[RI(m),z0-1],[RI(m),z0],[tl,z1],[t,z1+(L-c)*TA],[t,h+1]]);
  }
 }
 if(has_D(m)) let(t=tipD(m)) intersection() {
  strips(D_ANG,tab_width,-1,hD(m)+1);
  difference() {
   prism(RI(m)+min_edge/2,0,hD(m));
   let(tl=tabL(t), z1=tab_tip+(L-c)*TA) star_stack([[t,-1],[t,tab_tip],[tl,z1],[RI(m),hD(m)],[RI(m),hD(m)+1]]);
  }
 }
}
module notches(m) {
 w=tab_width+2*c;
 if(m>0 && !rises(m)) strips(U_ANG,w,notch_top_z(m),H(m)+1);
 if(m>0 && rises(m)) {
  // The solid top cap only needs the notches at its rim, where the stop tabs reach in
  if(m==n-1 && !hollow_cap) difference() {
   strips(D_ANG,w,-1,notch_bot_z(m));
   prism(tipD(m-1)-c,-2,notch_bot_z(m)+1);
  }
  else strips(D_ANG,w,-1,notch_bot_z(m));
 }
}
module eye() {
 star_eye=[for(i=[0:9]) let(a=90+i*36, r=i%2==0?eye_radius:eye_radius*0.5) [r*cos(a),r*sin(a)]];
 translate([0,0,H(n-1)+eye_radius*0.55]) rotate([90,0,0]) linear_extrude(eye_thickness,center=true)
  difference() { polygon(star_eye); translate([0,eye_radius*0.2]) circle(eye_hole_radius,$fn=24); }
}
PALETTE=["#c0392b","#e67e22","#f1c40f","#2ecc71","#1abc9c","#3498db","#9b59b6","#e84393","#ecf0f1","#95a5a6","#d35400","#16a085","#8e44ad","#27ae60","#2980b9"];
// Ring m in its own print coordinates (bottom on the bed)
module ring(m) color(ring_colors?PALETTE[(n-m-1)%len(PALETTE)]:ball_color) difference() {
 union() { ring_body(m); tabs(m); if(m==n-1) eye(); }
 notches(m);
}
module ornament() for(m=[0:n-1]) translate([0,0,view=="deployed"?ZLO(m):0]) ring(m);

// --- top level ---
if(cut_away) difference() { ornament(); translate([-2*ball_radius,0,-3*ball_radius]) cube(6*ball_radius); }
else ornament();
