extends MultiMeshInstance3D
## Buhar ve toz: az sayıda, kameraya dönük, toplamalı parçacık.

const N := 220
var _p := []
var _sira := 0

func _ready() -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.vertex_color_use_as_albedo = true; m.albedo_texture = load("res://textures/puff.png"); m.disable_fog = true
	var q := QuadMesh.new(); q.size = Vector2(0.38, 0.38); q.material = m
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_colors = true; multimesh.mesh = q; multimesh.instance_count = N
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-20, -10, -20), Vector3(40, 30, 40))
	for i in N: _p.append(null); multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3(0, -50, 0))); multimesh.set_instance_color(i, Color.BLACK)

func emit(o: Vector3, yon: Vector3, n: int, hiz: float) -> void:
	for i in mini(n, Cfg.KADEME[Ayar.d.quality].parcacik):
		var v := Vector3(yon.x * hiz * randf_range(0.2, 1) + randf_range(-0.3, 0.3), yon.y * hiz * randf_range(0.2, 1) + randf_range(-0.1, 0.5), yon.z * hiz * randf_range(0.2, 1) + randf_range(-0.3, 0.3))
		_p[_sira] = {"p": o + Vector3(randf_range(-0.2, 0.2), randf_range(-0.15, 0.15), randf_range(-0.1, 0.1)), "v": v, "t": 0.0, "omur": randf_range(1.2, 3.4)}; _sira = (_sira + 1) % N

func ilerlet(dt: float) -> void:
	for i in N:
		var q = _p[i]
		if q == null: continue
		q.t += dt; q.v *= exp(-2.4 * dt); q.v.y += 0.05 * dt; q.p += q.v * dt
		var a: float = 0.0 if q.t >= q.omur else 0.085 * minf(1.0, q.t * 9.0) * (1.0 - q.t / q.omur)
		multimesh.set_instance_transform(i, Transform3D(Basis(), q.p)); multimesh.set_instance_color(i, Color(a, a, a * 0.95))
		if q.t >= q.omur: _p[i] = null
