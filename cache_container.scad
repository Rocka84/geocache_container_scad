// SPDX-License-Identifier: CC-BY-SA-4.0

part = "both"; //["container", "lid", "both", "assembled", "text_only": "text only (use for multicolor printing)", "gasket": "gasket (TPU)"]

/* [Container] */
// Usable interior height including neck/thread (mm)
inner_height = 50; //[15:1:200]
thread_type = "PCO_1881"; //["PCO_1881": "PCO 1881 (PETling kurz, 2.7mm)", "PCO_1810": "PCO 1810 (PETling lang, 3.175mm)", "custom": "Custom diameter (not PETling compatible)"]
// Ignored unless thread_type is "custom" (mm)
inner_diameter = 30; //[10:0.5:120]
// Make container body flush with the lid outer diameter
flush_with_lid = true;
// Wall thickness when not flush with lid (mm)
wall_thickness = 2.5; //[1.2:0.1:10]

/* [Text] */
// Text on side A, first line
Text_A1 = "GCXXXXX";
// Text on side A, second line
Text_A2 = "My Cache Name";
// Text on side B, first line
Text_B1 = "geocaching.com";
// Text on side B, second line
Text_B2 = "";

font = "TeX Gyre HerosCn:style=Bold";
// 0 = auto size
Text_A_size = 0; //[0:0.1:25]
// Use the same auto font size for both lines on side A
Text_A_same_size = false;
Text_A_orientation = "vertical"; //["vertical": "Vertical", "horizontal": "Horizontal"]
// 0 = auto size
Text_B_size = 0; //[0:0.1:25]
// Use the same auto font size for both lines on side B
Text_B_same_size = false;
Text_B_orientation = "vertical"; //["vertical": "Vertical", "horizontal": "Horizontal"]

/* [Logo] */
// Logo instead of text on side A
logo_on_side_A = false;
logo_on_sides = "one"; //["none": "None", "one": "One side (90°)", "both": "Both sides (90° & 270°)"]
logo_size = 20; //[5:0.5:60]
logo_rotate = 0; //[0: "Upright", 90: "Horizontal (like text)"]

/* [Lid] */
lid_eyelet = false;
// Flat TPU gasket thickness inside the lid (0 = disabled)
gasket_h = 1.5; //[0:0.1:2.5]
pole_cap = false;
//Inner diameter of the cap
pole_cap_d = 50.5;
//Outer height of the cap
pole_cap_h = 50;
pole_cap_ridge = true;
pole_cap_reinforcement = true;

/* [Debugging] */
test_cut = false;
// Max horizontal text wrap angle (deg)
text_max_arc = 110; //[30:5:160]
$fn = 300;

module __Customizer_End__(){}

use <fonts/texgyreheroscn-bold.otf>

// PCO-1881 / PCO-1810 (28mm PETling) or custom diameter base dimensions
is_custom = (thread_type == "custom");
is_1810 = (thread_type == "PCO_1810");
// Smoothly scale thread pitch, depth, clearance and walls for large custom diameters (40..100mm)
custom_scale = is_custom ? min(1, max(0, (inner_diameter - 40) / 60)) : 0;

thread_pitch = is_1810 ? 3.175 : 2.7 + 1.3 * custom_scale;
neck_h = is_1810 ? 16.0 : 12.0 + 4.0 * custom_scale;
c_thread_turns = is_1810 ? 2.0 : 1.75;

// 3D-print tolerances and wall thicknesses
container_tol = 0.2;
lid_bore_tol = 0.4 + 0.1 * custom_scale;
lid_crest_tol = 0.2 + 0.1 * custom_scale;
neck_wall = 1.5 + 1.0 * custom_scale;
lid_wall = 1.5 + 1.0 * custom_scale;
thread_depth = 1.0 + 0.5 * custom_scale;

r_inner = is_custom ? inner_diameter / 2 : 11.0;
r_neck = is_custom ? r_inner + neck_wall : 12.5;
r_thread_nominal = is_custom ? r_neck + thread_depth + container_tol : 13.7;
neck_overlap = 0.2;

// Derived radii and heights
r_c_thread = r_thread_nominal - container_tol;
r_lid_inner = r_thread_nominal + lid_bore_tol;
r_lid_crest = r_neck + lid_crest_tol;
r_lid = r_lid_inner + lid_wall;

min_wall = 1.2;
r_outer = flush_with_lid ? r_lid : r_inner + max(min_wall, wall_thickness);
c_lip = r_lid - r_outer;

bottom_chamfer = min(1.5, max(0, r_outer - r_inner));
container_bottom = 1.6 + 0.8 * custom_scale;
min_body_h = max(3.0, bottom_chamfer + (c_lip > 0 ? c_lip + 0.6 : 0) + 0.5);
body_h = max(min_body_h, inner_height + container_bottom - (neck_h - neck_overlap));
actual_inner_h = body_h + neck_h - neck_overlap - container_bottom;

text_z_min = bottom_chamfer;
text_z_max = body_h - (c_lip > 0 ? c_lip + 0.6 : 0);

lid_bottom = (lid_eyelet ? 5 : 2) + 0.8 * custom_scale;
lid_bottom_chamfer = lid_eyelet ? min(4, r_lid - 3) : 1;
lid_cavity_h = neck_h + max(1.0, gasket_h - 0.5);
lid_h = lid_bottom + lid_cavity_h;

total_h_container = body_h + neck_h - neck_overlap;
total_h_assembled = max(body_h + lid_h, pole_cap ? pole_cap_h : 0);

echo(
  str(
    "Dimensions -> Inner: ",
    actual_inner_h,
    "mm (Ø",
    2 * r_inner,
    "mm) | Outer: Ø",
    2 * r_outer,
    "mm (Lid Ø",
    2 * r_lid,
    "mm) | Container (no lid): ",
    total_h_container,
    "mm | Total (with lid): ",
    total_h_assembled,
    "mm"
  )
);
if (actual_inner_h > inner_height + 0.01)
  echo(str("WARNING: inner_height clamped to minimum ", actual_inner_h, "mm for ", thread_type));
if (!flush_with_lid && wall_thickness < min_wall)
  echo(str("WARNING: wall_thickness clamped to minimum ", min_wall, "mm"));
if (pole_cap && pole_cap_d <= 2 * r_lid)
  echo(str("WARNING: pole_cap_d (", pole_cap_d, "mm) must be larger than lid outer diameter (", 2 * r_lid, "mm)"));

thread_flank_angle = 30;

is_webscad = !is_undef($webscad) && $webscad;

function thread_flank_dz(depth, pitch, flank_angle = thread_flank_angle) =
  let (crest_w = pitch / 8) min(depth * tan(flank_angle), (pitch * 0.92 - crest_w) / 2);

function thread_root_w(depth, pitch, flank_angle = thread_flank_angle) =
  pitch / 8 + 2 * thread_flank_dz(depth, pitch, flank_angle);

module thread(
  r_root,
  r_crest,
  pitch,
  length,
  fn = ($fn == 0 ? 36 : $fn),
  flank_angle = thread_flank_angle,
  wall_anchor = 0.5
) {
  inner = r_crest < r_root;
  depth = abs(r_crest - r_root);
  crest_w = pitch / 8;
  flank_dz = thread_flank_dz(depth, pitch, flank_angle);
  root_w = crest_w + 2 * flank_dz;

  // Cross-section [radius, z_offset] ordered clockwise in (r, z) for outward normals
  section =
    inner ? [
        [r_root + wall_anchor, 0],
        [r_root, 0],
        [r_crest, flank_dz],
        [r_crest, flank_dz + crest_w],
        [r_root, root_w],
        [r_root + wall_anchor, root_w],
      ]
    : [
      [r_root - wall_anchor, root_w],
      [r_root, root_w],
      [r_crest, flank_dz + crest_w],
      [r_crest, flank_dz],
      [r_root, 0],
      [r_root - wall_anchor, 0],
    ];

  n = len(section);
  steps = max(1, ceil(length / pitch * fn));

  vertices = [
    for (step = [0:steps]) let (
      frac = step / steps,
      angle = frac * (length / pitch) * 360,
      z_shift = frac * length,
      ca = cos(angle),
      sa = sin(angle)
    ) for (pt = section) [pt[0] * ca, pt[0] * sa, pt[1] + z_shift],
  ];

  last = steps * n;
  start_cap = [for (i = [1:n - 2]) [0, i, i + 1]];
  end_cap = [for (i = [1:n - 2]) [last, last + i + 1, last + i]];
  side_faces = [
    for (step = [0:steps - 1]) let (ring0 = step * n, ring1 = ring0 + n) for (i = [0:n - 1]) let (j = (i + 1) % n) each [
      [ring0 + i, ring1 + i, ring1 + j],
      [ring0 + i, ring1 + j, ring0 + j],
    ],
  ];

  polyhedron(points=vertices, faces=concat(start_cap, side_faces, end_cap), convexity=10);
}

c_thread_len = c_thread_turns * thread_pitch;
c_thread_root_w = thread_root_w(r_c_thread - r_neck, thread_pitch);
c_thread_z = max(0.5, neck_h - 1.0 - (c_thread_len + c_thread_root_w));

module container_thread() {
  render() difference() {
      union() {
        cylinder(r=r_neck, h=neck_h - 0.4);
        translate([0, 0, neck_h - 0.4]) cylinder(r1=r_neck, r2=r_neck - 0.4, h=0.4);
        intersection() {
          translate([0, 0, c_thread_z])
            thread(r_neck, r_c_thread, thread_pitch, c_thread_len);
          translate([0, 0, 0.2])
            cylinder(r=r_c_thread + 1, h=neck_h - 0.6);
        }
      }
      translate([0, 0, -1]) cylinder(r=r_inner, h=neck_h + 2);
      translate([0, 0, neck_h - 0.4])
        cylinder(r1=r_inner, r2=r_inner + 0.45, h=0.45);
    }
}

function sum_list(v, i = 0) =
  i >= len(v) ? 0 : v[i] + sum_list(v, i + 1);

function est_char_width(c) =
  len(search(c, "ijlI1.,!|:;'\" ")) > 0 ? 0.34
  : len(search(c, "frt()-/\\")) > 0 ? 0.45
  : len(search(c, "mwMW@%")) > 0 ? 0.95
  : len(search(c, "ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ")) > 0 ? 0.78
  : 0.62;

// Text width per 1mm font size; uses exact textmetrics() if enabled, else heuristic
function text_unit_width(txt) =
  len(txt) == 0 ? 0
  : let (tm = textmetrics(txt, size=10, font=font)) !is_undef(tm) ? tm.size[0] / 10
  : sum_list([for (i = [0:len(txt) - 1]) est_char_width(txt[i])]) * 1.05;

function auto_line_text_size(txt, two_lines = false, horizontal = false) =
  let (
    avail_z = max(4, (text_z_max - text_z_min) - 6.0),
    w = text_unit_width(txt),
    logo_half_deg = (logo_on_sides != "none") ? (logo_size / 2 / r_outer * 180 / PI) : 0,
    max_arc_deg = (logo_on_sides != "none") ? min(text_max_arc, max(30, 2 * (90 - logo_half_deg - 10))) : text_max_arc,
    avail_arc = r_outer * max_arc_deg * PI / 180,
    max_h = horizontal
      ? min(two_lines ? avail_z / 2.45 : avail_z * 0.65, (two_lines ? 0.36 : 0.50) * r_outer)
      : (two_lines ? 0.36 : 0.45) * r_outer,
    avail_len = horizontal ? avail_arc : avail_z
  ) w <= 0 ? 0 : min(max_h, avail_len / w);

module curved_text(txt, size, thickness = 0.65, cut = false) {
  text_z_center = (text_z_min + text_z_max) / 2;
  difference() {
    intersection() {
      translate([0, 0, text_z_center])
        rotate([-90, 90, 0])
          linear_extrude(r_outer + 2, convexity=10) {
            text(txt, size=size, halign="center", valign="center", font=font);
          }
      translate([0, 0, text_z_min])
        cylinder(r=r_outer + (cut ? 1.0 : 0.01), h=max(0.1, text_z_max - text_z_min));
    }
    translate([0, 0, -1])
      cylinder(r=r_outer - thickness, h=body_h + 2);
  }
}

module curved_text_horizontal(txt, size, z_pos, thickness = 0.65, cut = false) {
  est_w = max(size, text_unit_width(txt) * size * 1.1);
  // Wrap in narrow angular slices for undistorted cylindrical curvature
  slice_arc = max(0.8, r_outer * 5 * PI / 180);
  slices = max(1, ceil(est_w / slice_arc));
  step_w = est_w / slices;

  difference() {
    intersection() {
      union() {
        for (i = [0:slices - 1]) {
          x_i = -est_w / 2 + (i + 0.5) * step_w;
          a_i = x_i / r_outer * 180 / PI;
          rotate([0, 0, a_i])
            translate([0, 0, z_pos])
              rotate([90, 0, 180])
                linear_extrude(r_outer + 2, convexity=10)
                  intersection() {
                    translate([-x_i, 0])
                      text(txt, size=size, halign="center", valign="center", font=font);
                    square([step_w + 0.05, size * 2.5], center=true);
                  }
        }
      }
      translate([0, 0, text_z_min])
        cylinder(r=r_outer + (cut ? 1.0 : 0.01), h=max(0.1, text_z_max - text_z_min));
    }
    translate([0, 0, -1])
      cylinder(r=r_outer - thickness, h=body_h + 2);
  }
}

module create_side_text(t1, t2, manual_size, same_size = false, orientation = "vertical", cut = false) {
  horizontal = (orientation == "horizontal");
  two_lines = (t1 != "" && t2 != "");
  raw_s1 = t1 == "" ? 0 : (manual_size > 0 ? manual_size : auto_line_text_size(t1, two_lines, horizontal));
  raw_s2 = t2 == "" ? 0 : (manual_size > 0 ? manual_size : auto_line_text_size(t2, two_lines, horizontal));
  s1 = (two_lines && same_size) ? min(raw_s1, raw_s2) : raw_s1;
  s2 = (two_lines && same_size) ? min(raw_s1, raw_s2) : raw_s2;
  text_z_center = (text_z_min + text_z_max) / 2;

  if (horizontal) {
    if (two_lines) {
      gap = 0.45 * (s1 + s2) / 2;
      z1 = text_z_center + (s2 + gap) / 2;
      z2 = text_z_center - (s1 + gap) / 2;
      if (s1 > 0)
        curved_text_horizontal(t1, s1, z1, cut=cut);
      if (s2 > 0)
        curved_text_horizontal(t2, s2, z2, cut=cut);
    } else if (s1 > 0) {
      curved_text_horizontal(t1, s1, text_z_center, cut=cut);
    } else if (s2 > 0) {
      curved_text_horizontal(t2, s2, text_z_center, cut=cut);
    }
  } else {
    if (two_lines) {
      gap = 0.45 * (s1 + s2) / 2;
      a1 = ( (s2 + gap) / 2) / r_outer * 180 / PI;
      a2 = -( (s1 + gap) / 2) / r_outer * 180 / PI;
      if (s1 > 0)
        rotate([0, 0, a1])
          curved_text(t1, s1, cut=cut);
      if (s2 > 0)
        rotate([0, 0, a2])
          curved_text(t2, s2, cut=cut);
    } else if (s1 > 0) {
      curved_text(t1, s1, cut=cut);
    } else if (s2 > 0) {
      curved_text(t2, s2, cut=cut);
    }
  }
}

module logo_2d(size = logo_size) {
  scale(size / 21.824)
    translate([-21.824 / 2, -12])
      intersection() {
        if (is_webscad) {
          import("https://cdn.jsdelivr.net/npm/simple-icons/icons/geocaching.svg", dpi=25.4, center=false);
        } else {
          //Please download the logo (e.g. from the URL above) and place it in the same folder as this script
          import("geocaching.svg", dpi=25.4, center=false);
        }
        square([22, 24]);
      }
}

module curved_logo(size = logo_size, thickness = 0.65, cut = false) {
  text_z_center = (text_z_min + text_z_max) / 2;
  difference() {
    intersection() {
      translate([0, 0, text_z_center])
        rotate([90, 0, 180])
          linear_extrude(r_outer + 2, convexity=10)
            rotate([0, 0, -logo_rotate])
              logo_2d(size);
      translate([0, 0, text_z_min])
        cylinder(r=r_outer + (cut ? 1.0 : 0.01), h=max(0.1, text_z_max - text_z_min));
    }
    translate([0, 0, -1])
      cylinder(r=r_outer - thickness, h=body_h + 2);
  }
}

// Align elements to world axes: Side A on -Y (front), Side Logo 1 on -X (left), Side B on +Y (back)
text_base_angle = 180;

module create_text(cut = false) {
  render() rotate([0, 0, text_base_angle]) {
    if (logo_on_side_A)
      curved_logo(cut=cut);
    else
      create_side_text(Text_A1, Text_A2, Text_A_size, Text_A_same_size, Text_A_orientation, cut=cut);

    rotate([0, 0, 180])
      create_side_text(Text_B1, Text_B2, Text_B_size, Text_B_same_size, Text_B_orientation, cut=cut);

    // -90 deg places the side logo between Text_A and Text_B when reading top-to-bottom
    if (logo_on_sides == "one" || logo_on_sides == "both")
      rotate([0, 0, -90])
        curved_logo(cut=cut);
    if (logo_on_sides == "both")
      rotate([0, 0, 90])
        curved_logo(cut=cut);
  }
}

module container() {
  translate([0, 0, body_h - neck_overlap]) container_thread();
  difference() {
    union() {
      if (bottom_chamfer > 0) {
        cylinder(r1=r_outer - bottom_chamfer, r2=r_outer, h=bottom_chamfer);
        translate([0, 0, bottom_chamfer])
          cylinder(r=r_outer, h=body_h - bottom_chamfer);
      } else {
        cylinder(r=r_outer, h=body_h);
      }

      if (c_lip > 0) {
        translate([0, 0, body_h - c_lip - 0.6])
          cylinder(r1=r_outer, r2=r_lid, h=c_lip);
        translate([0, 0, body_h - 0.6])
          cylinder(r=r_lid, h=0.6);
      }
    }
    translate([0, 0, container_bottom])
      union() {
        cylinder(r1=r_inner - 1, r2=r_inner, h=1);
        translate([0, 0, 1]) cylinder(r=r_inner, h=body_h);
      }

    create_text(cut=true);
  }
}

module lid() {
  thread_z_start = gasket_h > 0 ? lid_bottom + gasket_h : lid_bottom - 0.2;
  lid_pole_cap()
    lid_add_eyelet() {
      difference() {
        union() {
          cylinder(r1=r_lid - lid_bottom_chamfer, r2=r_lid, h=lid_bottom_chamfer);
          translate([0, 0, lid_bottom_chamfer]) cylinder(r=r_lid, h=lid_h - lid_bottom_chamfer - 0.4);
          translate([0, 0, lid_h - 0.4]) cylinder(r1=r_lid, r2=r_lid - 0.4, h=0.4);
        }
        translate([0, 0, lid_bottom]) cylinder(r=r_lid_inner, h=lid_cavity_h + 1);
      }
      difference() {
        intersection() {
          translate([0, 0, lid_bottom - thread_pitch])
            thread(r_lid_inner, r_lid_crest, thread_pitch, lid_cavity_h + 2 * thread_pitch);
          translate([0, 0, thread_z_start])
            cylinder(r=r_lid - 0.45, h=lid_h - thread_z_start);
        }
        // 45 deg relief cone so the thread grows out of the lid wall without mid-air overhangs
        if (gasket_h > 0)
          translate([0, 0, thread_z_start - 0.01])
            cylinder(r1=r_lid_inner + 0.01, r2=0, h=r_lid_inner + 0.01);
      }
    }
}

module teardrop_2d(r) {
  circle(r=r);
  rotate(45) square(r);
}

module lid_add_eyelet() {
  if (!lid_eyelet)
    children();
  else {
    hole_r = 1.1;
    hole_z = lid_bottom_chamfer / 2 + 0.1;
    difference() {
      children();
      // Apex points toward +Z (print up) for support-free 45 deg overhang
      translate([0, 0, hole_z])
        rotate([90, 0, 90])
          linear_extrude(height=2 * r_lid + 2, center=true)
            teardrop_2d(hole_r);
    }
  }
}

module lid_pole_cap() {
  children();
  if (pole_cap) {
    //color("white", 0.8)
    difference() {
      d = pole_cap_d + 2 * lid_wall;
      union() {
        cylinder(h=bottom_chamfer, d1=d - bottom_chamfer, d2=d);
        translate([0, 0, bottom_chamfer])
          cylinder(h=pole_cap_h - 2 * bottom_chamfer, d=d);
        translate([0, 0, pole_cap_h - bottom_chamfer])
          cylinder(h=bottom_chamfer, d1=d, d2=d - bottom_chamfer);
      }
      translate([0, 0, lid_bottom]) cylinder(h=pole_cap_h, d=pole_cap_d);
    }
    if (pole_cap_ridge)
      rotate_extrude(360) translate([pole_cap_d / 2 + 0.6, pole_cap_h - 10, 0]) circle(r=0.8);

    //Reinforcement
    b = 45;
    w = 10;
    if (pole_cap_reinforcement && pole_cap_d / 2 > r_lid + 1)
      for (a = [0, 90, 180, 270])
        rotate([0, 0, a])
          intersection() {
            rotate([0, 0, -b / 2])
              rotate_extrude(b)
                translate([r_lid, 0, lid_bottom])
                  polygon(
                    [
                      [0, 0],
                      [0, lid_h - 0.4],
                      [pole_cap_d / 2 - r_lid, 0],
                    ]
                  );

            translate([r_lid - 2, -w / 2, lid_bottom])
              cube([pole_cap_d / 2 - r_lid + 2, w, lid_h]);
          }
  }
}

module create_gasket() {
  h = gasket_h > 0 ? gasket_h : 1.5;
  r_g_inner = r_inner - 0.2;
  r_g_outer = r_lid_inner - 0.15;
  difference() {
    cylinder(r=r_g_outer, h=h);
    translate([0, 0, -1])
      cylinder(r=r_g_inner, h=h + 2);
  }
}

difference() {
  if (part == "container")
    container();
  else if (part == "lid")
    render() lid();
  else if (part == "assembled") {
    // Compute phase angle so container and lid threads mesh in assembled view
    assembled_gap = 0.1;
    l_thread_root_w = thread_root_w(r_lid_inner - r_lid_crest, thread_pitch);
    c_tooth_z0 = (body_h - neck_overlap) + c_thread_z + c_thread_root_w / 2;
    l_tooth_z0 = (body_h + lid_h + assembled_gap) - (lid_bottom - thread_pitch + l_thread_root_w / 2);
    assembled_lid_rot = ( ( (l_tooth_z0 - c_tooth_z0) % thread_pitch) - thread_pitch / 2) / thread_pitch * 360;

    container();
    translate([0, 0, body_h + lid_h + assembled_gap])
      rotate([0, 0, assembled_lid_rot])
        rotate([180, 0, 0])
          lid();
    color("white") create_text();
    if (gasket_h > 0)
      color("grey")
        translate([0, 0, body_h + lid_cavity_h + assembled_gap - gasket_h])
          create_gasket();
  } else if (part == "both") {
    container();
    translate([r_outer + (pole_cap ? pole_cap_d / 2 : r_lid) + 8, 0, 0])
      lid();
  } else if (part == "text_only") {
    create_text();
  } else if (part == "gasket") {
    translate([0, 0, lid_bottom])
      create_gasket();
  }

  if (test_cut) {
    cut_xy = max(r_outer, r_lid, pole_cap ? pole_cap_d / 2 + lid_wall : 0) + 10;
    translate([0, 0, -1])
      rotate([0, 0, -90])
        cube([cut_xy, cut_xy, total_h_assembled + 10]);
  }
}
