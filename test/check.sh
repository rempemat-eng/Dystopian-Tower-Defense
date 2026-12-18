#!/usr/bin/env bash
# Godot may finish with exit status 0 after a runtime script error.
set -euo pipefail
cd "$(dirname "$0")/.."
log=$(mktemp)
trap 'rm -f "$log"' EXIT
run_godot() {
    if ! "${GODOT:-godot}" --headless "$@" >"$log" 2>&1 || grep -qE '(SCRIPT ERROR|ERROR):' "$log"; then
        cat "$log" >&2
        exit 1
    fi
}
run_suite() {
    run_godot -s "$1"
    if ! grep -E '^[a-zA-Z ]+: [1-9][0-9]* checks, 0 failed$' "$log"; then
        cat "$log" >&2
        exit 1
    fi
}
run_godot --import
python3 tools/reference_report.py
python3 tools/check_assets.py
bash test/survey/check.sh
bash test/survey/check.sh --all-stages
run_suite test/survey/traverse.gd
run_suite test/survey/gallery.gd
run_suite test/survey/machinery.gd
run_suite test/game_test.gd
run_suite test/spells_test.gd
run_suite test/auger_sound_test.gd
run_suite test/road_fx_test.gd
run_suite test/stroke_test.gd
run_suite test/load_motion_test.gd
run_suite test/shift_beats.gd
run_suite test/gate_paint_test.gd
run_suite test/line_fleet_test.gd
run_suite test/road_orders_test.gd
run_suite test/crew_issue_test.gd
run_suite test/dry_road/cab_test.gd
run_godot -s test/dry_road/tread_test.gd
grep -E '^[1-9][0-9]* rolling checks, 0 failed$' "$log"
run_suite test/trial_rig_test.gd
run_suite test/dry_road/runner_test.gd
run_suite test/trial_test.gd
run_suite test/trial_clearance_test.gd
run_suite test/dry_ui_test.gd
run_suite test/camera_test.gd
run_suite test/tilt_test.gd
run_suite test/fitting_test.gd
run_suite test/catalog_test.gd
run_suite test/ending_test.gd
run_suite test/complete_test.gd
run_suite test/repair_hud_test.gd
run_suite test/boss_signals_test.gd
run_suite test/final_rigs_test.gd
run_suite test/finale_test.gd
run_suite test/rules_test.gd
run_suite test/recovery_test.gd
run_suite test/exchange_test.gd
run_suite test/drought_test.gd
run_suite test/exchange_fx_test.gd
run_suite test/profile_rules_test.gd
run_suite test/map_test.gd
run_suite test/layout_test.gd
run_suite test/site_clearance_test.gd
run_suite test/placement_overlap_test.gd
run_suite test/site_survey_test.gd
run_suite test/induction_sites_test.gd
run_suite test/clearance_visual_test.gd
run_suite test/crossing_test.gd
run_suite test/combat_test.gd
run_suite test/reel_test.gd
run_suite test/crew_test.gd
run_suite test/award_test.gd
run_suite test/hud_test.gd
run_suite test/menu_grid_test.gd
run_suite test/safe_exit_test.gd
run_suite test/window_controls_test.gd
run_suite test/planning_test.gd
run_suite test/ledger_test.gd
run_suite test/ledger_proof.gd
run_suite test/quality_test.gd
run_suite test/world_cache_test.gd
run_suite test/hud_cache_test.gd
run_suite test/hud_fade_test.gd
run_suite test/benchmark_test.gd
run_suite test/fleet_tint_test.gd
run_suite test/plant_integrity_test.gd
run_suite test/plant_plate_test.gd
run_suite test/hud_alert_test.gd
run_suite test/effect_pool_test.gd
run_suite test/dock_test.gd
run_suite test/fx_test.gd
run_suite test/physical_fx_test.gd
run_suite test/readability_test.gd
run_suite test/survey_test.gd
run_suite test/portrait_test.gd
run_suite test/sharpness_test.gd
run_suite test/chart_test.gd
run_suite test/model_test.gd
run_suite test/traffic_paint_test.gd
run_suite test/surface_finish_test.gd
run_suite test/fixed_caps_test.gd
run_suite test/pass_fittings_test.gd
run_suite test/service_feeds_test.gd
run_suite test/crew_shadow_test.gd
run_suite test/rig_motion_test.gd
run_suite test/service_clearance_test.gd
run_suite test/asphalt_test.gd
run_suite test/fleet_test.gd
run_suite test/board/regulars_test.gd
run_suite test/dispatch_test.gd
run_suite test/exchange_rigs_test.gd
run_suite test/salt_lesson_test.gd
run_suite test/terrain_test.gd
run_suite test/quarry_test.gd
run_suite test/quarry_overlap_test.gd
run_suite test/salt_art_test.gd
run_suite test/salt_overlap_test.gd
run_suite test/coast_art_test.gd
run_suite test/coast_overlap_test.gd
run_suite test/tide_signs_test.gd
run_suite test/notes_test.gd
run_suite test/tide_test.gd
run_suite test/coast_lesson_test.gd
run_suite test/grade_traffic_test.gd
run_suite test/junction_test.gd
run_suite test/play_gap_test.gd
run_godot -s test/survey/nest_clearance.gd -- --dry --stop=0 --at=9:2439
grep -q "Play hulls: 7 checks, 0 failed" "$log" || { cat "$log" >&2; exit 1; }
run_suite test/wind_test.gd
run_suite test/dust_batch_test.gd
run_suite test/road_guide_test.gd
run_suite test/spillway_test.gd
run_suite test/stress_test.gd
run_suite test/balance_test.gd
run_suite test/kiln_balance_test.gd
run_suite test/transfer_test.gd
run_suite test/audio_test.gd
run_godot -s test/district_score.gd
run_godot -s test/access_text_test.gd
run_godot -s test/access_survey_test.gd
run_godot -s test/ultra/rules.gd
run_godot -s test/season/teaching_test.gd
run_godot -s test/legibility_test.gd
run_godot -s test/key_bindings_test.gd
run_godot -s test/key_routes_test.gd
run_godot -s test/finish/legacy.gd
python3 -B tools/ledger_catalog.py --check
run_suite test/foley_test.gd
run_suite test/profile_test.gd
run_suite test/progression_test.gd
run_suite test/route_test.gd
run_suite test/shift_test.gd
run_suite test/roster_profile_test.gd
run_suite test/crew_van_test.gd
run_suite test/relief_controls_test.gd
run_suite test/register_ui_test.gd
run_suite test/van_shop_test.gd
run_suite test/campaign_test.gd
run_suite test/overtime_test.gd
run_suite test/overtime_profile_test.gd
run_suite test/overtime_controls_test.gd
run_suite test/overtime_ui_test.gd
run_suite test/fuel_test.gd
run_suite test/receiving_test.gd
run_suite test/scene_test.gd
run_suite test/hostile_test.gd
run_suite test/kiln_scene_test.gd
run_suite test/shell_test.gd
# These cover the actual eight-stop main route on every check run. Some
# controllers report transaction counts before their assertion totals.
run_suite test/dry_freight_test.gd
run_suite test/dry_traffic_test.gd
for suite in test/rehearsal_test.gd test/frontier/line/*_test.gd; do
    run_godot -s "$suite"
    # Match the hosted runner. Some suites count fittings or views, not checks.
    if ! grep -E '(^|[[:space:]])0 (failed|failures)($|[^a-z])' "$log"; then
        cat "$log" >&2
        exit 1
    fi
done
run_godot --quit-after 90
echo 'Startup passed'
if [[ "${INLAND:-0}" == 1 ]]; then
    run_suite test/frontier/desk_test.gd
    run_suite test/frontier/copy_test.gd
    run_suite test/frontier/contracts_test.gd
    run_suite test/frontier/feel/shift_test.gd
    run_suite test/frontier/regions/berth_test.gd
    run_suite test/frontier/canal/yard_clearance_test.gd
    run_suite test/frontier/workyards.gd
    run_suite test/frontier/dock/check.gd
    run_suite test/frontier/dock/gear_test.gd
    run_suite test/frontier/thaw/check.gd
    run_suite test/frontier/thaw/inspection.gd
    run_suite test/frontier/winter_clearance_test.gd
    run_suite test/frontier/winter_polish_test.gd
    run_suite test/frontier/west_polish_test.gd
    run_godot -s test/frontier/canal/gauge.gd
    grep -E '^Ropewalk gauge: 0 failed$' "$log"
    run_suite test/frontier/relief/rules_test.gd
    run_suite test/frontier/relief/art/rigs_test.gd
    run_suite test/frontier/relief/desk_test.gd
    run_suite test/frontier/relief/bends_test.gd
    run_godot -s test/frontier/relief/runs.gd
    [[ $(grep -c '^RESULT ' "$log") == 24 ]]
    echo 'Twenty-four Second call orders complete'
    run_suite test/frontier/return/rules_test.gd
    run_godot -s test/frontier/return/runs.gd
    [[ $(grep -c '^RESULT ' "$log") == 12 ]]
    echo 'Twelve Back shift orders complete'
    run_godot -s test/frontier/canal/pilot_test.gd
    grep -E '^Ropewalk · [1-9][0-9]* checks · 0 failed$' "$log"
    run_godot -s test/frontier/mill/check.gd
    grep -E '^Rag mill +/ +[1-9][0-9]* checks +/ +0 failures$' "$log"
    run_godot -s test/frontier/regions/region_test.gd
    grep -E '^Regional checks [1-9][0-9]*, 0 failed$' "$log"
    python3 -B test/frontier/verify_grid.py review/logic/{canal,mill,dock,thaw}
fi
if [[ "${FULL_SPEED:-0}" == 1 ]]; then run_suite test/speed_test.gd; fi
if [[ "${FULL_MATRIX:-0}" == 1 ]]; then run_suite test/challenges_test.gd; fi
if [[ "${FULL_MATRIX:-0}" == 1 ]]; then bash test/matrix.sh; fi
if [[ "${FULL_OVERTIME:-0}" == 1 ]]; then run_suite test/overtime_replay_test.gd; fi
if [[ "${FULL_VAN:-0}" == 1 ]]; then run_suite test/van_replay_test.gd; fi
