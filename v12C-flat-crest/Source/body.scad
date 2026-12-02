// All dimensions in mm. Set part to red-base, crest-red, crest-white, or fit-coupon.
$fn = 96;
part = "red-base";
socket_diameter = 12.85;
socket_depth = 15.5;
socket_chamfer = .6;

module rounded_plate(length, width, height, radius) {
    hull()
        for (x = [-1, 1], y = [-1, 1])
            translate([x*(length/2-radius), y*(width/2-radius), 0])
                cylinder(r=radius, h=height);
}

module plinth() {
    length = 188;
    width = 46;
    height = 9;
    chamfer = 1.25;
    corner = 4;
    slice = .01;
    union() {
        hull() {
            rounded_plate(length-2*chamfer, width-2*chamfer, slice, corner-chamfer);
            translate([0,0,chamfer]) rounded_plate(length, width, slice, corner);
        }
        translate([0,0,chamfer])
            rounded_plate(length, width, height-2*chamfer, corner);
        hull() {
            translate([0,0,height-chamfer-slice])
                rounded_plate(length, width, slice, corner);
            translate([0,0,height-slice])
                rounded_plate(length-2*chamfer, width-2*chamfer, slice, corner-chamfer);
        }
        translate([0,-19.8,8.5]) rounded_plate(49, 3.6, 33.5, 1.2);
    }
}

panel_depth = 2.0;
panel_thickness = 1.8;
edge_clearance = .20;
crest_depth = .6;

module panel(inset = 0) {
    hull()
        for (x = [-19,19], z = [-12,12])
            translate([x,z]) circle(2.5-inset);
}

module tapered_panel(thickness, face_inset) {
    slice = .001;
    hull() {
        linear_extrude(slice) panel(face_inset+thickness);
        translate([0,0,thickness-slice])
            linear_extrude(slice) panel(face_inset);
    }
}

module crest() {
    scale([.56,.56]) import("crest-red.svg", center=true);
}

module red_base() {
    difference() {
        plinth();
        translate([0,-21.6,26.4]) rotate([90,0,0]) {
            translate([0,0,-panel_depth]) tapered_panel(panel_depth,0);
            linear_extrude(.02) panel();
        }
    }
}

module crest_red() {
    translate([0,0,panel_thickness-crest_depth])
        linear_extrude(crest_depth) crest();
}

module crest_white() {
    difference() {
        tapered_panel(panel_thickness,edge_clearance);
        translate([0,0,panel_thickness-crest_depth])
            linear_extrude(crest_depth+.02) crest();
    }
}

module fit_coupon() {
    height = 18;
    extension = .05;
    difference() {
        hull()
            for (x = [-34,34], y = [-8,8])
                translate([x,y,0]) cylinder(r=3,h=height);
        translate([-37,-11,-.1]) cube([5,4,height+.2]);
        for (i = [0:3]) {
            diameter = socket_diameter+.2*(i-2);
            x = -28.5+19*i;
            translate([x,0,height-socket_depth])
                cylinder(d=diameter,h=socket_depth+extension);
            translate([x,0,height-socket_chamfer])
                cylinder(d1=diameter,d2=diameter+2*(socket_chamfer+extension),
                         h=socket_chamfer+extension);
        }
    }
}

if (part == "red-base") red_base();
if (part == "crest-red") crest_red();
if (part == "crest-white") crest_white();
if (part == "fit-coupon") fit_coupon();
