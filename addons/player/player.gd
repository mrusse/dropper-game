extends CharacterBody3D

@export var can_move : bool = true
@export var has_gravity : bool = true
@export var can_jump : bool = true
@export var can_sprint : bool = false
@export var can_freefly : bool = false


@export_group("Speeds")
@export var look_speed : float = 0.002
@export var base_speed : float = 7.0
@export var jump_velocity : float = 4.5
@export var sprint_speed : float = 10.0
@export var freefly_speed : float = 25.0

@export var slow_fall_duration_s: float = 2.0
@export var slow_fall_max_speed: float = 6.0

@export_group("Input Actions")
@export var input_left : String = "ui_left"
@export var input_right : String = "ui_right"
@export var input_forward : String = "ui_up"
@export var input_back : String = "ui_down"
@export var input_jump : String = "ui_accept"
@export var input_sprint : String = "sprint"
@export var input_freefly : String = "freefly"

@export var Score_Label: Label

var mouse_captured : bool = true
var look_rotation : Vector2
var move_speed : float = 0.0
var freeflying : bool = false
var falling : bool = false
var game_over: bool = false

var slow_fall_unlocked: bool = false
var slow_fall_time_left: float = 0.0

@onready var head: Node3D = $Head
@onready var collider: CollisionShape3D = $Collider

var look_delta := Vector2.ZERO
const MAX_MOUSE_REL := 80.0

func _ready() -> void:
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed(input_jump):
		if slow_fall_time_left <= 0.0 and $GameOverCanvas.visible == false:
			var inv_label := get_tree().get_first_node_in_group("inv_number") as Label
			var inv_label_number := int(inv_label.text)

			if inv_label_number > 0:
				$Head/slow_mo.play()

				slow_fall_time_left = slow_fall_duration_s
				
				if inv_label_number > 1:
					var cd := get_tree().get_first_node_in_group("inv_time_cooldown")
					if cd:
						cd.call("start", slow_fall_duration_s)

				inv_label_number -= 1

				if inv_label_number < 1:
					inv_label.visible = false
					var inv_icon_time := get_tree().get_first_node_in_group("inv_time") as TextureRect
					var inv_icon_empty := get_tree().get_first_node_in_group("inv_empty") as TextureRect
					inv_icon_time.visible = false
					inv_icon_empty.visible = true

				inv_label.text = str(inv_label_number)

	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		release_mouse()
	if not mouse_captured and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		capture_mouse()
	if mouse_captured and event is InputEventMouseMotion:
		var r: Vector2 = (event as InputEventMouseMotion).relative
		r.x = clamp(r.x, -MAX_MOUSE_REL, MAX_MOUSE_REL)
		r.y = clamp(r.y, -MAX_MOUSE_REL, MAX_MOUSE_REL)
		look_delta += r
	if can_freefly and Input.is_action_just_pressed(input_freefly):
		if not freeflying:
			enable_freefly()
		else:
			disable_freefly()
			
func _process(delta):
	var is_web := OS.get_name() == "Web"
	if mouse_captured and look_delta != Vector2.ZERO:
		var final_delta := look_delta

		if is_web:
			var fps := Engine.get_frames_per_second()
			final_delta *= (delta * fps)

		rotate_look(final_delta)
		look_delta = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if can_freefly and freeflying:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var motion := (head.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		motion *= freefly_speed * delta
		move_and_collide(motion)
		return
	
	if has_gravity:
		#print(collider.global_position.y)
		if not is_on_floor():
			var score_int = int(collider.global_position.y)
			var speed_int = int(velocity.y)
			if score_int > 0:
				score_int = 0
			Score_Label.text = "Distance: " + str(abs(score_int)) + "m"
			
			if(abs(velocity.y) < 50):
				velocity += get_gravity() * delta
			if slow_fall_time_left > 0.0:
				slow_fall_time_left -= delta
				if velocity.y < 0.0:
					velocity.y = max(velocity.y, -slow_fall_max_speed)
			
	if can_jump:
		if Input.is_action_just_pressed(input_jump) and is_on_floor():
			velocity.y = jump_velocity

	if can_sprint and Input.is_action_pressed(input_sprint):
			move_speed = sprint_speed
	else:
		move_speed = base_speed

	if can_move:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if move_dir:
			velocity.x = move_dir.x * move_speed
			velocity.z = move_dir.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			velocity.z = move_toward(velocity.z, 0, move_speed)
	else:
		velocity.x = 0
		velocity.y = 0
	
	if velocity.y < -5:
		falling = true

	if velocity.y > -1 and head.global_position.y < 0 and falling == true:
		velocity.y = 0
		$GameOverCanvas.show_overlay("Game Over")
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_viewport().set_input_as_handled()
		
		if not game_over:
			$Head/cat_song.stop()
			$oof.play(.19)
			game_over = true

	move_and_slide()

func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-85), deg_to_rad(85))
	look_rotation.y -= rot_input.x * look_speed
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)

func enable_freefly():
	collider.disabled = true
	freeflying = true
	velocity = Vector3.ZERO

func disable_freefly():
	collider.disabled = false
	freeflying = false

func capture_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_captured = true

func release_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	mouse_captured = false
