// Cover (lid) for "Wingspan Spinner Main Housing", in two pieces: cover + glue-on handle
// Dimensions measured from ../models/original/housing.stl (the spinner's main housing):
//   outer diameter 180 mm, total height 55 mm,
//   straight wall up to z = 35, then a cone up to the centre ring (r = 45) at z = 55.

/* [Output] */
// Which piece to produce (export "cover" and "handle" separately, or "both" on one plate).
// "test_ring" is a thin slice of the skirt to check the clearance before printing the whole cover.
part = "both"; // [both, cover, handle, test_ring]
// "bevel": hugs the housing inside, 45-degree bevel outside, prints top-down without supports.
// "cone":  hugs the housing with a thin wall everywhere; lightest, but needs supports.
// "flat":  a plain cup that prints without supports, but leaves the pockets open to each other.
style = "bevel"; // [bevel, cone, flat]
// Lay the pieces out as they should be printed (off = assembled view)
print_orientation = true;
// Show the housing as a ghost in the assembled view to check the fit
show_housing = false;

/* [Fit] */
// Gap between housing wall and skirt, per side (0.4 = easy slide, 0.2 = snug, 0.1 = press fit)
clearance = 0.4;
// Gap above the housing, under the top of the cover
top_gap = 0.2;
// Wall and top thickness
wall = 2.0;
// How far the skirt reaches down the side of the housing (35 = flush with the housing's bottom)
skirt = 35;
// Extend the skirt further down so it also covers the base piece under the housing
cover_base = true;
// Height of the base piece up to its rim (measured from ../models/original/base.stl: 8 mm)
base_h = 8;
// Gap between the top of the base piece and the bottom of the housing
base_gap = 2;

// Height of the clearance test ring
test_ring_h = 6;

/* [Edges] */
// Soften the cover's outer corners on "cone" (round) and "flat" (small bevel); "bevel" uses the fillets below
ease_cover = true;
// Bevel on the skirt's lower edge, outside and inside (the inside one helps the cover slide on)
skirt_bevel = 0.6;
// "bevel" style: radius of the rounded shoulder between the side wall and the 45-degree slope
shoulder_fillet = 8;
// "bevel" style: radius on the edge of the flat top. That edge sits on the bed when printing,
// so keep it small or the first layers of the curve print rough.
top_fillet = 1.5;
// Rounding radius of the handle's edges
handle_round = 1.2;

/* [Handle] */
// Radius of the stem and of the grip on top of it
handle_stem_r = 6;
handle_grip_r = 11;
// Height of the handle above the cover
handle_h = 14;
// Radius of the peg under the handle that goes into the guide hole
peg_r = 4;
// Groove across the top of the handle that keeps an elastic band in place when it is looped
// over the cover and under the base to hold everything shut
elastic_groove = true;
// Width and depth of that groove
groove_w = 4;
groove_d = 1.5;
// Gap between peg and guide hole, per side (room for glue)
peg_clearance = 0.15;

/* [Housing measurements] */
housing_r     = 90;   // outer radius
housing_h     = 55;   // total height
cone_start_z  = 35;   // height where the straight wall ends
top_r         = 45;   // radius of the centre ring at full height
housing_centre = [128, 128]; // XY position of the housing axis inside the STL

$fn = 180;

base_centre = [435.2, 128]; // XY position of the base piece's axis inside its STL

base_drop = base_h + base_gap; // how far the base's bottom is below the housing's bottom
skirt_bottom = cone_start_z - skirt - (cover_base ? base_drop : 0);
cover_top    = housing_h + top_gap + wall;   // z of the cover's outer top face

// 2D half-profile of the space the housing needs (x = radius, y = height)
module cavity_profile() {
    R = housing_r + clearance;
    H = housing_h + top_gap;
    if (style != "flat")
        polygon([
            [0, skirt_bottom - 1],
            [R, skirt_bottom - 1],
            [R, cone_start_z + top_gap],
            [top_r + clearance, H],
            [0, H],
        ]);
    else
        polygon([
            [0, skirt_bottom - 1],
            [R, skirt_bottom - 1],
            [R, H],
            [0, H],
        ]);
}

// Outside of the "bevel" style: straight skirt, a rounded shoulder, a 45-degree slope, a flat top.
// The shoulder's arc is centred level with the corner of the cavity, which keeps a full wall
// thickness there whatever the fillet radius.
module bevel_outer_profile() {
    Ro   = housing_r + clearance + wall;
    Ztop = housing_h + top_gap + wall;
    R    = max(shoulder_fillet, wall);
    rt   = top_fillet;
    m    = R + rt + 1;                                   // margin so only the real corners get rounded
    low  = skirt_bottom - m;
    zb   = cone_start_z + top_gap + R * (sqrt(2) - 1);   // where skirt and slope would meet
    Zhi  = Ztop + m;
    offset(r = rt) offset(delta = -rt)
        intersection() {
            offset(r = R) offset(delta = -R)
                polygon([
                    [-m, low],
                    [Ro, low],
                    [Ro, zb],
                    [Ro - (Zhi - zb), Zhi],
                    [-m, Zhi],
                ]);
            translate([-m, low]) square([Ro + m + 1, Ztop - low]);
        }
}

// Triangles that cut a bevel on the outer and inner lower edge of the skirt
module skirt_bevels() {
    b  = skirt_bevel;
    Ri = housing_r + clearance;
    Ro = Ri + wall;
    if (b > 0) {
        polygon([[Ro - b, skirt_bottom - 0.01], [Ro + 0.01, skirt_bottom - 0.01], [Ro + 0.01, skirt_bottom + b]]);
        polygon([[Ri + b, skirt_bottom - 0.01], [Ri - 0.01, skirt_bottom - 0.01], [Ri - 0.01, skirt_bottom + b]]);
    }
}

// Cover with a guide hole through the centre of the top for the handle's peg
module cover() {
    difference() {
        rotate_extrude()
            intersection() {
                difference() {
                    if (style == "bevel")     bevel_outer_profile();
                    else if (!ease_cover)     offset(delta = wall) cavity_profile();
                    else if (style == "cone") offset(r = wall) cavity_profile();
                    else                      offset(delta = wall, chamfer = true) cavity_profile();
                    cavity_profile();
                    skirt_bevels();
                }
                // keep only the positive-radius half, above the skirt's lower edge
                translate([0, skirt_bottom])
                    square([housing_r + clearance + wall + 1, housing_h + wall + skirt + base_drop + 2]);
            }
        translate([0, 0, cover_top - wall - 1])
            cylinder(r = peg_r + peg_clearance, h = wall + 2);
    }
}

// Handle, base at z = 0, peg hanging below. The stem flares out at 45 degrees into the grip.
module knob() {
    flare = handle_grip_r - handle_stem_r;
    e = handle_round;
    difference() {
        knob_body(flare, e);
        // round-bottomed channel straight across the top of the grip
        if (elastic_groove)
            hull() for (dz = [0, 10])
                translate([0, 0, handle_h - groove_d + groove_w / 2 + dz])
                    rotate([90, 0, 0])
                        cylinder(d = groove_w, h = 2 * handle_grip_r + 2, center = true, $fn = 48);
    }
}

module knob_body(flare, e) {
    rotate_extrude() {
        // body: drawn mirrored and extended below z = 0 so only the visible edges get rounded
        intersection() {
            offset(r = e) offset(delta = -e)
                polygon([
                    [-handle_stem_r, -5],
                    [handle_stem_r, -5],
                    [handle_stem_r, handle_h - flare - 3],
                    [handle_grip_r, handle_h - 3],
                    [handle_grip_r, handle_h],
                    [-handle_grip_r, handle_h],
                    [-handle_grip_r, handle_h - 3],
                    [-handle_stem_r, handle_h - flare - 3],
                ]);
            square([handle_grip_r + 1, handle_h + 1]);
        }
        // peg, with a small bevel on its tip to find the hole easily
        polygon([
            [0, -wall],
            [peg_r - 0.4, -wall],
            [peg_r, -wall + 0.4],
            [peg_r, 0.01],
            [0, 0.01],
        ]);
    }
}

module housing() {
    translate([-housing_centre[0], -housing_centre[1], 0])
        import("../models/original/housing.stl", convexity = 10);
    translate([-base_centre[0], -base_centre[1], -base_drop])
        import("../models/original/base.stl", convexity = 10);
}

module cover_for_print() {
    if (style != "cone")
        // flat top on the bed, no supports needed
        translate([0, 0, cover_top]) rotate([180, 0, 0]) cover();
    else
        // skirt on the bed; supports go inside where the marks are hidden
        translate([0, 0, -skirt_bottom]) cover();
}

// Grip face on the bed, peg pointing up: no overhangs, no supports
module knob_for_print() {
    translate([0, 0, handle_h]) rotate([180, 0, 0]) knob();
}

// The lowest few millimetres of the skirt on its own: same inner diameter, wall and bevels as the cover
module test_ring() {
    translate([0, 0, -skirt_bottom])
        rotate_extrude()
            difference() {
                translate([housing_r + clearance, skirt_bottom]) square([wall, test_ring_h]);
                skirt_bevels();
            }
}

if (part == "test_ring") {
    test_ring();
} else if (print_orientation) {
    if (part != "handle") cover_for_print();
    if (part != "cover")
        translate([part == "both" ? housing_r + clearance + wall + handle_grip_r + 10 : 0, 0, 0])
            knob_for_print();
} else {
    if (show_housing) %housing();
    if (part != "handle") cover();
    if (part != "cover") translate([0, 0, cover_top]) knob();
}
