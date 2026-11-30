$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$godotExe = Join-Path $projectRoot '.tools/godot/Godot_v4.7.2-stable_win64_console.exe'
if (-not (Test-Path -LiteralPath $godotExe)) { throw 'Godot portátil não encontrado em .tools/godot.' }
$testData = Join-Path $projectRoot '.tools/testdata'
New-Item -ItemType Directory -Force $testData | Out-Null
$previousAppData = $env:APPDATA
$previousLocalAppData = $env:LOCALAPPDATA
try {
    $env:APPDATA = $testData
    $env:LOCALAPPDATA = $testData
    foreach ($test in @('test_state.gd', 'test_flow.gd', 'test_assets.gd', 'test_foundation_dimensions.gd', 'test_map.gd', 'test_daily_collection.gd', 'test_water_mission.gd', 'test_water_tutorial_cistern.gd', 'test_energy_mission.gd', 'test_energy_city_effect.gd', 'test_journal.gd', 'test_settings.gd', 'test_education_data.gd', 'test_education_ui.gd', 'test_education_flow.gd', 'test_education_recycling.gd', 'test_education_progress.gd', 'test_education_compat.gd', 'test_education_assessment.gd', 'test_water_energy_sequence.gd', 'test_inventory.gd', 'test_center.gd', 'test_center_save_feedback.gd', 'test_simulation.gd', 'test_economy.gd', 'test_police.gd', 'test_police_ui.gd', 'test_map_expansion.gd', 'test_city_plaza.gd', 'test_city_destinations.gd', 'test_city_cleanup.gd', 'test_city_overlap.gd', 'test_waste_visuals.gd', 'test_projects.gd', 'test_input.gd', 'test_s3_journey.gd', 'route_certificate.gd', 'test_flora.gd', 'test_mobility.gd', 'test_recycling_drag.gd', 'test_recycling_feedback.gd', 'test_recycling_bin_symbols.gd', 'test_bin_focus.gd', 'test_recic_guide.gd', 'test_recic_interaction.gd', 'test_dialogue_sequence.gd', 'test_intro_story.gd', 'test_save_safety.gd', 'test_save_notice.gd', 'test_mission_save_failure.gd', 'test_tutorial_engine.gd', 'test_tutorial.gd', 'test_tutorial_ui.gd', 'test_tutorial_demo.gd', 'test_full_inventory_ui.gd')) {
        & $godotExe --headless --path (Join-Path $projectRoot 'game') --script "res://tests/$test"
        if ($LASTEXITCODE -ne 0) { throw "Falha no teste $test (código $LASTEXITCODE)." }
    }
} finally {
    $env:APPDATA = $previousAppData
    $env:LOCALAPPDATA = $previousLocalAppData
}
