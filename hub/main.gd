extends Control
## Unity-Hub-style launcher: Projects / Installs / Learn.
## Engines = paths to editor executables. Projects open with: <engine> --editor --path <dir>

const SAVE_PATH := "user://hub.json"

const COL_BG := Color("#2a2a2a")
const COL_SIDE := Color("#232323")
const COL_ROW := Color("#333333")
const COL_ROW_HOVER := Color("#3b3b3b")
const COL_SEL := Color("#3a3a3a")
const COL_ACCENT := Color("#3a79bb")
const COL_ACCENT_HOVER := Color("#4a89cb")
const COL_TEXT := Color("#d2d2d2")
const COL_DIM := Color("#8a8a8a")
const COL_BAD := Color("#d46a6a")

const TABS := [
	["projects", "Projects"],
	["installs", "Installs"],
	["learn", "Learn"],
]

const LEARN_LINKS := [
	["Documentation", "Official manual and class reference", "https://docs.godotengine.org"],
	["Tutorials", "Step-by-step guides for beginners", "https://docs.godotengine.org/en/stable/getting_started/introduction/index.html"],
	["Community", "Forums, Discord and more", "https://godotengine.org/community"],
	["Asset Library", "Free add-ons and templates", "https://godotengine.org/asset-library/asset"],
]

var data := {"projects": [], "engines": [], "default": 0}
var current_tab := "projects"
var search_text := ""

var tab_buttons := {}
var content: VBoxContainer
var list_box: VBoxContainer


func _ready() -> void:
	get_window().title = "Hub"
	get_window().min_size = Vector2i(900, 560)
	theme = _make_theme()
	_load_data()
	_build_ui()
	_show_tab("projects")


# ---------------------------------------------------------------- data

func _load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for k in data:
			if parsed.has(k):
				data[k] = parsed[k]


func _save_data() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))


# ---------------------------------------------------------------- theme

func _style(c: Color, radius: int = 4, pad_h: int = 0, pad_v: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_h
	s.content_margin_right = pad_h
	s.content_margin_top = pad_v
	s.content_margin_bottom = pad_v
	return s


func _make_theme() -> Theme:
	var t := Theme.new()
	t.set_color("font_color", "Label", COL_TEXT)

	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var c := Color("#4a4a4a")
		if state == "hover":
			c = Color("#575757")
		elif state == "pressed":
			c = Color("#3a3a3a")
		elif state == "disabled":
			c = Color("#3a3a3a")
		var sb := _style(c, 3, 14, 7)
		if state == "focus":
			sb.bg_color = Color(0, 0, 0, 0)
			sb.set_border_width_all(1)
			sb.border_color = COL_ACCENT
		t.set_stylebox(state, "Button", sb)
	t.set_color("font_color", "Button", COL_TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)

	t.add_type("AccentButton")
	t.set_type_variation("AccentButton", "Button")
	t.set_stylebox("normal", "AccentButton", _style(COL_ACCENT, 3, 16, 7))
	t.set_stylebox("hover", "AccentButton", _style(COL_ACCENT_HOVER, 3, 16, 7))
	t.set_stylebox("pressed", "AccentButton", _style(COL_ACCENT, 3, 16, 7))
	t.set_color("font_color", "AccentButton", Color.WHITE)

	t.add_type("DangerButton")
	t.set_type_variation("DangerButton", "Button")

	for state in ["normal", "focus", "read_only"]:
		var sb := _style(Color("#1e1e1e"), 3, 10, 7)
		if state == "focus":
			sb.set_border_width_all(1)
			sb.border_color = COL_ACCENT
		t.set_stylebox(state, "LineEdit", sb)
	t.set_color("font_color", "LineEdit", COL_TEXT)
	return t


# ---------------------------------------------------------------- layout

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = COL_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := HBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)

	# Sidebar
	var side := PanelContainer.new()
	side.custom_minimum_size = Vector2(220, 0)
	side.add_theme_stylebox_override("panel", _style(COL_SIDE, 0, 12, 16))
	root.add_child(side)

	var side_box := VBoxContainer.new()
	side_box.add_theme_constant_override("separation", 4)
	side.add_child(side_box)

	var title := Label.new()
	title.text = "Hub"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_constant_override("line_spacing", 0)
	side_box.add_child(title)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 14)
	side_box.add_child(gap)

	for t in TABS:
		var b := Button.new()
		b.text = t[1]
		b.flat = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_show_tab.bind(t[0]))
		side_box.add_child(b)
		tab_buttons[t[0]] = b

	# Main area
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	root.add_child(margin)

	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)


func _show_tab(id: String) -> void:
	current_tab = id
	for k in tab_buttons:
		var sb := _style(COL_SEL if k == id else Color(0, 0, 0, 0), 3, 14, 8)
		for st in ["normal", "hover", "pressed", "focus"]:
			tab_buttons[k].add_theme_stylebox_override(st, sb)

	for c in content.get_children():
		content.remove_child(c)
		c.queue_free()

	match id:
		"projects":
			_build_projects_tab()
		"installs":
			_build_installs_tab()
		"learn":
			_build_learn_tab()


func _header(title_text: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var l := Label.new()
	l.text = title_text
	l.add_theme_font_size_override("font_size", 26)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	content.add_child(h)
	return h


func _button(text: String, cb: Callable, accent := false) -> Button:
	var b := Button.new()
	b.text = text
	if accent:
		b.theme_type_variation = "AccentButton"
	b.pressed.connect(cb)
	return b


func _scroll_list() -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(sc)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	sc.add_child(box)
	return box


func _row() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _style(COL_ROW, 4, 14, 10))
	p.mouse_entered.connect(func(): p.add_theme_stylebox_override("panel", _style(COL_ROW_HOVER, 4, 14, 10)))
	p.mouse_exited.connect(func(): p.add_theme_stylebox_override("panel", _style(COL_ROW, 4, 14, 10)))
	return p


func _label(text: String, size: int = 14, color: Color = COL_TEXT, min_w: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if min_w > 0:
		l.custom_minimum_size = Vector2(min_w, 0)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l


# ---------------------------------------------------------------- projects tab

func _build_projects_tab() -> void:
	var h := _header("Projects")
	var search := LineEdit.new()
	search.placeholder_text = "Search"
	search.custom_minimum_size = Vector2(220, 0)
	search.text = search_text
	search.text_changed.connect(func(t: String):
		search_text = t
		_refresh_projects())
	h.add_child(search)
	h.add_child(_button("Add", _on_add_project))
	h.add_child(_button("New project", _on_new_project, true))
	list_box = _scroll_list()
	_refresh_projects()


func _project_info(dir: String) -> Dictionary:
	var cfg_path := dir.path_join("project.godot")
	var info := {"name": dir.get_file(), "version": "", "modified": 0, "exists": FileAccess.file_exists(cfg_path)}
	if not info.exists:
		return info
	info.modified = FileAccess.get_modified_time(cfg_path)
	var cfg := ConfigFile.new()
	if cfg.load(cfg_path) == OK:
		info.name = str(cfg.get_value("application", "config/name", info.name))
		var feats: Variant = cfg.get_value("application", "config/features", PackedStringArray())
		if feats is PackedStringArray:
			for f in feats:
				if f.length() > 0 and f[0].is_valid_int():
					info.version = f
					break
	return info


func _refresh_projects() -> void:
	if list_box == null or not is_instance_valid(list_box):
		return
	for c in list_box.get_children():
		list_box.remove_child(c)
		c.queue_free()

	var items: Array = []
	for p in data.projects:
		var info := _project_info(str(p))
		info["path"] = str(p)
		if search_text.is_empty() or str(info.name).to_lower().contains(search_text.to_lower()):
			items.append(info)
	items.sort_custom(func(a, b): return a.modified > b.modified)

	if items.is_empty():
		var hint := _label("No projects yet. Click “New project” or “Add”.", 15, COL_DIM)
		list_box.add_child(hint)
		return

	for info in items:
		list_box.add_child(_project_row(info))


func _project_row(info: Dictionary) -> Control:
	var row := _row()
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	row.add_child(hb)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 2)
	hb.add_child(vb)
	var name_text: String = info.name if info.exists else str(info.name) + "  (missing)"
	vb.add_child(_label(name_text, 16, COL_TEXT if info.exists else COL_BAD))
	vb.add_child(_label(info.path, 12, COL_DIM))

	hb.add_child(_label(("Godot " + info.version) if info.version != "" else "—", 13, COL_DIM, 90))
	var mod_text := "—"
	if info.modified > 0:
		mod_text = Time.get_datetime_string_from_unix_time(info.modified, true).substr(0, 16)
	hb.add_child(_label(mod_text, 13, COL_DIM, 130))

	var open_b := _button("Open", _open_project.bind(info.path), true)
	open_b.disabled = not info.exists
	hb.add_child(open_b)
	hb.add_child(_button("Remove", _remove_project.bind(info.path)))

	row.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.double_click and ev.button_index == MOUSE_BUTTON_LEFT and info.exists:
			_open_project(info.path))
	return row


func _on_add_project() -> void:
	_pick(FileDialog.FILE_MODE_OPEN_FILE, "Select project.godot", ["project.godot ; Godot project"], _add_project_file)


func _add_project_file(path: String) -> void:
	_add_project(path.get_base_dir())


func _add_project(dir: String) -> void:
	if not FileAccess.file_exists(dir.path_join("project.godot")):
		_msg("No project.godot found in:\n" + dir)
		return
	if not data.projects.has(dir):
		data.projects.append(dir)
		_save_data()
	_refresh_projects()


func _remove_project(dir: String) -> void:
	data.projects.erase(dir)
	_save_data()
	_refresh_projects()


func _engine_path() -> String:
	var engines: Array = data.engines
	var idx: int = int(data.default)
	if engines.is_empty():
		return ""
	if idx < 0 or idx >= engines.size():
		idx = 0
	return str(engines[idx].path)


func _open_project(dir: String, engine_index: int = -1) -> void:
	var exe := _engine_path()
	if engine_index >= 0 and engine_index < data.engines.size():
		exe = str(data.engines[engine_index].path)
	if exe.is_empty() or not FileAccess.file_exists(exe):
		_msg("No editor selected.\nOpen the Installs tab and locate a Godot editor first.")
		_show_tab("installs")
		return
	var pid := OS.create_process(exe, ["--editor", "--path", dir])
	if pid <= 0:
		_msg("Could not start the editor:\n" + exe)


# ---------------------------------------------------------------- new project

func _on_new_project() -> void:
	var dlg := ConfirmationDialog.new()
	dlg.title = "New project"
	dlg.ok_button_text = "Create"
	dlg.min_size = Vector2i(560, 0)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)

	vb.add_child(_label("Project name"))
	var name_edit := LineEdit.new()
	name_edit.text = "New Game"
	vb.add_child(name_edit)

	vb.add_child(_label("Location"))
	var loc_row := HBoxContainer.new()
	vb.add_child(loc_row)
	var loc_edit := LineEdit.new()
	loc_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	loc_edit.text = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	loc_row.add_child(loc_edit)
	loc_row.add_child(_button("Browse", func():
		_pick(FileDialog.FILE_MODE_OPEN_DIR, "Select folder", [], func(d: String): loc_edit.text = d)))

	vb.add_child(_label("Editor version"))
	var eng := OptionButton.new()
	for e in data.engines:
		eng.add_item(str(e.name))
	if data.engines.is_empty():
		eng.add_item("(no editor installed)")
		eng.disabled = true
	else:
		eng.select(clampi(int(data.default), 0, data.engines.size() - 1))
	vb.add_child(eng)

	add_child(dlg)
	dlg.confirmed.connect(func():
		_create_project(name_edit.text.strip_edges(), loc_edit.text.strip_edges(), eng.selected))
	dlg.canceled.connect(dlg.queue_free)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.popup_centered()


func _create_project(pname: String, location: String, engine_index: int) -> void:
	if pname.is_empty() or location.is_empty():
		_msg("Name and location are required.")
		return
	var dir := location.path_join(pname)
	if FileAccess.file_exists(dir.path_join("project.godot")):
		_msg("A project already exists there:\n" + dir)
		return
	if DirAccess.make_dir_recursive_absolute(dir) != OK:
		_msg("Could not create folder:\n" + dir)
		return

	var ver := ""
	if engine_index >= 0 and engine_index < data.engines.size():
		ver = str(data.engines[engine_index].get("version", ""))
	var feats := "PackedStringArray(\"%s\")" % ver if ver != "" else "PackedStringArray()"
	var f := FileAccess.open(dir.path_join("project.godot"), FileAccess.WRITE)
	if f == null:
		_msg("Could not write project.godot in:\n" + dir)
		return
	f.store_string("config_version=5\n\n[application]\n\nconfig/name=\"%s\"\nconfig/features=%s\n" % [pname.c_escape(), feats])
	f.close()

	_add_project(dir)
	_open_project(dir, engine_index)


# ---------------------------------------------------------------- installs tab

func _build_installs_tab() -> void:
	var h := _header("Installs")
	h.add_child(_button("Locate editor", _on_locate_engine, true))
	list_box = _scroll_list()
	_refresh_engines()


func _refresh_engines() -> void:
	for c in list_box.get_children():
		list_box.remove_child(c)
		c.queue_free()

	if data.engines.is_empty():
		list_box.add_child(_label("No editors yet. Click “Locate editor” and pick your Godot .exe.", 15, COL_DIM))
		return

	for i in data.engines.size():
		var e: Dictionary = data.engines[i]
		var row := _row()
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		row.add_child(hb)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 2)
		hb.add_child(vb)
		var is_default: bool = (i == int(data.default))
		vb.add_child(_label(str(e.name) + ("   • default" if is_default else ""), 16, COL_TEXT))
		var ok := FileAccess.file_exists(str(e.path))
		vb.add_child(_label(str(e.path) + ("" if ok else "  (file not found)"), 12, COL_DIM if ok else COL_BAD))

		if not is_default:
			hb.add_child(_button("Set default", _set_default_engine.bind(i)))
		hb.add_child(_button("Remove", _remove_engine.bind(i)))
		list_box.add_child(row)


func _on_locate_engine() -> void:
	_pick(FileDialog.FILE_MODE_OPEN_FILE, "Select Godot editor", ["*.exe, *.x86_64, *.app ; Godot editor", "* ; All files"], _add_engine)


func _add_engine(path: String) -> void:
	for e in data.engines:
		if str(e.path) == path:
			return
	var output: Array = []
	var version := ""
	var code := OS.execute(path, ["--version"], output, true)
	if code == 0 and output.size() > 0:
		var parts := str(output[0]).strip_edges().split(".")
		if parts.size() >= 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
			version = "%s.%s" % [parts[0], parts[1]]
			var full := "%s.%s.%s" % [parts[0], parts[1], parts[2] if parts.size() > 2 and parts[2].is_valid_int() else "0"]
			var nm := "Godot " + full
			data.engines.append({"name": nm, "path": path, "version": version})
	if version == "":
		data.engines.append({"name": path.get_file().get_basename(), "path": path, "version": ""})
	_save_data()
	_refresh_engines()


func _set_default_engine(i: int) -> void:
	data.default = i
	_save_data()
	_refresh_engines()


func _remove_engine(i: int) -> void:
	data.engines.remove_at(i)
	data.default = 0
	_save_data()
	_refresh_engines()


# ---------------------------------------------------------------- learn tab

func _build_learn_tab() -> void:
	_header("Learn")
	var box := _scroll_list()
	for l in LEARN_LINKS:
		var row := _row()
		var hb := HBoxContainer.new()
		row.add_child(hb)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(vb)
		vb.add_child(_label(l[0], 16))
		vb.add_child(_label(l[1], 12, COL_DIM))
		hb.add_child(_button("Open", func(): OS.shell_open(l[2])))
		box.add_child(row)


# ---------------------------------------------------------------- helpers

func _pick(mode: int, title_text: String, filters: Array, cb: Callable) -> void:
	var fd := FileDialog.new()
	fd.use_native_dialog = true
	fd.access = FileDialog.ACCESS_FILESYSTEM
	fd.file_mode = mode
	fd.title = title_text
	fd.filters = PackedStringArray(filters)
	fd.file_selected.connect(cb)
	fd.dir_selected.connect(cb)
	fd.canceled.connect(fd.queue_free)
	fd.visibility_changed.connect(func(): if not fd.visible: fd.queue_free.call_deferred())
	add_child(fd)
	fd.popup_centered_ratio(0.7)


func _msg(text: String) -> void:
	var d := AcceptDialog.new()
	d.dialog_text = text
	d.title = "Hub"
	add_child(d)
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)
	d.popup_centered()
