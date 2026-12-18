// Star tree ornament, dimensions estimated in millimeters.
// Print-in-place telescoping: print it collapsed, pull the hanging eye up to deploy.
/* [Overall] */
outer_radius=60; // [30:1:100]
tier_height=17.5; // [5:0.5:25]
ring_count=7; // [2:1:10]
star_points=10; // [5:1:14]
valley_ratio=0.72; // [0.55:0.01:0.9]
view="collapsed"; // [collapsed, deployed]
cut_away=true; // Cut the model in half to show the lock profile
/* [Details] */
wall_width=2.8; // [1:0.1:5]
clearance=0.4; // [0.2:0.05:1]
edge_chamfer=0.5; // [0.1:0.05:1]
center_point_height=12; // [3:1:25]
/* [Telescoping lock] */
// How far each lip reaches over the neighbouring ring's lip
lip_depth=1.2; // [0.6:0.1:2.5]
// Height of the flat face of each lip
lip_height=0.8; // [0.4:0.1:2]
// Snap bumps per ring that hold it extended (0 = none)
detent_count=4; // [0:1:10]
// How far each bump overlaps the ring above it while snapping past
detent_interference=0.25; // [0:0.05:0.6]
detent_length=4; // [1:0.5:10]
/* [Star hanging eye] */
eye_radius=6; // [3:0.5:12]
eye_hole_radius=1.5; // [0.7:0.1:3]
eye_thickness=3; // [1:0.5:6]
eye_fillet=0.5; // [0.1:0.1:1]
quality=32; // [16:4:80]
$fn=quality;

pitch=wall_width+clearance;
H=tier_height;
L=lip_depth;
lh=lip_height;
c=min(edge_chamfer,wall_width/3,tier_height/4,eye_thickness/4,lip_height/2);
// Outward lip on each piece sits this high, leaving room for the ridge below it.
lip_z=lh+clearance/2;
// How far each piece rises when deployed: until its lip seats under the top lip of the ring outside it.
deployed_step=H-3*lh-2*L+clearance/2;
// Detent bump: once deployed, its lower 45 degree flank sits 0.1 mm above the outer
// ring's top chamfer, so the piece cannot drop back without snapping past it.
bump_h=clearance+detent_interference;
bump_flat=0.4;
bump_z=H-deployed_step-c-clearance+0.1;
echo(deployed_step=deployed_step, deployed_height=ring_count*deployed_step+H+center_point_height);

assert(clearance>0 && wall_width>2*c);
assert(L>clearance+0.2, "lip_depth must exceed clearance for the lips to catch");
assert(wall_width-L>=1, "wall_width - lip_depth must leave at least 1 mm of wall");
assert(lh>clearance && lh>c, "lip_height must exceed clearance and edge_chamfer");
assert(lh+L<=H-lh-L, "tier_height too small for the lips");
assert(bump_z>=lip_z+L+lh && bump_z+2*bump_h+bump_flat+0.3<H-lh-L, "tier_height too small for the detent");
assert(eye_hole_radius+eye_fillet<eye_radius*0.5);

// Star outline and its exact inward offsets (same result as offset(delta=-d)).
function star_pts(r,n,ratio)=[for(i=[0:2*n-1]) let(a=90+i*180/n,rr=r*(i%2==0?1:ratio)) [rr*cos(a),rr*sin(a)]];
P=star_pts(outer_radius,star_points,valley_ratio);
NP=len(P);
function left_normal(p,q)=let(e=(q-p)/norm(q-p)) [-e[1],e[0]];
MT=[for(k=[0:NP-1]) let(a=left_normal(P[(k+NP-1)%NP],P[k]),b=left_normal(P[k],P[(k+1)%NP])) (a+b)/(1+a*b)];
function off_pt(k,d)=P[k%NP]+d*MT[k%NP];
function outline_ok(d)=min([for(k=[0:NP-1]) (P[(k+1)%NP]-P[k])*(off_pt(k+1,d)-off_pt(k,d))])>0;
assert(outline_ok(ring_count*pitch+wall_width), "Star too small for this many rings: lower ring_count or wall_width");

module star2d(r,n,ratio) { polygon(star_pts(r,n,ratio)); }
module inset_star(d) { offset(delta=-d) star2d(outer_radius,star_points,valley_ratio); }

// Sweep a closed cross-section [[inset, z], ...] all the way round the star outline.
module star_sweep(prof) {
 M=len(prof);
 polyhedron(
  points=[for(k=[0:NP-1]) for(j=[0:M-1]) let(q=off_pt(k,prof[j][0])) [q[0],q[1],prof[j][1]]],
  faces=[for(k=[0:NP-1]) for(j=[0:M-1]) let(k1=(k+1)%NP,j1=(j+1)%M) [k*M+j,k*M+j1,k1*M+j1,k1*M+j]],
  convexity=10);
}

// Outer face of a piece whose nominal outer inset is a.
// Plain (outermost ring): straight wall. Otherwise: inset by L, with an outward V-lip
// that is trapped between the outer ring's bottom ridge and its top lip.
function outer_side(a,plain)=plain
 ? [[a+c,0],[a,c],[a,H-c],[a+c,H]]
 : [[a+L+c,0],[a+L,c],[a+L,lip_z],[a,lip_z+L],[a,lip_z+L+lh],[a+L,lip_z+2*L+lh],[a+L,H-c],[a+L+c,H]];
// Inner face (top to bottom) of a ring whose wall ends at inset b:
// a top lip that stops the inner piece rising further, and a bottom ridge that stops it dropping out.
function inner_side(b)=
 [[b+L-c,H],[b+L,H-c],[b+L,H-lh],[b,H-lh-L],[b,lh+L],[b+L,lh],[b+L,c],[b+L-c,0]];

module detent_bump(a_s,k) {
 // a_s: inset of the piece's outer face above its lip. Bump points outward, 45 degree flanks.
 prof=[[a_s+0.3,bump_z-0.3],[a_s-bump_h,bump_z+bump_h],[a_s-bump_h,bump_z+bump_h+bump_flat],[a_s+0.3,bump_z+2*bump_h+bump_flat+0.3]];
 len_k=norm(off_pt(k+1,a_s)-off_pt(k,a_s));
 t0=0.5-detent_length/(2*len_k);
 t1=0.5+detent_length/(2*len_k);
 function pt(t,p)=let(q=off_pt(k,p[0])*(1-t)+off_pt(k+1,p[0])*t) [q[0],q[1],p[1]];
 polyhedron(
  points=concat([for(p=prof) pt(t0,p)],[for(p=prof) pt(t1,p)]),
  faces=[[3,2,1,0],[4,5,6,7],[1,5,4,0],[2,6,5,1],[3,7,6,2],[0,4,7,3]]);
}
module detents(a_s) {
 if(detent_count>0) for(j=[0:detent_count-1]) detent_bump(a_s,floor(j*NP/detent_count));
}

module tier(i) {
 a=i*pitch;
 star_sweep(concat(outer_side(a,i==0),inner_side(a+wall_width)));
 if(i>0) detents(a+L);
}
module center_piece() {
 a=ring_count*pitch;
 b=a+wall_width;
 star_sweep(concat(outer_side(a,false),[[b,H],[b,0]]));
 linear_extrude(height=H,convexity=10) inset_star(b-0.1);
 detents(a+L);
 translate([0,0,H-c-0.05])
  linear_extrude(height=center_point_height+c,scale=0.06,convexity=10)
   inset_star(a+L+c);
}

module bevel_kernel(r) {
 hull() { cylinder(h=r,r1=r,r2=0); mirror([0,0,1]) cylinder(h=r,r1=r,r2=0); }
}
module beveled_extrusion(h,bevel) {
 translate([0,0,bevel]) minkowski() {
  linear_extrude(height=h-2*bevel,convexity=10) offset(delta=-bevel) children();
  bevel_kernel(bevel);
 }
}
module eye_shape() {
 difference() {
  offset(r=eye_fillet) offset(delta=-eye_fillet) star2d(eye_radius,5,0.52);
  circle(r=eye_hole_radius);
 }
}
module eye() {
 translate([0,0,tier_height+center_point_height+eye_radius*0.35])
  rotate([90,0,0]) translate([0,0,-eye_thickness/2])
   beveled_extrusion(eye_thickness,c) eye_shape();
}

module ornament() {
 step=view=="deployed"?deployed_step:0;
 for(i=[0:ring_count-1]) translate([0,0,i*step]) tier(i);
 translate([0,0,ring_count*step]) { center_piece(); eye(); }
}

if(cut_away)
 difference() {
  ornament();
  translate([-2*outer_radius,0,-1]) cube([4*outer_radius,2*outer_radius,ring_count*H+H+center_point_height+4*eye_radius]);
 }
else ornament();
