// Cover (lid) for "Wingspan Spinner Main Housing": one piece, with a finger groove under the rim of its top
// Dimensions measured from ../models/original/housing.stl (the spinner's main housing):
//   outer diameter 180 mm, total height 55 mm,
//   straight wall up to z = 35, then a cone up to the centre ring (r = 45) at z = 55.

/* [Output] */
// Which piece to produce.
// "test_ring" is a thin slice of the skirt to check the clearance before printing the whole cover.
part = "cover"; // [cover, test_ring]
// "bevel": hugs the housing inside, 45-degree bevel outside, prints top-down without supports.
// "cone":  hugs the housing with a thin wall everywhere; lightest, but needs supports.
// "flat":  a plain cup that prints without supports, but leaves the pockets open to each other.
style = "bevel"; // [bevel, cone, flat]
// Lay the piece out as it should be printed (off = assembled view)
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

/* [Finger groove] */
// "bevel" style: the top overhangs as a rim, leaving a groove under it to hook your fingers in
// and lift the cover. Nothing sticks up above the flat top.
pull_groove = true;
// How far the rim sticks out over the groove
groove_depth = 10;
// Thickness of the rim at its outer edge, and how much of that edge is straight
rim_h = 6;
rim_edge = 2;
// The underside of the rim slopes up towards the inside by this angle, so fingers hook in
groove_undercut = 10;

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
    offset(r = rt) offset(delta = -rt) {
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
        if (pull_groove) rim_profile(Ro + zb, Ztop, m);
    }
}

// Rim around the flat top. K is r + z along the 45-degree slope it grows out of.
// Seen as printed (top face on the bed) it widens at 45 degrees, runs straight, then steps back in:
// that step is the underside your fingers pull on, and it needs no support.
module rim_profile(K, Ztop, m) {
    zl = Ztop - rim_h;                       // height of the rim's lower outer edge
    re = min(K - zl + groove_depth, housing_r + clearance + wall);   // rim radius, never wider than the cover
    d  = re - (K - zl);                      // actual overhang
    s  = d / (1 - tan(groove_undercut));     // horizontal run of the sloped underside back to the slope
    polygon([
        [-m, Ztop],
        [re - (rim_h - rim_edge), Ztop],
        [re, zl + rim_edge],
        [re, zl],
        [re - s, zl + s * tan(groove_undercut)],
        [-m, zl + s * tan(groove_undercut)],
    ]);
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

module cover() {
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
    cover_for_print();
} else {
    if (show_housing) %housing();
    cover();
}
