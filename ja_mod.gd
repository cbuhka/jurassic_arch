extends Node
# JA Mod 1.9 для Jurassic Architect 1.2.10 (Godot 4.8). F2 открывает и закрывает панель. Только одиночная игра.
const VER := "1.9"
# Родня: эти виды ходят и охотятся вместе. Кого здесь нет, тот держится только своего вида.
const KIN := {
	"velociraptor": "raptor", "utahraptor": "raptor", "deinonychus": "raptor", "pyroraptor": "raptor", "microraptor": "raptor",
	"austroraptor": "raptor", "atrociraptor": "raptor", "bambiraptor": "raptor", "dromaeosaurus": "raptor",
	"trex": "tyrant", "tarbosaurus": "tyrant", "albertosaurus": "tyrant", "gorgosaurus": "tyrant", "yutyrannus": "tyrant", "guanlong": "tyrant",
	"giganotosaurus": "carchar", "carcharodontosaurus": "carchar", "acrocanthosaurus": "carchar", "concavenator": "carchar",
	"spinosaurus": "spino", "suchomimus": "spino", "baryonyx": "spino", "irritator": "spino",
	"allosaurus": "allo", "metriacanthosaurus": "allo", "ceratosaurus": "cerato", "carnotaurus": "cerato",
	"dilophosaurus": "dilopho", "cryolophosaurus": "dilopho"}
var win: Window
var status: Label
var info: Label
var amount: LineEdit
var eggs: OptionButton
var key_down := false
var t := 0.0
var t_info := 0.0
var keep_cash := false
var happy := false
var no_ill := false
var fences_ok := false
var staff_ok := false
var fame := false
var crowd := false
var hunt := false
var duel := false
var hunt_t := 0.0
var herd_t := 0.0
var arenas := {}      # номер вольера -> {"fight", "gong", "crowd"}
var arena_mesh: ArrayMesh
var shows := {}       # вольер, где идёт бой -> {"until", "call", "most"}
var the_park = null   # парк, к которому относятся арены и зрители
var faints := []      # кто из гостей лежит в обмороке
var clock := 0.0      # игровые секунды с начала
var scared := {}      # кого прогнали: uid -> до какого времени не нападает
var eaten := 0
var meals: Array[Dictionary] = []   # идущие сцены охоты

# ---------- язык ----------
# По-русски, если в игре выбран русский, иначе по-английски.
const EN := {
	"ОГО!": "WHOA!",
	"МАМА!": "MOMMY!",
	"ЖЕСТЬ!": "BRUTAL!",
	"ОХРЕНЕТЬ!": "HOLY CRAP!",
	"Я СНИМАЮ!": "I'M FILMING!",
	"ВОТ ЭТО ДА!": "OH WOW!",
	"А-А-А!": "AAAAH!",
	"ТАК ЕГО!": "GET HIM!",
	"ОН ЕГО СЪЕЛ!": "HE ATE HIM!",
	"Я В ШОКЕ!": "I'M SHOCKED!",
	"ЕЩЁ!!!": "MORE!!!",
	"НЕ МОГУ СМОТРЕТЬ!": "I CAN'T LOOK!",
	"ЭТО В ПРОГРАММЕ?!": "IS THIS PART OF THE SHOW?!",
	"ВЕРНИТЕ БИЛЕТ!": "I WANT A REFUND!",
	"ЛУЧШИЙ ДЕНЬ!": "BEST DAY EVER!",
	"МНЕ ПЛОХО...": "I FEEL SICK...",
	"ПРОДУЛ...": "LOST IT ALL...",
	"ЖУЛЬЁ!": "CHEATERS!",
	"СУДЬЮ НА МЫЛО!": "BOO, REFEREE!",
	"А ЖЕНЕ ЧТО СКАЖУ?": "WHAT DO I TELL MY WIFE?",
	"БОЛЬШЕ НЕ СТАВЛЮ!": "NEVER BETTING AGAIN!",
	"ОН ПОДДАВАЛСЯ!": "IT WAS RIGGED!",
	"рапторы": "raptors",
	"тираннозавры": "tyrannosaurs",
	"кархародонтозавры": "carcharodontosaurs",
	"спинозавры": "spinosaurs",
	"аллозавры": "allosaurs",
	"цератозавры": "ceratosaurs",
	"дилофозавры": "dilophosaurs",
	"Арена: бой начинается, бойцов %d": "Arena: the fight begins, fighters: %d",
	"Арена: победил %s (%s)": "Arena: the winner is %s (%s)",
	"Арена: победила стая из %d, вожак %s (%s)": "Arena: won by a pack of %d led by %s (%s)",
	". Зрителей: %d": ". Spectators: %d",
	"Ставки закрыты: %d, в банке %s. Чаще ставят на: %s (%d%%)": "Bets are closed: %d, %s in the pot. Crowd favorite: %s (%d%%)",
	"Тотализатор: угадали %d из %d, лучший выигрыш %s, в кассу парка %s": "Betting: %d of %d guessed right, best win %s, the park takes %s",
	"Тотализатор: не угадал никто, весь банк %s уходит в кассу парка": "Betting: nobody guessed right, the whole pot of %s goes to the park",
	"Тотализатор: угадали все, делить нечего, ставки вернули": "Betting: everyone guessed right, bets are returned",
	"Сначала загрузите или начните парк.": "Load or start a park first.",
	"Совместная игра: мод отключён.": "Co-op game: the mod is off.",
	"динозавр": "dinosaur",
	"динозавра": "dinosaurs",
	"динозавров": "dinosaurs",
	"Деньги: %s": "Money: %s",
	"Введите целое число, например 250000 (можно с минусом).": "Enter a whole number, for example 250000 (minus is allowed).",
	"Знания: %s": "Knowledge: %s",
	"Исследований завершено: %d": "Research finished: %d",
	"Сейчас ничего не исследуется.": "Nothing is being researched now.",
	"Открыто исследований: %d, это всё.": "Research unlocked: %d, that is everything.",
	"Уровень парка уже максимальный: %d.": "The park level is already at maximum: %d.",
	"Уровень парка: %d": "Park level: %d",
	"Накормлены и довольны: %s, вылечено: %d": "Fed and happy: %s, healed: %d",
	"Починено секций забора: %d": "Fence sections repaired: %d",
	"Опыт +500: %d чел.": "Experience +500: %d people",
	"Перелом! %s (%s) одолел нападавшего: %s (%s)": "Upset! %s (%s) beat the attacker: %s (%s)",
	"%s (%s): стая прибежала на помощь, %s": "%s (%s): the pack came to help, %s",
	"теперь обед - %s (%s)": "now lunch is %s (%s)",
	"%s (%s) прогнан": "%s (%s) is driven off",
	"%s съедает: %s (%s)": "%s eats %s (%s)",
	"Стая из %d съедает: %s (%s)": "A pack of %d eats %s (%s)",
	"%s (%s) победил и съел: %s (%s)": "%s (%s) beat and ate %s (%s)",
	"Стая из %d (вожак %s, %s) победила: %s (%s)": "A pack of %d (led by %s, %s) beat %s (%s)",
	", сытость +%d": ", food +%d",
	". Сытость +%d. Всего: %d": ". Food +%d. Total: %d",
	"Яйцо в вольере: %s": "Egg placed in an enclosure: %s",
	"Подходящего вольера нет, яйцо ждёт у портала.": "No suitable enclosure, the egg is waiting at the Portal.",
	"Некуда: нужен пустой вольер или вольер этого вида с крепким забором.": "No room: you need an empty enclosure or one of this species with a strong fence.",
	"Скорость времени: x%d": "Time speed: x%d",
	"Деньги: %s   Знания: %s   Уровень парка: %d\nРепутация: %d   Динозавров: %d   Гостей: %d   Персонал: %d": "Money: %s   Knowledge: %s   Park level: %d\nReputation: %d   Dinosaurs: %d   Guests: %d   Staff: %d",
	"ВЫКЛ   ": "OFF   ",
	"ВКЛ     ": "ON     ",
	"Деньги": "Money",
	"+100 тыс.": "+100K",
	"+1 млн": "+1M",
	"+10 млн": "+10M",
	"своя сумма": "any amount",
	"Добавить": "Add",
	"Денег не меньше 1 млн": "Money never below 1M",
	"Наука и парк": "Research and park",
	"Знания +1000": "Knowledge +1000",
	"Завершить текущее": "Finish current",
	"Открыть всё": "Unlock all",
	"Уровень +1": "Level +1",
	"Репутация всегда 100": "Reputation always 100",
	"Наплыв гостей x5": "Guest rush x5",
	"Динозавры и персонал": "Dinosaurs and staff",
	"Накормить и вылечить": "Feed and heal",
	"Починить заборы": "Repair fences",
	"Персонал: опыт +500": "Staff: experience +500",
	"Динозавры всегда сыты и довольны": "Dinosaurs are always fed and happy",
	"Динозавры не болеют": "Dinosaurs never get ill",
	"Хищники охотятся на травоядных": "Predators hunt herbivores",
	"Голодные хищники едят друг друга": "Hungry predators eat each other",
	"Заборы не ломаются": "Fences never break",
	"Персонал не устаёт": "Staff never get tired",
	"Яйцо в подарок": "Gift egg",
	"Подарить": "Give",
	"Скорость времени (пауза в игре на пробеле)": "Time speed (Space pauses the game)",
	"Готов.": "Ready.",
	"Ставится внутри вольера. Хищники в нём всегда голодны и бьются, пока не останется одна родня. Победителей арена кормит и лечит. Бой начинается через 15 секунд после последнего новичка.": "Place it inside an enclosure. Predators there are always hungry and fight until one family is left. The winners are fed and healed. The fight starts 15 seconds after the last newcomer."}
var lang := ""

func T(ru: String) -> String:
	return ru if TranslationServer.get_locale().begins_with("ru") else String(EN.get(ru, ru))

# В настройках игры сменили язык: окно и описание арены собираются заново, переключатели остаются как были.
func _language() -> void:
	var now := TranslationServer.get_locale()
	if now == lang or win == null: return
	lang = now
	var was := win.visible
	win.queue_free()
	_build()
	load("res://scripts/core/db.gd").buildables().erase(ARENA)
	_arena_item()
	if was: toggle()

func _ready() -> void:
	_arena_setup()
	process_mode = Node.PROCESS_MODE_ALWAYS
	print("[JaMod] v", VER, " loaded. F2 = menu")
	_build.call_deferred()

# ---------- доступ к игре ----------
# ---------- здание "Арена" ----------
const ARENA := "ja_arena"
const GONG := 15.0      # сколько игровых секунд ждать после последнего новичка

func _arena_setup() -> void:
	arena_mesh = _arena_model()
	get_tree().node_added.connect(_arena_dress)
	_arena_item()
	_arena_icon()

func _arena_item() -> void:
	var all: Dictionary = load("res://scripts/core/db.gd").buildables()
	if not all.has(ARENA):
		all[ARENA] = {"name": "Arena", "description": T(T("Ставится внутри вольера. Хищники в нём всегда голодны и бьются, пока не останется одна родня. Победителей арена кормит и лечит. Бой начинается через 15 секунд после последнего новичка.")),
			"category": "decor", "cost": 5000, "upkeep": 50, "inside_enclosure": true, "sound": "build_stone", "beauty": 6, "beauty_radius": 3}

# Незнакомое здание игра рисует розовым шаром, здесь он заменяется на модель арены.
func _arena_dress(n: Node) -> void:
	if n is MeshInstance3D and n.mesh != arena_mesh and n.get_parent() != null and String(n.get_parent().name).begins_with(ARENA + "_"):
		n.mesh = arena_mesh
		n.material_override = null
		n.position = Vector3.ZERO

func _arena_part(groups: Dictionary, col: Color, mesh: Mesh, pos: Vector3, rot := Vector3.ZERO, glow := 0.0) -> void:
	var key := "%s|%s" % [col.to_html(), glow]
	if not groups.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.85
		if glow > 0.0:
			m.emission_enabled = true
			m.emission = col
			m.emission_energy_multiplier = glow
		st.set_material(m)
		groups[key] = st
	groups[key].append_from(mesh, 0, Transform3D(Basis.from_euler(rot).scaled(Vector3.ONE * 1.5), pos * 1.5))

func _cyl(top: float, bottom: float, h: float, sides := 14) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = sides
	m.rings = 1
	return m

func _cube(x: float, y: float, z: float) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3(x, y, z)
	return m

func _arena_model() -> ArrayMesh:
	var g := {}
	var stone := Color(0.62, 0.57, 0.50)
	var wood := Color(0.36, 0.22, 0.13)
	var gold := Color(0.88, 0.66, 0.22)
	_arena_part(g, stone, _cyl(0.92, 1.0, 0.24, 10), Vector3(0, 0.12, 0))
	_arena_part(g, Color(0.74, 0.69, 0.60), _cyl(0.74, 0.80, 0.16, 10), Vector3(0, 0.32, 0))
	for x in [-0.62, 0.62]:
		_arena_part(g, wood, _cyl(0.08, 0.11, 2.5, 8), Vector3(x, 1.6, 0))
		_arena_part(g, stone, _cyl(0.20, 0.10, 0.20, 8), Vector3(x, 2.92, 0))
		_arena_part(g, Color(1.0, 0.55, 0.12), _cyl(0.0, 0.15, 0.48, 7), Vector3(x, 3.22, 0), Vector3.ZERO, 1.6)
		_arena_part(g, Color(0.72, 0.12, 0.10), _cube(0.26, 0.95, 0.03), Vector3(x * 1.38, 2.05, 0))
	_arena_part(g, wood, _cube(1.9, 0.16, 0.16), Vector3(0, 2.62, 0))
	_arena_part(g, gold, _cyl(0.47, 0.47, 0.07, 22), Vector3(0, 1.72, 0), Vector3(PI / 2, 0, 0))
	_arena_part(g, Color(0.98, 0.82, 0.40), _cyl(0.17, 0.17, 0.14, 16), Vector3(0, 1.72, 0), Vector3(PI / 2, 0, 0))
	for x in [-0.3, 0.3]: _arena_part(g, wood, _cyl(0.02, 0.02, 0.5, 5), Vector3(x, 2.32, 0))
	# три царапины от когтей на гонге, с двух сторон
	for z in [-0.06, 0.06]:
		for x in [-0.28, 0.0, 0.28]: _arena_part(g, Color(0.45, 0.10, 0.06), _cube(0.05, 0.5, 0.05), Vector3(x, 1.72, z), Vector3(0, 0, 0.35))
	var out := ArrayMesh.new()
	for k in g: out = g[k].commit(out)
	return out

# Картинка для меню строительства: один кадр модели.
func _arena_icon() -> void:
	if DisplayServer.get_name() == "headless": return
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var mi := MeshInstance3D.new()
	mi.mesh = arena_mesh
	vp.add_child(mi)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.95, 0.87)
	env.ambient_light_energy = 0.75
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 35, 0)
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 28
	vp.add_child(cam)
	cam.position = Vector3(5.2, 5.0, 10.6)
	cam.look_at(Vector3(0, 2.55, 0))
	for i in 4: await get_tree().process_frame
	var img := vp.get_texture().get_image()
	vp.queue_free()
	if img == null or img.is_empty(): return
	load("res://scripts/ui/thumbnail_baker.gd")._shared[ARENA] = ImageTexture.create_from_image(img)

# ---------- зрители ----------
const WOW := ["ОГО!", "МАМА!", "ЖЕСТЬ!", "ОХРЕНЕТЬ!", "Я СНИМАЮ!", "ВОТ ЭТО ДА!", "А-А-А!", "ТАК ЕГО!"]
const KILL := ["ОН ЕГО СЪЕЛ!", "Я В ШОКЕ!", "ОХРЕНЕТЬ!", "ЕЩЁ!!!", "НЕ МОГУ СМОТРЕТЬ!", "ЭТО В ПРОГРАММЕ?!", "ВЕРНИТЕ БИЛЕТ!", "ЛУЧШИЙ ДЕНЬ!"]

# В вольере драка: зрителей зовут и не отпускают, пока она идёт.
func _show(pen: int, secs: float, most: int) -> void:
	if not shows.has(pen): shows[pen] = {"until": 0.0, "call": 0.0, "most": 0}
	shows[pen]["until"] = maxf(shows[pen]["until"], clock + secs)
	shows[pen]["most"] = maxi(shows[pen]["most"], most)

func _fans(p: Node, pen: int) -> Array:
	return p.visitors.filter(func(v): return is_instance_valid(v) and not v.done and not v.scared and v.watching(pen))

func _crowd_tick(p: Node) -> void:
	for v in p.visitors:
		if v.has_meta("ja_run") and (v.state != v.State.WALK or v.scared):
			v._speed /= 1.9      # добежал
			v.remove_meta("ja_run")
	for pen in shows.keys():
		var sh: Dictionary = shows[pen]
		if clock > sh["until"] or not p.clock.is_open():
			shows.erase(pen)
			continue
		for v in _fans(p, pen):
			if v.state != v.State.WATCH: continue
			v._t = maxf(v._t, 1.5 + 0.6 * p.speed)
			if v._pose == "" or v._pose == "lean":
				var roll := randf()
				if roll < 0.05: v.take_photo()
				elif roll < 0.12: v.awe("", false)
				elif roll < 0.16: v.wave_back()
		if clock >= sh["call"]:
			sh["call"] = clock + 2.0
			_call_fans(p, pen, sh["most"])

func _call_fans(p: Node, pen: int, most: int) -> void:
	var spots: Array = p.viewpoints.filter(func(vp): return vp["rid"] == pen and int(vp.get("deck", -1)) < 0 and not bool(vp.get("sky", false)))
	if spots.is_empty(): return
	var nav = load("res://scripts/core/grid_nav.gd")
	var free := []
	var have := 0
	for v in p.visitors:
		if v.done or v.scared or v.state not in [v.State.WALK, v.State.WATCH]: continue
		if v._rid == pen:
			have += 1
			if v.state == v.State.WALK and v._need_shop < 0: _hurry(v)      # и так шёл сюда
			continue
		if v._need_shop >= 0 or v._vp_deck >= 0 or v._vp_sky or v._sent_home or v.group != 0 or p.grid.skywalk_at(v.tile) != 0 or not p.grid.is_path(v.tile): continue
		free.append(v)
	var mid: Vector3 = p.tile_center(spots[0]["tile"])
	free.sort_custom(func(a, b): return a.position.distance_squared_to(mid) < b.position.distance_squared_to(mid))
	for v in free.slice(0, mini(8, most - have) if most > have else 0):
		var vp: Dictionary = spots[randi() % spots.size()]
		for k in 2:
			var c: Dictionary = spots[randi() % spots.size()]
			if p.tile_center(c["tile"]).distance_to(v.position) < p.tile_center(vp["tile"]).distance_to(v.position): vp = c
		var way = nav.find_path(p.grid, v.tile, vp["tile"], nav.Mode.VISITOR)
		if way.is_empty() or way.size() > 90: continue
		v._set_path(way)
		v._look = vp["look"]
		v._rid = pen
		v.visits_left += 1       # это сверх его планов
		v.state = v.State.WALK
		_hurry(v)

func _hurry(v) -> void:
	if v.has_meta("ja_run"): return
	v.set_meta("ja_run", true)
	v._speed *= 1.9
	if randf() < 0.3: v.emote("alert", Color(0.9, 0.35, 0.2))

# Реакция трибун. force: 1 - укус, 2 - кого-то съели или стая пришла на выручку, 3 - конец боя на арене.
func _wow(p: Node, pen: int, force: int, hush := false) -> void:
	var fans := _fans(p, pen)
	if fans.is_empty(): return
	fans.shuffle()
	var words: Array = KILL if force == 2 else WOW
	var audio = get_node_or_null("/root/Audio")
	var at: Vector3 = fans[0].global_position + Vector3(0, 1.5, 0)
	if audio != null:
		audio.play_body("crowd_ooh" if fans.size() >= 3 else "visitor_wow", at)
		if force == 3 and fans.size() >= 3: audio.play_at("applause", at)
	var loud := 0
	var down := 0
	var ran := 0
	for v in fans:
		v.satisfaction = minf(100.0, v.satisfaction + [0.0, 1.0, 8.0, 15.0][force])
		if force == 2 and v.state == v.State.WATCH and not v.is_kid() and v.group == 0 and not v.has_rider():
			var roll := randf()
			if roll < 0.10 and down < 3:
				down += 1
				_faint(v)
				continue
			if roll > 0.96 and ran < 2:
				ran += 1
				v.panic(v._look)      # нервы сдали: с криком домой
				continue
		if not hush and loud < 5 and randf() < 0.6:
			loud += 1
			v.awe("", false)
			_shout(v, T(words[(loud + randi() % 2 * 4) % words.size()]))
		elif randf() < 0.8: v.awe("", false)

# Крик над головой. В игровой пузырёк длинная фраза не помещается, поэтому просто крупный текст.
func _shout(v, text: String, col := Color(1.0, 0.93, 0.35)) -> void:
	if v._body == null or DisplayServer.get_name() == "headless": return
	v._emote_cd = 3.0
	var l := Label3D.new()
	l.text = text
	l.font = load("res://scripts/ui/ui_kit.gd").font("display_bold")
	l.font_size = 64
	l.outline_size = 18
	l.modulate = col
	l.outline_modulate = Color(0.30, 0.05, 0.03)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.fixed_size = true
	l.pixel_size = 0.00036
	l.no_depth_test = true
	l.render_priority = 12
	l.outline_render_priority = 11
	v.add_child(l)
	l.position = Vector3(randf_range(-0.4, 0.4), 1.9 + randf() * 1.3, 0)
	l.scale = Vector3.ONE * 0.2
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.7)
	tw.tween_property(l, "position:y", l.position.y + 0.7, 0.5)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)

func _faint(v) -> void:
	if v._body == null or faints.any(func(f): return is_same(f["v"], v)): return
	v.awe("", false)
	_shout(v, T("МНЕ ПЛОХО..."))
	faints.append({"v": v, "t": 0.0})

# Падает навзничь, лежит пять секунд, поднимается.
func _faint_tick(dt: float) -> void:
	for i in range(faints.size() - 1, -1, -1):
		var v = faints[i]["v"]
		if not is_instance_valid(v) or v._body == null:
			faints.remove_at(i)
			continue
		faints[i]["t"] += dt
		var t2: float = faints[i]["t"]
		if t2 > 6.4 or v.state != v.State.WATCH:
			v._body.rotation.x = 0.0
			faints.remove_at(i)
			continue
		v._t = maxf(v._t, 2.0 + 0.6 * float(v.park.speed))
		v._body.rotation.x = -PI / 2.0 * (smoothstep(0.5, 1.0, t2) - smoothstep(5.6, 6.4, t2))

# Вольеры с ареной: держит бойцов голодными, объявляет начало и победителя.
func _arenas(p: Node) -> void:
	if not is_same(the_park, p):      # загружен другой парк
		the_park = p
		arenas.clear()
		shows.clear()
		faints.clear()
		scared.clear()
	var seen := {}
	for id in p.objects:
		if String(p.objects[id]["kind"]) != ARENA: continue
		var tile: Vector2i = p.objects[id]["tile"]
		if p.grid.enclosure_at(tile).is_empty(): continue
		var pen: int = p.grid.region_index(tile)
		if seen.has(pen): continue
		seen[pen] = true
		if not arenas.has(pen): arenas[pen] = {"fight": false, "gong": clock + GONG, "crowd": 0, "bets": [], "who": {}, "open": true, "size": 0}
		var a: Dictionary = arenas[pen]
		var team := []
		var kins := {}
		var food := 0
		var crowd_now := 0
		for d in p.dinos:
			if d.loose or p.grid.region_index(d.tile) != pen: continue
			crowd_now += 1
			# на арене не до забора
			p.security._stress.erase(d.get_instance_id())
			p.security._unease.erase(d.get_instance_id())
			if d.state == d.State.PUSH: p.security._end_push(d, 5.0)
			if _can_hunt(d):
				d.health = maxf(d.health, 12.0)      # при нуле портал забрал бы бойца в больницу
				_heal_ill(d)
				team.append(d)
				kins[_kin(d)] = true
			elif String(d.data.get("diet", "")) == "herbivore": food += 1
		if crowd_now > a["crowd"]: a["gong"] = clock + GONG
		a["crowd"] = crowd_now
		var at := Vector3(p.tile_center(tile).x, 0.5, p.tile_center(tile).z)
		if not team.is_empty() and (kins.size() > 1 or food > 0):
			if clock < a["gong"] and not a["fight"]:
				_show(pen, 4.0, 80)
				_take_bets(p, pen, a, team)
				continue
			if not a["fight"]:
				a["fight"] = true
				a["size"] = team.size()
				p.notify_at.emit(T("Арена: бой начинается, бойцов %d") % team.size(), &"warn", at)
				say(T("Арена: бой начинается, бойцов %d") % team.size())
				var audio = get_node_or_null("/root/Audio")
				if audio != null: audio.play_at("crowd_ooh", at)
			_show(pen, 8.0, 80)
			# ставки принимают до первой крови
			if team.size() < a["size"] and a["open"]: _close_bets(p, a, at)
			a["size"] = maxi(a["size"], team.size())
			_take_bets(p, pen, a, team)
			for d in team:
				d.starved_hours = 0
				d.thirst = maxf(d.thirst, 60.0)
				if not _busy(d): d.hunger = 9.5
		elif a["fight"]:
			if team.any(func(d): return _busy(d)): continue      # пусть доедят
			a["fight"] = false
			if team.is_empty():
				a["bets"] = []
				a["who"] = {}
				a["open"] = true
				continue
			team.sort_custom(func(x, y): return _power(x) > _power(y))
			for d in team:
				d.hunger = 95.0
				d.health = 100.0
				_heal_ill(d)
			var text := T("Арена: победил %s (%s)") % [team[0].nick, team[0].species_name]
			if team.size() > 1: text = T("Арена: победила стая из %d, вожак %s (%s)") % [team.size(), team[0].nick, team[0].species_name]
			var seats := _fans(p, pen).size()
			if seats > 0: text += T(". Зрителей: %d") % seats
			p.notify_at.emit(text, &"warn", at)
			say(text)
			team[0]._roar()
			_show(pen, 6.0, 80)
			_wow(p, pen, 3, not a["bets"].is_empty())
			_pay_bets(p, a, team, at)
	for pen in arenas.keys():
		if not seen.has(pen): arenas.erase(pen)

# ---------- тотализатор для зрителей ----------
const KIN_NAMES := {"raptor": "рапторы", "tyrant": "тираннозавры", "carchar": "кархародонтозавры", "spino": "спинозавры",
	"allo": "аллозавры", "cerato": "цератозавры", "dilopho": "дилофозавры"}
const LOST := ["ПРОДУЛ...", "ЖУЛЬЁ!", "СУДЬЮ НА МЫЛО!", "А ЖЕНЕ ЧТО СКАЖУ?", "БОЛЬШЕ НЕ СТАВЛЮ!", "ОН ПОДДАВАЛСЯ!"]

func _side(kin: String, team: Array) -> String:
	var kinds := {}
	for d in team:
		if _kin(d) == kin: kinds[d.species_name] = true
	return String(kinds.keys()[0]) if kinds.size() == 1 else T(String(KIN_NAMES.get(kin, kin)))

# Каждый взрослый зритель ставит один раз. Чаще на сильных, но любители риска есть всегда.
func _take_bets(p: Node, pen: int, a: Dictionary, team: Array) -> void:
	if not a["open"]: return
	var might := {}
	for d in team: might[_kin(d)] = float(might.get(_kin(d), 0.0)) + _power(d)
	if might.size() < 2: return
	var total := 0.0
	for k in might:
		might[k] = pow(might[k], 1.3)
		total += might[k]
	var heard := 0
	for v in _fans(p, pen):
		if v.is_kid() or v.group != 0 or a["who"].has(v.get_instance_id()): continue
		var roll := randf() * total
		var on: String = might.keys()[0]
		for k in might:
			on = k
			roll -= might[k]
			if roll <= 0.0: break
		var sum: int = [10, 20, 20, 50, 50, 100][randi() % 6]
		a["who"][v.get_instance_id()] = true
		a["bets"].append({"v": v, "on": on, "sum": sum, "side": _side(on, team)})
		if heard < 2 and randf() < 0.5:
			heard += 1
			_shout(v, "$%d: %s!" % [sum, _side(on, team).to_upper()], Color(0.75, 0.95, 1.0))

func _close_bets(p: Node, a: Dictionary, at: Vector3) -> void:
	a["open"] = false
	if a["bets"].is_empty(): return
	var bank := 0
	var by := {}
	for b in a["bets"]:
		bank += b["sum"]
		by[b["side"]] = int(by.get(b["side"], 0)) + b["sum"]
	var top: String = by.keys()[0]
	for k in by:
		if by[k] > by[top]: top = k
	var text := T("Ставки закрыты: %d, в банке %s. Чаще ставят на: %s (%d%%)") % [a["bets"].size(), fmt(bank), top, int(round(100.0 * by[top] / bank))]
	p.notify_at.emit(text, &"info", at)
	say(text)

# Проигранное делят угадавшие, каждому по его ставке. Десятую часть проигранного берёт касса парка.
func _pay_bets(p: Node, a: Dictionary, team: Array, at: Vector3) -> void:
	var bets: Array = a["bets"]
	a["bets"] = []
	a["who"] = {}
	a["open"] = true
	if bets.is_empty(): return
	var kin := _kin(team[0])
	var good := 0
	var lost := 0
	var hits := 0
	for b in bets:
		if b["on"] == kin:
			good += b["sum"]
			hits += 1
		else: lost += b["sum"]
	# никто не угадал - всё проигранное уходит в кассу
	var fee: int = lost if good == 0 else int(round(lost * 0.1))
	p.economy.earn(fee, &"donations")
	var best := 0
	var glad := 0
	var mad := 0
	bets.shuffle()
	for b in bets:
		var win: int = int(round(float(lost - fee) * b["sum"] / good)) if b["on"] == kin else 0
		best = maxi(best, win)
		var v = b["v"]
		if not is_instance_valid(v) or v.done or v.scared: continue
		if b["on"] == kin:
			v.satisfaction = minf(100.0, v.satisfaction + 10.0)
			v.awe("", false)
			if glad < 4 and win > 0:
				glad += 1
				_shout(v, "+$%d!" % win, Color(0.45, 1.0, 0.45))
		else:
			v.satisfaction = maxf(0.0, v.satisfaction - 6.0)
			if mad < 4:
				_shout(v, T(LOST[(mad + bets.size()) % LOST.size()]), Color(1.0, 0.55, 0.45))
				mad += 1
	var text := T("Тотализатор: угадали %d из %d, лучший выигрыш %s, в кассу парка %s") % [hits, bets.size(), fmt(best), fmt(fee)]
	if hits == 0: text = T("Тотализатор: не угадал никто, весь банк %s уходит в кассу парка") % fmt(fee)
	elif lost == 0: text = T("Тотализатор: угадали все, делить нечего, ставки вернули")
	p.notify_at.emit(text, &"info", at)
	say(text)

func _heal_ill(d) -> void:
	if d.ill == "": return
	d.ill = ""
	d.ill_hours = 0
	d.on_healed()

# Можно ли охотиться в этом вольере: на арене решает гонг, в остальных - переключатель.
func _may(pen: int, on: bool) -> bool:
	return arenas[pen]["fight"] if arenas.has(pen) else (on and not happy)

func scene() -> Node:
	var s = get_tree().current_scene
	if s != null and "park" in s and "hud" in s and "menu_mode" in s and not s.menu_mode and is_instance_valid(s.park):
		return s
	return null

func why_not() -> String:
	var s = scene()
	if s == null or s.park.economy == null or s.park.grid == null or s.hud == null:
		return T("Сначала загрузите или начните парк.")
	var c = get_node_or_null("/root/Coop")
	if s.park.mirror or (c != null and c.active):
		return T("Совместная игра: мод отключён.")
	return ""

func park() -> Node:
	return scene().park if why_not() == "" else null

func say(s: String) -> void:
	print("[JaMod] ", s)
	if status: status.text = s

func ready_or_say() -> Node:
	var w := why_not()
	if w != "":
		say(w)
		return null
	return scene().park

func dino_word(n: int) -> String:
	return "%d %s" % [n, T("динозавр") if n % 10 == 1 and n % 100 != 11 else T("динозавра") if n % 10 in [2, 3, 4] and not n % 100 in [12, 13, 14] else T("динозавров")]

# ---------- действия ----------
func add_money(x: float) -> void:
	var p = ready_or_say()
	if p == null: return
	p.economy.borrow(maxi(int(x), -int(p.economy.money)))
	say(T("Деньги: %s") % fmt(p.economy.money))

func add_custom() -> void:
	var s := amount.text.replace(" ", "")
	if not s.is_valid_int() or absf(s.to_float()) > 1e12:
		say(T("Введите целое число, например 250000 (можно с минусом)."))
		return
	add_money(s.to_float())

func add_knowledge(x: float) -> void:
	var p = ready_or_say()
	if p == null: return
	p.research.add(x)
	say(T("Знания: %s") % num(p.research.knowledge))

func finish_research() -> void:
	var p = ready_or_say()
	if p == null: return
	var n := 0
	while p.research.active != "" and n < 50:
		p.research.hurry(1e6)
		n += 1
	say(T("Исследований завершено: %d") % n if n > 0 else T("Сейчас ничего не исследуется."))

func all_research() -> void:
	var p = ready_or_say()
	if p == null: return
	var r = p.research
	# без сигналов по каждому пункту, иначе игра засыплет экран сообщениями
	for id in [r.active] + r.queue:
		if id != "": r.knowledge += float(r.paid.get(id, 0))
	r.active = ""
	r.progress = 0.0
	r.queue.clear()
	r.paid.clear()
	for n in r.nodes(): r.done[String(n["id"])] = true
	r._rebuild()
	r._announce(true)
	p.apply_research()
	say(T("Открыто исследований: %d, это всё.") % r.nodes().size())

func level_up() -> void:
	var p = ready_or_say()
	if p == null: return
	if p.level.level >= p.level.max_level():
		say(T("Уровень парка уже максимальный: %d.") % p.level.level)
		return
	p.level.add(p.level.to_next() + 1)
	say(T("Уровень парка: %d") % p.level.level)

func _feed(p: Node) -> void:
	for d in p.dinos:
		for k in ["hunger", "thirst", "comfort", "herd", "enrichment", "happiness"]: d.set(k, 100.0)
		d.starved_hours = 0

func _cure(p: Node) -> int:
	var n := 0
	for d in p.dinos:
		d.health = 100.0
		if d.ill != "":
			d.ill = ""
			d.ill_hours = 0
			d.on_healed()
			n += 1
	return n

func care_dinos() -> void:
	var p = ready_or_say()
	if p == null: return
	_feed(p)
	var n := _cure(p)
	say(T("Накормлены и довольны: %s, вылечено: %d") % [dino_word(p.dinos.size()), n])

func _mend(p: Node) -> int:
	var n := 0
	for e in p.security.broken_edges():
		if p.security.rebuild(e): n += 1
	for e in p.security.damaged_edges():
		p.security.repair(e, 1e9)
		n += 1
	return n

# Забор целее всего, когда его не таранят: гасим само желание вырваться, каждый кадр.
func _calm(p: Node) -> void:
	if p == null: return
	var sec = p.security
	sec._stress.clear()
	sec._unease.clear()
	for d in p.dinos:
		if d.state == d.State.PUSH: sec._end_push(d, 5.0)

func mend_fences() -> void:
	var p = ready_or_say()
	if p == null: return
	say(T("Починено секций забора: %d") % _mend(p))

func _rest(p: Node) -> void:
	for s in p.staff.people:
		s.energy = 100.0
		s.morale = 100.0
		s.exhausted = false

func train_all() -> void:
	var p = ready_or_say()
	if p == null: return
	for s in p.staff.people.duplicate(): p.staff.add_xp(s, 500.0)
	say(T("Опыт +500: %d чел.") % p.staff.people.size())

func _meals(dt: float) -> void:
	var p = park()
	if p == null or (p.speed <= 0 and is_instance_valid(p)):
		if p == null: meals.clear()
		return
	# на быстрой перемотке сцена ускоряется, но не до мельтешения
	var step := minf(dt, 0.05) * clampf(float(p.speed), 1.0, 3.0)
	for i in range(meals.size() - 1, -1, -1):
		if not _meal(meals[i], step): meals.remove_at(i)

func _kin(d) -> String:
	return KIN.get(d.species_id, d.species_id)

# Голодная родня рядом, которая пойдёт вместе с d. Сытые и чужие не участвуют.
func _gather(p: Node, d, target, pen: int, below: float) -> Array:
	var pack := [d]
	for c in p.dinos:
		# обычно до шести, но на крупного хищника мелочь собирается толпой
		if pack.size() >= 14 or (pack.size() >= 6 and (String(target.data.get("diet", "")) != "carnivore" or _might(pack) > _power(target) * 1.1)): break
		if c == d or is_same(c, target) or not _can_hunt(c) or _busy(c) or c.hunger > below or _kin(c) != _kin(d) or p.grid.region_index(c.tile) != pen: continue
		if c.global_position.distance_to(target.global_position) < (45.0 if d.hunger < 10.0 else 24.0) + _len(target): pack.append(c)
	return pack

func _might(pack: Array) -> float:
	var x := 0.0
	for c in pack: x += _power(c)
	return x

func _attack(p: Node, pack: Array, prey, pen: int, duel_scene: bool) -> void:
	for c in pack + [prey]:
		if c.state == c.State.SLEEP: c.wake()
		c.hold()
	if prey._anims.has("death"):
		prey._anim.get_animation(prey._anims["death"]).loop_mode = Animation.LOOP_NONE
	var m := {"park": p, "prey": prey, "pack": pack, "pen": pen, "phase": "chase", "t": 0.0, "bite": 0.0, "bites": 0}
	if duel_scene: m["duel"] = true
	meals.append(m)
	_show(pen, 12.0, 25)

# Ближайшее травоядное в пределах досягаемости, с которым справится стая d; null, если такого нет.
func _prey_for(p: Node, d, pen: int):
	var prey = null
	var best := 0.0
	for o in p.dinos:
		if String(o.data.get("diet", "")) != "herbivore" or o.loose or _busy(o) or p.grid.region_index(o.tile) != pen: continue
		if o.state == o.State.TRANQ: continue
		var far: float = d.global_position.distance_to(o.global_position)
		if (far > 14.0 + _len(d) + _len(o) and not arenas.has(pen)) or (prey != null and far >= best): continue
		if d.hunger > 12.0 and _might(_gather(p, d, o, pen, 70.0)) < _power(o) * 0.35: continue
		prey = o
		best = far
	return prey

func _plants_near(p: Node, d, pen: int) -> bool:
	for o in p.dinos:
		if String(o.data.get("diet", "")) == "herbivore" and not o.loose and p.grid.region_index(o.tile) == pen and (d.global_position.distance_to(o.global_position) <= 14.0 + _len(d) + _len(o) or arenas.has(pen)): return true
	return false

# Голодный хищник выбирает ближайшее травоядное, с которым справится его стая. Совсем голодному всё равно, какого оно размера.
func _hunt(p: Node) -> void:
	if meals.size() >= 3: return
	for d in p.dinos:
		if not _can_hunt(d) or d.hunger > 35.0 or _busy(d) or float(scared.get(d.uid, 0.0)) > clock: continue
		var pen: int = p.grid.region_index(d.tile)
		if not _may(pen, hunt): continue
		var prey = _prey_for(p, d, pen)
		if prey == null: continue
		_attack(p, _gather(p, d, prey, pen, 70.0), prey, pen, false)
		return

# Сытая родня держится вместе: отставшие подходят к вожаку. Голод важнее: голодные уходят искать еду.
func _flock(p: Node) -> void:
	var lead := {}
	for d in p.dinos:
		if not _can_hunt(d) or _busy(d): continue
		var key := "%s|%d" % [_kin(d), p.grid.region_index(d.tile)]
		if not lead.has(key) or _power(d) > _power(lead[key]): lead[key] = d
	var nav = load("res://scripts/core/grid_nav.gd")
	var moved := 0
	for d in p.dinos:
		if moved >= 4: return
		if not _can_hunt(d) or _busy(d) or d.hunger <= 35.0 or d.thirst < 40.0 or not d.free_to_see(): continue
		var pen: int = p.grid.region_index(d.tile)
		var boss = lead.get("%s|%d" % [_kin(d), pen])
		if boss == null or boss == d: continue
		var room: float = 1.5 + (_len(d) + _len(boss)) * 0.4
		# считаем не по текущему месту, а по тому, куда оба идут
		var to: Vector3 = d.walk_target() if d.walk_target() != Vector3.INF else d.position
		var hub: Vector3 = boss.walk_target() if boss.walk_target() != Vector3.INF else boss.position
		if to.distance_to(hub) < room + 2.5: continue
		var fl: Dictionary = nav.flood(p.grid, d.tile, nav.Mode.DINO, pen, false, 1500)
		var goal := -1
		var best := INF
		for i in fl["order"]:
			var far: float = absf(p.tile_center(p.grid.tile_of(i)).distance_to(hub) - room) + randf()
			if far < best:
				best = far
				goal = i
		# не пройти ближе (вода, камни): не топтаться зря
		if goal < 0 or best > absf(to.distance_to(hub) - room) - 1.5: continue
		var way = nav.path_from_flood(p.grid, fl, goal)
		if way.size() < 2: continue
		d.go_see(way, Vector3.ZERO)
		moved += 1

# Сила: размер, здоровье и немного сытости. По ней решается, кто кого.
func _power(d) -> float:
	return _len(d) * (0.4 + 0.6 * clampf(d.health / 100.0, 0.0, 1.0)) * (0.9 + 0.1 * d.hunger / 100.0)

# Сила жертвы вместе с роднёй рядом: за своего вступятся.
func _guard(p: Node, d, pen: int) -> float:
	var x := 0.0
	for c in p.dinos:
		if _can_hunt(c) and _kin(c) == _kin(d) and p.grid.region_index(c.tile) == pen and (c == d or (not _busy(c) and c.global_position.distance_to(d.global_position) < 24.0)): x += _power(c)
	return x

# Травоядных рядом нет, а есть хочется: стая родни нападает на самого слабого чужого.
# Чужих нет, а голод уже нестерпимый: родство больше не считается, сильнейший нападает на слабейшего своего.
func _duel(p: Node) -> void:
	if meals.size() >= 3: return
	var hungry := []
	for d in p.dinos:
		if _can_hunt(d) and not _busy(d) and d.hunger < 20.0 and float(scared.get(d.uid, 0.0)) <= clock: hungry.append(d)
	hungry.sort_custom(func(a, b): return _power(a) > _power(b))
	for d in hungry:
		var pen: int = p.grid.region_index(d.tile)
		if not _may(pen, duel): continue
		# сначала травоядные: друг за друга берутся, только если до тех далеко или их нет
		if _may(pen, hunt) and _plants_near(p, d, pen): continue
		var alien = null
		var own = null
		var least := 0.0
		for o in p.dinos:
			if o == d or o.loose or p.grid.region_index(o.tile) != pen: continue
			if not _can_hunt(o) or _busy(o): continue
			if _kin(o) != _kin(d):
				var guard := _guard(p, o, pen)
				if alien == null or guard < least:
					alien = o
					least = guard
			elif _power(o) <= _power(d) and (own == null or _power(o) < _power(own)): own = o
		if alien != null:
			var pack := _gather(p, d, alien, pen, 40.0)
			# от крайнего голода осторожность пропадает: нападёт и на того, за кого вступится стая
			if _might(pack) >= (_power(alien) if d.hunger < 10.0 else least):
				_attack(p, pack, alien, pen, true)
				return
		if own != null and d.hunger < 8.0:
			_attack(p, [d], own, pen, true)
			return

func _busy(d) -> bool:
	for m in meals:
		if is_same(m["prey"], d) or m["pack"].has(d): return true
	return false

func _blood(p: Node, at: Vector3, size: float) -> void:
	p.health.sparkles(p, at, Color(0.85, 0.16, 0.10), size, 14)

func _meal_ok(m: Dictionary) -> bool:
	if not is_instance_valid(m["park"]) or not is_instance_valid(m["prey"]) or m["prey"].is_queued_for_deletion(): return false
	var left := []
	for c in m["pack"]:
		if is_instance_valid(c) and not c.is_queued_for_deletion() and c.state == c.State.IDLE: left.append(c)
	m["pack"] = left
	return not left.is_empty() and m["prey"].state == m["prey"].State.IDLE

# Игра сама держит участников на месте (hold), здесь только сцена.
func _meal(m: Dictionary, dt: float) -> bool:
	var fell: bool = m["phase"] in ["fall", "feast"]
	if not _meal_ok(m):
		if fell and is_instance_valid(m["park"]) and is_instance_valid(m["prey"]) and not m["prey"].is_queued_for_deletion(): m["park"].remove_dino(m["prey"])
		_free_pack(m)
		return false
	var p = m["park"]
	var prey = m["prey"]
	var spot: Vector3 = prey.position
	m["t"] += dt
	match m["phase"]:
		"chase":
			var near := 0
			for c in m["pack"]:
				if _far(c, prey):
					_close(m, c, dt)
					continue
				near += 1
				c._turn_to(spot - c.position, dt)
				c._play("idle", 1.2)
			if m.has("duel"): prey._turn_to(m["pack"][0].position - prey.position, dt)
			else: prey._turn_to(prey.position - m["pack"][0].position, dt * 0.4)
			if near == m["pack"].size() or (near > 0 and m["t"] > 3.0) or m["t"] > 7.0: _phase(m, "bite")
		"bite":
			if m.has("duel") and m["bites"] >= 5 and not m.has("help") and _rescue(m): return true
			if m.has("duel"): _face(prey, m["pack"][0], dt * 2.5)
			for c in m["pack"]:
				if _far(c, prey): _close(m, c, dt)       # кто не успел, добегает
			m["bite"] -= dt
			if m["pack"].all(func(c): return _far(c, prey)):
				if m["t"] < 20.0: return true
				for c in m["pack"]: scared[c.uid] = clock + 40.0       # не пройти: вода, камни
				_free_pack(m)
				return false
			if m["bite"] <= 0.0:
				m["bite"] = 0.75
				m["bites"] += 1
				for i in m["pack"].size():
					var c = m["pack"][i]
					if _far(c, prey): continue
					c.ram()
					if i < 3: _blood(p, spot + (c.position - spot) * 0.35 + Vector3(0, prey.badge_height() * randf_range(0.3, 0.55), 0), clampf(_len(prey) * 0.05, 0.3, 0.9))
				if m.has("duel"):
					prey._turn_to(m["pack"][0].position - prey.position, 0.2)
					if m["bites"] < ROUNDS * 4 - 1 and randf() < 0.8: prey.ram()       # жертва тоже огрызается
				prey._jolt = 0.4
				_show(m["pen"], 12.0, 25)
				if m["bites"] % 6 == 1 or m["bites"] == 4: _wow(p, m["pen"], 1)
				if m.has("duel"): _wear(m)
				_sound(p, m["pack"][0])
			# бой идёт раундами: четыре удара, потом расходятся и кружат
			if m.has("duel") and m["bites"] < ROUNDS * 4:
				if m["bites"] % 4 == 0 and m["bite"] < 0.15 and int(m.get("rest", 0)) < m["bites"]:
					m["rest"] = m["bites"]
					_phase(m, "circle")
			elif m["bites"] >= 4:
				if m.has("duel") and _upset(m): prey = m["prey"]
				if prey._anims.has("death"): prey._replay("death")
				_wow(p, m["pen"], 2)
				_phase(m, "fall")
		"circle":
			_circle(m, dt)
			if m["t"] > 3.2:
				_phase(m, "bite")
				if randf() < 0.5: _sound(p, prey)
		"fall":
			for c in m["pack"]:
				if _far(c, prey): _close(m, c, dt)
			if m["t"] > 2.2:
				if m.has("saved"): _only_hungry(m)
				_phase(m, "feast")
				m["gain"] = _portion(prey, m["pack"])
		"feast":
			m["bite"] -= dt
			for c in m["pack"]:
				var to: Vector3 = spot - c.position
				to.y = 0.0
				c._turn_to(to, dt)
				if c._head != null: c._head.amount = 0.7 + 0.3 * sin(m["t"] * 5.0 + c.uid)
				c.hunger = minf(100.0, c.hunger + m["gain"] * dt / 8.0)   # пир длится 8 секунд
			if m["bite"] <= 0.0:
				m["bite"] = 1.1
				var c = m["pack"][randi() % m["pack"].size()]
				c.ram()
				_blood(p, spot + (c.position - spot) * 0.4 + Vector3(0, 0.6, 0), clampf(_len(prey) * 0.04, 0.3, 0.7))
			if m["t"] > 5.5: prey.position.y -= dt * maxf(prey.badge_height(), 1.0) * 0.45
			if m["t"] > 8.0:
				_finish_meal(m)
				return false
	return true

const ROUNDS := 5

func _face(d, foe, dt: float) -> void:
	var to: Vector3 = foe.position - d.position
	to.y = 0.0
	d._turn_to(to, dt)

# Раны: к концу боя измотаны все, проигравший сильнее.
func _wear(m: Dictionary) -> void:
	if not m.has("odds"):
		var mine := pow(_might(m["pack"]), 2.0)
		m["odds"] = mine / maxf(mine + pow(_power(m["prey"]), 2.0), 0.01)
	m["prey"].health = maxf(minf(m["prey"].health, 30.0), m["prey"].health - 3.0)
	for c in m["pack"]: c.health = maxf(minf(c.health, 50.0), c.health - 1.0)

# Исход решает сила, но не наверняка: слабый иногда переламывает бой, и тогда падает нападавший.
func _upset(m: Dictionary) -> bool:
	if m.has("turned") or randf() < float(m.get("odds", 1.0)): return false
	var hero = m["prey"]
	var pack: Array = m["pack"]
	var boss = pack[0]
	m["pack"] = []
	for c in pack:
		if c == boss: continue
		scared[c.uid] = clock + 15.0
		_run_off(m["park"], c, hero.position)
	if boss._anims.has("death"): boss._anim.get_animation(boss._anims["death"]).loop_mode = Animation.LOOP_NONE
	m["prey"] = boss
	m["pack"] = [hero]
	m["turned"] = true
	var text := T("Перелом! %s (%s) одолел нападавшего: %s (%s)") % [hero.nick, hero.species_name, boss.nick, boss.species_name]
	m["park"].notify_at.emit(text, &"warn", Vector3(hero.global_position.x, 0.5, hero.global_position.z))
	say(text)
	return true

# Передышка: бойцы ходят вокруг противника боком и не сводят с него глаз.
func _circle(m: Dictionary, dt: float) -> void:
	var p = m["park"]
	var prey = m["prey"]
	_face(prey, m["pack"][0], dt * 2.5)
	prey._play("idle", 1.2)
	var side := 1.0 if int(m["bites"] / 4) % 2 == 0 else -1.0
	for c in m["pack"]:
		var off: Vector3 = c.position - prey.position
		off.y = 0.0
		var want: float = (_len(c) * 0.42 + _len(prey) * 0.10) * 1.35 + 0.8
		var dist := maxf(off.length(), 0.1)
		var v: float = float(c.data.get("walk_speed", 1.5)) * 1.3
		var step: Vector3 = off.normalized().rotated(Vector3.UP, PI / 2.0) * side * v * dt + off.normalized() * clampf(want - dist, -v * dt, v * dt)
		var np: Vector3 = c.position + step
		var tile: Vector2i = p.world_to_tile(np)
		if p.grid.region_index(tile) == m["pen"]:
			c.position = np
			c.tile = tile
		c._turn_to(step.normalized() * 0.6 - off.normalized(), dt)
		c._play("walk", 1.1)

func _far(c, prey) -> bool:
	var to: Vector3 = prey.position - c.position
	to.y = 0.0
	return to.length() > _len(c) * 0.42 + _len(prey) * 0.10

func _close(m: Dictionary, c, dt: float) -> void:
	var p = m["park"]
	var to: Vector3 = m["prey"].position - c.position
	to.y = 0.0
	c._turn_to(to, dt)
	var reach: float = _len(c) * 0.42 + _len(m["prey"]) * 0.10
	var np: Vector3 = c.position + to.normalized() * minf(float(c.data.get("run_speed", 4.0)) * dt, to.length() - reach * 0.95)
	var tile: Vector2i = p.world_to_tile(np)
	if p.grid.region_index(tile) == m["pen"]:
		c.position = np
		c.tile = tile
	c._play("run" if c._anims.has("run") else "walk", 1.0)

# Напали на одного - бежит вся родня, даже сытая. Если вместе они сильнее, нападавшим конец:
# голодная стая съедает вожака, сытая просто прогоняет всех. Возвращает true, если сцена повернулась.
func _rescue(m: Dictionary) -> bool:
	m["help"] = true
	var p = m["park"]
	var prey = m["prey"]
	var foes: Array = m["pack"]
	if _kin(foes[0]) == _kin(prey): return false
	var help := []
	for c in p.dinos:
		if help.size() >= 7 and _might(help) > _might(foes) or help.size() >= 14: break
		if c == prey or not _can_hunt(c) or _busy(c) or _kin(c) != _kin(prey) or p.grid.region_index(c.tile) != m["pen"]: continue
		if c.position.distance_to(prey.position) < 45.0: help.append(c)
	if help.is_empty() or _might(help) + _power(prey) <= _might(foes): return false
	help.sort_custom(func(a, b): return _power(a) > _power(b))
	prey.health = maxf(minf(prey.health, 20.0), prey.health - 10.0)
	var boss = foes[0]
	for c in foes:
		if _power(c) > _power(boss): boss = c
	var team := help + [prey]
	var hungry := team.any(func(c): return c.hunger <= 70.0)
	for c in foes:
		if c == boss and hungry: continue
		c.health = maxf(minf(c.health, 20.0), c.health - 15.0)
		scared[c.uid] = clock + 40.0
		_run_off(p, c, prey.position)
	var what := T("%s (%s): стая прибежала на помощь, %s") % [prey.nick, prey.species_name, T("теперь обед - %s (%s)") % [boss.nick, boss.species_name] if hungry else T("%s (%s) прогнан") % [boss.nick, boss.species_name]]
	p.notify_at.emit(what, &"warn", Vector3(prey.global_position.x, 0.5, prey.global_position.z))
	say(what)
	help[0]._roar()
	_wow(p, m["pen"], 1)
	if not hungry:
		m["pack"] = []
		_free_pack(m)
		return true
	for c in help:
		if c.state == c.State.SLEEP: c.wake()
		c.hold()
	if boss._anims.has("death"): boss._anim.get_animation(boss._anims["death"]).loop_mode = Animation.LOOP_NONE
	m["saved"] = true
	m.erase("odds")
	m.erase("rest")
	m["prey"] = boss
	m["pack"] = team
	m["bites"] = 0
	_phase(m, "chase")
	return true

# Отбивали все, а едят только голодные: сытым мясо хищника ни к чему.
func _only_hungry(m: Dictionary) -> void:
	var eat := []
	var full := []
	for c in m["pack"]: (eat if c.hunger <= 70.0 and not _far(c, m["prey"]) else full).append(c)
	if eat.is_empty(): return
	m["pack"] = eat
	for c in full: c._set_state(c.State.IDLE, randf_range(1.0, 2.5))

func _run_off(p: Node, c, from: Vector3) -> void:
	c._set_state(c.State.IDLE, 2.0)
	var nav = load("res://scripts/core/grid_nav.gd")
	var fl: Dictionary = nav.flood(p.grid, c.tile, nav.Mode.DINO, p.grid.region_index(c.tile), false, 1500)
	var goal := -1
	var best := 0.0
	for i in fl["order"]:
		var far: float = p.tile_center(p.grid.tile_of(i)).distance_to(from)
		if far > best:
			best = far
			goal = i
	if goal < 0: return
	var way = nav.path_from_flood(p.grid, fl, goal)
	if way.size() > 1: c._start_path(way, c.State.IDLE, Vector3.ZERO)
	if c.state == c.State.MOVE and not c.running:
		c.running = true
		c._speed = float(c.data.get("run_speed", 4.0))
		c._play("run" if c._anims.has("run") else "walk", 1.0)

# Сколько сытости достанется каждому: чем крупнее добыча и меньше стая, тем больше.
func _portion(prey, pack: Array) -> float:
	var mouths := 0.0
	for c in pack: mouths += _len(c) * _len(c)
	return clampf(150.0 * _len(prey) * _len(prey) / maxf(mouths, 0.1), 2.0, 100.0)

func _phase(m: Dictionary, to: String) -> void:
	m["phase"] = to
	m["t"] = 0.0
	m["bite"] = 0.0

func _sound(p: Node, d) -> void:
	var audio = get_node_or_null("/root/Audio")
	if audio != null: audio.play_at(String(d.data.get("call", "bellow")), d.global_position + Vector3(0, 2, 0), -4, float(d.data.get("call_pitch", 1)) * 1.15)

func _free_pack(m: Dictionary) -> void:
	for c in m["pack"]:
		if is_instance_valid(c) and not c.is_queued_for_deletion() and c.state == c.State.IDLE: c._set_state(c.State.IDLE, randf_range(1.5, 3.0))
	if is_instance_valid(m["prey"]) and not m["prey"].is_queued_for_deletion() and m["prey"].state == m["prey"].State.IDLE:
		m["prey"]._set_state(m["prey"].State.IDLE, 1.0)

func _finish_meal(m: Dictionary) -> void:
	var p = m["park"]
	var prey = m["prey"]
	var pack: Array = m["pack"]
	var gain: float = m["gain"]
	for c in pack:
		if gain >= 15.0: c.starved_hours = 0
		c.happiness = minf(100.0, c.happiness + gain * 0.4)
	eaten += 1
	var text := (T("%s съедает: %s (%s)") % [pack[0].nick, prey.nick, prey.species_name]) if pack.size() < 2 else (T("Стая из %d съедает: %s (%s)") % [pack.size(), prey.nick, prey.species_name])
	if m.has("duel"):
		if not no_ill and not arenas.has(m["pen"]):
			for c in pack:
				if c.ill == "": p.health.make_ill(c, "tummy")
		text = (T("%s (%s) победил и съел: %s (%s)") % [pack[0].nick, pack[0].species_name, prey.nick, prey.species_name]) if pack.size() < 2 else (T("Стая из %d (вожак %s, %s) победила: %s (%s)") % [pack.size(), pack[0].nick, pack[0].species_name, prey.nick, prey.species_name])
	var at := Vector3(prey.global_position.x, 0.5, prey.global_position.z)
	p.remove_dino(prey)
	p.notify_at.emit(text + T(", сытость +%d") % int(round(gain)), &"warn", at)
	say(text + T(". Сытость +%d. Всего: %d") % [int(round(gain)), eaten])
	_free_pack(m)
	pack[0]._roar()

func _can_hunt(d) -> bool:
	return String(d.data.get("diet", "")) == "carnivore" and not d.loose and d.is_adult() and d.state != d.State.TRANQ

func _len(d) -> float:
	return float(d.data.get("length_m", 4)) * d.size_factor()

func gift_egg() -> void:
	var p = ready_or_say()
	if p == null: return
	if eggs.item_count == 0 or eggs.selected < 0: return
	var id: String = eggs.get_item_metadata(eggs.selected)
	match String(p.portal_egg(id)):
		"nest": say(T("Яйцо в вольере: %s") % eggs.get_item_text(eggs.selected))
		"waits": say(T("Подходящего вольера нет, яйцо ждёт у портала."))
		_: say(T("Некуда: нужен пустой вольер или вольер этого вида с крепким забором."))

func set_speed(x: float) -> void:
	if ready_or_say() == null: return
	scene().hud.set_speed(x)
	say(T("Скорость времени: x%d") % int(x))

func set_no_ill(on: bool) -> void:
	no_ill = on
	var p = park()
	if p != null: p.health.natural = not on

func set_crowd(on: bool) -> void:
	crowd = on
	var p = park()
	if p != null and (on or p.visitor_arrival_factor > 1.0): p.visitor_arrival_factor = 5.0 if on else 1.0

# ---------- цикл ----------
func _process(dt: float) -> void:
	if not meals.is_empty(): _meals(dt)
	if not faints.is_empty(): _faint_tick(dt)
	if fences_ok: _calm(park())
	var k := Input.is_physical_key_pressed(KEY_F2)
	if k and not key_down and win: toggle()
	key_down = k
	t += dt
	if t < 0.25: return
	_language()
	t_info += t
	t = 0.0
	if win and win.visible and t_info > 0.5:
		t_info = 0.0
		_refresh()
	var p = park()
	if p == null: return
	if keep_cash and p.economy.money < 1000000: p.economy.borrow(1000000 - p.economy.money)
	_arena_item()
	if happy: _feed(p)
	if p.speed > 0:
		clock += 0.25 * p.speed
		_arenas(p)
		_crowd_tick(p)
	if p.speed > 0 and ((hunt or duel) and not happy or not arenas.is_empty()):
		hunt_t += 0.25 * p.speed
		if hunt_t >= 2.0:
			hunt_t = 0.0
			_hunt(p)
			_duel(p)
		herd_t += 0.25 * p.speed
		if herd_t >= 1.5:
			herd_t = 0.0
			if (hunt or duel) and not happy: _flock(p)
	if no_ill:
		p.health.natural = false
		_cure(p)
	if fences_ok: _mend(p)
	if staff_ok: _rest(p)
	if fame: p.reputation = 100.0
	# меньше 1 ставит обучение игры, его не трогаем
	if crowd and p.visitor_arrival_factor >= 1.0: p.visitor_arrival_factor = 5.0

func _refresh() -> void:
	var w := why_not()
	if w != "":
		info.text = w
		return
	var p = scene().park
	if eggs.item_count == 0: _fill_eggs()
	info.text = T("Деньги: %s   Знания: %s   Уровень парка: %d\nРепутация: %d   Динозавров: %d   Гостей: %d   Персонал: %d") % [
		fmt(p.economy.money), num(p.research.knowledge), p.level.level, int(p.reputation), p.dinos.size(), p.visitors.size(), p.staff.people.size()]

func _fill_eggs() -> void:
	var db = load("res://scripts/core/db.gd")
	if db == null: return
	for id in db.species_ids():
		eggs.add_item(tr(String(db.species_def(id).get("name", id))))
		eggs.set_item_metadata(eggs.item_count - 1, id)

func num(x: float) -> String:
	var s := str(int(absf(x)))
	var r := ""
	while s.length() > 3:
		r = " " + s.right(3) + r
		s = s.left(-3)
	return ("-" if x < 0 else "") + s + r

func fmt(x: float) -> String:
	return num(x) + " $"

func toggle() -> void:
	if win.visible:
		win.hide()
	else:
		win.popup_centered()
		_refresh()

# ---------- окно ----------
func _btn(p: Node, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	p.add_child(b)

func _chk(p: Node, text: String, cb: Callable, now := false) -> void:
	var c := Button.new()
	c.toggle_mode = true
	c.text = T("ВЫКЛ   ") + text
	c.alignment = HORIZONTAL_ALIGNMENT_LEFT
	c.focus_mode = Control.FOCUS_NONE
	if now:
		c.set_pressed_no_signal(true)
		c.text = T("ВКЛ     ") + text
	c.toggled.connect(func(on: bool):
		cb.call(on)
		c.text = (T("ВКЛ     ") if on else T("ВЫКЛ   ")) + text)
	p.add_child(c)

func _box(col: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = col
	b.set_corner_radius_all(4)
	b.set_content_margin_all(6)
	return b

func _row(p: Node, title: String) -> HBoxContainer:
	if title != "":
		var l := Label.new()
		l.text = title
		p.add_child(l)
	var h := HBoxContainer.new()
	p.add_child(h)
	return h

func _build() -> void:
	win = Window.new()
	win.name = "JaModWindow"
	win.title = "JA Mod %s  (F2)" % VER
	win.visible = false
	win.always_on_top = true
	win.unresizable = true
	win.size = Vector2i(600, 896)
	win.close_requested.connect(win.hide)
	add_child(win)
	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.13, 0.11)
	bg.add_theme_stylebox_override("panel", sb)
	win.add_child(bg)
	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	for s in ["left", "right", "top", "bottom"]:
		mc.add_theme_constant_override("margin_" + s, 14)
	win.add_child(mc)
	var th := Theme.new()
	th.default_font_size = 15
	for c in ["Label", "Button", "LineEdit", "OptionButton"]: th.set_color("font_color", c, Color(0.93, 0.97, 0.94))
	for c in ["Button", "OptionButton"]:
		th.set_stylebox("normal", c, _box(Color(0.18, 0.31, 0.26)))
		th.set_stylebox("hover", c, _box(Color(0.25, 0.43, 0.35)))
		th.set_stylebox("pressed", c, _box(Color(0.62, 0.42, 0.10)))
		th.set_stylebox("hover_pressed", c, _box(Color(0.72, 0.50, 0.14)))
	th.set_stylebox("normal", "LineEdit", _box(Color(0.03, 0.06, 0.05)))
	mc.theme = th
	bg.theme = th
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	mc.add_child(v)
	info = Label.new()
	v.add_child(info)
	var h := _row(v, T("Деньги"))
	_btn(h, T("+100 тыс."), add_money.bind(1e5))
	_btn(h, T("+1 млн"), add_money.bind(1e6))
	_btn(h, T("+10 млн"), add_money.bind(1e7))
	h = _row(v, "")
	amount = LineEdit.new()
	amount.placeholder_text = T("своя сумма")
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	amount.text_submitted.connect(func(_s): add_custom())
	h.add_child(amount)
	_btn(h, T("Добавить"), add_custom)
	_chk(v, T("Денег не меньше 1 млн"), func(on): keep_cash = on, keep_cash)
	h = _row(v, T("Наука и парк"))
	_btn(h, T("Знания +1000"), add_knowledge.bind(1000.0))
	_btn(h, T("Завершить текущее"), finish_research)
	_btn(h, T("Открыть всё"), all_research)
	_btn(h, T("Уровень +1"), level_up)
	_chk(v, T("Репутация всегда 100"), func(on): fame = on, fame)
	_chk(v, T("Наплыв гостей x5"), set_crowd, crowd)
	h = _row(v, T("Динозавры и персонал"))
	_btn(h, T("Накормить и вылечить"), care_dinos)
	_btn(h, T("Починить заборы"), mend_fences)
	_btn(h, T("Персонал: опыт +500"), train_all)
	_chk(v, T("Динозавры всегда сыты и довольны"), func(on): happy = on, happy)
	_chk(v, T("Динозавры не болеют"), set_no_ill, no_ill)
	_chk(v, T("Хищники охотятся на травоядных"), func(on): hunt = on, hunt)
	_chk(v, T("Голодные хищники едят друг друга"), func(on): duel = on, duel)
	_chk(v, T("Заборы не ломаются"), func(on): fences_ok = on, fences_ok)
	_chk(v, T("Персонал не устаёт"), func(on): staff_ok = on, staff_ok)
	h = _row(v, T("Яйцо в подарок"))
	eggs = OptionButton.new()
	eggs.focus_mode = Control.FOCUS_NONE
	eggs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(eggs)
	_btn(h, T("Подарить"), gift_egg)
	h = _row(v, T("Скорость времени (пауза в игре на пробеле)"))
	for x in [1.0, 2.0, 4.0, 8.0, 16.0]:
		_btn(h, "x%d" % int(x), set_speed.bind(x))
	status = Label.new()
	status.text = T("Готов.")
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(status)
