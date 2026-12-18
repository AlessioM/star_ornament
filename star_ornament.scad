// Star tree ornament, dimensions estimated in millimeters.
// Print-in-place telescoping: print it collapsed, pull the hanging eye up to deploy.
/* [Overall] */
// Degrees the deployed tree turns from bottom to top (0 = straight). Every piece gets the same
// screw-shaped twist, so the rings turn a little as they slide out.
twist=90; // [-180:5:180]
outer_radius=60; // [30:1:100]
tier_height=15.5; // [5:0.5:25]
ring_count=8; // [2:1:10]
star_points=10; // [5:1:14]
valley_ratio=0.85; // [0.55:0.01:0.9]
view="collapsed"; // [collapsed, deployed]
cut_away=false; // Cut the model in half to show the lock profile
// Display colour (preview and render only; STL files carry no colour)
tree_color="#5cbf5a"; // color
/* [Details] */
wall_width=2.8; // [1:0.1:5]
// Inward lean of each tier's outer face, in degrees. Walls are thickened automatically to allow it.
wall_lean=8; // [0:0.5:15]
// Extra step width on the outermost tier, shrinking to 0 at the top tier: makes the tree
// steeper towards the top. The outer rings get a wider gap and deeper lips to match.
step_taper=2; // [0:0.1:4]
clearance=0.4; // [0.2:0.05:1]
edge_chamfer=0.5; // [0.1:0.05:1]
// Chamfer cut across each star point, measured along each edge from the point (0 = sharp)
star_tip_chamfer=0.8; // [0:0.1:3]
center_point_height=15; // [3:1:45]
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
/* [Organic rings] */
// Extra height of the wavy crest on top of each ring (0 = flat tops)
wave_amplitude=7; // [0:0.5:10]
// Lowest crest height above the ring top
wave_min=0.8; // [0:0.1:3]
// Main waves around each ring
wave_count=3; // [1:1:8]
// Change to get a different random pattern
wave_seed=11; // [0:1:100]
/* [Ornament cut-outs] */
cutouts=true;
// Teardrops point upward (45 degree sides, which also print cleanly); round gives circles
cutout_shape="tear"; // [tear, round]
// Chance that a wall face gets a bauble
cutout_density=0.5; // [0:0.05:1]
cutout_min_radius=1.5; // [1:0.1:4]
cutout_max_radius=3; // [1:0.1:6]
// 45 degree chamfer on both ends of each hole (0 = none)
cutout_chamfer=0.6; // [0:0.1:1.5]
// Change to get a different random layout
cutout_seed=5; // [0:1:100]
/* [Center piece] */
hollow_center=true;
// Shell thickness around the hollow, measured from the centre piece's outer face
center_shell=2.4; // [1.2:0.2:5]
// Star steps stacked on top of the centre piece, like a small deployed tree
center_steps=2; // [1:1:6]
// Tip radius of the top step (the hanging eye sits on it)
center_top_radius=3.5; // [2:0.5:15]
// Wavy rims on the centre piece steps, like the rings
center_rims=true;
/* [Star hanging eye] */
eye_radius=6; // [3:0.5:12]
eye_hole_radius=1.5; // [0.7:0.1:3]
eye_thickness=3; // [1:0.5:6]
eye_fillet=0.5; // [0.1:0.1:1]
quality=32; // [16:4:80]

/* [Hidden] */
// Everything below is derived from the settings above
$fn=quality;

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
// Wall lean: the outer face tilts inward from just above the snap bumps (z_lean) to the top.
// The inner face stays vertical so the rings still slide, which makes the wall thinner
// towards the top; W is the wall width needed to keep min_top of wall at the top.
sl=tan(wall_lean);
z_lean=bump_z+2*bump_h+bump_flat+0.5;
min_top=2*c+0.2;
W=max(wall_width,L+min_top+sl*(H-z_lean),min_top+sl*(H-c));
pitch=W+clearance;
// Extra gap between ring i and the piece inside it, and each ring's inset from the outside
function gap_extra(i)=ring_count>1?step_taper*max(0,ring_count-1-i)/(ring_count-1):0;
function ring_a(i)=i<=0?0:ring_a(i-1)+pitch+gap_extra(i-1);
function lean(z,z0)=sl*max(0,z-z0);
echo(wall_lean=wall_lean, effective_wall_width=W);
echo(deployed_step=deployed_step, deployed_height=ring_count*deployed_step+H+center_point_height);
// Twist: everything is mapped by (x,y,z) -> (x,y rotated by tau*z, z). Sliding a piece up by s
// then means turning it by tau*s, and all fits and stops stay exactly as in the straight design.
tau=twist/(ring_count*deployed_step+H+center_point_height); // degrees per mm
function tw(p)=let(a=tau*p[2]) [p[0]*cos(a)-p[1]*sin(a),p[0]*sin(a)+p[1]*cos(a),p[2]];
tw_dz=0.75; // longest vertical step between twisted vertices
// Insert points so no segment of a closed profile [[inset,z],...] rises more than tw_dz
function refine(prof)=tau==0?prof:[for(j=[0:len(prof)-1]) let(p=prof[j],q=prof[(j+1)%len(prof)],
  n=max(1,ceil(abs(q[1]-p[1])/tw_dz))) for(t=[0:n-1]) p+(q-p)*t/n];
function tw_slices(h)=tau==0?1:max(1,ceil(h/tw_dz));
if(twist!=0) echo(str("twist: ",round(tau*deployed_step*10)/10," degrees per tier"));

assert(clearance>0 && wall_width>2*c);
assert(L>clearance+0.2, "lip_depth must exceed clearance for the lips to catch");
assert(wall_width-L>=1, "wall_width - lip_depth must leave at least 1 mm of wall");
assert(lh>clearance && lh>c, "lip_height must exceed clearance and edge_chamfer");
assert(lh+L<=H-lh-L, "tier_height too small for the lips");
assert(bump_z>=lip_z+L+lh && bump_z+2*bump_h+bump_flat+0.3<H-lh-L, "tier_height too small for the detent");
assert(eye_hole_radius+eye_fillet<eye_radius*0.5);

// Star outline and its exact inward offsets (same result as offset(delta=-d)).
function star_pts(r,n,ratio)=[for(i=[0:2*n-1]) let(a=90+i*180/n,rr=r*(i%2==0?1:ratio)) [rr*cos(a),rr*sin(a)]];
P0=star_pts(outer_radius,star_points,valley_ratio);
NP0=len(P0);
function left_normal(p,q)=let(e=(q-p)/norm(q-p)) [-e[1],e[0]];
MT0=[for(k=[0:NP0-1]) let(a=left_normal(P0[(k+NP0-1)%NP0],P0[k]),b=left_normal(P0[k],P0[(k+1)%NP0])) (a+b)/(1+a*b)];
// Chamfered outline: each star point (even index) becomes two points star_tip_chamfer along
// its edges. Both move inward with the tip's miter, so every inset keeps the same chamfer
// and neighbouring rings stay at least clearance apart across it.
tc=star_tip_chamfer;
function unit(v)=v/norm(v);
P=[for(k=[0:NP0-1]) let(u_in=unit(P0[k]-P0[(k+NP0-1)%NP0]),u_out=unit(P0[(k+1)%NP0]-P0[k]))
   each (k%2==0 && tc>0 ? [P0[k]-tc*u_in,P0[k]+tc*u_out] : [P0[k]])];
MT=[for(k=[0:NP0-1]) each (k%2==0 && tc>0 ? [MT0[k],MT0[k]] : [MT0[k]])];
NP=len(P);
// Indices of the real star edges (not the short chamfer flats)
IS_REAL=[for(k=[0:NP0-1]) each (k%2==0 && tc>0 ? [false,true] : [true])];
RE=[for(j=[0:NP-1]) if(IS_REAL[j]) j];
function off_pt(k,d)=P[k%NP]+d*MT[k%NP];
function edge_pt(k,t,d)=off_pt(k,d)*(1-t)+off_pt(k+1,d)*t;
function outline_ok(d)=min([for(k=[0:NP-1]) (P[(k+1)%NP]-P[k])*(off_pt(k+1,d)-off_pt(k,d))])>0;
assert(lh+L+step_taper<=H-lh-L-step_taper, "tier_height too small for step_taper");
assert(outline_ok(ring_a(ring_count)+W), "Star too small for this many rings: lower ring_count, wall_width or wall_lean");

module star2d(r,n,ratio) { polygon(star_pts(r,n,ratio)); }
module inset_star(d) { polygon([for(k=[0:NP-1]) off_pt(k,d)]); }

// Sweep a closed cross-section [[inset, z], ...] all the way round the star outline.
// When twisted, each star edge is split into pieces no longer than tw_dl so the flat triangles
// stay within a few microns of the true twisted surface.
tw_dl=1;
EDGE_N=[for(k=[0:NP-1]) tau==0?1:max(1,ceil(norm(P[(k+1)%NP]-P[k])/tw_dl))];
EDGE_T=[for(k=[0:NP-1]) for(t=[0:EDGE_N[k]-1]) [k,t/EDGE_N[k]]];
module star_sweep(prof0) {
 prof=refine(prof0);
 M=len(prof);
 NC=len(EDGE_T);
 polyhedron(
  points=[for(et=EDGE_T) for(j=[0:M-1]) let(q=edge_pt(et[0],et[1],prof[j][0])) tw([q[0],q[1],prof[j][1]])],
  faces=[for(k=[0:NC-1]) for(j=[0:M-1]) let(k1=(k+1)%NC,j1=(j+1)%M,A=k*M+j,B=k*M+j1,C=k1*M+j1,D=k1*M+j)
         each [[A,B,C],[A,C,D]]],
  convexity=10);
}

// Outer face of a piece whose nominal outer inset is a.
// Plain (outermost ring): straight wall. Otherwise: inset by L, with an outward V-lip
// that is trapped between the outer ring's bottom ridge and its top lip.
// Above z_lean (or above the bottom chamfer on the outermost ring) the outer face leans inward.
function outer_side(a,plain)=plain
 ? [[a+c,0],[a,c],[a+lean(H-c,c),H-c],[a+lean(H,c)+c,H]]
 : [[a+L+c,0],[a+L,c],[a+L,lip_z],[a,lip_z+L],[a,lip_z+L+lh],[a+L,lip_z+2*L+lh],[a+L,z_lean],
    [a+L+lean(H-c,z_lean),H-c],[a+L+lean(H,z_lean)+c,H]];
// Inner face (top to bottom) of a ring whose wall ends at inset b:
// a top lip that stops the inner piece rising further, and a bottom ridge that stops it dropping out.
// e widens the lips to bridge the extra gap of a tapered step; their 45 degree ramps grow
// with them, so the extension distance and snap position stay the same.
function inner_side(b,e=0)=
 [[b+L+e-c,H],[b+L+e,H-c],[b+L+e,H-lh],[b,H-lh-L-e],[b,lh+L+e],[b+L+e,lh],[b+L+e,c],[b+L+e-c,0]];

module detent_bump(a_s,k) {
 // a_s: inset of the piece's outer face above its lip. Bump points outward, 45 degree flanks.
 prof=[[a_s+0.3,bump_z-0.3],[a_s-bump_h,bump_z+bump_h],[a_s-bump_h,bump_z+bump_h+bump_flat],[a_s+0.3,bump_z+2*bump_h+bump_flat+0.3]];
 len_k=norm(off_pt(k+1,a_s)-off_pt(k,a_s));
 // Never longer than the face, or the bump would stick out past the star's corners
 bl=min(detent_length,len_k-1);
 t0=0.5-bl/(2*len_k);
 t1=0.5+bl/(2*len_k);
 function pt(t,p)=let(q=off_pt(k,p[0])*(1-t)+off_pt(k+1,p[0])*t) tw([q[0],q[1],p[1]]);
 // Sampled finely along its length and height when twisted; end caps fan from their centres
 rp=refine(prof);
 M=len(rp);
 nb=tau==0?1:max(1,ceil(bl/0.5));
 cols=[for(c=[0:nb]) t0+(t1-t0)*c/nb];
 ctr=[(prof[0][0]+prof[2][0])/2,(prof[0][1]+prof[2][1])/2];
 X0=(nb+1)*M;
 if(bl>=0.8) polyhedron(
  points=concat([for(t=cols) for(p=rp) pt(t,p)],[pt(t0,ctr),pt(t1,ctr)]),
  faces=concat(
   [for(c=[0:nb-1]) for(j=[0:M-1]) let(j1=(j+1)%M,A=c*M+j1,B=(c+1)*M+j1,C=(c+1)*M+j,D=c*M+j) each [[A,B,C],[A,C,D]]],
   [for(j=[0:M-1]) [X0,(j+1)%M,j]],
   [for(j=[0:M-1]) [X0+1,nb*M+j,nb*M+(j+1)%M]]));
}
module detents(a_s) {
 if(detent_count>0) for(j=[0:detent_count-1]) detent_bump(a_s,RE[floor(j*len(RE)/detent_count)]);
}

// Wavy crest on top of a ring, between insets o (outer face) and n (inner face).
// Its inner face stays at the wall body, clear of the inner piece's detent bumps.
crest_segs=12; // samples per star edge
phases=rands(0,360,2*(ring_count+12),wave_seed);
function wave(th,i)=0.5+0.35*sin(wave_count*th+phases[2*i])+0.15*sin((2*wave_count+1)*th+phases[2*i+1]);
// Outer face leans from zo, inner face from zn (both with wall_lean); the inner ring has
// already slid past that height, so the inner face may follow the lean.
module crest(i,o,n,zb=H,amp=wave_amplitude,mn=wave_min,zo=H,zn=H) {
 z0=zb-c;
 NS=NP*crest_segs;
 oa=function(z) o+lean(z,zo);
 na=function(z) n+lean(z,zn);
 // Its tall sides are split into ns pieces so the twist follows them closely
 ns=tau==0?1:12;
 prof=function(zt) concat(
   [for(t=[0:ns-1]) let(z=z0+(zt-c-z0)*t/ns) [oa(z),z]],
   [[oa(zt-c),zt-c],[oa(zt)+c,zt],[na(zt)-c,zt]],
   [for(t=[0:ns-1]) let(z=zt-c-(zt-c-z0)*t/ns) [na(z),z]],
   [[na(z0),z0]]);
 M=2*ns+4;
 pts=[for(q=[0:NS-1]) let(k=floor(q/crest_segs),t=(q%crest_segs)/crest_segs,
        p=edge_pt(k,t,o),zt=zb+mn+amp*wave(atan2(p[1],p[0]),i))
       for(pr=prof(zt)) let(e=edge_pt(k,t,pr[0])) tw([e[0],e[1],pr[1]])];
 polyhedron(points=pts,
  faces=[for(q=[0:NS-1]) for(j=[0:M-1]) let(q1=(q+1)%NS,j1=(j+1)%M,A=q*M+j,B=q*M+j1,C=q1*M+j1,D=q1*M+j)
         each [[A,B,C],[A,C,D]]],
  convexity=10);
}

// Round bauble cut-outs. Each one goes on a flat wall face, away from the corners, in the
// band that shows when deployed: above the wavy crest of the ring below (measured at that
// spot) and below this ring's own crest. Faces that carry the snap bumps are skipped so the
// top lip stays whole where the bumps catch.
// Cut-out shape: a circle, or a teardrop whose point sits r*sqrt(2) above the centre so its
// sides run at 45 degrees.
tt=cutout_shape=="tear"?sqrt(2):1;
// The same shape as a twisted solid: it runs along the horizontal unit axis A from C+A*s0 for
// length l, radius r1 tapering to r2, point upward. Built point by point so it twists with
// the walls it cuts.
module tear_cut(C,A,s0,l,r1,r2) {
 S=[A[1],-A[0],0];
 n=36;
 // Unit outline, counter-clockwise in (S, up): the point, then the circle from 135 to 405 degrees
 ol=tt>1 ? concat([[0,tt]],[for(j=[0:n]) let(f=135+270*j/n) [cos(f),sin(f)]])
         : [for(j=[0:n-1]) let(f=360*j/n) [cos(f),sin(f)]];
 m=len(ol);
 sl=[[s0,r1],[s0+l,r2]];
 pts=concat(
  [for(q=sl) for(o=ol) tw(C+A*q[0]+S*(o[0]*q[1])+[0,0,o[1]*q[1]])],
  [for(q=sl) tw(C+A*q[0])]);
 polyhedron(points=pts,faces=concat(
  [for(j=[0:m-1]) let(j1=(j+1)%m) each [[j,j1,m+j1],[j,m+j1,m+j]]],
  [for(j=[0:m-1]) [2*m,(j+1)%m,j]],
  [for(j=[0:m-1]) [2*m+1,m+j,m+(j+1)%m]]),convexity=4);
}
function crest_h(th,i)=wave_min+wave_amplitude>0?wave_min+wave_amplitude*wave(th,i):0;
function is_detent_edge(k)=detent_count>0 && len([for(j=[0:detent_count-1]) if(RE[floor(j*len(RE)/detent_count)]==k) 1])>0;
function hole_plan(i)=[for(q=[0:len(RE)-1]) let(
  k=RE[q],
  R=rands(0,1,4,cutout_seed*1000+i*NP0+q),
  dm=ring_a(i)+W/2,
  p0=off_pt(k,dm), p1=off_pt(k+1,dm), l=norm(p1-p0), e=(p1-p0)/l,
  // Stretch of this face that is straight on every surface the hole cuts. A hole that stays
  // below the top lip only cuts the wall body; one that reaches into the lip or the crest
  // also cuts those deeper faces, whose corners leave a shorter straight stretch.
  a=ring_a(i), b=a+W,
  ao=i==0?a:a+L,
  ai_full=b+max(L+gap_extra(i),lean(H+wave_min+wave_amplitude,H)),
  z_lip=H-lh-L-gap_extra(i),
  st=function(ai) let(lo=max((off_pt(k,ao)-p0)*e,(off_pt(k,ai)-p0)*e,0),
                      hi=min((off_pt(k+1,ao)-p0)*e,(off_pt(k+1,ai)-p0)*e,l)) [lo,hi],
  full=(st(ai_full)[1]-st(ai_full)[0])/2-0.8>=cutout_min_radius,
  s_lo=full?st(ai_full)[0]:st(b)[0],
  s_hi=full?st(ai_full)[1]:st(b)[1],
  r_fit=(s_hi-s_lo)/2-0.8,
  r0=min(cutout_min_radius+R[1]*(cutout_max_radius-cutout_min_radius),r_fit),
  pc=p0+e*(s_lo+r0+0.8+R[3]*max(0,s_hi-s_lo-2*(r0+0.8))),
  th=atan2(pc[1],pc[0]),
  dth=r0/norm(pc)*180/PI,
  low=i==0?lh+L:H-deployed_step+max([for(s=[-1:1]) crest_h(th+s*dth,i-1)]),
  high=H+min([for(s=[-1:1]) crest_h(th+s*dth,i)])-c,
  zlo=low+0.8, zhi=full?high-0.8:min(high-0.8,z_lip-0.3-cutout_chamfer),
  r=min(r0,(zhi-zlo)/(1+tt)),
  zc=zlo+r+R[2]*max(0,zhi-zlo-(1+tt)*r))
 if(R[0]<cutout_density && !is_detent_edge(k) && r>=cutout_min_radius) [pc,p1-p0,zc,r]];
// Cutter axis u points outward. The wall body runs from u_in (inner face) to u_out (outer face);
// the chamfer is capped so the two cones never meet inside a thin wall.
module cutout_holes(i) {
 a=ring_a(i);
 Le=L+gap_extra(i); // depth of this ring's top lip
 dm=a+W/2;
 for(h=hole_plan(i)) let(r=h[3],z=h[2],
   // Wall faces at this hole's height (the outer face leans, the crest's inner face too)
   u_out=dm-(i==0?a+lean(z,c):a+L+lean(z,z_lean)),
   u_in=dm-(a+W+lean(z,H)),
   ch=max(0,min(cutout_chamfer,(u_out-u_in)/2-0.2)),
   // Run the inner chamfer through the top lip only if the hole reaches it
   Lc=z+tt*r>H-lh-Le?Le:0)
  let(C=[h[0].x,h[0].y,z],e=unit(h[1]),A=[e.y,-e.x,0]) {
   tear_cut(C,A,-(W+L+1),2*(W+L)+2,r,r);
   if(ch>0) {
    tear_cut(C,A,u_out-ch,ch+1,r,r+ch+1);
    // Runs on past the top lip (depth L) so no thin sliver of lip is left loose
    tear_cut(C,A,u_in-Lc-1,ch+Lc+1,r+ch+Lc+1,r);
   }
  }
}

// Rings whose flat faces are too short for a cutout_min_radius hole get round holes through
// their star points instead, drilled straight in, in the same visible band.
function face_room(i)=let(a=ring_a(i),b=a+W,ao=i==0?a:a+L)
 max([for(k=RE) let(dm=a+W/2,p0=off_pt(k,dm),p1=off_pt(k+1,dm),l=norm(p1-p0),e=(p1-p0)/l,
   lo=max((off_pt(k,ao)-p0)*e,(off_pt(k,b)-p0)*e,0),hi=min((off_pt(k+1,ao)-p0)*e,(off_pt(k+1,b)-p0)*e,l)) (hi-lo)/2-0.8]);
function ring_face_d(i,z)=i==0?ring_a(0)+lean(z,c):ring_a(i)+L+lean(z,z_lean);
function ring_tip_plan(i)=[for(t=[0:star_points-1]) let(
  k0=2*t,
  R=rands(0,1,4,cutout_seed*1000+800+i*NP0+t),
  u=unit(MT0[k0]),
  th=atan2(-u[1],-u[0]),
  rad=norm(tip_front(k0,ring_face_d(i,H))),
  r_max=min(cutout_max_radius,rad*sin(180/star_points)-0.5),
  dth=r_max/rad*180/PI,
  low=i==0?lh+L:max([for(q=[-4:4]) H-deployed_step+crest_h(th+q*dth/4,i-1)]),
  high=H-c+min([for(q=[-4:4]) crest_h(th+q*dth/4,i)]),
  zlo=low+0.8, zhi=high-0.8,
  r=min(cutout_min_radius+R[1]*(cutout_max_radius-cutout_min_radius),r_max,(zhi-zlo)/(1+tt)),
  zc=zlo+r+R[2]*max(0,zhi-zlo-(1+tt)*r))
 if(R[0]<cutout_density && r>=cutout_min_radius) [k0,zc,r]];
module ring_tip_holes(i) {
 for(h=ring_tip_plan(i)) let(k0=h[0],z=h[1],r=h[2],
   u=unit(MT0[k0]),
   e=unit(P0[(k0+1)%NP0]-P0[k0]),
   back=r*(e*u)/sqrt(1-(e*u)^2),
   p=tip_front(k0,ring_face_d(i,z)),
   ch=min(cutout_chamfer,r/2))
  let(C=[p.x,p.y,z],A=[u.x,u.y,0]) {
   // Through the wall and its lips at the point
   tear_cut(C,A,-1,1+back+(W+L+gap_extra(i)+1)*norm(MT0[k0])+1,r,r);
   if(ch>0) tear_cut(C,A,-1,1+ch,r+ch+1,r);
  }
}

module tier(i) {
 a=ring_a(i);
 difference() {
  union() {
   star_sweep(concat(outer_side(a,i==0),inner_side(a+W,gap_extra(i))));
   if(i>0) detents(a+L);
   if(wave_min+wave_amplitude>0) crest(i,i==0?a:a+L,a+W,zo=i==0?c:z_lean,zn=H);
  }
  if(cutouts) { if(face_room(i)>=cutout_min_radius) cutout_holes(i); else ring_tip_holes(i); }
 }
}

// Hollow underside of the centre piece: a star pyramid open at the bottom whose walls
// lean at most 45 degrees (at the star tips), so it prints without supports.
function tip_radius(d)=max([for(k=[0:NP-1]) norm(off_pt(k,d))]);
module center_hollow(d0) {
 r=tip_radius(d0);
 h=min(r,H-center_shell);
 translate([0,0,-0.01])
  linear_extrude(height=h+0.01,scale=1-h/r,twist=-tau*(h+0.01),slices=tw_slices(h),convexity=10) inset_star(d0);
}
// Stepped top: star steps set in further each time, rising center_point_height in total.
// Step faces lean like the tiers (parallel to the body's leaning face). The top step's
// points reach center_top_radius at its top edge.
step_h=center_point_height/center_steps;
d0=ring_a(ring_count)+L+lean(H,z_lean); // body outer face at its top
// Deepest inset at which the (chamfered) star outline is still valid
d_lim=min([for(d=[0:0.1:outer_radius]) if(!outline_ok(d)) d])-0.1;
d_top_req=(outer_radius-center_top_radius)/norm(MT0[0]);
d_top=min(d_top_req,d_lim-0.7);
if(d_top<d_top_req) echo(str("NOTE: centre piece too small for center_top_radius=",center_top_radius,
  "; top step limited to ",round(tip_radius(d_top)*10)/10," mm tip radius"));
d_n=d_top-sl*center_point_height; // top step outer face at the body's top height
step_inset=(d_n-d0)/center_steps;
rim_w=W-L-lean(H,z_lean);
assert(step_inset>0, "Centre piece too small for stepped top: lower ring_count, wall_width, wall_lean or center_point_height, or raise center_top_radius");
function step_d(k)=d0+k*step_inset;
// Step k: a leaning star band from just under the body top to its own top. Its vertical inner
// face reaches under step k+1 (or, for the top step, a solid core fills the middle).
module star_step(k) {
 d=step_d(k);
 zb=H-c;
 zt=H+k*step_h;
 e=d+lean(zt,H)+0.5+(k<center_steps?step_inset:0);
 star_sweep([[d,zb],[d+lean(zt-c,H),zt-c],[d+lean(zt,H)+c,zt],[e,zt],[e,zb]]);
 if(k==center_steps) translate([0,0,zb]) rotate([0,0,tau*zb])
  linear_extrude(height=zt-zb,twist=-tau*(zt-zb),slices=tw_slices(zt-zb),convexity=10) inset_star(e-0.1);
}
// Bauble recesses on the centre piece. Its flat faces are too short for round holes, so these
// sit on the star points instead: blind round recesses drilled straight in at each point, on
// the body (in the band that shows when deployed) and on every step. They shrink with the
// spacing between points, down to 0.8 mm radius; smaller ones are left out.
tip_idx=function(k0) tc>0?k0+k0/2:k0;
function tip_front(k0,d)=let(j=tip_idx(k0)) tc>0?(off_pt(j,d)+off_pt(j+1,d))/2:off_pt(j,d);
function center_face_d(s,z)=s==0?ring_a(ring_count)+L+lean(z,z_lean):step_d(s)+lean(z,H);
center_hollow_h=hollow_center?min(tip_radius(max(ring_a(ring_count)+L+center_shell,ring_a(ring_count)+W+0.4)),H-center_shell):0;
function center_bauble_plan()=[for(s=[0:center_steps]) for(t=[0:star_points-1]) let(
  k0=2*t,
  R=rands(0,1,4,cutout_seed*1000+500+s*NP0+t),
  u=unit(MT0[k0]),
  th=atan2(-u[1],-u[0]),
  zb=H+(s-1)*step_h,
  high=s==0?H-c:H+s*step_h-c,
  zhi=high-0.6,
  d_top=center_face_d(s,zhi),
  spacing=2*norm(tip_front(k0,d_top))*sin(180/star_points),
  r_max=min(cutout_max_radius,spacing/2-0.5),
  // The wavy edge below (ring crest or step rim) is checked across the recess's whole width
  dth=r_max/norm(tip_front(k0,d_top))*180/PI,
  below=function(a) s==0 ? H-deployed_step+crest_h(a,ring_count-1)
    : center_rims && wave_min+wave_amplitude>0
      ? zb+max(2*c,wave_min*step_h/H)+wave_amplitude*step_h/H*wave(a,ring_count+s-1) : zb,
  low=max(concat([for(q=[-4:4]) below(th+q*dth/4)],[s==0?center_hollow_h:0])),
  zlo=low+0.6,
  r=min(cutout_min_radius+R[1]*(cutout_max_radius-cutout_min_radius),r_max,(zhi-zlo)/(1+tt)),
  zc=zlo+r+R[2]*max(0,zhi-zlo-(1+tt)*r))
 if(R[0]<cutout_density && r>=0.8) [s,k0,zc,r]];
module center_baubles() {
 for(h=center_bauble_plan()) let(s=h[0],k0=h[1],z=h[2],r=h[3],
   u=unit(MT0[k0]),
   e=unit(P0[(k0+1)%NP0]-P0[k0]),
   // how far the faces fall back from the point at the hole's edge
   back=r*(e*u)/sqrt(1-(e*u)^2),
   p=tip_front(k0,center_face_d(s,z)),
   ch=min(cutout_chamfer,r/2))
  let(C=[p.x,p.y,z],A=[u.x,u.y,0]) {
   tear_cut(C,A,-1,1+back+1.2,r,r);
   if(ch>0) tear_cut(C,A,-1,1+ch,r+ch+1,r);
  }
}
module center_piece() {
 difference() {
  center_piece_solid();
  if(cutouts) center_baubles();
 }
}
module center_piece_solid() {
 a=ring_a(ring_count);
 b=a+W;
 star_sweep(concat(outer_side(a,false),[[b,H],[b,0]]));
 difference() {
  union() {
   linear_extrude(height=H,twist=-tau*H,slices=tw_slices(H),convexity=10) inset_star(b-0.1);
   for(k=[1:center_steps]) star_step(k);
  }
  if(hollow_center) center_hollow(max(a+L+center_shell,b+0.4));
 }
 detents(a+L);
 // Wavy rims on the body and on every step except the top one, scaled to the step height
 if(center_rims && wave_min+wave_amplitude>0)
  for(k=[0:center_steps-1]) let(zb=H+k*step_h,o=step_d(k)+lean(zb,H))
   crest(ring_count+k,o,o+rim_w,zb,wave_amplitude*step_h/H,max(2*c,wave_min*step_h/H),zo=zb,zn=zb);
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
 ze=tier_height+center_point_height+eye_radius*0.35;
 rotate([0,0,tau*ze]) translate([0,0,ze])
  rotate([90,0,0]) translate([0,0,-eye_thickness/2])
   beveled_extrusion(eye_thickness,c) eye_shape();
}

module ornament() {
 step=view=="deployed"?deployed_step:0;
 color(tree_color) {
  // Deployed pieces move along the screw path: up by i*step and turned by tau*i*step
  for(i=[0:ring_count-1]) translate([0,0,i*step]) rotate([0,0,tau*i*step]) tier(i);
  translate([0,0,ring_count*step]) rotate([0,0,tau*ring_count*step]) { center_piece(); eye(); }
 }
}

if(cut_away)
 difference() {
  ornament();
  translate([-2*outer_radius,0,-1]) cube([4*outer_radius,2*outer_radius,ring_count*H+H+center_point_height+4*eye_radius]);
 }
else ornament();
