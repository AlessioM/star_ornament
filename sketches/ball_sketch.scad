// SKETCH (concept only, no lock geometry yet): alternating telescoping BALL ornament.
// Rings numbered k = 1..n from the inside out (n odd). Deploying, odd rings rise and even rings
// drop: top to bottom 1 3 5 ... n ... 6 4 2 (n=5: 1 3 5 4 2). The outermost ring is the equator.
// Each ring's outer face follows a sphere; the inner face stays vertical so the rings can slide.
// Upper half: plain sphere. Lower half: the sphere would be an overhang (it widens going up), so
// each dropping ring starts at its bottom corner on the sphere and widens at 45 degrees at most:
// it stays inside the sphere and prints without supports.
//
// Why the steps: rings that touch when deployed (k and k+2) have ring k+1 between them in the
// print, so each visible step inward is at least one ring pitch plus a wall. They hook together
// with tabs through slots in ring k+1, which has gone the other way by then.

/* [Sketch] */
view="all"; // [all, collapsed, deployed, section]
n=11; // [3:2:15]
ball_radius=40;
star_points=10;
valley_ratio=0.88;
wall=2.8;      // wall of each ring at its widest (sleeve) part
min_edge=1.2;  // wall left at the thin far edge of each ring's band
gap=0.4;
sleeve=3;      // hidden overlap of each ring inside its deployed neighbour (where the hooks go)
slice=0.5;     // vertical resolution of the curved faces
cap_eye=true;

assert(n%2==1, "Use an odd ring count: the outermost ring is the equator");

R=ball_radius;
pitch=wall+gap;
COLORS=["#c0392b","#e67e22","#f1c40f","#2ecc71","#1abc9c","#3498db","#9b59b6","#e84393","#ecf0f1","#95a5a6","#d35400","#16a085","#8e44ad","#27ae60","#2980b9"];
// m = 0 (outermost, equator) .. n-1 (innermost). Ring number k = n - m.
function A(m)=R-m*pitch;                       // max outer (tip) radius of ring m
function I(m)=m==n-1?0:A(m+1)+gap;            // vertical inner face (0: solid innermost)
function side(m)=m==0?0:(m%2==0?1:-1);         // +1 rises, -1 drops

// Ball profile: radius at height z, and the height at which it has radius r on side s
function prof(z)=sqrt(max(0,R*R-z*z));
function zat(r,s)=s*sqrt(max(0,R*R-r*r));
// Far (pole-side) end of ring m's visible band, on side s
function zend(m,s)=m==n-1?R:zat(I(m)+min_edge,s<0?-1:1);
function zstart(m)=m==0?0:zend(m<=2?0:m-2,side(m)); // where the previous ring on this side ends
// Vertical extent of ring m in deployed coordinates
function zlo(m)=m==0?zend(0,-1):side(m)>0?zstart(m)-sleeve:zend(m,-1);
function zhi(m)=m==0?zend(0,1):side(m)>0?zend(m,1):zstart(m)+sleeve;
// Outer radius of ring m at height z: the sphere, capped at the ring's max radius; dropping
// rings (and the equator ring's lower half) also widen at no more than 45 degrees going up.
function rout(m,z)=let(zb=zlo(m), rb=I(m)+min_edge)
 side(m)<0||(m==0&&z<0) ? min(A(m),prof(z),rb+(z-zb)) : min(A(m),prof(z));

function star_pts(r,k,ratio)=[for(i=[0:2*k-1]) let(a=90+i*180/k,rr=r*(i%2==0?1:ratio)) [rr*cos(a),rr*sin(a)]];
module star(r) polygon(star_pts(r,star_points,valley_ratio));

// Ring m as a 3D body in deployed coordinates
module ring(m) {
 z0=zlo(m); z1=zhi(m); ns=max(1,ceil((z1-z0)/slice)); dz=(z1-z0)/ns;
 color(COLORS[(n-m-1)%len(COLORS)]) difference() {
  union() for(i=[0:ns-1]) let(za=z0+i*dz, zb=za+dz, ra=max(0.01,rout(m,za)), rb=max(0.01,rout(m,zb)))
   translate([0,0,za]) linear_extrude(dz+0.001,scale=rb/ra) star(ra);
  if(I(m)>0) translate([0,0,z0-1]) linear_extrude(z1-z0+2) star(I(m));
 }
 if(m==n-1 && cap_eye) color(COLORS[(n-m-1)%len(COLORS)]) translate([0,0,R+3]) rotate([90,0,0])
  translate([0,0,-1.5]) linear_extrude(3) difference() { star_eye(); circle(1.3,$fn=16); }
}
module star_eye() polygon(star_pts(5,5,0.45));

module ornament(deployed) for(m=[0:n-1]) translate([0,0,deployed?0:-zlo(m)]) ring(m);

// Half section (r,z) of each ring, for the profile diagram
module section(deployed) for(m=[0:n-1]) let(z0=zlo(m), z1=zhi(m), ns=max(1,ceil((z1-z0)/slice)),
  out=[for(i=[0:ns]) let(z=z0+i*(z1-z0)/ns) [rout(m,z),z]], sh=deployed?0:-z0)
 translate([0,sh]) {
  color(COLORS[(n-m-1)%len(COLORS)]) linear_extrude(1) polygon(concat([[I(m),z0]],out,[[I(m),z1]]));
  color("black") translate([(I(m)+A(m))/2,(deployed&&side(m)<0)?z0-3.2:z1+0.8,1]) linear_extrude(0.2)
   text(str(n-m),size=2.2,halign="center");
 }

echo(str("Deployed: ",round(zhi(n-1)-zlo(n-2))," mm tall ball of radius ",R,"; collapsed height ",
 round(max([for(m=[0:n-1]) zhi(m)-zlo(m)]))," mm"));
for(m=[0:n-1]) echo(str("ring ",n-m,": band ",round(zlo(m)*10)/10," .. ",round(zhi(m)*10)/10,
 ", height ",round((zhi(m)-zlo(m))*10)/10, side(m)>0?" (rises)":side(m)<0?" (drops)":" (equator)"));

sp=1.25*R;
if(view=="all") { translate([-sp,0,0]) ornament(false); translate([sp,0,0]) ornament(true); }
if(view=="collapsed") ornament(false);
if(view=="deployed") ornament(true);
if(view=="section") { translate([-R-15,0]) section(false); translate([15,0]) section(true);
 color("#bbb") translate([15,0,-1]) linear_extrude(0.5) difference() { circle(R+0.3,$fn=120); circle(R,$fn=120); translate([-2*R,-2*R]) square([2*R,4*R]); } }
