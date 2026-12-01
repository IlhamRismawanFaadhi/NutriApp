extends SubViewportContainer

@onready var sub_viewport: SubViewport = $SubViewport
@onready var camera_live_display: TextureRect = $SubViewport/Photos
@onready var debug_label: RichTextLabel = $SubViewport/Photos/Panel/RichTextLabel
signal photo_captured(image_base64: String)
var _active_feed: CameraFeed = null
var _live_texture: Texture2D = null
var _live_material: ShaderMaterial = null
var _is_captured: bool = false

func _ready() -> void:
	CameraServer.camera_feed_added.connect(_on_camera_feed_added)
	debug_label.text = "Memulai..."
	
	if OS.get_name() == "Android":
		if "android.permission.CAMERA" in OS.get_granted_permissions():
			_start_camera()
		else:
			debug_label.text = "Meminta izin kamera..."
			get_tree().on_request_permissions_result.connect(_on_permission_result)
			OS.request_permission("android.permission.CAMERA")
	else:
		_start_camera()

func _on_permission_result(permission: String, granted: bool) -> void:
	if permission == "android.permission.CAMERA" and granted:
		_start_camera()
	elif permission == "android.permission.CAMERA" and not granted:
		debug_label.text = "Izin kamera ditolak oleh pengguna."

func _start_camera() -> void:
	CameraServer.monitoring_feeds = true
	debug_label.text = "Mencari kamera... Feed count: " + str(CameraServer.get_feed_count())
	
	if CameraServer.get_feed_count() > 0:
		_setup_feed(CameraServer.get_feed(0))

func _on_camera_feed_added(id: int) -> void:
	if _active_feed == null:
		for feed in CameraServer.feeds():
			if feed.get_id() == id:
				_setup_feed(feed)
				break

func _setup_feed(feed: CameraFeed) -> void:
	_active_feed = feed
	
	var formats := _active_feed.get_formats()
	var selected_index := 0
	var format_info := ""
	
	for i in range(formats.size()):
		var fmt: Dictionary = formats[i]
		var fmt_str := str(fmt).to_upper()
		format_info += "[%d]: %s\n" % [i, fmt.get("format", "unknown")]
		
		if "RGBA" in fmt_str or "RGB" in fmt_str or "YUV" in fmt_str or "NV21" in fmt_str:
			selected_index = i
			break
	
	if formats.size() > 0:
		_active_feed.set_format(selected_index, {})
		
	_active_feed.set_active(true)
	
	var cam_texture_y := CameraTexture.new()
	cam_texture_y.camera_feed_id = _active_feed.get_id()
	cam_texture_y.which_feed = CameraServer.FEED_Y_IMAGE
	
	var cam_texture_cbcr := CameraTexture.new()
	cam_texture_cbcr.camera_feed_id = _active_feed.get_id()
	cam_texture_cbcr.which_feed = CameraServer.FEED_CBCR_IMAGE
	
	var shader := Shader.new()
	shader.code = """
	shader_type canvas_item;
	
	uniform sampler2D camera_cbcr;
	
	void fragment() {
		vec2 rotated_uv = vec2(UV.y, 1.0 - UV.x);
		
		float y = texture(TEXTURE, rotated_uv).r;
		vec2 cbcr = texture(camera_cbcr, rotated_uv).rg - vec2(0.5, 0.5);
		
		float r = y + 1.402 * cbcr.y;
		float g = y - 0.344136 * cbcr.x - 0.714136 * cbcr.y;
		float b = y + 1.772 * cbcr.x;
		
		COLOR = vec4(r, g, b, 1.0);
	}
	"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("camera_cbcr", cam_texture_cbcr)
	
	_live_material = mat
	_live_texture = cam_texture_y
	
	_apply_live_camera()
	debug_label.text = "Pakai format [%d]:\n%s" % [selected_index, format_info]

func _apply_live_camera() -> void:
	camera_live_display.material = _live_material
	camera_live_display.texture = _live_texture
	_is_captured = false

func _on_capture_pressed() -> void:
	if _active_feed == null or _is_captured:
		return
	
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	
	var captured_img := sub_viewport.get_texture().get_image()
	if captured_img != null and not captured_img.is_empty():
		var captured_tex := ImageTexture.create_from_image(captured_img)
		
		camera_live_display.material = null
		camera_live_display.texture = captured_tex
		_is_captured = true
		debug_label.text = "Foto berhasil di-capture! (" + str(captured_img.get_size()) + ")"
		# Ubah ke Base64 dan kirim sinyal ke main_menu
		var work_img: Image = captured_img.duplicate()
		if work_img.get_width() > 512:
			var new_height: int = max(1, int(512.0 * float(work_img.get_height()) / float(work_img.get_width())))
			work_img.resize(512, new_height)
		var base64_str: String = Marshalls.raw_to_base64(work_img.save_jpg_to_buffer(0.8))
		photo_captured.emit(base64_str)
	else:
		debug_label.text = "Gagal mengambil gambar dari SubViewport."

func _on_cancle_capture_pressed() -> void:
	if _active_feed == null or not _is_captured:
		return
	
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_apply_live_camera()
	debug_label.text = "Kembali ke kamera live."

func _exit_tree() -> void:
	if _active_feed != null:
		_active_feed.set_active(false)
