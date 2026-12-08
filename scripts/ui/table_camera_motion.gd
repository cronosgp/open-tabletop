extends RefCounted

static func offset(yaw: float, pitch: float, distance: float) -> Vector3:
	return Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * distance

static func zoom_weight(delta: float, motion: bool) -> float:
	return 1.0 - exp(-18.0 * delta) if motion else 1.0

static func pan_weight(delta: float, motion: bool) -> float:
	return 1.0 - exp(-16.0 * minf(maxf(delta, 0.0), 0.05)) if motion else 1.0

static func orbit_weight(delta: float, motion: bool) -> float:
	return 1.0 - exp(-20.0 * minf(maxf(delta, 0.0), 0.05)) if motion else 1.0

static func orbit_velocity_weight(delta: float, motion: bool) -> float:
	return 1.0 - exp(-16.0 * minf(maxf(delta, 0.0), 0.05)) if motion else 1.0

static func ground_anchor(camera: Camera3D, screen: Vector2, elevation: float = 0.0) -> Variant:
	var origin := camera.project_ray_origin(screen)
	var direction := camera.project_ray_normal(screen)
	return Plane(Vector3.UP, elevation).intersects_ray(origin, direction)

static func anchored_pivot(pivot: Vector3, anchor: Variant, ratio: float) -> Vector3:
	if not anchor is Vector3: return pivot
	var shift: Vector3 = (anchor - pivot) * (1.0 - ratio)
	shift.y = 0.0
	return pivot + shift

static func next_trauma(trauma: float, delta: float, decay: float = 1.8) -> float:
	if trauma <= 0.0:
		return 0.0
	return maxf(0.0, trauma - decay * maxf(0.0, delta))

static func shake_offset(trauma: float, elapsed: float, max_offset: Vector2 = Vector2(0.32, 0.22), reduced_motion: bool = false) -> Vector3:
	if reduced_motion or trauma <= 0.0:
		return Vector3.ZERO
	var strength := clampf(trauma, 0.0, 1.0)
	strength = strength * strength
	return Vector3(
		max_offset.x * strength * sin(elapsed * 37.0),
		max_offset.y * strength * sin(elapsed * 49.0),
		0.0
	)
