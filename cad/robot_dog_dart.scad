// =============================================================================
// Tueesn Robot Dog — Parametric Replacement Dart (1-Piece & 2-Piece Soft-Tip)
// =============================================================================
// Calibrated from metric tape-measure photos + side-by-side printed fit-test
// comparison (v2 verified working & test-fired on Bambu Lab P2S in PETG).
//
// IMPORTANT PRINT STRENGTH NOTE:
// The catch groove neck is 2.50 mm in diameter. Printing shafts HORIZONTALLY
// with 6+ wall loops runs continuous filament strands lengthwise through the
// catch neck for ~5-10x higher bending/snap strength than vertical printing.
//
// Supported `part` modes (set via CLI `-D part="..."` or OpenSCAD Customizer):
//   "2pc_shaft"         - 2-piece rigid PETG shaft with dual retention barbs
//                         (horizontal, 360° round, sits directly on bed)
//   "2pc_tip"           - 2-piece soft TPU 90A mushroom tip with 45° support-
//                         free underside flare, barb pockets & cushion cavity
//   "2pc_tip_exact"     - 2-piece soft TPU 90A tip with exact OEM 90° dome back
//   "full_exact"        - 1-piece exact OEM profile, lying horizontal (supports)
//   "full_split_halves" - 1-piece exact OEM profile split lengthwise (no supports)
//   "fit_test_single"   - Single support-free flat-bottom fit-test dart
//   "fit_test_pack"     - 3-dart tolerance plate (4.15 / 4.25 / 4.35 mm)
//   "vertical_exact"    - Exact 1-piece OEM profile standing upright (reference)
// =============================================================================

/* [Output Variant] */
part = "full_exact"; // ["2pc_shaft", "2pc_tip", "2pc_tip_exact", "full_exact", "full_split_halves", "fit_test_single", "fit_test_pack", "vertical_exact"]

/* [Critical Fit & Catch Dimensions (mm)] */
// Main shaft outer diameter (slides inside launcher barrel; 4.25 mm verified smooth fit)
shaft_d = 4.25;
// Tail cylinder outer diameter (OEM matches shaft diameter)
tail_d = 4.25;
// Tail length from rounded rear tip to the 90-degree catch shoulder (v2 calibrated)
tail_len = 12.6;
// Catch groove neck diameter (v2 calibrated to OEM 2.50 mm; verified catch & fire)
groove_d = 2.50;
// Catch groove flat axial length
groove_len = 2.70;
// Conical ramp length transitioning from groove back up to main shaft
ramp_len = 2.20;
// Exposed straight shaft length between ramp end and front collar
exposed_shaft_len = 34.7;

/* [Front Collar & Mushroom Tip Dimensions (mm)] */
// Front collar outer diameter (OEM soft sleeve)
collar_d = 6.00;
// Front collar axial length
collar_len = 10.5;
// Mushroom bumper dome maximum outer diameter
dome_d = 11.2;
// Mushroom bumper dome axial length (semi-ellipsoidal profile)
dome_len = 8.1;

/* [2-Piece PETG Shaft + TPU 90A Tip Joint (mm)] */
// Mounting stem core outer diameter inside the TPU collar
stem_d = 3.40;
// Dual rounded retention barb outer diameter (interlocks into TPU pockets)
stem_barb_d = 4.00;
// Mounting stem length past the collar stop shoulder
stem_len = 11.0;
// Radial-equivalent diametral clearance on TPU bore (-0.05 mm = snug interference for TPU 90A)
tip_bore_clearance = -0.05;
// Add a support-free 45-deg internal air-cushion chamber inside the TPU dome for softer impacts
tip_cushion_cavity = true;
// Internal cushion chamber diameter (only used when tip_cushion_cavity = true)
tip_cavity_d = 4.50;

/* [Fine Details & Stress Relief (mm)] */
// Tiny edge break on the outer rim of the 90-deg catch lip (prevents print burr)
catch_outer_chamfer = 0.12;
// Generous root fillet at the inner corner of the catch groove (reduces snap stress)
groove_root_fillet = 0.35;
// Rear bevel where the collar meets the shaft (1-piece variants)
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
    t_len + g_len + r_len + s_len,                          // 4: collar start (52.2 mm)
    t_len + g_len + r_len + s_len + c_len,                  // 5: dome back face (62.7 mm)
    t_len + g_len + r_len + s_len + c_len + d_len           // 6: nose apex (70.8 mm)
];

// =============================================================================
// Shared 2D arc helpers (strictly positive X for intermediate points; poles closed by caller)
// =============================================================================
function hemisphere_arc(r, z_center, n_steps = 12) = [
    for (i = [1 : n_steps])
        let(a = -90 + 90 * i / n_steps)
        [r * cos(a), z_center + r * sin(a)]
];

function top_hemisphere_arc(r, z_center, n_steps = 12) = [
    for (i = [1 : n_steps - 1])
        let(a = 90 * i / n_steps)
        [r * cos(a), z_center + r * sin(a)]
];

function semi_ellipse_arc(r_max, z_base, len, rim_r = 0.25, n_steps = 20) =
    concat(
        rim_r > 0 ? [
            [r_max - rim_r, z_base],
            [r_max - rim_r * (1 - cos(45)), z_base + rim_r * (1 - sin(45))],
            [r_max, z_base + rim_r]
        ] : [[r_max, z_base]],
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

// =============================================================================
// Common rear body profile: tail tip -> catch groove -> ramp -> straight shaft
// =============================================================================
function rear_body_points(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d,
    t_len = tail_len,
    g_len = groove_len,
    r_len = ramp_len,
    s_len = exposed_shaft_len
) =
    let(
        s_r = s_d / 2,
        t_r = t_d / 2,
        g_r = g_d / 2,
        st = dart_stations(t_len, g_len, r_len, s_len, collar_len, dome_len),
        z_catch  = st[1],
        z_ramp0  = st[2],
        z_ramp1  = st[3],
        z_collar = st[4],
        ch       = min(catch_outer_chamfer, (t_r - g_r) * 0.3),
        rf       = min(groove_root_fillet, (t_r - g_r) * 0.4, g_len * 0.25)
    )
    concat(
        [[0, 0]],
        hemisphere_arc(t_r, t_r, 12),
        [
            [t_r, z_catch - ch],
            [t_r - ch, z_catch],
            [g_r + rf, z_catch],
            [g_r + rf * 0.293, z_catch + rf * 0.293],
            [g_r, z_catch + rf],
            [g_r, z_ramp0 - rf * 0.5],
            [g_r + (s_r - g_r) * 0.08, z_ramp0 + r_len * 0.06],
            [s_r - (s_r - g_r) * 0.08, z_ramp1 - r_len * 0.06],
            [s_r, z_ramp1 + 0.15],
            [s_r, z_collar]
        ]
    );

// =============================================================================
// 1-Piece Exact Profile (rear body + collar + semi-ellipsoidal mushroom dome)
// =============================================================================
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
        c_r = c_d / 2,
        d_r = d_d / 2,
        st = dart_stations(t_len, g_len, r_len, s_len, c_len, d_len),
        z_collar = st[4],
        z_dome   = st[5],
        z_tip    = st[6],
        cb       = min(collar_rear_bevel, (c_r - s_r) * 0.8)
    )
    concat(
        rear_body_points(s_d, t_d, g_d, t_len, g_len, r_len, s_len),
        [
            [c_r - cb * 0.4, z_collar + cb * 0.4],
            [c_r, z_collar + cb],
            [c_r, z_dome]
        ],
        semi_ellipse_arc(d_r, z_dome, d_len, dome_rim_radius, 20),
        [[0, z_tip]]
    );

// =============================================================================
// 2-Piece Rigid PETG Shaft Profile (with dual rounded retention barbs)
// =============================================================================
function shaft_2pc_profile_points(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d
) =
    let(
        s_r = s_d / 2,
        st = dart_stations(),
        zc = st[4],                 // 52.2 mm collar stop shoulder
        sr = stem_d / 2,            // 1.70 mm stem core radius
        br = stem_barb_d / 2,       // 2.00 mm barb crest radius
        sf = min(0.25, (s_r - sr) * 0.6), // small stress-relief fillet at shoulder
        z_end = zc + stem_len       // 63.2 mm stem nose tip
    )
    concat(
        rear_body_points(s_d, t_d, g_d),
        [
            // Positive axial stop shoulder for TPU collar rear face
            [sr + sf, zc],
            [sr + sf * 0.293, zc + sf * 0.293],
            [sr, zc + sf],

            // Barb 1 (steeper rear retention face, gentle front push-on ramp)
            [sr, zc + 2.35],
            [br, zc + 2.80],
            [br, zc + 3.35],
            [sr, zc + 4.10],

            // Inter-barb locking valley
            [sr, zc + 6.10],

            // Barb 2
            [br, zc + 6.55],
            [br, zc + 7.10],
            [sr, zc + 7.85],

            // Straight stem up to rounded nose cap
            [sr, z_end - sr]
        ],
        top_hemisphere_arc(sr, z_end - sr, 10),
        [[0, z_end]]
    );

// =============================================================================
// 2-Piece Soft TPU 90A Tip Profile (vertical, Z=0 at collar rear face)
// Single closed 2D hollow-wall polygon => zero 3D booleans, guaranteed manifold!
// =============================================================================
function tip_2pc_profile_points(support_free = true) =
    let(
        c_r  = collar_d / 2,                              // 3.00 mm
        d_r  = dome_d / 2,                                // 5.60 mm
        h_tot = collar_len + dome_len,                    // 18.60 mm
        flare_h = d_r - c_r,                              // 2.60 mm (exact 45-deg flare)
        b_r  = stem_d / 2 + tip_bore_clearance / 2,       // 1.675 mm snug TPU bore
        bp_r = stem_barb_d / 2 + tip_bore_clearance / 2,  // 1.975 mm barb pocket
        entry_r = min(c_r - 0.55, b_r + 0.45),            // ~2.125 mm funnel lead-in
        cav_r = tip_cavity_d / 2,                         // 2.25 mm cushion cavity
        z_stem = stem_len,                                // 11.0 mm stem nose station
        // Outer dome curve
        outer_dome = support_free
            ? concat(
                [[c_r, collar_len]],
                semi_ellipse_arc(d_r, collar_len + flare_h, h_tot - (collar_len + flare_h), 0, 20)
              )
            : concat(
                [[c_r, collar_len]],
                semi_ellipse_arc(d_r, collar_len, dome_len, dome_rim_radius, 20)
              ),
        // Inner cavity top & transition down to stem nose station
        inner_top = tip_cushion_cavity
            ? [
                // 45-deg support-free conical roof closing on Z axis
                [0, z_stem + 0.60 + 1.80 + cav_r],        // z = 15.65 mm (2.95 mm nose wall)
                [cav_r, z_stem + 0.60 + 1.80],            // z = 13.40 mm
                [cav_r, z_stem + 0.60],                   // z = 11.60 mm (45-deg entry flare)
                [b_r, z_stem]                             // z = 11.00 mm
              ]
            : [
                [0, z_stem + b_r],                        // 45-deg support-free blind cone
                [b_r, z_stem]
              ]
    )
    concat(
        // Bottom collar ring (Z = 0) with tiny outer elephant-foot relief chamfer
        [
            [entry_r, 0],
            [c_r - 0.25, 0],
            [c_r, 0.25]
        ],
        outer_dome,
        [[0, h_tot]],
        // Inner bore descending from cushion roof back down to Z = 0
        inner_top,
        [
            // Matching pocket for Barb 2
            [b_r, 7.85],
            [bp_r, 7.10],
            [bp_r, 6.55],
            [b_r, 6.10],

            // Middle locking neck
            [b_r, 4.10],

            // Matching pocket for Barb 1
            [bp_r, 3.35],
            [bp_r, 2.80],
            [b_r, 2.35],

            // Lower locking neck & funnel entry chamfer
            [b_r, 0.50]
        ]
    );

// =============================================================================
// Core 3D Solids
// =============================================================================

// Exact axially symmetric 1-piece dart along +Z (tail at Z=0, nose at Z=70.8 mm)
module dart_solid_vertical(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d,
    c_d = collar_d,
    d_d = dome_d
) {
    rotate_extrude(angle = 360, convexity = 6)
        polygon(points = dart_profile_points(
            s_d = s_d, t_d = t_d, g_d = g_d, c_d = c_d, d_d = d_d
        ));
}

// 2-Piece Rigid PETG Shaft oriented horizontally along +X, resting on Z=0
module dart_2pc_shaft(
    s_d = shaft_d,
    t_d = tail_d,
    g_d = groove_d
) {
    translate([0, 0, max(s_d, t_d) / 2])
        rotate([0, 90, 0])
            rotate_extrude(angle = 360, convexity = 6)
                polygon(points = shaft_2pc_profile_points(s_d = s_d, t_d = t_d, g_d = g_d));
}

// 2-Piece Soft TPU 90A Tip standing upright collar-down on Z=0
module dart_2pc_tip(support_free = true) {
    rotate_extrude(angle = 360, convexity = 6)
        polygon(points = tip_2pc_profile_points(support_free = support_free));
}

// Exact 1-piece dart oriented horizontally along +X, resting on Z=0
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
    g_d = groove_d
) {
    st = dart_stations();
    total_len = st[6];
    difference() {
        rotate([0, 90, 0])
            dart_solid_vertical(s_d = s_d, t_d = t_d, g_d = g_d);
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

// Support-free horizontal fit-test dart (flat bottom for quick barrel-fit checks)
module dart_fit_test_single(
    s_d = shaft_d,
    label = ""
) {
    g_d = groove_d + (s_d - shaft_d) * 0.5;
    st = dart_stations();
    total_len = st[6];
    z_axis = s_d / 2 - bed_flat_depth;

    difference() {
        translate([0, 0, z_axis])
            rotate([0, 90, 0])
                dart_solid_vertical(s_d = s_d, t_d = s_d, g_d = g_d);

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
if (part == "2pc_shaft") {
    dart_2pc_shaft();
} else if (part == "2pc_tip") {
    dart_2pc_tip(support_free = true);
} else if (part == "2pc_tip_exact") {
    dart_2pc_tip(support_free = false);
} else if (part == "full_exact") {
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
