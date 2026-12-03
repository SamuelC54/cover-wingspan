// Cover (lid) for "Wingspan Spinner Main Housing": one piece, with a finger groove under the rim of its top
// Dimensions measured from ../models/original/housing.stl (the spinner's main housing):
//   outer diameter 180 mm, total height 55 mm,
//   straight wall up to z = 35, then a cone up to the centre ring (r = 45) at z = 55.

/* [Output] */
// Which piece to produce.
// "test_ring" is a thin slice of the skirt to check the clearance before printing the whole cover.
part = "cover"; // [cover, test_ring]
// "flow":  hugs the housing inside; outside, the flat top flows into the side wall in one curve.
//          Prints top-down without supports.
// "bevel": hugs the housing inside, 45-degree bevel outside, prints top-down without supports.
// "cone":  hugs the housing with a thin wall everywhere; lightest, but needs supports.
// "flat":  a plain cup that prints without supports, but leaves the pockets open to each other.
style = "bevel"; // [bevel, flow, cone, flat]
// Lay the piece out as it should be printed (off = assembled view)
print_orientation = true;
// Show the housing as a ghost in the assembled view to check the fit
show_housing = false;

/* [Fit] */
// Gap between housing wall and skirt, per side (0.5 = easy slide, 0.4 = slides but drags,
// 0.2 = snug, 0.1 = press fit)
clearance = 0.5;
// Gap above the housing, under the top of the cover
top_gap = 0.2;
// Wall and top thickness
wall = 2.0;
// How far the skirt reaches down the side of the housing.
// 22 = about halfway down the whole stack; 35 = flush with the housing's bottom.
// Keep it above 10: the housing's rim dips 7 mm between the dividers and the skirt has to cover that.
skirt = 22;
// Extend the skirt further down so it also covers the base piece under the housing
cover_base = false;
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
// Thicker rounded lip around the lower edge: how far it stands out from the wall (0 = no lip) and its height.
// It adds twice its thickness to the cover's diameter.
lip_t = 1.0;
lip_h = 4;
// "flow" style: how far in from the side wall the curve starts on the flat top. The curve is a quarter
// ellipse this wide and as tall as the sloped part of the housing. Wider looks rounder, but the part
// of the curve next to the flat top is shallower than 45 degrees and prints rougher the wider it is.
flow_w = 12;
// "bevel" style: radius of the rounded shoulder between the side wall and the 45-degree slope
shoulder_fillet = 1.5;
// "bevel" style: radius on the edge of the flat top, matched to the shoulder.
// That edge sits on the bed when printing: a large radius here makes the first few millimetres
// overhang at a shallow angle, so they can print rough. 1.5 prints cleanly.
top_fillet = 1.5;

/* [Side texture] */
// Fine vertical ribs around the side wall, for grip and to hide layer lines.
// They stand out less than the lip, so they do not make the cover any wider.
side_ribs = true;
// Number of ribs around the cover, and how far they stand out from the wall
rib_count = 144;
rib_h = 0.8;

/* [Grip] */
// How the cover is lifted off. Nothing may stick up above the flat top, or the game box won't close.
//   "none":    plain cover, held by its sides
//   "pull":    a dip in the centre of the top with a bar across it to hook a finger under
//   "notches": two finger notches on opposite sides of the shoulder ("bevel" style only)
//   "ribbon":  two slots in the top to thread a ribbon loop through
//   "rim":     the top overhangs as a rim with a groove under it all the way round ("bevel" style only)
grip = "none"; // [none, pull, notches, ribbon, rim]

// "pull": radius of the dip at the top face, and of its flat floor (the sides slope at 45 degrees)
pull_r = 24;
pull_floor_r = 8;
// "pull": width and depth of the bar, and thickness of the shell that hangs into the centre bowl
pull_bar_w = 9;
pull_bar_h = 5;
pull_wall = 1.6;

// "notches": each scoop is a smooth oval dish. Its width around the cover, its height up the slope,
// and how far its centre sits below the flat top.
notch_w = 26;
notch_h = 20;
notch_drop = 10;

// "ribbon": slot length and width, and the distance between the two slots
ribbon_w = 16;
ribbon_slot = 3;
ribbon_gap = 18;

// "rim": how far the rim sticks out over the groove
groove_depth = 10;
// "rim": thickness of the rim at its outer edge, and how much of that edge is straight
rim_h = 6;
rim_edge = 2;
// "rim": the underside slopes up towards the inside by this angle, so fingers hook in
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
// thickness there whatever the fillet radius. A fillet smaller than the wall is rounded off the
// corner a wall-sized fillet would have, which only leaves more material.
module bevel_outer_profile() {
    Ro   = housing_r + clearance + wall;
    Ztop = housing_h + top_gap + wall;
    R    = max(shoulder_fillet, wall);                   // sets where the slope sits
    rs   = shoulder_fillet;                              // the rounding actually applied
    rt   = top_fillet;
    m    = R + rt + 1;                                   // margin so only the real corners get rounded
    low  = skirt_bottom - m;
    zb   = cone_start_z + top_gap + R * (sqrt(2) - 1);   // where skirt and slope would meet
    Zhi  = Ztop + m;
    offset(r = rt) offset(delta = -rt) {
        intersection() {
            offset(r = rs) offset(delta = -rs)
                polygon([
                    [-m, low],
                    [Ro, low],
                    [Ro, zb],
                    [Ro - (Zhi - zb), Zhi],
                    [-m, Zhi],
                ]);
            translate([-m, low]) square([Ro + m + 1, Ztop - low]);
        }
        if (grip == "rim") rim_profile(Ro + zb, Ztop, m);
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

// Outside of the "flow" style: flat top, then a quarter ellipse down to the side wall, which it
// meets level with the corner of the cavity so the wall never gets thinner than it should.
function flow_cz() = cone_start_z + top_gap;
function flow_b()  = housing_h + top_gap + wall - flow_cz();
module flow_outer_profile() {
    Ro   = housing_r + clearance + wall;
    Ztop = housing_h + top_gap + wall;
    polygon(concat(
        [[0, skirt_bottom - 1], [Ro, skirt_bottom - 1]],
        [for (t = [0 : 2 : 90]) [Ro - flow_w + flow_w * cos(t), flow_cz() + flow_b() * sin(t)]],
        [[0, Ztop]]
    ));
}

// radius of the cover's outside at height z, on the curved or sloped part
function outer_r_at(z) =
    let (Ro = housing_r + clearance + wall)
    style == "flow"
        ? Ro - flow_w + flow_w * sqrt(max(0, 1 - pow((z - flow_cz()) / flow_b(), 2)))
        : Ro + cone_start_z + top_gap + max(shoulder_fillet, wall) * (sqrt(2) - 1) - z;

// Triangles that cut a bevel on the outer and inner lower edge of the skirt
module skirt_bevels(outer = true) {
    b  = skirt_bevel;
    Ri = housing_r + clearance;
    Ro = Ri + wall;
    if (b > 0) {
        if (outer)
            polygon([[Ro - b, skirt_bottom - 0.01], [Ro + 0.01, skirt_bottom - 0.01], [Ro + 0.01, skirt_bottom + b]]);
        polygon([[Ri + b, skirt_bottom - 0.01], [Ri - 0.01, skirt_bottom - 0.01], [Ri - 0.01, skirt_bottom + b]]);
    }
}

// Lip around the lower edge. Seen as printed (open side up) it flares out at 45 degrees, so no supports.
module lip_profile() {
    Ro = housing_r + clearance + wall;
    polygon([
        [Ro - 0.5, skirt_bottom],
        [Ro + lip_t, skirt_bottom],
        [Ro + lip_t, skirt_bottom + lip_h],
        [Ro, skirt_bottom + lip_h + lip_t],
        [Ro - 0.5, skirt_bottom + lip_h + lip_t],
    ]);
}
// what to cut away to round the lip's lower outer corner
module lip_round() {
    Ro = housing_r + clearance + wall;
    rr = min(lip_t + wall - skirt_bevel - 0.4, lip_h) * 0.6;
    translate([Ro + lip_t - rr, skirt_bottom])
        difference() {
            translate([0, -0.01]) square([rr + 0.01, rr + 0.01]);
            translate([0, rr]) circle(r = rr, $fn = 48);
        }
}

module cover_shell() {
    rotate_extrude()
        intersection() {
            difference() {
                union() {
                    if (style == "flow")      flow_outer_profile();
                    else if (style == "bevel") bevel_outer_profile();
                    else if (!ease_cover)     offset(delta = wall) cavity_profile();
                    else if (style == "cone") offset(r = wall) cavity_profile();
                    else                      offset(delta = wall, chamfer = true) cavity_profile();
                    if (lip_t > 0) lip_profile();
                }
                cavity_profile();
                skirt_bevels(outer = lip_t <= 0);
                if (lip_t > 0) lip_round();
            }
            // keep only the positive-radius half, above the skirt's lower edge
            translate([0, skirt_bottom])
                square([housing_r + clearance + wall + lip_t + 5, housing_h + wall + skirt + base_drop + 2]);
        }
}

// --- "pull": dip in the top with a bar across it -------------------------------------------
// The dip is a cone with 45-degree sides so that, printed top-down, it closes over without supports.
module pull_dip_profile() {
    polygon([
        [0, cover_top + 1],
        [pull_r, cover_top + 1],
        [pull_r, cover_top],
        [pull_floor_r, cover_top - (pull_r - pull_floor_r)],
        [0, cover_top - (pull_r - pull_floor_r)],
    ]);
}
module pull_dip() { rotate_extrude() pull_dip_profile(); }
// the dip plus the shell around it, cut off at the top face
module pull_cup() {
    rotate_extrude()
        intersection() {
            offset(delta = pull_wall) pull_dip_profile();
            translate([0, cover_top - pull_r - 10]) square([pull_r + 10, pull_r + 10]);
        }
}
// half-round bar, flat side flush with the top
module pull_bar() {
    r = pull_bar_w / 2;
    intersection() {
        translate([0, 0, cover_top - pull_bar_h + r])
            rotate([0, 90, 0]) cylinder(r = r, h = 2 * pull_r + 10, center = true, $fn = 64);
        translate([0, 0, cover_top - 50]) cylinder(r = pull_r + 10, h = 50);
        pull_cup();
    }
}

// --- "notches": two finger scoops in the thick shoulder --------------------------------------
// Each scoop is one smooth oval dish: a stretched ball centred on the cover's surface. The half of
// the dish above its centre curves back under the surface, which is what fingers pull up against.
// The deepest part is cut flat, parallel to the sloped ceiling of the cavity underneath and a full
// wall thickness above it. Printed top-down that flat is a short bridge and the rest needs no support.
module notch_cut() {
    Ro    = housing_r + clearance + wall;
    slope = (housing_h - cone_start_z) / (housing_r - top_r);   // of the cavity's ceiling
    rs    = notch_h / 2;
    zc    = cover_top - notch_drop;
    rc    = outer_r_at(zc);
    // lowest allowed floor at radius r: the cavity ceiling plus a wall measured square to it
    function floor_z(r) = cone_start_z + top_gap + (housing_r + clearance - r) * slope + wall * sqrt(1 + slope * slope);
    // For printing, the dish's walls should not lean past 45 degrees before the flat floor starts.
    // That happens this far below the centre, so the floor is raised to there if it would be lower.
    k    = notch_w / notch_h;
    lift = max(0, (zc - floor_z(rc)) - rs / sqrt(k * k + 1));
    r0 = rc - rs - 5;
    r1 = Ro + lip_t + 30;
    intersection() {
        translate([rc, 0, zc]) scale([1, k, 1]) sphere(r = rs, $fn = 96);
        rotate([90, 0, 0]) linear_extrude(400, center = true)
            polygon([[r0, floor_z(r0) + lift], [r1, floor_z(r1) + lift], [r1, zc + rs + 5], [r0, zc + rs + 5]]);
    }
}

module cover() {
    cover_body();
    if (side_ribs) ribs();
}

module cover_body() {
    if (grip == "pull") {
        difference() {
            union() { cover_shell(); pull_cup(); }
            pull_dip();
        }
        pull_bar();
    } else if (grip == "notches" && (style == "flow" || style == "bevel")) {
        difference() {
            cover_shell();
            for (a = [0, 180]) rotate(a) notch_cut();
        }
    } else if (grip == "ribbon") {
        difference() {
            cover_shell();
            for (sx = [-1, 1])
                translate([sx * ribbon_gap / 2, 0, cover_top - wall / 2])
                    cube([ribbon_slot, ribbon_w, wall + 2], center = true);
        }
    } else {
        cover_shell();
    }
}

// Ribs around the straight part of the side wall: a wavy outline pulled straight up.
// They run from the lip up to where the wall starts to curve in, and fade out there at 45 degrees,
// so printed top-down they grow out of the wall without needing support.
module ribs() {
    Ro = housing_r + clearance + wall;
    z1 = skirt_bottom + (lip_t > 0 ? lip_h : 0);
    z2 = cone_start_z + top_gap;
    steps = rib_count * 8;
    module wavy()
        polygon([for (i = [0 : steps - 1])
            let (a = 360 * i / steps, r = Ro - 0.3 + (rib_h + 0.3) * (0.5 + 0.5 * cos(rib_count * a)))
            [r * cos(a), r * sin(a)]]);
    if (z2 - rib_h > z1)
        difference() {
            union() {
                translate([0, 0, z1]) linear_extrude(z2 - rib_h - z1) wavy();
                translate([0, 0, z2 - rib_h]) linear_extrude(rib_h, scale = Ro / (Ro + rib_h)) wavy();
            }
            // only the part outside the wall is needed
            translate([0, 0, z1 - 1]) cylinder(r = Ro - 0.5, h = z2 - z1 + 2);
        }
}

// Shown in the assembled view only: the ribbon loop threaded through the two slots
module ribbon_preview() {
    color("orange") translate([0, 0, cover_top])
        rotate([90, 0, 0]) linear_extrude(ribbon_w - 2, center = true)
            difference() {
                scale([1, 1.6]) circle(d = ribbon_gap + 1, $fn = 64);
                scale([1, 1.7]) circle(d = ribbon_gap - 1, $fn = 64);
                translate([-50, -100]) square([100, 100]);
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
    if (grip == "ribbon") ribbon_preview();
    cover();
}
