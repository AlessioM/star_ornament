// SKETCH (concept only, no lock geometry): alternating telescoping ornament.
// Rings numbered from the inside out 1..n (n odd). When deployed, odd rings rise and even rings
// drop. For n=5, top to bottom: 1 3 5 2 4.
//   odd k  -> level (n-k)/2   (n stays at level 0, 1 ends on top)
//   even k -> level -k/2      (2 just under n, the highest even ring at the bottom)
// Neighbours in the deployed stack (1-3, 3-5, 5-2, 2-4) are NOT neighbours in the nest:
// the ring(s) between them have moved away by then, so they hook together with tabs that
// pass through vertical slots in the rings in between (drawn as dark tabs in the section).

/* [Sketch] */
view="all"; // [all, collapsed, deployed, section]
n=5; // [3:2:9]
outer_radius=40;
star_points=10;
valley_ratio=0.85;
ring_height=12;
wall=2.8;
gap=0.4;
overlap=1.6; // how far deployed neighbours overlap at their hook
label=true;

assert(n%2==1, "Sketch assumes an odd ring count: the outermost ring stays in the middle");

COLORS=["#e74c3c","#f1c40f","#2ecc71","#3498db","#9b59b6","#e67e22","#1abc9c","#ecf0f1","#d35400"];
pitch=wall+gap;
function d_out(k)=(n-k)*pitch;          // inset of ring k's outer face from the star outline
function level(k)=k%2==1?(n-k)/2:-k/2;
step=ring_height-overlap;
function z_dep(k)=level(k)*step;

function star_pts(r,m,ratio)=[for(i=[0:2*m-1]) let(a=90+i*180/m,rr=r*(i%2==0?1:ratio)) [rr*cos(a),rr*sin(a)]];
module star() polygon(star_pts(outer_radius,star_points,valley_ratio));
module ring2d(k) difference() { offset(delta=-d_out(k)) star(); offset(delta=-d_out(k)-wall) star(); }

module ring3d(k) color(COLORS[(k-1)%len(COLORS)])
 if(k==1) linear_extrude(ring_height) offset(delta=-d_out(1)) star(); // innermost: solid centre
 else linear_extrude(ring_height) ring2d(k);

module tag(k,pos) if(label) color("white") translate(pos) rotate([90,0,0])
 linear_extrude(0.6) text(str(k),size=5,halign="center",valign="center");

module ornament(deployed) {
 for(k=[1:n]) translate([0,0,deployed?z_dep(k):0]) ring3d(k);
 // hanging star on ring 1
 color(COLORS[0]) translate([0,0,(deployed?z_dep(1):0)+ring_height+4]) rotate([90,0,0])
  translate([0,0,-1.5]) linear_extrude(3) difference() { polygon(star_pts(5,5,0.45)); circle(1.3,$fn=16); }
}

// Half section in the XZ plane: each ring as its wall rectangle, plus the hook tabs between
// deployed neighbours (they reach across the radius of the rings that have moved away).
function r_out(k)=outer_radius*valley_ratio-d_out(k); // radius measured at a star valley
module section(deployed) {
 for(k=[1:n]) let(z=deployed?z_dep(k):0, ro=r_out(k)) {
  color(COLORS[(k-1)%len(COLORS)]) translate([k==1?0:ro-wall,z]) square([k==1?ro:wall,ring_height]);
  if(label) color("black") translate([ro-wall/2,z+ring_height+2.5]) text(str(k),size=3,halign="center");
 }
 if(deployed) {
  // deployed stack from top to bottom, then hook each adjacent pair
  order=concat([for(k=[1:2:n]) k],[for(k=[2:2:n-1]) k]);
  for(j=[0:len(order)-2]) let(a=order[j],b=order[j+1],
      top=z_dep(a)>z_dep(b)?a:b, bot=top==a?b:a,
      zc=z_dep(bot)+ring_height-overlap/2,
      r0=min(r_out(a),r_out(b))-wall, r1=max(r_out(a),r_out(b)))
   color("#333") translate([r0,zc-0.4]) square([r1-r0,0.8]);
 }
}

sp=2.6*outer_radius;
if(view=="collapsed"||view=="all") translate([view=="all"?-sp/2:0,0,0]) ornament(false);
if(view=="deployed"||view=="all") translate([view=="all"?sp/2:0,0,0]) ornament(true);
if(view=="section") {
 translate([-outer_radius-10,0]) section(false);
 translate([10,0]) section(true);
}
