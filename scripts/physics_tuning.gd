extends Resource

@export_group("Movimento")
@export_range(1.0, 500.0) var walk_speed: = 186.0
@export_range(1.0, 600.0) var run_speed: = 278.0
@export_range(1.0, 5000.0) var acceleration: = 1850.0
@export_range(1.0, 5000.0) var braking: = 2350.0
@export_range(1.0, 5000.0) var turning: = 3000.0
@export_range(0.1, 2.0) var wet_grip: = 0.63
@export_range(0.1, 2.0) var grass_grip: = 0.82
@export_range(20.0, 1000.0) var enemy_acceleration: = 850.0
@export_range(20.0, 1500.0) var enemy_braking: = 1050.0
@export_range(0.0, 1.0) var separation: = 0.55

@export_group("Impacto")
@export_range(0.1, 10.0) var player_mass: = 1.0
@export_range(0.1, 10.0) var heavy_mass: = 2.3
@export_range(0.1, 20.0) var boss_mass: = 4.0
@export_range(0.0, 20.0) var knockback: = 6.0
@export_range(1.0, 3000.0) var impact_braking: = 1050.0
@export_range(0.0, 200.0) var prop_push: = 115.0
@export_range(0.1, 15.0) var light_crate_mass: = 0.85
@export_range(0.1, 15.0) var heavy_crate_mass: = 3.2
@export_range(0.0, 1.0) var crate_friction: = 0.75
@export_range(1.0, 500.0) var crate_inertia_per_mass: = 95.0

@export_group("Câmara")
@export_range(1.0, 20.0) var camera_smoothing: = 8.0
@export_range(0.0, 32.0) var camera_lookahead: = 19.0
@export_range(0.0, 8.0) var camera_shake: = 3.0
