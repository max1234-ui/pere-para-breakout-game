extends CharacterBody2D

@export var movementSpeed = 400
@export var bounce = 1
@export var bg_interval = 1

var sad: AudioStreamPlayer
var stop_timer: Timer

var bg: TextureRect
var bg_timer: Timer
var bg_images: Array[Texture2D] = []
var video: VideoStreamPlayer

func _ready():
	velocity = Vector2(movementSpeed * 0.4, movementSpeed)

	sad = AudioStreamPlayer.new()
	sad.stream = load("res://sad.mp3")
	sad.stream.loop = true
	add_child(sad)
	sad.play()

	stop_timer = Timer.new()
	stop_timer.one_shot = true
	stop_timer.wait_time = 0.5
	stop_timer.timeout.connect(_on_stop_timer_timeout)
	add_child(stop_timer)

	_setup_background()
	bg_timer.start()

func _setup_background():
	var paths: Array[String] = []
	var dir = DirAccess.open("res://backgrounds")
	if dir:
		for file in dir.get_files():
			file = file.trim_suffix(".import").trim_suffix(".remap")
			if file.get_extension().to_lower() in ["png", "jpg", "jpeg", "webp"]:
				var path = "res://backgrounds/" + file
				if path not in paths:
					paths.append(path)
	for path in paths:
		bg_images.append(load(path))

	var layer = CanvasLayer.new()
	layer.layer = -1
	add_child(layer)

	bg = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	layer.add_child(bg)

	video = VideoStreamPlayer.new()
	video.stream = load("res://primo.ogv")
	video.set_anchors_preset(Control.PRESET_FULL_RECT)
	video.expand = true
	video.loop = true
	video.visible = false
	layer.add_child(video)

	bg_timer = Timer.new()
	bg_timer.wait_time = bg_interval
	bg_timer.timeout.connect(_next_background)
	add_child(bg_timer)

	_next_background()

func _next_background():
	if bg_images.is_empty():
		return
	var next = bg_images.pick_random()
	if bg_images.size() > 1:
		while next == bg.texture:
			next = bg_images.pick_random()
	bg.texture = next

func _on_stop_timer_timeout():
	video.stop()
	video.visible = false
	sad.stream_paused = false
	bg_timer.start()

func _physics_process(delta):
	var collision = move_and_collide(velocity * delta)
	if collision:
		velocity = velocity.bounce(collision.get_normal()) * bounce
		var other = collision.get_collider()
		if other.is_in_group("bricks"):
			other.queue_free()
			sad.stream_paused = true
			bg_timer.stop()
			if not video.is_playing():
				video.visible = true
				video.play()
			stop_timer.start()
