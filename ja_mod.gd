extends Node
# JA Mod 1.1 для Jurassic Architect 1.2.10 (Godot 4.8). F2 открывает и закрывает панель. Только одиночная игра.
const VER := "1.1"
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
var hunt_t := 0.0
var eaten := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	print("[JaMod] v", VER, " loaded. F2 = menu")
	_build.call_deferred()

# ---------- доступ к игре ----------
func scene() -> Node:
	var s = get_tree().current_scene
	if s != null and "park" in s and "hud" in s and "menu_mode" in s and not s.menu_mode and is_instance_valid(s.park):
		return s
	return null

func why_not() -> String:
	var s = scene()
	if s == null or s.park.economy == null or s.park.grid == null or s.hud == null:
		return "Сначала загрузите или начните парк."
	var c = get_node_or_null("/root/Coop")
	if s.park.mirror or (c != null and c.active):
		return "Совместная игра: мод отключён."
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
	return "%d %s" % [n, "динозавр" if n % 10 == 1 and n % 100 != 11 else "динозавра" if n % 10 in [2, 3, 4] and not n % 100 in [12, 13, 14] else "динозавров"]

# ---------- действия ----------
func add_money(x: float) -> void:
	var p = ready_or_say()
	if p == null: return
	p.economy.borrow(maxi(int(x), -int(p.economy.money)))
	say("Деньги: %s" % fmt(p.economy.money))

func add_custom() -> void:
	var s := amount.text.replace(" ", "")
	if not s.is_valid_int() or absf(s.to_float()) > 1e12:
		say("Введите целое число, например 250000 (можно с минусом).")
		return
	add_money(s.to_float())

func add_knowledge(x: float) -> void:
	var p = ready_or_say()
	if p == null: return
	p.research.add(x)
	say("Знания: %s" % num(p.research.knowledge))

func finish_research() -> void:
	var p = ready_or_say()
	if p == null: return
	var n := 0
	while p.research.active != "" and n < 50:
		p.research.hurry(1e6)
		n += 1
	say("Исследований завершено: %d" % n if n > 0 else "Сейчас ничего не исследуется.")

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
	say("Открыто исследований: %d, это всё." % r.nodes().size())

func level_up() -> void:
	var p = ready_or_say()
	if p == null: return
	if p.level.level >= p.level.max_level():
		say("Уровень парка уже максимальный: %d." % p.level.level)
		return
	p.level.add(p.level.to_next() + 1)
	say("Уровень парка: %d" % p.level.level)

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
	say("Накормлены и довольны: %s, вылечено: %d" % [dino_word(p.dinos.size()), n])

func _mend(p: Node) -> int:
	var n := 0
	for e in p.security.broken_edges():
		if p.security.rebuild(e): n += 1
	for e in p.security.damaged_edges():
		p.security.repair(e, 1e9)
		n += 1
	return n

func mend_fences() -> void:
	var p = ready_or_say()
	if p == null: return
	say("Починено секций забора: %d" % _mend(p))

func _rest(p: Node) -> void:
	for s in p.staff.people:
		s.energy = 100.0
		s.morale = 100.0
		s.exhausted = false

func train_all() -> void:
	var p = ready_or_say()
	if p == null: return
	for s in p.staff.people.duplicate(): p.staff.add_xp(s, 500.0)
	say("Опыт +500: %d чел." % p.staff.people.size())

# Голодный хищник съедает ближайшее травоядное в своём вольере, стая рядом наедается вместе с ним.
func _hunt(p: Node) -> void:
	for d in p.dinos.duplicate():
		if not _can_hunt(d) or d.hunger > 35.0: continue
		var pen: int = p.grid.region_index(d.tile)
		var prey = null
		var best := 0.0
		for o in p.dinos:
			if String(o.data.get("diet", "")) != "herbivore" or o.loose or p.grid.region_index(o.tile) != pen: continue
			var far: float = d.global_position.distance_to(o.global_position)
			if far < 6.0 + _len(d) + _len(o) and (prey == null or far < best):
				prey = o
				best = far
		if prey == null: continue
		var at: Vector3 = prey.global_position
		var pack := 0
		for c in p.dinos:
			if not _can_hunt(c) or c.hunger > 80.0 or p.grid.region_index(c.tile) != pen: continue
			if c != d and c.global_position.distance_to(at) > 20.0 + _len(prey): continue
			c.hunger = 100.0
			c.starved_hours = 0
			c.happiness = maxf(c.happiness, 80.0)
			if c.has_method("_replay") and c.state != c.State.SLEEP: c._replay("attack")
			pack += 1
		eaten += 1
		var text := "%s съедает: %s (%s)" % [d.nick, prey.nick, prey.species_name] if pack < 2 else "Стая из %d съедает: %s (%s)" % [pack, prey.nick, prey.species_name]
		p.health.sparkles(p, at + Vector3(0, prey.badge_height() * 0.4, 0), Color(0.9, 0.25, 0.15), clampf(_len(prey) * 0.16, 0.6, 2.2), 40)
		p.remove_dino(prey)
		p.notify_at.emit(text, &"warn", at)
		say(text + ". Всего: %d" % eaten)
		return   # не больше одной жертвы за раз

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
		"nest": say("Яйцо в вольере: %s" % eggs.get_item_text(eggs.selected))
		"waits": say("Подходящего вольера нет, яйцо ждёт у портала.")
		_: say("Некуда: нужен пустой вольер или вольер этого вида с крепким забором.")

func set_speed(x: float) -> void:
	if ready_or_say() == null: return
	scene().hud.set_speed(x)
	say("Скорость времени: x%d" % int(x))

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
	var k := Input.is_physical_key_pressed(KEY_F2)
	if k and not key_down and win: toggle()
	key_down = k
	t += dt
	if t < 0.25: return
	t_info += t
	t = 0.0
	if win and win.visible and t_info > 0.5:
		t_info = 0.0
		_refresh()
	var p = park()
	if p == null: return
	if keep_cash and p.economy.money < 1000000: p.economy.borrow(1000000 - p.economy.money)
	if happy: _feed(p)
	elif hunt and p.speed > 0:
		hunt_t += 0.25 * p.speed
		if hunt_t >= 2.0:
			hunt_t = 0.0
			_hunt(p)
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
	info.text = "Деньги: %s   Знания: %s   Уровень парка: %d\nРепутация: %d   Динозавров: %d   Гостей: %d   Персонал: %d" % [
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

func _chk(p: Node, text: String, cb: Callable) -> void:
	var c := Button.new()
	c.toggle_mode = true
	c.text = "ВЫКЛ   " + text
	c.alignment = HORIZONTAL_ALIGNMENT_LEFT
	c.focus_mode = Control.FOCUS_NONE
	c.toggled.connect(func(on: bool):
		cb.call(on)
		c.text = ("ВКЛ     " if on else "ВЫКЛ   ") + text)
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
	win.size = Vector2i(600, 832)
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
	var h := _row(v, "Деньги")
	_btn(h, "+100 тыс.", add_money.bind(1e5))
	_btn(h, "+1 млн", add_money.bind(1e6))
	_btn(h, "+10 млн", add_money.bind(1e7))
	h = _row(v, "")
	amount = LineEdit.new()
	amount.placeholder_text = "своя сумма"
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	amount.text_submitted.connect(func(_s): add_custom())
	h.add_child(amount)
	_btn(h, "Добавить", add_custom)
	_chk(v, "Денег не меньше 1 млн", func(on): keep_cash = on)
	h = _row(v, "Наука и парк")
	_btn(h, "Знания +1000", add_knowledge.bind(1000.0))
	_btn(h, "Завершить текущее", finish_research)
	_btn(h, "Открыть всё", all_research)
	_btn(h, "Уровень +1", level_up)
	_chk(v, "Репутация всегда 100", func(on): fame = on)
	_chk(v, "Наплыв гостей x5", set_crowd)
	h = _row(v, "Динозавры и персонал")
	_btn(h, "Накормить и вылечить", care_dinos)
	_btn(h, "Починить заборы", mend_fences)
	_btn(h, "Персонал: опыт +500", train_all)
	_chk(v, "Динозавры всегда сыты и довольны", func(on): happy = on)
	_chk(v, "Динозавры не болеют", set_no_ill)
	_chk(v, "Хищники охотятся на травоядных", func(on): hunt = on)
	_chk(v, "Заборы не ломаются", func(on): fences_ok = on)
	_chk(v, "Персонал не устаёт", func(on): staff_ok = on)
	h = _row(v, "Яйцо в подарок")
	eggs = OptionButton.new()
	eggs.focus_mode = Control.FOCUS_NONE
	eggs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(eggs)
	_btn(h, "Подарить", gift_egg)
	h = _row(v, "Скорость времени (пауза в игре на пробеле)")
	for x in [1.0, 2.0, 4.0, 8.0, 16.0]:
		_btn(h, "x%d" % int(x), set_speed.bind(x))
	status = Label.new()
	status.text = "Готов."
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(status)
