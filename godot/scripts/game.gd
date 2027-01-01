extends Node3D

const POWER := 12.0
const MAX_PULL := 2.3
const BIRD_RADIUS := 0.34
const ORIGIN := Vector3(-5.0, 2.5, 0.0)

var camera: Camera3D
var bird: RigidBody3D
var pigs: Array[RigidBody3D] = []
var blocks: Array[RigidBody3D] = []
var aiming := false
var pull_point := ORIGIN
var shot_active := false
var shots_left := 3
var level := 1
var score := 0
var hud: CanvasLayer
var status_label: Label
var score_label: Label
var level_label: Label
var next_button: Button

func _ready() -> void:
    _build_world()
    _build_hud()
    _new_level()

func _mat(color: Color, roughness := 0.65) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _build_world() -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.12, 0.34, 0.66)
    sky_mat.sky_horizon_color = Color(0.78, 0.88, 0.98)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.ambient_light_energy = 0.8
    env_node.environment = env
    add_child(env_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.shadow_enabled = true
    sun.light_energy = 1.25
    add_child(sun)

    camera = Camera3D.new()
    camera.position = Vector3(0, 5.2, 15.5)
    camera.fov = 48
    camera.look_at(Vector3(0, 2.1, 0))
    add_child(camera)
    camera.current = true

    var floor_body := StaticBody3D.new()
    floor_body.position.y = -0.35
    var floor_mesh := MeshInstance3D.new()
    var floor_box := BoxMesh.new()
    floor_box.size = Vector3(30, 0.7, 12)
    floor_mesh.mesh = floor_box
    floor_mesh.material_override = _mat(Color(0.25, 0.49, 0.20))
    floor_body.add_child(floor_mesh)
    var floor_shape := CollisionShape3D.new()
    var floor_collision := BoxShape3D.new()
    floor_collision.size = floor_box.size
    floor_shape.shape = floor_collision
    floor_body.add_child(floor_shape)
    add_child(floor_body)

    for i in range(5):
        var cloud := MeshInstance3D.new()
        var cloud_mesh := SphereMesh.new()
        cloud_mesh.radius = 0.7
        cloud.mesh = cloud_mesh
        cloud.position = Vector3(-8 + i * 4.0, 7.5 + sin(i) * 1.0, -7)
        cloud.scale = Vector3(1.8, 0.65, 0.6)
        cloud.material_override = _mat(Color(0.97, 0.99, 1.0))
        add_child(cloud)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 16)
    panel.custom_minimum_size = Vector2(260, 78)
    hud.add_child(panel)
    var column := VBoxContainer.new()
    panel.add_child(column)
    level_label = Label.new()
    level_label.add_theme_font_size_override("font_size", 19)
    column.add_child(level_label)
    score_label = Label.new()
    column.add_child(score_label)

    status_label = Label.new()
    status_label.anchor_left = 0.5
    status_label.anchor_right = 0.5
    status_label.offset_left = -260
    status_label.offset_right = 260
    status_label.offset_top = 22
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 23)
    hud.add_child(status_label)

    var controls := HBoxContainer.new()
    controls.anchor_left = 1
    controls.anchor_top = 1
    controls.anchor_right = 1
    controls.anchor_bottom = 1
    controls.offset_left = -300
    controls.offset_top = -68
    controls.offset_right = -18
    controls.offset_bottom = -16
    controls.alignment = BoxContainer.ALIGNMENT_END
    hud.add_child(controls)
    var restart := Button.new()
    restart.text = "↻ Yeniden başlat"
    restart.pressed.connect(_new_level)
    controls.add_child(restart)
    next_button = Button.new()
    next_button.text = "Sonraki bölüm ▶"
    next_button.visible = false
    next_button.pressed.connect(_next_level)
    controls.add_child(next_button)

func _new_level() -> void:
    for n in get_children():
        if n is RigidBody3D:
            n.queue_free()
    pigs.clear()
    blocks.clear()
    shots_left = 3
    shot_active = false
    aiming = false
    next_button.visible = false
    _make_slingshot()
    _make_bird()
    _make_fortress()
    _update_hud()
    status_label.text = "Kuşu geriye çek ve bırak!"

func _make_slingshot() -> void:
    var wood := _mat(Color(0.28, 0.12, 0.045))
    _static_box(Vector3(-5.5, 1.0, 0), Vector3(0.25, 2.0, 0.35), wood)
    _static_box(Vector3(-4.55, 1.0, 0), Vector3(0.25, 2.0, 0.35), wood)

func _make_bird() -> void:
    bird = RigidBody3D.new()
    bird.position = ORIGIN
    bird.mass = 1.0
    bird.freeze = true
    bird.linear_damp = 0.12
    var body := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = BIRD_RADIUS
    sphere.height = BIRD_RADIUS * 2.0
    body.mesh = sphere
    body.material_override = _mat(Color(0.86, 0.12, 0.07), 0.3)
    bird.add_child(body)
    _add_face(bird, true)
    var shape := CollisionShape3D.new()
    var collision := SphereShape3D.new()
    collision.radius = BIRD_RADIUS
    shape.shape = collision
    bird.add_child(shape)
    add_child(bird)

func _add_face(parent: Node3D, is_bird: bool) -> void:
    var eye_mat := _mat(Color(0.98, 0.98, 0.9))
    var pupil_mat := _mat(Color(0.025, 0.02, 0.02))
    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        var em := SphereMesh.new()
        em.radius = 0.105
        eye.mesh = em
        eye.position = Vector3(side * 0.13, 0.12, -0.27)
        eye.material_override = eye_mat
        parent.add_child(eye)
        var pupil := MeshInstance3D.new()
        var pm := SphereMesh.new()
        pm.radius = 0.048
        pupil.mesh = pm
        pupil.position = eye.position + Vector3(0, 0, -0.08)
        pupil.material_override = pupil_mat
        parent.add_child(pupil)
    if is_bird:
        var beak := MeshInstance3D.new()
        var bm := PrismMesh.new()
        bm.size = Vector3(0.28, 0.18, 0.24)
        beak.mesh = bm
        beak.position = Vector3(0, -0.04, -0.37)
        beak.material_override = _mat(Color(1.0, 0.53, 0.04))
        parent.add_child(beak)

func _make_fortress() -> void:
    var x := 4.0 + (level - 1) * 0.35
    var wood := _mat(Color(0.55, 0.30, 0.12))
    var stone := _mat(Color(0.48, 0.53, 0.58))
    var glass := _mat(Color(0.30, 0.72, 0.88, 0.7), 0.2)
    _make_block(Vector3(x, 0.65, 0), Vector3(0.35, 1.3, 0.55), wood)
    _make_block(Vector3(x + 2, 0.65, 0), Vector3(0.35, 1.3, 0.55), wood)
    _make_block(Vector3(x + 1, 1.48, 0), Vector3(2.4, 0.28, 0.65), stone)
    _make_block(Vector3(x, 2.45, 0), Vector3(0.32, 1.55, 0.55), stone)
    _make_block(Vector3(x + 2, 2.45, 0), Vector3(0.32, 1.55, 0.55), stone)
    _make_block(Vector3(x + 1, 3.42, 0), Vector3(2.4, 0.25, 0.65), glass)
    _make_pig(Vector3(x + 1, 0.35, -0.55))
    _make_pig(Vector3(x + 1, 1.95, -0.55))
    if level >= 2:
        _make_block(Vector3(x + 3, 0.7, -0.3), Vector3(0.3, 1.4, 0.5), wood)
        _make_block(Vector3(x + 4, 0.7, -0.3), Vector3(0.3, 1.4, 0.5), wood)
        _make_block(Vector3(x + 3.5, 1.55, -0.3), Vector3(1.5, 0.25, 0.55), stone)
        _make_pig(Vector3(x + 3.5, 1.9, -0.7))

func _make_block(pos: Vector3, size: Vector3, mat: Material) -> void:
    var rb := RigidBody3D.new()
    rb.position = pos
    rb.mass = maxf(0.7, size.x * size.y * size.z * 2.0)
    var mesh := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mesh.mesh = bm
    mesh.material_override = mat
    rb.add_child(mesh)
    var cs := CollisionShape3D.new()
    var bs := BoxShape3D.new()
    bs.size = size
    cs.shape = bs
    rb.add_child(cs)
    add_child(rb)
    blocks.append(rb)

func _make_pig(pos: Vector3) -> void:
    var pig := RigidBody3D.new()
    pig.position = pos
    pig.mass = 0.8
    var mesh := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.36
    sphere.height = 0.72
    mesh.mesh = sphere
    mesh.material_override = _mat(Color(0.34, 0.72, 0.16), 0.35)
    pig.add_child(mesh)
    _add_face(pig, false)
    var cs := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 0.36
    cs.shape = shape
    pig.add_child(cs)
    add_child(pig)
    pigs.append(pig)

func _static_box(pos: Vector3, size: Vector3, mat: Material) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mesh.mesh = bm
    mesh.material_override = mat
    body.add_child(mesh)
    var cs := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    cs.shape = shape
    body.add_child(cs)
    add_child(body)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _begin_aim(event.position)
        elif aiming:
            _launch()
    elif event is InputEventMouseMotion and aiming:
        _drag(event.position)
    elif event is InputEventScreenTouch:
        if event.pressed:
            _begin_aim(event.position)
        elif aiming:
            _launch()
    elif event is InputEventScreenDrag and aiming:
        _drag(event.position)

func _begin_aim(screen: Vector2) -> void:
    if shot_active or not is_instance_valid(bird) or shots_left <= 0:
        return
    if camera.unproject_position(bird.global_position).distance_to(screen) < 100:
        aiming = true
        _drag(screen)

func _drag(screen: Vector2) -> void:
    var ray_from := camera.project_ray_origin(screen)
    var ray_dir := camera.project_ray_normal(screen)
    var hit = Plane(Vector3.FORWARD, 0).intersects_ray(ray_from, ray_dir)
    if hit == null:
        return
    var offset: Vector3 = hit - ORIGIN
    offset.x = clampf(offset.x, -2.0, 1.5)
    offset.y = clampf(offset.y, -1.6, 2.0)
    if offset.length() > MAX_PULL:
        offset = offset.normalized() * MAX_PULL
    pull_point = ORIGIN + offset
    bird.global_position = pull_point

func _launch() -> void:
    aiming = false
    var impulse := (ORIGIN - pull_point) * POWER
    if impulse.length() < 3.0:
        bird.global_position = ORIGIN
        return
    bird.freeze = false
    bird.apply_central_impulse(impulse)
    shot_active = true
    shots_left -= 1
    status_label.text = "İsabet ettir!"

func _process(_delta: float) -> void:
    if shot_active and is_instance_valid(bird):
        if bird.global_position.y < -3.0 or absf(bird.global_position.x) > 20.0 or (bird.linear_velocity.length() < 0.3 and bird.global_position.y < 0.8):
            _end_shot()
    var alive := 0
    for pig in pigs:
        if is_instance_valid(pig) and pig.global_position.y > -2:
            alive += 1
    if pigs.size() > 0 and alive == 0:
        status_label.text = "HARİKA! TÜM DOMUZLAR YENİLDİ!"
        next_button.visible = true
        shot_active = true

func _end_shot() -> void:
    if not shot_active:
        return
    shot_active = false
    if is_instance_valid(bird):
        bird.freeze = true
        bird.visible = false
    if _living_pigs() > 0 and shots_left > 0:
        await get_tree().create_timer(0.7).timeout
        _make_bird()
        status_label.text = "Sıradaki kuş hazır!"
    elif _living_pigs() > 0:
        status_label.text = "Atışlar bitti! Yeniden dene."
    _update_hud()

func _living_pigs() -> int:
    var total := 0
    for pig in pigs:
        if is_instance_valid(pig) and pig.global_position.y > -2:
            total += 1
    return total

func _next_level() -> void:
    score += _living_pigs() * 100
    level += 1
    _new_level()

func _update_hud() -> void:
    level_label.text = "BÖLÜM %d  •  KUŞ: %d" % [level, shots_left]
    score_label.text = "PUAN: %d  •  DOMUZ: %d" % [score, _living_pigs()]
