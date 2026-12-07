extends Node2D
# Sushi Kaki Lima - game masak sushi ala Overcooked (Godot 4.3)
#
# Kontrol:
#   Gerak       : WASD / Panah     (HP: geser di sisi kiri layar)
#   Ambil/Taruh : E / Enter        (HP: tombol AMBIL)
#   Potong      : tahan Spasi      (HP: tahan tombol POTONG)
#
# Alur: Menu Start -> hitung 1, 2, 3, Cooking Time! -> main 5 menit
#       -> GAME OVER -> menu akhir (skor, PLAY AGAIN, QUIT).
# Skor: setiap bahan di pesanan bernilai 25 poin
#       (2 bahan = 50, 3 bahan = 75, 4 bahan = 100).

const W := 640.0
const H := 360.0
const TOP := 40.0
const SPEED := 110.0
const HALF_X := 7.0
const HALF_Y := 4.0
const REACH := 16.0
const GAME_TIME := 180.0
const ORDER_TIME := 90.0
const MAX_ORDERS := 4
const COOK_TIME := 25.0
const BURN_TIME := 8.0
const CUT_TIME := 6.0            # lama memotong (otomatis setelah Spasi ditekan)
const CHECK_AT := 4.0            # skill check muncul sekali setelah 4 detik proses
const CHECK_REV := 1.8           # lama satu putaran jarum (detik)
const CHECK_GOOD_W := 0.14       # lebar area check (satu putaran penuh = 1.0)
const CHECK_GREAT_W := 0.05     # lebar area putih (di awal area check)
const CHECK_GREAT_SPEED := 1.6   # kecepatan progres kalau kena area putih
const IMPATIENT_TIME := 40.0     # waktu pesanan pelanggan tidak sabaran (kartu merah)
const POINT_PER_ING := 25
const MAX_PLATE := 4
const GAMEOVER_TIME := 2.8
const CD_STEP := 0.85
const CD_COOK := 1.3
const ORDER_GAP := 20.0          # jeda antar pesanan baru (detik)
const SPRINT_MULT := 1.7         # kecepatan lari saat menahan Z
const WASH_TIME := 3.0           # lama mencuci satu piring (tahan Spasi)
const DIRTY_DELAY := 3.0         # piring kotor muncul di wastafel setelah diantar
const PLATE_STOCK_START := 0     # piring bersih di tumpukan atas (awalnya kosong, total piring cuma 5)
const TABLE_PLATES := [3, 2]     # piring kosong awal: meja kiri 3, meja kanan 2
const PX_GLYPHS := {
	"0": ["111", "101", "101", "101", "111"],
	"1": ["010", "110", "010", "010", "111"],
	"2": ["111", "001", "111", "100", "111"],
	"3": ["111", "001", "111", "001", "111"],
	"4": ["101", "101", "111", "001", "001"],
	"5": ["111", "100", "111", "001", "111"],
	"6": ["111", "100", "111", "101", "111"],
	"7": ["111", "001", "010", "010", "010"],
	"8": ["111", "101", "111", "101", "111"],
	"9": ["111", "101", "111", "001", "111"],
	"x": ["000", "101", "010", "101", "000"],
}
const STREAK_MAX := 4            # pengali poin maksimal (x1 sampai x4)
const CUST_SLOTS := [392.0, 408.0, 424.0, 440.0]   # posisi pelanggan di belakang jendela ANTAR
const CUST_ENTER_X := 476.0
const CUST_FEET_Y := 91.0
const CUST_SHOW_H := 16          # tinggi bagian pelanggan yang terlihat (sampai pinggang)
const PAUSE_BTN := Rect2(604, 6, 28, 28)
const PAUSE_LABELS := ["LANJUTKAN", "RESTART", "QUIT", "HOW TO PLAY"]
const STORY_TEXT := ["Seorang pekerja yang dipecat dan berpindah profesi", "menjadi seorang chef sushi kaki lima di Jepang."]
const STORY_CPS := 26.0          # kecepatan teks cerita (huruf per detik)
const TUT_RECT := Rect2(60, 14, 520, 332)
const BTN_TUT_START := Rect2(250, 304, 140, 30)
const SETTINGS_PATH := "user://settings.cfg"
const PETAL_COUNT := 55
const SLASH_TIME := 0.3

# Bentuk kelopak sakura (cembung, titik ujung di atas) dan variasi warnanya
const PETAL_SHAPE := [
	Vector2(0.0, -1.0), Vector2(0.45, -0.7), Vector2(0.62, -0.1), Vector2(0.4, 0.55),
	Vector2(0.0, 0.95), Vector2(-0.4, 0.55), Vector2(-0.62, -0.1), Vector2(-0.45, -0.7),
]
const PETAL_COLS := [Color("ffb8cc"), Color("ff9fba"), Color("ffd9e4")]

# Area lantai dapur yang bisa dilewati chef (koordinat layar 640x360)
const FLOOR := Rect2(88, 131, 476, 116)
const ISLANDS := [Rect2(179, 159, 125, 55), Rect2(390, 159, 121, 55)]

# Tombol di gambar menu (koordinat layar 640x360)
const BTN_NEW := Rect2(228, 181, 86, 63)
const BTN_QUIT_START := Rect2(326, 181, 85, 63)
const BTN_AGAIN := Rect2(206, 210, 120, 58)
const BTN_QUIT_END := Rect2(332, 210, 88, 58)
const SCORE_BOX := Rect2(316, 174, 80, 18)
const BTN_GEAR := Rect2(603, 285, 28, 28)
const BTN_HELP := Rect2(603, 315, 28, 28)

const CUT := {"fish_raw": "fish_cut", "cuc_raw": "cuc_cut"}
const ADD_OK := ["rice_cooked", "fish_cut", "cuc_cut", "nori"]

const RECIPES := [
	{"name": "Nasi", "ing": ["rice_cooked"], "tex": "rice_cooked"},
	{"name": "Sashimi", "ing": ["fish_cut"], "tex": "fish_cut"},
	{"name": "Onigiri", "ing": ["rice_cooked", "nori"], "tex": "sushi_onigiri"},
	{"name": "Nigiri", "ing": ["rice_cooked", "fish_cut"], "tex": "sushi_nigiri"},
	{"name": "Maki Timun", "ing": ["rice_cooked", "nori", "cuc_cut"], "tex": "sushi_maki_nori"},
	{"name": "Maki Salmon", "ing": ["rice_cooked", "fish_cut", "nori"], "tex": "sushi_maki_salmon"},
	{"name": "Uramaki", "ing": ["rice_cooked", "fish_cut", "cuc_cut"], "tex": "sushi_uramaki"},
]

const ING_NAME := {
	"rice_raw": "Beras", "rice_cooked": "Nasi", "rice_burnt": "Nasi gosong",
	"fish_raw": "Ikan", "fish_cut": "Ikan potong", "cuc_raw": "Timun",
	"cuc_cut": "Timun potong", "nori": "Nori",
}

# Kartu pesanan: bahan (wujud sebelum diproses) dan cara memasaknya
const ING_SHOW := {"rice_cooked": "rice_cooked", "fish_cut": "fish_raw", "cuc_cut": "cuc_raw", "nori": "nori"}
const ING_PROC := {"rice_cooked": "icon_pot", "fish_cut": "icon_knife", "cuc_cut": "icon_knife"}

var TEX := {
	"kitchen": preload("res://assets/kitchen.png"),
	"menu_start": preload("res://assets/menu_start.png"),
	"menu_end": preload("res://assets/menu_end.png"),
	"chef": preload("res://assets/chef.png"),
	"rice_raw": preload("res://assets/rice_raw.png"),
	"rice_cooked": preload("res://assets/rice_cooked.png"),
	"rice_burnt": preload("res://assets/rice_burnt.png"),
	"fish_raw": preload("res://assets/fish_raw.png"),
	"fish_cut": preload("res://assets/fish_cut.png"),
	"cuc_raw": preload("res://assets/cuc_raw.png"),
	"cuc_cut": preload("res://assets/cuc_cut.png"),
	"nori": preload("res://assets/nori.png"),
	"plate": preload("res://assets/plate.png"),
	"sushi_onigiri": preload("res://assets/sushi_onigiri.png"),
	"sushi_nigiri": preload("res://assets/sushi_nigiri.png"),
	"sushi_maki_nori": preload("res://assets/sushi_maki_nori.png"),
	"sushi_maki_salmon": preload("res://assets/sushi_maki_salmon.png"),
	"sushi_uramaki": preload("res://assets/sushi_uramaki.png"),
	"num1": preload("res://assets/num1.png"),
	"num2": preload("res://assets/num2.png"),
	"num3": preload("res://assets/num3.png"),
	"cooking_time": preload("res://assets/cooking_time.png"),
	"game_over": preload("res://assets/game_over.png"),
	"slash": preload("res://assets/slash.png"),
	"pot_a": preload("res://assets/pot_a.png"),
	"pot_b": preload("res://assets/pot_b.png"),
	"icon_pot": preload("res://assets/icon_pot.png"),
	"icon_knife": preload("res://assets/icon_knife.png"),
	"story_office": preload("res://assets/story_office.png"),
	"scroll": preload("res://assets/scroll_btn.png"),
	"customers": preload("res://assets/customers.png"),
	"flame_a": preload("res://assets/flame_a.png"),
	"flame_b": preload("res://assets/flame_b.png"),
}
var MUSIC: AudioStream = preload("res://assets/music.wav")

var rng := RandomNumberGenerator.new()
var font: Font = ThemeDB.fallback_font
var bg_sprite: Sprite2D

# Status game: menu, story, controls, tutorial, countdown, play, gameover, end
var state := "menu"
var overlay := ""  # "", "settings", "howto"
var state_t := 0.0
var cd_phase := -1
var paused := false
var story_done := false

# Data dapur
var stations: Array = []
var pos := Vector2(326, 236)
var facing := Vector2.UP
var flip := false
var held = null
var orders: Array = []
var last_recipe := -1
var spawn_timer := 1.0
var time_left := GAME_TIME
var score := 0
var served := 0
var toast_text := ""
var toast_t := 0.0
var t_now := 0.0
var chop_t := 0.0
var walk_t := 0.0

# Efek visual: kelopak sakura (menu), tebasan pisau dan percikan (talenan)
var petals: Array = []
var slashes: Array = []
var sparks: Array = []
var slash_dir := 1.0

# Piring: stok bersih di tumpukan atas, piring kotor di wastafel
var plate_stock := PLATE_STOCK_START
var dirty := 0
var dirty_queue: Array = []

# Streak poin dan pelanggan
var streak := 0
var streak_pop := 0.0
var leavers: Array = []
var popups: Array = []

# Suara
var sfx := {}
var players: Array = []
var player_i := 0
var music_player: AudioStreamPlayer
var music_vol := 0.6
var sfx_vol := 0.8
var drag_slider := ""

# Kontrol sentuh (HP)
var show_touch := false
var joy_idx := -1
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var btn_a_idx := -1
var btn_b_idx := -1
var btn_c_idx := -1
const TBTN_A := Vector2(592, 300)
const TBTN_B := Vector2(536, 330)
const TBTN_C := Vector2(536, 280)


func _ready() -> void:
	rng.randomize()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Tombol sentuh hanya tampil di HP (Android/iOS)
	show_touch = OS.has_feature("mobile")
	# Latar belakang memakai filter halus supaya gambar besar tetap tajam
	bg_sprite = Sprite2D.new()
	bg_sprite.centered = false
	bg_sprite.show_behind_parent = true
	bg_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(bg_sprite)
	setup_audio()
	load_settings()
	build_sounds()
	go_menu()


# ---------------------------------------------------------------- audio

func setup_audio() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		p.volume_db = -4.0
		add_child(p)
		players.append(p)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	music_player.stream = MUSIC
	music_player.volume_db = -6.0
	add_child(music_player)
	music_player.finished.connect(music_player.play)  # ulangi musik terus
	music_player.play()


func apply_volume() -> void:
	var mi := AudioServer.get_bus_index("Music")
	var si := AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(mi, linear_to_db(maxf(music_vol, 0.0001)))
	AudioServer.set_bus_mute(mi, music_vol <= 0.001)
	AudioServer.set_bus_volume_db(si, linear_to_db(maxf(sfx_vol, 0.0001)))
	AudioServer.set_bus_mute(si, sfx_vol <= 0.001)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		music_vol = clampf(float(cfg.get_value("audio", "music", music_vol)), 0.0, 1.0)
		sfx_vol = clampf(float(cfg.get_value("audio", "sfx", sfx_vol)), 0.0, 1.0)
	apply_volume()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_vol)
	cfg.set_value("audio", "sfx", sfx_vol)
	cfg.save(SETTINGS_PATH)


# Membuat satu segmen gelombang suara 16-bit. kind: square, sine, tri, noise
func render_seg(f0: float, f1: float, dur: float, kind: String, vol: float) -> PackedByteArray:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		phase += lerpf(f0, f1, t) / float(rate)
		var v := 0.0
		match kind:
			"square":
				v = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
			"sine":
				v = sin(TAU * phase)
			"tri":
				v = 4.0 * absf(fmod(phase, 1.0) - 0.5) - 1.0
			"noise":
				v = rng.randf_range(-1.0, 1.0)
		var env := (1.0 - t) * minf(1.0, t * 40.0)
		data.encode_s16(i * 2, int(clampf(v * env * vol, -1.0, 1.0) * 32767.0))
	return data


func add_sfx(sname: String, segs: Array, kind: String, vol: float) -> void:
	var data := PackedByteArray()
	for sg in segs:
		data.append_array(render_seg(sg[0], sg[1], sg[2], kind, vol))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.stereo = false
	w.data = data
	sfx[sname] = w


func build_sounds() -> void:
	add_sfx("pick", [[500, 800, 0.07]], "square", 0.25)
	add_sfx("put", [[300, 200, 0.08]], "tri", 0.6)
	add_sfx("chop", [[0, 0, 0.05]], "noise", 0.6)
	add_sfx("done", [[880, 880, 0.08], [1175, 1175, 0.15]], "sine", 0.5)
	add_sfx("ding", [[1320, 1320, 0.3]], "sine", 0.5)
	add_sfx("warn", [[700, 700, 0.08]], "square", 0.25)
	add_sfx("burn", [[0, 0, 0.6]], "noise", 0.5)
	add_sfx("score", [[988, 988, 0.07], [1319, 1319, 0.22]], "square", 0.3)
	add_sfx("wrong", [[150, 110, 0.25]], "square", 0.35)
	add_sfx("trash", [[0, 0, 0.18]], "noise", 0.4)
	add_sfx("order", [[660, 660, 0.08], [880, 880, 0.12]], "sine", 0.4)
	add_sfx("expire", [[440, 300, 0.3]], "tri", 0.6)
	add_sfx("over", [[523, 523, 0.15], [392, 392, 0.15], [330, 330, 0.15], [262, 262, 0.4]], "square", 0.3)
	add_sfx("beep", [[660, 660, 0.15]], "square", 0.3)
	add_sfx("go", [[660, 660, 0.08], [880, 880, 0.08], [1320, 1320, 0.3]], "square", 0.3)
	add_sfx("click", [[900, 600, 0.05]], "square", 0.25)
	add_sfx("wash", [[0, 0, 0.1]], "noise", 0.3)
	add_sfx("check", [[1200, 1200, 0.09]], "sine", 0.45)
	add_sfx("streak", [[660, 660, 0.06], [880, 880, 0.06], [1175, 1175, 0.14]], "square", 0.25)


func sfx_play(sname: String) -> void:
	if not sfx.has(sname):
		return
	var p: AudioStreamPlayer = players[player_i]
	player_i = (player_i + 1) % players.size()
	p.stream = sfx[sname]
	p.play()


# ---------------------------------------------------------------- alur game

func go_menu() -> void:
	state = "menu"
	overlay = ""
	state_t = 0.0
	paused = false
	music_player.stream_paused = false
	music_player.pitch_scale = 1.0
	bg_sprite.texture = TEX.menu_start
	bg_sprite.scale = Vector2(W / TEX.menu_start.get_width(), H / TEX.menu_start.get_height())
	init_petals()


func go_story() -> void:
	# Flashback cerita setelah menekan NEW
	state = "story"
	overlay = ""
	state_t = 0.0
	story_done = false
	bg_sprite.texture = null


func story_total() -> int:
	var n := 0
	for line in STORY_TEXT:
		n += (line as String).length()
	return n


func story_n() -> int:
	if story_done:
		return story_total()
	return int(maxf(state_t - 0.6, 0.0) * STORY_CPS)


func story_advance() -> void:
	sfx_play("click")
	if story_n() < story_total():
		story_done = true
	else:
		go_controls()


func go_controls() -> void:
	# Cara bermain: tombol-tombol yang dipakai, sebelum cara memasak
	state = "controls"
	overlay = ""
	state_t = 0.0
	bg_sprite.texture = TEX.kitchen
	bg_sprite.scale = Vector2(W / TEX.kitchen.get_width(), H / TEX.kitchen.get_height())


func go_tutorial() -> void:
	# Cara memasak sebelum hitungan 3-2-1
	state = "tutorial"
	overlay = ""
	state_t = 0.0
	bg_sprite.texture = TEX.kitchen
	bg_sprite.scale = Vector2(W / TEX.kitchen.get_width(), H / TEX.kitchen.get_height())


func start_game() -> void:
	reset_game()
	paused = false
	music_player.stream_paused = false
	state = "countdown"
	overlay = ""
	state_t = 0.0
	cd_phase = -1
	bg_sprite.texture = TEX.kitchen
	bg_sprite.scale = Vector2(W / TEX.kitchen.get_width(), H / TEX.kitchen.get_height())


func go_end() -> void:
	state = "end"
	overlay = ""
	state_t = 0.0
	music_player.pitch_scale = 1.0
	bg_sprite.texture = TEX.menu_end
	bg_sprite.scale = Vector2(W / TEX.menu_end.get_width(), H / TEX.menu_end.get_height())
	init_petals()


func quit_game() -> void:
	save_settings()
	get_tree().quit()


func reset_game() -> void:
	stations.clear()
	# Kotak bahan & alat di meja atas
	add_station(Rect2(166, 88, 34, 43), "crate", "rice_raw")
	add_station(Rect2(202, 88, 36, 43), "crate", "fish_raw")
	add_station(Rect2(240, 88, 36, 43), "crate", "cuc_raw")
	add_station(Rect2(279, 88, 36, 43), "crate", "nori")
	add_station(Rect2(318, 88, 30, 43), "plates")
	add_station(Rect2(349, 88, 31, 43), "counter")
	add_station(Rect2(381, 88, 37, 43), "serve")
	add_station(Rect2(419, 88, 37, 43), "serve")
	add_station(Rect2(457, 88, 59, 43), "counter")
	add_station(Rect2(517, 88, 32, 43), "trash")
	# Sisi kiri: talenan
	add_station(Rect2(45, 148, 43, 34), "board")
	add_station(Rect2(45, 182, 43, 34), "counter")
	add_station(Rect2(45, 216, 43, 34), "board")
	# Sisi kanan: wastafel (meja), 2 kompor, meja
	add_station(Rect2(564, 148, 42, 32), "sink")
	add_station(Rect2(564, 180, 42, 20), "pot")
	add_station(Rect2(564, 200, 42, 19), "pot")
	add_station(Rect2(564, 219, 42, 28), "counter")
	# Meja tengah: dibagi menjadi slot 4 x 2
	for ii in range(ISLANDS.size()):
		var r: Rect2 = ISLANDS[ii]
		var cw := r.size.x / 4.0
		var ch := r.size.y / 2.0
		for row in range(2):
			for col in range(4):
				var st := add_station(Rect2(r.position.x + col * cw, r.position.y + row * ch, cw, ch), "counter")
				if row == 0 and col < TABLE_PLATES[ii]:
					st.item = {"plate": true, "c": []}
	pos = Vector2(346, 236)
	facing = Vector2.UP
	flip = false
	held = null
	orders.clear()
	last_recipe = -1
	spawn_timer = 1.0
	time_left = GAME_TIME
	score = 0
	served = 0
	toast_text = ""
	toast_t = 0.0
	chop_t = 0.0
	slashes.clear()
	sparks.clear()
	plate_stock = PLATE_STOCK_START
	dirty = 0
	dirty_queue.clear()
	streak = 0
	streak_pop = 0.0
	leavers.clear()
	popups.clear()
	joy_idx = -1
	joy_vec = Vector2.ZERO
	btn_a_idx = -1
	btn_b_idx = -1
	btn_c_idx = -1


func add_station(r: Rect2, t: String, src: String = "") -> Dictionary:
	var st := {"rect": r, "t": t, "item": null, "p": 0.0, "b": 0.0, "w": 0.0, "src": src, "run": false, "work": 0.0, "chk": 0, "na": 0.0, "zs": 0.0, "spd": 1.0, "stall": false}
	stations.append(st)
	return st


# ---------------------------------------------------------------- input

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var e := make_input_local(event) as InputEventScreenTouch
		if e.pressed:
			on_press(e.position, e.index)
		else:
			on_release(e.index)
	elif event is InputEventScreenDrag:
		var d := make_input_local(event) as InputEventScreenDrag
		on_drag(d.position, d.index)
	elif event is InputEventKey and event.pressed and not event.echo:
		on_key(event.keycode)


func on_key(k: int) -> void:
	if overlay != "":
		if k == KEY_ESCAPE or k == KEY_ENTER or k == KEY_E:
			close_overlay()
		return
	match state:
		"menu":
			if k == KEY_ENTER:
				sfx_play("click")
				go_story()
			elif k == KEY_ESCAPE:
				quit_game()
		"story":
			if k == KEY_ENTER or k == KEY_E or k == KEY_SPACE:
				story_advance()
			elif k == KEY_ESCAPE:
				sfx_play("click")
				go_controls()
		"controls":
			if k == KEY_ENTER or k == KEY_E or k == KEY_SPACE or k == KEY_ESCAPE:
				sfx_play("click")
				go_tutorial()
		"tutorial":
			if k == KEY_ENTER or k == KEY_E or k == KEY_SPACE:
				sfx_play("click")
				start_game()
		"end":
			if k == KEY_ENTER:
				sfx_play("click")
				start_game()
			elif k == KEY_ESCAPE:
				quit_game()
		"play":
			if k == KEY_ESCAPE or k == KEY_P:
				set_pause(not paused)
			elif paused:
				if k == KEY_ENTER:
					set_pause(false)
			elif k == KEY_E or k == KEY_ENTER:
				on_interact()
			elif k == KEY_SPACE:
				on_action()


func on_press(p: Vector2, idx: int) -> void:
	if overlay == "settings":
		if slider_rect("music").grow(8).has_point(p):
			drag_slider = "music"
			set_slider(p)
		elif slider_rect("sfx").grow(8).has_point(p):
			drag_slider = "sfx"
			set_slider(p)
		elif close_btn_rect().has_point(p):
			close_overlay()
		return
	if overlay == "howto":
		if howto_close_rect().has_point(p) or not howto_rect().has_point(p):
			close_overlay()
		return
	match state:
		"menu":
			if BTN_NEW.has_point(p):
				sfx_play("click")
				go_story()
			elif BTN_QUIT_START.has_point(p):
				sfx_play("click")
				quit_game()
			elif BTN_GEAR.has_point(p):
				open_overlay("settings")
			elif BTN_HELP.has_point(p):
				open_overlay("howto")
		"end":
			if BTN_AGAIN.has_point(p):
				sfx_play("click")
				start_game()
			elif BTN_QUIT_END.has_point(p):
				sfx_play("click")
				quit_game()
			elif BTN_GEAR.has_point(p):
				open_overlay("settings")
			elif BTN_HELP.has_point(p):
				open_overlay("howto")
		"story":
			story_advance()
		"controls":
			if BTN_TUT_START.has_point(p):
				sfx_play("click")
				go_tutorial()
		"tutorial":
			if BTN_TUT_START.has_point(p):
				sfx_play("click")
				start_game()
		"play":
			if paused:
				for i in range(PAUSE_LABELS.size()):
					if pause_btn_rect(i).has_point(p):
						pause_action(i)
						return
				return
			if PAUSE_BTN.grow(4.0).has_point(p):
				set_pause(true)
				return
			if not show_touch:
				return
			if p.distance_to(TBTN_A) < 34.0 and btn_a_idx == -1:
				btn_a_idx = idx
				on_interact()
			elif p.distance_to(TBTN_B) < 30.0 and btn_b_idx == -1:
				btn_b_idx = idx
				on_action()
			elif p.distance_to(TBTN_C) < 26.0 and btn_c_idx == -1:
				btn_c_idx = idx
			elif p.x < 320.0 and joy_idx == -1:
				joy_idx = idx
				joy_origin = p


func on_release(idx: int) -> void:
	drag_slider = ""
	if idx == joy_idx:
		joy_idx = -1
		joy_vec = Vector2.ZERO
	if idx == btn_a_idx:
		btn_a_idx = -1
	if idx == btn_b_idx:
		btn_b_idx = -1
	if idx == btn_c_idx:
		btn_c_idx = -1


func on_drag(p: Vector2, idx: int) -> void:
	if drag_slider != "":
		set_slider(p)
		return
	if idx == joy_idx:
		joy_vec = ((p - joy_origin) / 40.0).limit_length(1.0)
		if joy_vec.length() < 0.2:
			joy_vec = Vector2.ZERO


func set_pause(v: bool) -> void:
	paused = v
	music_player.stream_paused = v
	sfx_play("click")
	if v:
		joy_idx = -1
		joy_vec = Vector2.ZERO
		btn_a_idx = -1
		btn_b_idx = -1
		btn_c_idx = -1


func pause_btn_rect(i: int) -> Rect2:
	return Rect2((W - 140.0) / 2.0, 66.0 + i * 56.0, 140, 50)


func pause_action(i: int) -> void:
	match i:
		0:
			set_pause(false)
		1:
			sfx_play("click")
			start_game()
		2:
			sfx_play("click")
			go_menu()
		3:
			open_overlay("howto")


func open_overlay(o: String) -> void:
	sfx_play("click")
	overlay = o


func close_overlay() -> void:
	sfx_play("click")
	if overlay == "settings":
		save_settings()
	overlay = ""
	drag_slider = ""


func get_move() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1.0
	if v != Vector2.ZERO:
		return v.normalized()
	return joy_vec


func cut_held() -> bool:
	return Input.is_key_pressed(KEY_SPACE) or btn_b_idx != -1


func sprint_held() -> bool:
	return Input.is_key_pressed(KEY_Z) or btn_c_idx != -1


# ---------------------------------------------------------------- loop

func _process(delta: float) -> void:
	t_now += delta
	if state == "play" and paused:
		queue_redraw()
		return
	state_t += delta
	match state:
		"countdown":
			var ph := int(state_t / CD_STEP)
			if ph != cd_phase and ph <= 3:
				cd_phase = ph
				sfx_play("go" if ph == 3 else "beep")
			if state_t >= CD_STEP * 3.0 + CD_COOK:
				state = "play"
				state_t = 0.0
		"play":
			time_left -= delta
			if time_left <= 0.0:
				time_left = 0.0
				state = "gameover"
				state_t = 0.0
				held = null
				sfx_play("over")
			else:
				music_player.pitch_scale = 1.12 if time_left <= 30.0 else 1.0
				move_player(delta)
				update_stations(delta)
				update_orders(delta)
			toast_t -= delta
		"gameover":
			if state_t >= GAMEOVER_TIME:
				go_end()
		"menu", "end":
			update_petals(delta)
	update_fx(delta)
	queue_redraw()


func blocked(p: Vector2) -> bool:
	var box := Rect2(p.x - HALF_X, p.y - HALF_Y, HALF_X * 2.0, HALF_Y * 2.0)
	if not FLOOR.encloses(box):
		return true
	for isl in ISLANDS:
		if (isl as Rect2).intersects(box):
			return true
	return false


func move_player(delta: float) -> void:
	var v := get_move()
	if v == Vector2.ZERO:
		walk_t = 0.0
		return
	var run := sprint_held()
	walk_t += delta * (1.6 if run else 1.0)
	if absf(v.x) > absf(v.y):
		facing = Vector2(signf(v.x), 0.0)
		flip = v.x < 0.0
	else:
		facing = Vector2(0.0, signf(v.y))
	var step := v * SPEED * (SPRINT_MULT if run else 1.0) * delta
	var np := pos + Vector2(step.x, 0.0)
	if not blocked(np):
		pos = np
	np = pos + Vector2(0.0, step.y)
	if not blocked(np):
		pos = np


func target_station():
	var f := pos + facing * REACH
	for s in stations:
		if (s.rect as Rect2).has_point(f):
			return s
	return null


func update_stations(delta: float) -> void:
	# Piring kotor kembali ke wastafel setelah pesanan diantar
	for i in range(dirty_queue.size() - 1, -1, -1):
		dirty_queue[i] -= delta
		if dirty_queue[i] <= 0.0:
			dirty_queue.remove_at(i)
			dirty += 1
			sfx_play("put")
	for s in stations:
		if s.t == "sink":
			s.w = maxf(0.0, s.w - delta)
		elif s.t == "pot":
			update_pot(s, delta)
		elif s.t == "board":
			update_board(s, delta)
	# Mencuci piring kotor di wastafel (tahan Spasi / tombol POTONG)
	var cs = target_station()
	if cut_held() and cs != null and cs.t == "sink" and dirty > 0:
		cs.p += delta / WASH_TIME
		cs.w = 0.2
		chop_t -= delta
		if chop_t <= 0.0:
			sfx_play("wash")
			chop_t = 0.3
		if cs.p >= 1.0:
			cs.p = 0.0
			dirty -= 1
			plate_stock += 1
			sfx_play("done")
			show_toast("Piring bersih kembali ke tumpukan")
	else:
		chop_t = 0.0


func proc_reset(s: Dictionary) -> void:
	s.run = false
	s.work = 0.0
	s.chk = 0
	s.na = 0.0
	s.spd = 1.0
	s.stall = false


func work_step(s: Dictionary, delta: float, total: float) -> void:
	# Satu langkah proses (memotong / memasak) dengan skill check di detik ke-4
	if s.chk == 1:
		s.na += delta / CHECK_REV
		if s.na >= 1.0:
			resolve_check(s, 0)  # jarum satu putaran penuh tanpa ditekan = meleset
		return
	if not s.run:
		return
	s.p += delta / total * s.spd
	if s.chk == 0:
		s.work += delta
		if s.work >= CHECK_AT:
			s.chk = 1
			s.na = 0.0
			s.zs = rng.randf_range(0.3, 0.75)
			s.run = false
			sfx_play("check")


func check_center(s: Dictionary) -> Vector2:
	var c: Vector2 = (s.rect as Rect2).get_center()
	return c + Vector2(54.0 if s.t == "board" else -54.0, 0.0)


func check_result(s: Dictionary) -> int:
	var d: float = s.na - s.zs
	if d < 0.0 or d > CHECK_GOOD_W:
		return 0
	return 2 if d <= CHECK_GREAT_W else 1


func resolve_check(s: Dictionary, result: int) -> void:
	s.chk = 2
	var c := check_center(s) + Vector2(0, -26)
	if result == 0:
		s.run = false
		s.stall = true
		popups.append({"pos": c, "text": "MELESET", "col": Color("e8503a"), "t": 0.0})
		sfx_play("wrong")
	elif result == 1:
		s.run = true
		s.spd = 1.0
		popups.append({"pos": c, "text": "BAGUS", "col": Color("f2d16b"), "t": 0.0})
		sfx_play("done")
	else:
		s.run = true
		s.spd = CHECK_GREAT_SPEED
		popups.append({"pos": c, "text": "SEMPURNA!", "col": Color("ffffff"), "t": 0.0})
		sfx_play("streak")


func on_action() -> void:
	# Spasi: mulai memotong, jawab skill check, atau lanjutkan proses yang berhenti
	if state != "play" or paused:
		return
	var s = target_station()
	if s == null:
		return
	if s.chk == 1:
		resolve_check(s, check_result(s))
		return
	if s.t == "board" and s.item != null and CUT.has(s.item.get("id", "")):
		if not s.run:
			s.run = true
			s.stall = false
			sfx_play("click")
	elif s.t == "pot" and s.stall:
		s.stall = false
		s.run = true
		sfx_play("click")


func update_board(s: Dictionary, delta: float) -> void:
	if s.item == null:
		return
	var id: String = s.item.get("id", "")
	if not CUT.has(id):
		return
	work_step(s, delta, CUT_TIME)
	if s.run:
		s.w -= delta
		if s.w <= 0.0:
			s.w = 0.2
			sfx_play("chop")
			add_slash((s.rect as Rect2).get_center(), 1.0)
	if s.p >= 1.0:
		s.item = {"id": CUT[id]}
		s.p = 0.0
		proc_reset(s)
		sfx_play("done")
		add_slash((s.rect as Rect2).get_center(), 1.4)


func update_pot(s: Dictionary, delta: float) -> void:
	if s.item == null:
		return
	var id: String = s.item.get("id", "")
	if id == "rice_raw":
		work_step(s, delta, COOK_TIME)
		if s.p >= 1.0:
			s.item = {"id": "rice_cooked"}
			s.p = 0.0
			s.b = 0.0
			proc_reset(s)
			sfx_play("ding")
	elif id == "rice_cooked":
		s.b += delta / BURN_TIME
		if s.b > 0.6:
			s.w -= delta
			if s.w <= 0.0:
				sfx_play("warn")
				s.w = 0.5
		if s.b >= 1.0:
			s.item = {"id": "rice_burnt"}
			s.b = 0.0
			sfx_play("burn")
			show_toast("Nasi gosong! Buang ke tempat sampah")


# ---------------------------------------------------------------- pesanan

func difficulty_tier() -> int:
	# 0 = menit pertama (1 bahan), 1 = menit kedua (sampai 2 bahan), 2 = menit ketiga (sampai 3 bahan)
	var elapsed := GAME_TIME - time_left
	return clampi(int(elapsed / (GAME_TIME / 3.0)), 0, 2)


func impatient_chance() -> float:
	var chances: Array = [0.1, 0.25, 0.35]
	return chances[difficulty_tier()]


func pick_recipe() -> int:
	var tier := difficulty_tier()
	# bobot menurut jumlah bahan: [1 bahan, 2 bahan, 3 bahan]
	var all_weights: Array = [[1, 0, 0], [1, 3, 0], [1, 2, 4]]
	var weights: Array = all_weights[tier]
	var pool: Array = []
	for i in range(RECIPES.size()):
		var n: int = RECIPES[i].ing.size()
		var w: int = weights[n - 1]
		if i == last_recipe and tier > 0:
			w = maxi(0, w - 1)
		for k in range(w):
			pool.append(i)
	if pool.is_empty():
		pool.append(0)
	var r: int = pool[rng.randi_range(0, pool.size() - 1)]
	last_recipe = r
	return r


func update_orders(delta: float) -> void:
	spawn_timer -= delta
	if spawn_timer <= 0.0 and orders.size() < MAX_ORDERS:
		var r := pick_recipe()
		var used: Array = []
		for od in orders:
			used.append(od.slot)
		var slot := 0
		while used.has(slot):
			slot += 1
		var imp := rng.randf() < impatient_chance()
		var tmax := IMPATIENT_TIME if imp else ORDER_TIME
		orders.append({"r": r, "t": tmax, "tmax": tmax, "imp": imp, "slot": slot, "cust": rng.randi_range(0, 5), "cx": CUST_ENTER_X})
		spawn_timer = ORDER_GAP
		sfx_play("warn" if imp else "order")
	for i in range(orders.size() - 1, -1, -1):
		orders[i].t -= delta
		orders[i].cx = move_toward(orders[i].cx, CUST_SLOTS[orders[i].slot], 60.0 * delta)
		if orders[i].t <= 0.0:
			# Pesanan hangus: streak hilang dan poin dikurangi seperempat poin pesanan
			var base: int = POINT_PER_ING * RECIPES[orders[i].r].ing.size()
			var pen := int(round(base / 4.0))
			score = maxi(0, score - pen)
			streak = 0
			leavers.append({"cust": orders[i].cust, "x": orders[i].cx, "mood": "angry", "t": 0.0})
			orders.remove_at(i)
			show_toast("Pesanan hangus! -%d poin" % pen)
			sfx_play("expire")


func show_toast(txt: String) -> void:
	toast_text = txt
	toast_t = 1.8


func recipe_of(contents: Array) -> int:
	var got: Array = contents.duplicate()
	got.sort()
	for i in range(RECIPES.size()):
		var want: Array = RECIPES[i].ing.duplicate()
		want.sort()
		if want == got:
			return i
	return -1


func serve(plate: Dictionary) -> void:
	var rid := recipe_of(plate.c)
	if rid != -1:
		for i in range(orders.size()):
			if orders[i].r == rid:
				streak += 1
				var mult := mini(streak, STREAK_MAX)
				var gain: int = POINT_PER_ING * RECIPES[rid].ing.size() * mult
				score += gain
				served += 1
				streak_pop = 0.5
				show_toast("%s +%d poin! (x%d)" % [RECIPES[rid].name, gain, mult])
				sfx_play("streak" if mult > 1 else "score")
				dirty_queue.append(DIRTY_DELAY)
				leavers.append({"cust": orders[i].cust, "x": orders[i].cx, "mood": "happy", "t": 0.0})
				orders.remove_at(i)
				held = null
				return
	show_toast("Pesanan tidak cocok!")
	sfx_play("wrong")


# ---------------------------------------------------------------- interaksi

func on_interact() -> void:
	if state != "play" or paused:
		return
	var s = target_station()
	if s == null:
		return
	match s.t:
		"crate":
			if held == null:
				held = {"id": s.src}
				sfx_play("pick")
			elif held.has("plate") and can_add(held, s.src):
				held.c.append(s.src)
				sfx_play("put")
		"plates":
			if held == null:
				if plate_stock > 0:
					plate_stock -= 1
					held = {"plate": true, "c": []}
					sfx_play("pick")
				else:
					show_toast("Piring habis! Cuci piring kotor di wastafel")
					sfx_play("wrong")
			elif held.has("plate") and held.c.is_empty():
				plate_stock += 1
				held = null
				sfx_play("put")
		"trash":
			if held != null:
				if held.has("plate"):
					# piring tidak dibuang, hanya isinya dikosongkan
					if not held.c.is_empty():
						held.c.clear()
						sfx_play("trash")
				else:
					held = null
					sfx_play("trash")
		"sink":
			if dirty > 0:
				show_toast("Tahan Spasi / tombol POTONG untuk mencuci")
		"serve":
			if held != null and held.has("plate"):
				serve(held)
		_:
			station_interact(s)


func can_add(plate: Dictionary, id: String) -> bool:
	return ADD_OK.has(id) and not plate.c.has(id) and plate.c.size() < MAX_PLATE


func can_place(s: Dictionary, thing: Dictionary) -> bool:
	if s.t == "counter":
		return true
	if thing.has("plate"):
		return false
	var id: String = thing.id
	if s.t == "board":
		return CUT.has(id) or CUT.values().has(id)
	if s.t == "pot":
		return id == "rice_raw"
	return false


func can_take(s: Dictionary) -> bool:
	if s.item == null:
		return false
	if s.t == "pot":
		var id: String = s.item.get("id", "")
		return id == "rice_cooked" or id == "rice_burnt"
	return true


func station_interact(s: Dictionary) -> void:
	if held != null and s.item == null:
		if can_place(s, held):
			s.item = held
			s.p = 0.0
			s.b = 0.0
			proc_reset(s)
			if s.t == "pot":
				s.run = true  # beras langsung dimasak sendiri
			held = null
			sfx_play("put")
	elif held == null and s.item != null:
		if can_take(s):
			held = s.item
			s.item = null
			s.p = 0.0
			s.b = 0.0
			proc_reset(s)
			sfx_play("pick")
	elif held != null and s.item != null:
		# gabungkan bahan ke piring
		if held.has("plate") and not s.item.has("plate") and can_take(s):
			if can_add(held, s.item.id):
				held.c.append(s.item.id)
				s.item = null
				s.p = 0.0
				s.b = 0.0
				proc_reset(s)
				sfx_play("put")
			elif s.item.id == "rice_burnt":
				show_toast("Nasi gosong tidak bisa dipakai!")
				sfx_play("wrong")
		elif s.item.has("plate") and not held.has("plate"):
			if can_add(s.item, held.id):
				s.item.c.append(held.id)
				held = null
				sfx_play("put")


# ---------------------------------------------------------------- gambar

func draw_tex_fit(key: String, center: Vector2, box: float) -> void:
	# Gambar tekstur di tengah titik, diperkecil agar muat dalam kotak box x box
	var t: Texture2D = TEX[key]
	var sz := Vector2(t.get_width(), t.get_height())
	var k := minf(1.0, box / maxf(sz.x, sz.y))
	sz *= k
	draw_texture_rect(t, Rect2(center - sz / 2.0, sz), false)


func draw_tex_scaled(key: String, center: Vector2, sc: float) -> void:
	var t: Texture2D = TEX[key]
	var sz := Vector2(t.get_width(), t.get_height()) * sc
	draw_texture_rect(t, Rect2((center - sz / 2.0).round(), sz), false)


func draw_thing(thing: Dictionary, center: Vector2) -> void:
	if thing.has("plate"):
		draw_tex_scaled("plate", center + Vector2(0, 2), 1.6)
		var n: int = thing.c.size()
		var rid := recipe_of(thing.c)
		if rid != -1:
			draw_tex_fit(RECIPES[rid].tex, center, 18.0)
		elif n > 0:
			for i in range(n):
				var off := Vector2((i - (n - 1) / 2.0) * 7.0, -1.0 + (i % 2) * 2.0)
				draw_tex_fit(thing.c[i], center + off, 10.0)
	else:
		draw_tex_fit(thing.id, center, 18.0)


func draw_bar(rc: Rect2, frac: float, col: Color) -> void:
	var bar := Rect2(rc.position.x + 4.0, rc.end.y - 6.0, rc.size.x - 8.0, 5.0)
	draw_rect(bar, Color("1f1f2e"))
	draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2((bar.size.x - 2.0) * clampf(frac, 0.0, 1.0), 3.0)), col)


func draw_tex_up(key: String, center: Vector2, box: float) -> void:
	# Seperti draw_tex_fit tetapi boleh diperbesar agar mengisi kotak box x box
	var t: Texture2D = TEX[key]
	var sz := Vector2(t.get_width(), t.get_height())
	sz *= box / maxf(sz.x, sz.y)
	draw_texture_rect(t, Rect2((center - sz / 2.0).round(), sz), false)


func draw_steam(c: Vector2) -> void:
	for i in range(3):
		var ph := fmod(t_now * 0.9 + i * 0.33, 1.0)
		var sp := c + Vector2(sin(t_now * 2.5 + i * 2.1) * 3.0 + (i - 1) * 4.0, -12.0 - ph * 14.0)
		draw_circle(sp, 1.6 + ph * 2.0, Color(1, 1, 1, 0.55 * (1.0 - ph)))


func draw_cooking_pot(c: Vector2) -> void:
	# Panci nasi di atas api, api berkedip dua frame
	var key := "pot_a" if int(t_now * 6.0) % 2 == 0 else "pot_b"
	draw_tex_fit(key, c + Vector2(0, -1), 24.0)
	draw_steam(c)


func draw_sink(s: Dictionary) -> void:
	var rc: Rect2 = s.rect
	var mid := rc.get_center()
	if dirty > 0:
		var t: Texture2D = TEX.plate
		var sz := Vector2(t.get_width(), t.get_height()) * 1.5
		for i in range(mini(dirty, 3)):
			var pp := (mid - sz / 2.0 + Vector2(0, 3 - i * 3)).round()
			draw_texture_rect(t, Rect2(pp, sz), false, Color(0.72, 0.56, 0.4))
		text(Vector2(rc.position.x, rc.end.y - 3), "x%d" % dirty, 10, Color("fff3d6"), HORIZONTAL_ALIGNMENT_CENTER, rc.size.x)
	if s.p > 0.0:
		draw_bar(rc, s.p, Color("5bc0eb"))
	if s.w > 0.0:
		for i in range(4):
			var ph := fmod(t_now * 1.3 + i * 0.25, 1.0)
			var bp := mid + Vector2(sin(t_now * 4.0 + i * 2.3) * 8.0, 4.0 - ph * 16.0)
			draw_circle(bp, 1.5 + ph * 1.5, Color(0.8, 0.95, 1.0, 0.85 * (1.0 - ph)))


func draw_smoke(c: Vector2) -> void:
	for i in range(3):
		var ph := fmod(t_now * 0.8 + i * 0.33, 1.0)
		var sp := c + Vector2(sin(t_now * 3.0 + i * 2.0) * 4.0 + (i - 1) * 5.0, -8.0 - ph * 20.0)
		draw_circle(sp, 3.0 + ph * 3.0, Color(0.2, 0.2, 0.2, 0.6 * (1.0 - ph)))


func text(p: Vector2, s: String, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0, outline := Color(0, 0, 0, 0.85)) -> void:
	if outline.a > 0.0:
		draw_string_outline(font, p, s, align, width, size, 4, outline)
	draw_string(font, p, s, align, width, size, col)


func _draw() -> void:
	match state:
		"story":
			draw_story()
		"controls":
			draw_controls()
		"tutorial":
			draw_tutorial()
		"menu", "end":
			draw_petals()
			if state == "end":
				text(Vector2(SCORE_BOX.position.x, SCORE_BOX.position.y + 15), str(score), 16, Color("7a3b16"), HORIZONTAL_ALIGNMENT_CENTER, SCORE_BOX.size.x, Color("fbe3b0"))
		_:
			draw_kitchen()
			draw_hud()
			if state == "play" and show_touch:
				draw_touch_controls()
			if state == "play" and paused:
				draw_pause_menu()
			if state == "countdown":
				draw_countdown()
			elif state == "gameover":
				draw_game_over()
	if overlay == "settings":
		draw_settings()
	elif overlay == "howto":
		draw_howto()


func draw_kitchen() -> void:
	draw_customers()
	var ts = target_station() if state == "play" else null
	for s in stations:
		var rc: Rect2 = s.rect
		var mid := rc.get_center()
		if s.item != null:
			var iid: String = s.item.get("id", "")
			if s.t == "pot" and iid == "rice_raw":
				draw_cooking_pot(mid)
			else:
				draw_thing(s.item, mid + Vector2(0, -2 if s.t == "pot" else 0))
			if s.t == "pot":
				if iid == "rice_raw":
					draw_bar(rc, s.p, bar_col(s, Color("f2d16b")))
				elif iid == "rice_cooked":
					var flash: bool = s.b > 0.6 and int(t_now * 6.0) % 2 == 0
					draw_bar(rc, s.b, Color("ffffff") if flash else Color("e8503a"))
					if s.b > 0.6:
						text(rc.position + Vector2(-14, 15), "!", 16, Color("e8503a"), HORIZONTAL_ALIGNMENT_CENTER, 14)
				elif iid == "rice_burnt":
					draw_smoke(mid)
			elif s.t == "board" and (s.p > 0.0 or s.run):
				draw_bar(rc, s.p, bar_col(s, Color("5bbf4a")))
		if s.item != null and int(t_now * 3.0) % 2 == 0:
			var need_space := false
			if s.t == "board":
				need_space = CUT.has(s.item.get("id", "")) and not s.run and s.chk != 1
			elif s.t == "pot":
				need_space = s.stall
			if need_space:
				text(rc.position + Vector2(0, -3), "SPASI", 9, Color("e8503a") if s.stall else Color("f2d16b"), HORIZONTAL_ALIGNMENT_CENTER, rc.size.x)
		if s.t == "plates":
			draw_tex_fit("plate", Vector2(rc.position.x + 7, rc.end.y + 9), 11.0)
			text(Vector2(rc.position.x + 14, rc.end.y + 13), "x%d" % plate_stock, 10, Color("e8503a") if plate_stock == 0 else Color.WHITE)
		elif s.t == "sink":
			draw_sink(s)
	# Sorotan stasiun yang dituju
	if ts != null:
		var hr: Rect2 = ts.rect
		draw_rect(hr.grow(-1), Color(1, 1, 1, 0.95), false, 2.0)
	draw_fx()
	# Chef
	draw_rect(Rect2(pos + Vector2(-8, 1), Vector2(16, 4)), Color(0, 0, 0, 0.3))
	var bob := 0.0
	if walk_t > 0.0:
		bob = -absf(sin(walk_t * 14.0)) * 1.5
	var ct: Texture2D = TEX.chef
	var csz := Vector2(ct.get_width(), ct.get_height())
	var cpos := (pos + Vector2(-csz.x / 2.0, -csz.y + 3.0 + bob)).round()
	if flip:
		draw_set_transform(Vector2(cpos.x + csz.x, cpos.y), 0.0, Vector2(-1, 1))
		draw_texture(ct, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture(ct, cpos)
	if held != null:
		var hp := pos + Vector2(0, -12)
		if facing.x != 0.0:
			hp += Vector2(facing.x * 13.0, 0)
		elif facing.y < 0.0:
			hp += Vector2(0, -12)
		else:
			hp += Vector2(0, 6)
		draw_thing(held, hp)
	for s in stations:
		if s.chk == 1:
			draw_skill_check(s)


func bar_col(s: Dictionary, base: Color) -> Color:
	if s.stall:
		return Color("e8503a") if int(t_now * 4.0) % 2 == 0 else Color("7a1f1f")
	if s.spd > 1.0:
		return Color("ffd84a")
	return base


func draw_skill_check(s: Dictionary) -> void:
	# Ring skill check: jarum merah berputar, tekan Spasi saat jarum ada di area
	var c := check_center(s)
	var r := 17.0
	draw_circle(c, r + 6.0, Color(0.05, 0.05, 0.1, 0.8))
	draw_arc(c, r, 0.0, TAU, 40, Color(0.8, 0.8, 0.88), 2.0)
	var a0: float = -PI / 2.0 + s.zs * TAU
	draw_arc(c, r, a0, a0 + CHECK_GOOD_W * TAU, 12, Color("ffc94a"), 6.0)
	draw_arc(c, r, a0, a0 + CHECK_GREAT_W * TAU, 6, Color.WHITE, 6.0)
	var na: float = -PI / 2.0 + s.na * TAU
	draw_line(c, c + Vector2(cos(na), sin(na)) * (r + 3.0), Color("e8283c"), 2.0)
	draw_circle(c, 2.0, Color("e8283c"))
	text(c + Vector2(-22, r + 18), "SPASI!", 9, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 44)


func draw_hud() -> void:
	draw_rect(Rect2(0, 0, W, TOP), Color(0.11, 0.11, 0.17, 0.92))
	draw_rect(Rect2(0, TOP - 2, W, 2), Color("8a5a2b"))
	var secs := int(ceil(time_left))
	var tcol := Color.WHITE if time_left > 30.0 else Color("e8503a")
	text(Vector2(10, 27), "%02d:%02d" % [secs / 60, secs % 60], 20, tcol)
	for i in range(orders.size()):
		draw_order_card(i, orders[i])
	text(Vector2(478, 16), "SCORE", 10, Color("f2d16b"), HORIZONTAL_ALIGNMENT_RIGHT, 120)
	text(Vector2(478, 34), str(score), 18, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, 120)
	if state == "play":
		draw_rect(PAUSE_BTN.grow(1.0), Color("4a2a12"))
		draw_rect(PAUSE_BTN, Color("f2d6a2"))
		draw_rect(Rect2(PAUSE_BTN.position + Vector2(8, 7), Vector2(4, 14)), Color("7a3b16"))
		draw_rect(Rect2(PAUSE_BTN.position + Vector2(16, 7), Vector2(4, 14)), Color("7a3b16"))
	draw_streak()
	if toast_t > 0.0 and state == "play":
		text(Vector2(0, 346), toast_text, 14, Color("f2d16b"), HORIZONTAL_ALIGNMENT_CENTER, W)


func draw_order_card(i: int, o: Dictionary) -> void:
	# Hasil makanan di atas + bar waktu, bahan dan cara memasaknya di bawah
	var x := 90.0 + i * 104.0
	var rec: Dictionary = RECIPES[o.r]
	var frac: float = o.t / o.tmax
	var imp: bool = o.get("imp", false)
	var bc := Color("3f9a2a") if frac > 0.5 else (Color("f2d16b") if frac > 0.25 else Color("e8503a"))
	if imp:
		bc = Color("e8283c")
	var panel := Rect2(x, 3, 100, 38)
	draw_rect(panel.grow(1.0), Color("e8283c") if imp else Color("ffffff"))
	draw_rect(panel, Color("f6b8b8") if imp else Color("d5e0f5"))
	var bar := Rect2(x + 3, 6, 94, 6)
	draw_rect(bar, Color("1f1f2e"))
	draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(92.0 * frac, 4)), bc)
	draw_tex_up(rec.tex, Vector2(x + 50, 27), 26.0)
	if streak >= 1:
		draw_flame_num(Vector2(x + 82.0, 26.0), mini(streak + 1, STREAK_MAX), 26.0, true)
	if imp:
		text(Vector2(x + 6.0, 36.0), "!", 18, Color("e8283c"), HORIZONTAL_ALIGNMENT_LEFT, -1, Color(1, 1, 1, 0.9))
	var ing: Array = rec.ing
	var n := ing.size()
	var tw := 30.0
	var tx := x + (100.0 - tw * n) / 2.0
	for k in range(n):
		var tr := Rect2(tx + k * tw + 1.0, 42, tw - 2.0, 27)
		draw_rect(tr.grow(1.0), Color("e8283c") if imp else Color("ffffff"))
		draw_rect(tr, Color("eaa6a6") if imp else Color("aed3f2"))
		var id: String = ing[k]
		draw_tex_fit(ING_SHOW[id], tr.position + Vector2(tr.size.x / 2.0, 9), 12.0)
		if ING_PROC.has(id):
			draw_tex_fit(ING_PROC[id], tr.position + Vector2(tr.size.x / 2.0, 21), 12.0)


func draw_touch_controls() -> void:
	var jc := joy_origin if joy_idx != -1 else Vector2(64, 296)
	draw_circle(jc, 34.0, Color(1, 1, 1, 0.15))
	draw_circle(jc + joy_vec * 26.0, 14.0, Color(1, 1, 1, 0.35))
	draw_circle(TBTN_A, 26.0, Color(1, 1, 1, 0.5 if btn_a_idx != -1 else 0.25))
	draw_circle(TBTN_B, 22.0, Color(1, 1, 1, 0.5 if btn_b_idx != -1 else 0.25))
	draw_circle(TBTN_C, 20.0, Color(1, 1, 1, 0.5 if btn_c_idx != -1 else 0.25))
	text(TBTN_A + Vector2(-26, 4), "AMBIL", 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 52)
	text(TBTN_B + Vector2(-22, 4), "POTONG", 9, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 44)
	text(TBTN_C + Vector2(-20, 4), "LARI", 9, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 40)


# ---------------------------------------------------------------- cerita, tutorial, pause

func draw_story() -> void:
	draw_rect(Rect2(0, 0, W, H), Color("14101c"))
	var a := clampf(state_t / 0.9, 0.0, 1.0)
	var t: Texture2D = TEX.story_office
	var sz := Vector2(t.get_width(), t.get_height())
	var ip := Vector2((W - sz.x) / 2.0, 6.0)
	draw_rect(Rect2(ip, sz).grow(3.0), Color(0.55, 0.36, 0.17, a))
	draw_texture(t, ip, Color(1.0, 0.94, 0.84, a))
	text(Vector2(16, 28), "FLASHBACK", 12, Color("e8c48a"), HORIZONTAL_ALIGNMENT_LEFT, -1, Color(0, 0, 0, 0.85))
	var n := story_n()
	var shown := 0
	var y := 328.0
	for line in STORY_TEXT:
		var ln: String = line
		var k := clampi(n - shown, 0, ln.length())
		shown += ln.length()
		text(Vector2(0, y), ln.substr(0, k), 15, Color("fff3d6"), HORIZONTAL_ALIGNMENT_CENTER, W)
		y += 20.0
	if n >= story_total() and int(t_now * 2.0) % 2 == 0:
		text(Vector2(0, 22), "Sentuh layar untuk lanjut", 10, Color("f2d16b"), HORIZONTAL_ALIGNMENT_RIGHT, W - 14.0)


func draw_arrow(c: Vector2) -> void:
	var col := Color("8a5a2b")
	draw_rect(Rect2(c + Vector2(-9, -2), Vector2(12, 4)), col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(3, -7), c + Vector2(12, 0), c + Vector2(3, 7)]), col)


func draw_tut_cut(cy: float) -> void:
	# Animasi: ikan dan timun masuk ke talenan, dipotong pisau, keluar jadi irisan
	var T := fmod(t_now, 4.0)
	var sx := 270.0
	var bx := 395.0
	var ex := 520.0
	draw_arrow(Vector2(332, cy))
	draw_arrow(Vector2(457, cy))
	var br := Rect2(bx - 30.0, cy - 28.0, 60, 56)
	draw_rect(br.grow(2.0), Color("4a2a12"))
	draw_rect(br, Color("e0b873"))
	draw_rect(Rect2(br.position.x, br.end.y - 5.0, br.size.x, 5.0), Color("c99a5c"))
	var keys := ["fish_raw", "cuc_raw"]
	var cut_keys := ["fish_cut", "cuc_cut"]
	var ys := [cy - 12.0, cy + 12.0]
	for i in range(2):
		if T < 1.0:
			var e := 1.0 - pow(1.0 - T, 3.0)
			draw_tex_up(keys[i], Vector2(lerpf(sx, bx, e), ys[i]), 22.0)
		elif T < 2.4:
			draw_tex_up(keys[i], Vector2(bx, ys[i]), 22.0)
		elif T < 3.4:
			var e2 := 1.0 - pow(1.0 - (T - 2.4), 3.0)
			draw_tex_up(cut_keys[i], Vector2(lerpf(bx, ex, e2), ys[i]), 22.0)
		else:
			draw_tex_up(cut_keys[i], Vector2(ex, ys[i]), 22.0)
	if T >= 1.0 and T < 2.4:
		var seg := int(floor((T - 1.0) / 0.35))
		var k := fmod(T - 1.0, 0.35) / 0.35
		var dir := 1.0 if seg % 2 == 0 else -1.0
		var e3 := 1.0 - pow(1.0 - k, 3.0)
		var tx: Texture2D = TEX.slash
		var ssz := Vector2(tx.get_width(), tx.get_height())
		var sc := lerpf(0.5, 0.9, e3)
		draw_set_transform(Vector2(bx, cy), lerpf(-0.6, 0.3, e3) * dir, Vector2(sc * dir, sc))
		draw_texture_rect(tx, Rect2(-ssz / 2.0, ssz), false, Color(1, 1, 1, 1.0 - smoothstep(0.35, 1.0, k)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var cut_p := clampf((T - 1.0) / 1.4, 0.0, 1.0)
	var bar := Rect2(bx - 24.0, cy + 34.0, 48.0, 6.0)
	draw_rect(bar, Color("1f1f2e"))
	draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(46.0 * cut_p, 4.0)), Color("5bbf4a"))


func draw_tut_cook(cy: float) -> void:
	# Animasi: beras masuk panci di kompor, dimasak, keluar jadi nasi
	var T := fmod(t_now, 5.0)
	var sx := 270.0
	var px := 395.0
	var ex := 520.0
	draw_arrow(Vector2(332, cy))
	draw_arrow(Vector2(457, cy))
	var sr := Rect2(px - 34.0, cy - 8.0, 68, 36)
	draw_rect(sr.grow(2.0), Color("2a2a34"))
	draw_rect(sr, Color("4a4a58"))
	draw_circle(Vector2(px, cy + 12.0), 13.0, Color("2a2a34"))
	if T < 1.0:
		var e := 1.0 - pow(1.0 - T, 3.0)
		draw_tex_up("rice_raw", Vector2(lerpf(sx, px, e), cy), 26.0)
	elif T < 3.6:
		var key := "pot_a" if int(t_now * 6.0) % 2 == 0 else "pot_b"
		draw_tex_scaled(key, Vector2(px, cy - 2.0), 1.9)
		draw_steam(Vector2(px, cy - 8.0))
	elif T < 4.6:
		var e2 := 1.0 - pow(1.0 - (T - 3.6), 3.0)
		draw_tex_up("rice_cooked", Vector2(lerpf(px, ex, e2), cy), 26.0)
	else:
		draw_tex_up("rice_cooked", Vector2(ex, cy), 26.0)
	var cook_p := clampf((T - 1.0) / 2.6, 0.0, 1.0)
	var bar := Rect2(px - 24.0, cy + 34.0, 48.0, 6.0)
	draw_rect(bar, Color("1f1f2e"))
	draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(46.0 * cook_p, 4.0)), Color("f2d16b"))
	text(Vector2(px - 30.0, cy + 52.0), "25 detik", 10, Color("4a2410"), HORIZONTAL_ALIGNMENT_CENTER, 60.0, Color("fff3d6"))


func draw_keycap(kr: Rect2, label: String) -> void:
	draw_rect(kr.grow(1.0), Color("4a2a12"))
	draw_rect(kr, Color("f4e6c6"))
	draw_rect(Rect2(kr.position.x, kr.end.y - 3.0, kr.size.x, 3.0), Color("c9a86a"))
	text(Vector2(kr.position.x, kr.position.y + kr.size.y / 2.0 + 3.0), label, 10, Color("4a2410"), HORIZONTAL_ALIGNMENT_CENTER, kr.size.x, Color(0, 0, 0, 0))


func draw_controls() -> void:
	# Layar cara bermain: tombol keyboard dan tombol layar HP
	var r := TUT_RECT
	draw_panel(r)
	var dark := Color("4a2410")
	var lite := Color("fff3d6")
	var red := Color("c0392b")
	text(Vector2(r.position.x, r.position.y + 28), "CARA BERMAIN", 20, red, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, lite)
	var lx := r.position.x + 22.0
	text(Vector2(lx, r.position.y + 54), "KEYBOARD", 12, red, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	var rows := [
		[["W", "A", "S", "D"], "Gerak", "atau tombol panah"],
		[["E"], "Ambil / taruh", "bahan, barang, piring"],
		[["SPASI"], "Potong & skill check", "tahan: cuci piring"],
		[["Z"], "Lari", "tahan saat bergerak"],
		[["ESC"], "Jeda", "atau tombol P"],
	]
	var y := r.position.y + 66.0
	for row in rows:
		var kx := lx
		for k in row[0]:
			var kw := 22.0
			if k == "SPASI":
				kw = 46.0
			elif k == "ESC":
				kw = 30.0
			draw_keycap(Rect2(kx, y, kw, 22), k)
			kx += kw + 3.0
		text(Vector2(lx + 108.0, y + 10), row[1], 12, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
		text(Vector2(lx + 108.0, y + 22), row[2], 9, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
		y += 38.0
	# Sisi kanan: tombol di layar HP
	var sx := r.position.x + 290.0
	var sy := r.position.y + 62.0
	text(Vector2(sx, r.position.y + 54), "DI HP", 12, red, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	var scr := Rect2(sx, sy, 210, 160)
	draw_rect(scr.grow(2.0), Color("4a2a12"))
	draw_rect(scr, Color("1e1a28"))
	var wcol := Color(1, 1, 1, 0.22)
	draw_circle(Vector2(sx + 44, sy + 108), 24.0, wcol)
	draw_circle(Vector2(sx + 50, sy + 102), 11.0, Color(1, 1, 1, 0.45))
	text(Vector2(sx + 14, sy + 146), "GESER", 9, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 60.0)
	draw_circle(Vector2(sx + 166, sy + 100), 21.0, wcol)
	text(Vector2(sx + 140, sy + 103), "AMBIL", 9, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 52.0)
	draw_circle(Vector2(sx + 124, sy + 130), 17.0, wcol)
	text(Vector2(sx + 107, sy + 133), "POTONG", 8, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 34.0)
	draw_circle(Vector2(sx + 124, sy + 78), 15.0, wcol)
	text(Vector2(sx + 109, sy + 81), "LARI", 8, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30.0)
	var pb := Rect2(sx + 180, sy + 8, 20, 20)
	draw_rect(pb.grow(1.0), Color("4a2a12"))
	draw_rect(pb, Color("f2d6a2"))
	draw_rect(Rect2(pb.position + Vector2(5, 4), Vector2(3, 12)), Color("7a3b16"))
	draw_rect(Rect2(pb.position + Vector2(12, 4), Vector2(3, 12)), Color("7a3b16"))
	text(Vector2(sx + 165, sy + 40), "JEDA", 8, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 50.0)
	text(Vector2(sx, sy + 176), "Geser di sisi kiri layar untuk bergerak,", 10, dark, HORIZONTAL_ALIGNMENT_CENTER, 210.0, lite)
	text(Vector2(sx, sy + 190), "ketuk tombol di sisi kanan untuk aksi.", 10, dark, HORIZONTAL_ALIGNMENT_CENTER, 210.0, lite)
	draw_wood_button(BTN_TUT_START, "LANJUT")


func draw_tutorial() -> void:
	var r := TUT_RECT
	draw_panel(r)
	var dark := Color("4a2410")
	var lite := Color("fff3d6")
	text(Vector2(r.position.x, r.position.y + 28), "CARA MEMASAK", 20, Color("c0392b"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, lite)
	var lx := r.position.x + 22.0
	var cy1 := r.position.y + 90.0
	text(Vector2(lx, cy1 - 4), "1. POTONG", 15, Color("c0392b"), HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	text(Vector2(lx, cy1 + 13), "ikan & timun ke talenan,", 10, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	text(Vector2(lx, cy1 + 25), "tekan Spasi, jalan sendiri", 10, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	draw_tut_cut(cy1)
	var cy2 := r.position.y + 184.0
	text(Vector2(lx, cy2 - 4), "2. MASAK", 15, Color("c0392b"), HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	text(Vector2(lx, cy2 + 13), "beras ke kompor, matang", 10, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	text(Vector2(lx, cy2 + 25), "25 detik, jangan sampai gosong", 10, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	draw_tut_cook(cy2)
	text(Vector2(r.position.x, r.position.y + 252), "3. Di detik ke-4 ada skill check: tekan Spasi saat jarum merah di area. Putih = cepat.", 11, dark, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, lite)
	text(Vector2(r.position.x, r.position.y + 270), "4. Isi piring sesuai pesanan, antar ke ANTAR. Pesanan beruntun menaikkan streak.", 11, dark, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, lite)
	draw_wood_button(BTN_TUT_START, "MULAI")


func draw_pause_menu() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.55))
	text(Vector2(0, 52), "PAUSE", 22, Color("f2d16b"), HORIZONTAL_ALIGNMENT_CENTER, W)
	for i in range(PAUSE_LABELS.size()):
		var br := pause_btn_rect(i)
		draw_texture_rect(TEX.scroll, br, false)
		text(Vector2(br.position.x, br.position.y + br.size.y / 2.0 + 5.0), PAUSE_LABELS[i], 13, Color("7a3b16"), HORIZONTAL_ALIGNMENT_CENTER, br.size.x, Color(0, 0, 0, 0))


# ---------------------------------------------------------------- streak dan pelanggan

func draw_streak() -> void:
	var mult := mini(streak + 1, STREAK_MAX)
	var active := streak > 0
	var pr := Rect2(4, 44, 76, 34)
	draw_rect(pr.grow(1.0), Color(1, 1, 1, 0.9))
	draw_rect(pr, Color("2d2d44"))
	var hgt := 18.0
	if active:
		hgt = (18.0 + mult * 2.5) * (1.0 + streak_pop * 0.6)
	draw_flame_num(Vector2(22.0, 61.0), mult, hgt, active)
	text(Vector2(40, 56), "STREAK %d" % streak, 8, Color("c9c4bd"), HORIZONTAL_ALIGNMENT_LEFT, -1, Color(0, 0, 0, 0))
	text(Vector2(40, 71), "poin x%d" % mult, 10, Color("f2d16b") if active else Color("9aa0a6"), HORIZONTAL_ALIGNMENT_LEFT, -1, Color(0, 0, 0, 0))


func draw_flame_num(c: Vector2, mult: int, hgt: float, active: bool) -> void:
	# Api yang berkedip dengan angka pixel pengali di dalamnya (x2, x3, x4)
	var key := "flame_a" if int(t_now * 5.0) % 2 == 0 else "flame_b"
	var tx: Texture2D = TEX[key]
	var sz := Vector2(tx.get_width(), tx.get_height()) * (hgt / tx.get_height())
	var col := Color(1, 1, 1, 1) if active else Color(0.5, 0.5, 0.58, 0.75)
	draw_texture_rect(tx, Rect2((c - sz / 2.0).round(), sz), false, col)
	var sc := 2 if hgt >= 22.0 else 1
	var fill := Color(1, 1, 1, 1) if active else Color(0.85, 0.85, 0.9, 0.85)
	draw_pixel_text("%d" % mult, c + Vector2(0.0, hgt * 0.14), sc, fill, Color(0.45, 0.08, 0.05, 1) if active else Color(0.15, 0.15, 0.2, 0.9))


func draw_pixel_text(str_in: String, center: Vector2, sc: int, fill: Color, outline: Color) -> void:
	var total := str_in.length() * 4 * sc - sc
	var x0 := center.x - total / 2.0
	var y0 := center.y - 5.0 * sc / 2.0
	for pass_i in range(2):
		var cx := x0
		for ch in str_in:
			var rows: Array = PX_GLYPHS.get(ch, [])
			for ry in range(rows.size()):
				var row: String = rows[ry]
				for rx in range(3):
					if row[rx] == "1":
						var pp := Vector2(cx + rx * sc, y0 + ry * sc).round()
						if pass_i == 0:
							draw_rect(Rect2(pp - Vector2(1, 1), Vector2(sc + 2, sc + 2)), outline)
						else:
							draw_rect(Rect2(pp, Vector2(sc, sc)), fill)
			cx += 4.0 * sc


func draw_heart(c: Vector2, a: float) -> void:
	var col := Color(0.95, 0.25, 0.4, a)
	draw_rect(Rect2(c + Vector2(-3, -2), Vector2(2, 2)), col)
	draw_rect(Rect2(c + Vector2(1, -2), Vector2(2, 2)), col)
	draw_rect(Rect2(c + Vector2(-4, 0), Vector2(8, 2)), col)
	draw_rect(Rect2(c + Vector2(-2, 2), Vector2(4, 2)), col)
	draw_rect(Rect2(c + Vector2(-1, 4), Vector2(2, 1)), col)


func draw_customer(ct: int, x: float, bob: float, tint := Color.WHITE) -> void:
	var dest := Rect2(Vector2(x - 6.0, CUST_FEET_Y - CUST_SHOW_H + bob).round(), Vector2(12, CUST_SHOW_H))
	draw_texture_rect_region(TEX.customers, dest, Rect2(ct * 12, 0, 12, CUST_SHOW_H), tint)


func draw_customers() -> void:
	# Pelanggan berdiri di belakang jendela ANTAR, hanya badan atas yang terlihat
	var top_y := CUST_FEET_Y - CUST_SHOW_H
	for o in orders:
		var bob := sin(t_now * 3.0 + o.slot * 1.7) * 0.8
		var imp: bool = o.get("imp", false)
		draw_customer(o.cust, o.cx, bob, Color(1.0, 0.6, 0.6) if imp else Color.WHITE)
		if (imp or o.t / o.tmax < 0.25) and int(t_now * 4.0) % 2 == 0:
			text(Vector2(o.cx - 5.0, top_y - 2.0), "!", 12, Color("e8503a"), HORIZONTAL_ALIGNMENT_CENTER, 10.0)
	for lv in leavers:
		var shake := 0.0
		if lv.mood == "angry" and lv.t < 0.6:
			shake = sin(t_now * 30.0)
		draw_customer(lv.cust, lv.x + shake, 0.0)
		if lv.t < 0.9:
			if lv.mood == "happy":
				draw_heart(Vector2(lv.x, top_y - 8.0 - lv.t * 8.0), 1.0 - lv.t / 0.9)
			else:
				text(Vector2(lv.x - 5.0, top_y - 2.0), "!", 14, Color("e8503a"), HORIZONTAL_ALIGNMENT_CENTER, 10.0)


func draw_countdown() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.45))
	var ph := int(state_t / CD_STEP)
	if ph < 3:
		text(Vector2(0, 92), "Siap-siap...", 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, W)
		var local := fmod(state_t, CD_STEP) / CD_STEP
		var sc := 7.0 + (1.0 - minf(local * 4.0, 1.0)) * 3.0
		draw_tex_scaled("num%d" % (ph + 1), Vector2(W / 2.0, H / 2.0 + 10.0), sc)
	else:
		var local := clampf((state_t - CD_STEP * 3.0) / 0.25, 0.0, 1.0)
		var sc := lerpf(0.3, 1.0, local) + sin(t_now * 10.0) * 0.02
		draw_tex_scaled("cooking_time", Vector2(W / 2.0, H / 2.0 + 10.0), sc)


func draw_game_over() -> void:
	var a := clampf(state_t / 0.4, 0.0, 1.0)
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.75 * a))
	var sc := lerpf(9.0, 6.0, clampf(state_t / 0.3, 0.0, 1.0))
	draw_tex_scaled("game_over", Vector2(W / 2.0, H / 2.0 - 12.0), sc)
	if state_t > 0.8:
		text(Vector2(0, H / 2.0 + 88.0), "Skor akhir: %d" % score, 16, Color("f2d16b"), HORIZONTAL_ALIGNMENT_CENTER, W)


# ---------------------------------------------------------------- efek visual

func new_petal(anywhere: bool) -> Dictionary:
	return {
		"x": rng.randf_range(-20.0, W + 20.0),
		"y": rng.randf_range(-20.0, H) if anywhere else rng.randf_range(-30.0, -6.0),
		"vy": rng.randf_range(14.0, 34.0),
		"vx": rng.randf_range(6.0, 18.0),
		"sz": rng.randf_range(2.8, 5.4),
		"rot": rng.randf_range(0.0, TAU),
		"rv": rng.randf_range(-1.6, 1.6),
		"ph": rng.randf_range(0.0, TAU),
		"fs": rng.randf_range(1.5, 3.5),
		"sw": rng.randf_range(6.0, 16.0),
		"c": rng.randi_range(0, PETAL_COLS.size() - 1),
	}


func init_petals() -> void:
	petals.clear()
	for i in range(PETAL_COUNT):
		petals.append(new_petal(true))


func update_petals(delta: float) -> void:
	for p in petals:
		p.y += p.vy * delta
		p.x += (p.vx + sin(t_now * 0.9 + p.ph) * p.sw) * delta
		p.rot += p.rv * delta
		if p.y > H + 10.0:
			var np := new_petal(false)
			for k in np:
				p[k] = np[k]
		elif p.x > W + 24.0:
			p.x = -20.0


func draw_petals() -> void:
	for p in petals:
		# lebar kelopak berubah-ubah supaya terlihat berputar di udara
		var wob: float = 0.3 + 0.7 * absf(cos(t_now * p.fs + p.ph))
		var cr := cos(p.rot)
		var sr := sin(p.rot)
		var pts := PackedVector2Array()
		for q in PETAL_SHAPE:
			var v := Vector2(q.x * p.sz * wob, q.y * p.sz)
			pts.append(Vector2(p.x + v.x * cr - v.y * sr, p.y + v.x * sr + v.y * cr))
		draw_colored_polygon(pts, PETAL_COLS[p.c])
		if p.sz > 4.0:
			var hl := PackedVector2Array()
			for q in PETAL_SHAPE:
				var v := Vector2(q.x * p.sz * wob * 0.45, q.y * p.sz * 0.5 - p.sz * 0.15)
				hl.append(Vector2(p.x + v.x * cr - v.y * sr, p.y + v.x * sr + v.y * cr))
			draw_colored_polygon(hl, Color(1, 0.92, 0.95, 0.7))


func add_slash(c: Vector2, sc: float) -> void:
	slash_dir = -slash_dir
	slashes.append({
		"p": c + Vector2(rng.randf_range(-3.0, 3.0), rng.randf_range(-3.0, 3.0)),
		"t": 0.0, "sc": sc, "dir": slash_dir, "rot": rng.randf_range(-0.35, 0.35),
	})
	for i in range(int(6.0 * sc)):
		var a := rng.randf_range(0.0, TAU)
		var spd := rng.randf_range(25.0, 85.0)
		sparks.append({"p": c, "v": Vector2(cos(a), sin(a)) * spd, "t": 0.0, "life": rng.randf_range(0.2, 0.45)})


func update_fx(delta: float) -> void:
	streak_pop = maxf(0.0, streak_pop - delta)
	for i in range(popups.size() - 1, -1, -1):
		popups[i].t += delta
		if popups[i].t > 0.9:
			popups.remove_at(i)
	for i in range(leavers.size() - 1, -1, -1):
		var lv = leavers[i]
		lv.t += delta
		if lv.t > 0.6:
			lv.x += 70.0 * delta
		if lv.x > CUST_ENTER_X + 30.0:
			leavers.remove_at(i)
	for i in range(slashes.size() - 1, -1, -1):
		slashes[i].t += delta
		if slashes[i].t >= SLASH_TIME:
			slashes.remove_at(i)
	for i in range(sparks.size() - 1, -1, -1):
		var sp = sparks[i]
		sp.t += delta
		sp.v = sp.v + Vector2(0.0, 140.0 * delta)
		sp.p = sp.p + sp.v * delta
		if sp.t >= sp.life:
			sparks.remove_at(i)


func draw_fx() -> void:
	var tx: Texture2D = TEX.slash
	var sz := Vector2(tx.get_width(), tx.get_height())
	for fx in slashes:
		var k: float = clampf(fx.t / SLASH_TIME, 0.0, 1.0)
		var e := 1.0 - pow(1.0 - k, 3.0)
		var sc: float = lerpf(0.4, 0.7, e) * fx.sc
		var ang: float = fx.rot + lerpf(-0.6, 0.3, e) * fx.dir
		var al := 1.0 - smoothstep(0.35, 1.0, k)
		draw_set_transform(fx.p, ang, Vector2(sc * fx.dir, sc))
		draw_texture_rect(tx, Rect2(-sz / 2.0, sz), false, Color(1, 1, 1, al))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for sp in sparks:
		var a: float = 1.0 - sp.t / sp.life
		draw_rect(Rect2((sp.p as Vector2).round(), Vector2(2, 2)), Color(1.0, 0.72, 0.28, a))
	for pp in popups:
		var pc: Color = pp.col
		pc.a = 1.0 - pp.t / 0.9
		text((pp.pos as Vector2) + Vector2(-35.0, -pp.t * 14.0), pp.text, 11, pc, HORIZONTAL_ALIGNMENT_CENTER, 70.0)


# ---------------------------------------------------------------- panel UI

func draw_panel(r: Rect2) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.5))
	draw_rect(r.grow(3), Color("4a2a12"))
	draw_rect(r, Color("e8c48a"))
	var y := r.position.y + 14.0
	while y < r.end.y:
		draw_rect(Rect2(r.position.x, y, r.size.x, 1), Color("c99a5c"))
		y += 14.0
	draw_rect(r, Color("8a5a2b"), false, 3.0)
	for c in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		draw_rect(Rect2(c - Vector2(4, 4), Vector2(8, 8)), Color("6b3a1a"))
		draw_rect(Rect2(c - Vector2(2, 2), Vector2(4, 4)), Color("d9a441"))


func draw_wood_button(r: Rect2, label: String) -> void:
	draw_rect(r.grow(2), Color("4a2a12"))
	draw_rect(r, Color("f2d6a2"))
	draw_rect(Rect2(r.position.x, r.end.y - 4, r.size.x, 4), Color("c99a5c"))
	text(Vector2(r.position.x, r.position.y + r.size.y / 2.0 + 5.0), label, 14, Color("c0392b"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, Color("fff3d6"))


func settings_rect() -> Rect2:
	return Rect2(170, 70, 300, 210)


func howto_rect() -> Rect2:
	return Rect2(70, 2, 500, 356)


func close_btn_rect() -> Rect2:
	var r := settings_rect() if overlay == "settings" else howto_rect()
	return Rect2(r.get_center().x - 50, r.end.y - 40, 100, 28)


func slider_rect(which: String) -> Rect2:
	var r := settings_rect()
	var y := r.position.y + (78.0 if which == "music" else 130.0)
	return Rect2(r.position.x + 30, y, 200, 10)


func set_slider(p: Vector2) -> void:
	var sr := slider_rect(drag_slider)
	var v := clampf((p.x - sr.position.x) / sr.size.x, 0.0, 1.0)
	if drag_slider == "music":
		music_vol = v
	else:
		sfx_vol = v
		if int(t_now * 10.0) % 2 == 0:
			sfx_play("pick")
	apply_volume()


func draw_slider(which: String, label: String, v: float) -> void:
	var sr := slider_rect(which)
	text(Vector2(sr.position.x, sr.position.y - 8), label, 14, Color("5a2e10"), HORIZONTAL_ALIGNMENT_LEFT, -1, Color("fff3d6"))
	draw_rect(sr.grow(2), Color("4a2a12"))
	draw_rect(sr, Color("7a5a3a"))
	draw_rect(Rect2(sr.position, Vector2(sr.size.x * v, sr.size.y)), Color("e8503a"))
	var kx := sr.position.x + sr.size.x * v
	draw_rect(Rect2(kx - 6, sr.position.y - 5, 12, 20), Color("4a2a12"))
	draw_rect(Rect2(kx - 4, sr.position.y - 3, 8, 16), Color("fff3d6"))
	text(Vector2(sr.end.x + 12, sr.position.y + 10), "%d%%" % int(round(v * 100.0)), 14, Color("5a2e10"), HORIZONTAL_ALIGNMENT_LEFT, -1, Color("fff3d6"))


func draw_settings() -> void:
	var r := settings_rect()
	draw_panel(r)
	text(Vector2(r.position.x, r.position.y + 32), "PENGATURAN", 20, Color("c0392b"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, Color("fff3d6"))
	draw_slider("music", "Musik", music_vol)
	draw_slider("sfx", "Efek Suara", sfx_vol)
	draw_wood_button(close_btn_rect(), "TUTUP")


func howto_close_rect() -> Rect2:
	var r := howto_rect()
	return Rect2(r.end.x - 130.0, r.end.y - 38.0, 110, 28)


func draw_howto() -> void:
	var r := howto_rect()
	draw_panel(r)
	var x := r.position.x + 18.0
	var dark := Color("4a2410")
	var lite := Color("fff3d6")
	text(Vector2(r.position.x, r.position.y + 28), "HOW TO PLAY", 20, Color("c0392b"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, lite)
	var y := r.position.y + 50.0
	var ctrl := [
		["Gerak", "WASD atau panah, di HP geser di sisi kiri layar"],
		["Ambil/taruh", "E, di HP tombol AMBIL"],
		["Potong/Cuci", "Spasi (cuci piring: tahan Spasi), di HP tombol POTONG"],
		["Lari", "tahan Z, di HP tahan tombol LARI"],
		["Jeda", "Esc atau P, di HP tombol jeda kanan atas"],
	]
	for c in ctrl:
		text(Vector2(x, y), c[0] + ":", 12, Color("c0392b"), HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
		text(Vector2(x + 82, y), c[1], 12, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
		y += 17.0
	y += 4.0
	var steps := [
		"1. Ambil bahan dari kotak di meja atas (ikan masih utuh, potong dulu).",
		"2. Talenan: taruh bahan lalu tekan Spasi, memotong jalan sendiri (6 dtk).",
		"3. Kompor: beras masak sendiri (25 dtk). Nasi gosong buang ke sampah.",
		"4. Di detik ke-4 ada skill check: Spasi saat jarum di area. Putih = lebih cepat.",
		"5. Ambil piring (hanya 5), isi bahan, antar ke ANTAR. Cuci piring di wastafel.",
		"6. Streak x1-x4. Pesanan merah = pelanggan tidak sabar. Hangus: streak hilang.",
	]
	for s in steps:
		text(Vector2(x, y), s, 11, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
		y += 15.0
	y += 6.0
	text(Vector2(x, y), "Menu (25 poin per bahan, dikali streak):", 12, Color("c0392b"), HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	y += 8.0
	for i in range(RECIPES.size()):
		var rec: Dictionary = RECIPES[i]
		var col := i % 2
		var row := i / 2
		var cx := x + col * 236.0
		var cy := y + row * 24.0 + 12.0
		draw_tex_fit(rec.tex, Vector2(cx + 9, cy), 18.0)
		text(Vector2(cx + 22, cy + 4), rec.name, 11, dark, HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
		var ing: Array = rec.ing
		for k in range(ing.size()):
			draw_tex_fit(ing[k], Vector2(cx + 104 + k * 17, cy), 13.0)
		text(Vector2(cx + 106 + ing.size() * 17, cy + 4), "%d" % (ing.size() * POINT_PER_ING), 11, Color("c0392b"), HORIZONTAL_ALIGNMENT_LEFT, -1, lite)
	draw_wood_button(howto_close_rect(), "TUTUP")
