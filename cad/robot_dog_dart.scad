// =============================================================================
// Tueesn Robot Dog — Parametric Replacement Dart (Single-Material Proof of Concept)
// =============================================================================
// Calibrated from metric tape-measure reference photos (parallax-adjusted).
// Designed for FDM 3D printing on a Bambu Lab P2S (0.4 mm nozzle, 0.12-0.16 mm layers).
//
// IMPORTANT PRINT STRENGTH NOTE:
// The catch groove neck is only ~2.3 mm in diameter. Printing the dart
// HORIZONTALLY (shaft axis parallel to the build plate) runs filament strands
// lengthwise through the catch neck for ~5-10x higher bending/snap strength
// than vertical printing.
//
// Supported `part` modes (set via CLI `-D part="..."` or OpenSCAD Customizer):
//   "full_exact"        - 1-piece exact OEM revolved profile, lying horizontal
//                         (use Bambu Studio Tree/Snug supports)
//   "full_split_halves" - 1-piece exact OEM profile split lengthwise into two
//                         flat halves (ZERO supports, superglue together)
//   "fit_test_single"   - Single support-free horizontal proof-of-concept dart
//                         with flat bed-contact bottom & stop flange
//   "fit_test_pack"     - 3-dart tolerance test plate (3.95 / 4.10 / 4.25 mm)
//                         printed flat with ZERO supports to dial in barrel &
//                         catch fit in ~12 minutes
//   "vertical_exact"    - Exact OEM profile standing upright (nose down/tail up)
//                         for inspection or resin/multi-material reference
// =============================================================================

/* [Output Variant] */
part = "full_exact"; // ["full_exact", "full_split_halves", "fit_test_single", "fit_test_pack", "vertical_exact"]

/* [Critical Fit & Catch Dimensions (mm)] */
// Main shaft outer diameter (slides inside launcher barrel; 4.25 mm confirmed smooth fit)
shaft_d = 4.25;
// Tail cylinder outer diameter (OEM matches shaft diameter)
tail_d = 4.25;
// Tail length from rounded rear tip to the 90-degree catch shoulder (v2 side-by-side calibrated)
tail_len = 12.6;
// Catch groove neck diameter (v2 calibrated to OEM 2.50 mm; +28% bending strength over 2.30 mm)
groove_d = 2.50;
// Catch groove flat axial length
groove_len = 2.70;
// Conical ramp length transitioning from groove back up to main shaft
ramp_len = 2.20;
// Exposed straight shaft length between ramp end and front collar
exposed_shaft_len = 34.7;

/* [Front Collar & Mushroom Tip Dimensions (mm)] */
// Front collar outer diameter (OEM red sleeve)
collar_d = 6.00;
// Front collar axial length
collar_len = 10.5;
// Mushroom bumper dome maximum outer diameter
dome_d = 11.2;
// Mushroom bumper dome axial length (semi-ellipsoidal profile)
dome_len = 8.1;

/* [Fine Details & Stress Relief (mm)] */
// Tiny edge break on the outer rim of the 90-deg catch lip (prevents print burr)
catch_outer_chamfer = 0.12;
// Generous root fillet at the inner corner of the catch groove (reduces snap stress)
groove_root_fillet = 0.35;
// Rear bevel where the collar meets the shaft
collar_rear_bevel = 0.35;
// Tiny rim rounding on the outer back edge of the mushroom dome
dome_rim_radius = 0.25;

/* [Printability Options (mm)] */
// For fit_test_* variants: amount shaved off bottom of shaft for flat bed contact
bed_flat_depth = 0.35;
// For full_split_halves: spacing between the two halves on the build plate
split_pair_spacing = 15.0;
// For fit_test_pack: shaft diameters to test on one plate (centered on proven 4.25 mm fit)
test_diameters = [4.15, 4.25, 4.35];
// For fit_test_pack: Y spacing between test darts
test_pack_spacing = 15.0;

/* [Mesh Resolution] */
$fn = 64;

// =============================================================================
// Derived axial station positions (z = 0 at tail tip, increasing toward nose)
// =============================================================================
function dart_stations(
    t_len = tail_len,
    g_len = groove_len,
    r_len = ramp_len,
    s_len = exposed_shaft_len,
    c_len = collar_len,
    d_len = dome_len
) = [
    0,                                                      // 0: tail tip
    t_len,                                                  // 1: catch shoulder
    t_len + g_len,                                          // 2: groove end / ramp start
    t_len + g_len + r_len,                                  // 3: ramp end / shaft start
    t_len + g_len + r_len + s_len,                          // 4: collar start
    t_len + g_len + r_len + s_len + c_len,                  // 5: dome back face
    t_len + g_len + r_len + s_len + c_len + d_len           // 6: nose apex
];

// =============================================================================
// Build exact 2D half-profile (r >= 0, z from 0 to total_len) for rotate_extrude
// =============================================================================
function hemisphere_arc(r, z_center, n_steps = 12) = [
    for (i = [1 : n_steps])
        let(a = -90 + 90 * i / n_steps)
        [r * cos(a), z_center + r * sin(a)]
];

function semi_ellipse_arc(r_max, z_base, len, rim_r = 0.25, n_steps = 20) =
    concat(
        // Outer back rim with small smooth rounding
        rim_r > 0 ? [
            [r_max - rim_r, z_base],
            [r_max - rim_r * (1 - cos(45)), z_base + rim_r * (1 - sin(45))],
            [r_max, z_base + rim_r]
        ] : [[r_max, z_base]],
        // Semi-ellipse from back rim to nose apex (stop before x=0; closed by caller)
        [
            for (i = [1 : n_steps - 1])
                let(
                    t = 90 * i / n_steps,
                    rr = r_max * cos(t),
                    zz = z_base + rim_r + (len - rim_r) * sin(t)
                )
                [rr, zz]
        ]
    );

function dart_profile_points(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d,
    t_len = tail_len,
    g_len = groove_len,
    r_len = ramp_len,
    s_len = exposed_shaft_len,
    c_d = collar_d,
    c_len = collar_len,
    d_d = dome_d,
    d_len = dome_len
) =
    let(
        s_r = s_d / 2,
        t_r = t_d / 2,
        g_r = g_d / 2,
        c_r = c_d / 2,
        d_r = d_d / 2,
        st = dart_stations(t_len, g_len, r_len, s_len, c_len, d_len),
        z_catch  = st[1],
        z_ramp0  = st[2],
        z_ramp1  = st[3],
        z_collar = st[4],
        z_dome   = st[5],
        z_tip    = st[6],
        ch       = min(catch_outer_chamfer, (t_r - g_r) * 0.3),
        rf       = min(groove_root_fillet, (t_r - g_r) * 0.4, g_len * 0.25),
        cb       = min(collar_rear_bevel, (c_r - s_r) * 0.8)
    )
    concat(
        // Axis bottom start
        [[0, 0]],
        // Hemispherical tail end (z = 0 .. t_r)
        hemisphere_arc(t_r, t_r, 12),
        // Tail cylinder up to sharp 90-deg catch shoulder
        [
            [t_r, z_catch - ch],
            [t_r - ch, z_catch],
            // Sharp 90-deg step down to catch groove with tiny root stress-relief fillet
            [g_r + rf, z_catch],
            [g_r + rf * 0.293, z_catch + rf * 0.293],
            [g_r, z_catch + rf],
            // Straight catch groove floor
            [g_r, z_ramp0 - rf * 0.5],
            // Smooth entry into conical ramp
            [g_r + (s_r - g_r) * 0.08, z_ramp0 + r_len * 0.06],
            // Main conical ramp
            [s_r - (s_r - g_r) * 0.08, z_ramp1 - r_len * 0.06],
            // Smooth blend into main shaft
            [s_r, z_ramp1 + 0.15],
            // Main shaft up to front collar
            [s_r, z_collar],
            // Subtle bevel at rear of collar
            [c_r - cb * 0.4, z_collar + cb * 0.4],
            [c_r, z_collar + cb],
            // Front collar cylinder
            [c_r, z_dome]
        ],
        // Mushroom dome (semi-ellipse) up to nose apex
        semi_ellipse_arc(d_r, z_dome, d_len, dome_rim_radius, 20),
        // Close back on axis
        [[0, z_tip]]
    );

// =============================================================================
// Core 3D Solids
// =============================================================================

// Exact axially symmetric dart along +Z (tail at Z=0, nose at Z=total_len)
module dart_solid_vertical(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d,
    c_d = collar_d,
    d_d = dome_d
) {
    rotate_extrude(angle = 360, convexity = 4)
        polygon(points = dart_profile_points(
            s_d = s_d, t_d = t_d, g_d = g_d, c_d = c_d, d_d = d_d
        ));
}

// Exact dart oriented horizontally along +X, resting on Z=0
module dart_full_exact(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d
) {
    translate([0, 0, dome_d / 2])
        rotate([0, 90, 0])
            dart_solid_vertical(s_d = s_d, t_d = t_d, g_d = g_d);
}

// Lengthwise split half (top half of horizontal dart) with its flat split face at Z=0
module dart_split_half(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d,
    add_alignment_pin = false
) {
    st = dart_stations();
    total_len = st[6];
    difference() {
        rotate([0, 90, 0])
            dart_solid_vertical(s_d = s_d, t_d = t_d, g_d = g_d);
        // Cut away everything below Z = 0
        translate([-1, -dome_d, -dome_d])
            cube([total_len + 2, dome_d * 2, dome_d]);
    }
}

// Pair of lengthwise split halves ready to print flat on the bed with ZERO supports
module dart_full_split_halves(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d
) {
    translate([0, -split_pair_spacing / 2, 0])
        dart_split_half(s_d = s_d, t_d = t_d, g_d = g_d);
    translate([0, split_pair_spacing / 2, 0])
        dart_split_half(s_d = s_d, t_d = t_d, g_d = g_d);
}

// Support-free horizontal fit-test dart:
// - Exact shaft, tail, catch groove, ramp, collar start (52.6 mm), and dome back stop (63.1 mm)
// - Bottom of shaft has a tiny bed_flat_depth (0.35 mm) flat so the entire shaft
//   sits directly on Z=0 for zero-support lengthwise strength!
// - Collar and dome underside are trimmed cleanly flush to Z=0 so NO supports are needed
//   while preserving exact barrel insertion stops and top/side mushroom profile.
// - Optional recessed size label on top of the front dome/stop for easy identification.
module dart_fit_test_single(
    s_d = shaft_d,
    label = ""
) {
    // Keep groove diameter proportional to shaft or nominal?
    // Keep groove_d scaled slightly with shaft_d so radial catch depth stays ~0.925 mm
    g_d = groove_d + (s_d - shaft_d) * 0.5;
    st = dart_stations();
    total_len = st[6];
    z_axis = s_d / 2 - bed_flat_depth;

    difference() {
        union() {
            // Exact revolved dart shifted so bottom of shaft is -bed_flat_depth below Z=0
            translate([0, 0, z_axis])
                rotate([0, 90, 0])
                    dart_solid_vertical(s_d = s_d, t_d = s_d, g_d = g_d);

            // Add a tiny sacrificial bed-contact bridge under the 2.3 mm catch groove?
            // Actually at 2.7 mm span, Bambu P2S bridges 2.7 mm effortlessly with zero sag!
        }

        // Trim everything below Z = 0 flat to the build plate
        translate([-2, -dome_d, -dome_d])
            cube([total_len + 4, dome_d * 2, dome_d]);

        // Shave a tiny flat pad and engrave size label on top of collar when labeled
        if (label != "") {
            translate([st[4] + 1.0, -2.5, z_axis + collar_d / 2 - 0.30])
                cube([collar_len - 2.0, 5.0, 1.0]);
            translate([st[4] + collar_len / 2, 0, z_axis + collar_d / 2 - 0.70])
                linear_extrude(height = 0.8)
                    text(label, size = 2.2, font = "Liberation Sans:style=Bold",
                         halign = "center", valign = "center", $fn = 12);
        }
    }
}

// 3-size tolerance test plate printed flat with ZERO supports
module dart_fit_test_pack() {
    n = len(test_diameters);
    for (i = [0 : n - 1]) {
        d_val = test_diameters[i];
        y_off = (i - (n - 1) / 2) * test_pack_spacing;
        lbl = str(d_val);
        translate([0, y_off, 0])
            dart_fit_test_single(s_d = d_val, label = lbl);
    }
}

// =============================================================================
// Top-level dispatch
// =============================================================================
if (part == "full_exact") {
    dart_full_exact();
} else if (part == "full_split_halves") {
    dart_full_split_halves();
} else if (part == "fit_test_single") {
    dart_fit_test_single(s_d = shaft_d, label = "");
} else if (part == "fit_test_pack") {
    dart_fit_test_pack();
} else if (part == "vertical_exact") {
    dart_solid_vertical();
} else {
    assert(false, str("Unknown part mode: ", part));
}
