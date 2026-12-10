extends Control

# OroCranium 0.3 viewer: dark studio scene, procedural tissue shading, layered dissection.

const VERSION = "0.3"
const AUTHOR = "Lightko"
const AUTHOR_URL = "https://github.com/Lightko"
# Temporary greeting badge; an empty string removes it everywhere.
const GREETING = ""
const SYSTEMS = ["surface","fascia","muscles","organs","veins","arteries","nerves","lymph","joints","cartilage","teeth","bones"]
const TITLES = {"surface":"Кожа и области","bones":"Кости","cartilage":"Хрящи","teeth":"Зубы","joints":"Суставы и связки","muscles":"Мышцы","fascia":"Фасции","arteries":"Артерии","veins":"Вены и синусы","nerves":"Нервы","organs":"Органы и железы","lymph":"Лимфатическая система"}
const SWATCH = {"surface":"d9a184","bones":"e6dcc4","cartilage":"a9cbd2","teeth":"f3efe4","joints":"c9c3ae","muscles":"b8434b","fascia":"d8d6cc","arteries":"d8343a","veins":"4a6fc0","nerves":"f0c54e","organs":"d08a7a","lymph":"5cb85c"}
const PRESETS = [["skin","Кожа"],["muscles","Мышцы"],["bust","Препарат"],["skull","Череп"],["vessels","Сосуды"],["nerves","Нервы"]]
const TMJ = ["Articular capsule of temporomandibular joint","Articular disc of temporomandibular joint","Lateral temporomandibular ligament"]
const TEETH_ORDER = ["medial incisor","lateral incisor","canine","first premolar","second premolar","first molar","second molar"]
const V_BRANCHES = ["Trigeminal nerve (V)","Sensory root of trigeminal nerve","Motor root of trigeminal nerve","Ophthalmic nerve",
	"Maxillary nerve","Meningeal branch of maxillary nerve",
	"Anterior division of mandibular nerve","Posterior division of mandibular nerve","Inferior alveolar nerve","Lingual nerve",
	"Mental nerve","Buccal nerve","Chorda tympani","Nerve to mylohyoid muscle"]
# Dental close-ups: layers, partial selections, camera and pinned labels [structure, hint structure, hint offset].
const DENTAL_VIEWS = [
	{"title":"ВНЧС","sub":"Капсула, диск, связка, крыловидные мышцы",
		"systems":["bones","teeth","joints","muscles"],"side":"l",
		"only":{"joints":TMJ,"muscles":["Superior head of lateral pterygoid muscle","Inferior head of lateral pterygoid muscle","Medial pterygoid muscle"]},
		"ghost":["Articular capsule of temporomandibular joint","Zygomatic bone"],"opacity":{},
		"label_side":1,"focus":["Articular disc of temporomandibular joint"],"yaw":1.22,"pitch":-.12,"dist":3.3,
		"labels":[["Articular disc of temporomandibular joint","",[0,0,0]],["Articular capsule of temporomandibular joint","",[0,0,0]],
			["Lateral temporomandibular ligament","",[0,0,0]],["Mandible","Articular disc of temporomandibular joint",[0,-.12,0]],
			["Temporal bone","Articular disc of temporomandibular joint",[0,.12,0]],["Superior head of lateral pterygoid muscle","",[0,0,0]],
			["Inferior head of lateral pterygoid muscle","",[0,0,0]],["Zygomatic bone","",[0,0,0]]]},
	{"title":"Зубы","sub":"Нумерация FDI, корни видны сквозь кость",
		"systems":["bones","teeth"],"side":"",
		"only":{"bones":["Mandible","Maxilla"]},"ghost":[],"opacity":{"bones":.38},
		"focus":["Upper medial incisor","Lower second molar tooth","Upper second molar tooth"],"yaw":.62,"pitch":-.04,"dist":2.9,
		"labels":"teeth"},
	{"title":"Тройничный нерв","sub":"V1, V2 и ветви V3",
		"systems":["bones","teeth","nerves"],"side":"l",
		"only":{"nerves":V_BRANCHES},"ghost":[],"opacity":{"bones":.26},
		"focus":["Trigeminal nerve (V)","Inferior alveolar nerve","Mental nerve"],"yaw":1.30,"pitch":-.06,"dist":5.6,
		"labels":[["Trigeminal nerve (V)","",[0,0,0]],["Ophthalmic nerve","",[0,0,0]],["Maxillary nerve","",[0,0,0]],["Anterior division of mandibular nerve","",[0,0,0]],
			["Posterior division of mandibular nerve","",[0,0,0]],["Inferior alveolar nerve","",[0,0,0]],["Lingual nerve","",[0,0,0]],
			["Mental nerve","",[0,0,0]],["Buccal nerve","",[0,0,0]],["Chorda tympani","",[0,0,0]],["Nerve to mylohyoid muscle","",[0,0,0]]]},
	{"title":"Лицевой нерв и околоушная железа","sub":"Ход нерва через околоушную железу",
		"systems":["bones","teeth","muscles","organs","nerves","arteries"],"side":"l",
		"only":{"muscles":["Superficial part of masseter","Deep part of masseter","Buccinator","Zygomaticus major muscle"],
			"organs":["Parotid gland","Parotid duct","(Accessory parotid gland)","Sclera","Iris","Cornea"],"nerves":["Facial nerve (VII)"],
			"arteries":["Facial artery","Transverse facial artery","Superficial temporal artery"]},
		"ghost":["Parotid gland"],"opacity":{},
		"label_side":1,"focus":["Parotid gland","Parotid duct"],"yaw":1.15,"pitch":-.05,"dist":4.6,
		"labels":[["Parotid gland","",[0,0,0]],["Parotid duct","",[0,0,0]],["Facial nerve (VII)","",[0,0,0]],
			["Superficial part of masseter","",[0,0,0]],["Buccinator","",[0,0,0]],["Facial artery","",[0,0,0]],
			["Superficial temporal artery","",[0,0,0]],["Zygomaticus major muscle","",[0,0,0]]]},
	{"title":"Лимфоотток","sub":"Узлы и сосуды: отток от зубов и губ",
		"systems":["bones","teeth","lymph","organs"],"side":"l",
		"only":{"organs":["Submandibular gland","Parotid gland","Sclera","Iris","Cornea"]},"ghost":["Parotid gland","Submandibular gland"],
		"opacity":{"bones":.55},"label_side":1,
		"focus":["Submandibular nodes","Superficial parotid nodes","Inferior deep lateral cervical nodes"],"yaw":.95,"pitch":-.05,"dist":7.2,
		"labels":[["Submental nodes","",[0,0,0]],["Submandibular nodes","",[0,0,0]],["Jugulodigastric node","",[0,0,0]],
			["Superficial parotid nodes","",[0,0,0]],["Bucinator node","",[0,0,0]],["Mandibular node","",[0,0,0]],
			["Inferior deep lateral cervical nodes","",[0,0,0]],["Supraclavicular nodes","",[0,0,0]],
			["Lymphatic vessels of floor of mouth and submandibular region","",[0,0,0]],["Superficial lymphatic vessels of neck","",[0,0,0]]]}]
const QUIZ_REGIONS = [["all","Вся голова и шея"],["head","Голова"],["mouth","Полость рта и челюсти"],["neck","Шея"]]
const QUIZ_TISSUES = [["all","Все ткани"],["bones","Кости и хрящи"],["teeth","Зубы"],["muscles","Мышцы"],["vessels","Сосуды"],
	["nerves","Нервы"],["organs","Органы и железы"],["joints","Суставы и связки"]]
const QUIZ_TISSUE_SYSTEMS = {"all":["bones","cartilage","teeth","muscles","arteries","veins","nerves","organs","joints"],
	"bones":["bones","cartilage"],"teeth":["teeth"],"muscles":["muscles"],"vessels":["arteries","veins"],"nerves":["nerves"],
	"organs":["organs"],"joints":["joints"]}
const QUIZ_FORMATS = [["mixed","Смешанный"],["name","Назовите выделенную структуру"],["find","Покажите структуру на модели"]]
const QUIZ_COUNTS = [10,15,20]
const QUIZ_EXCLUDE = ["sclera","iris","cornea","lens","mucosa of nasal cavity","eyelashes","hairs of eyebrow"]
const ACCENT = Color("e0a03c")
const INK = Color("e6e8ea")
const MUTED = Color("8b9197")
const PANEL = Color("181a1d")
const PANEL_2 = Color("1f2226")
const LINE = Color(1,1,1,0.07)
# Layout sizes in physical pixels; init() multiplies them by the monitor scale.
var HEADER = 46
var STATUS = 26
var SIDEBAR = 340
var INSPECTOR = 330
var ui_scale = 1.0

# Appearance per tissue: light colour, dark colour, roughness, specular, fibre, bump, noise scale, noise amount, rim, sss.
const LOOKS = {
	"skin":["d6a388","b27a62",.52,.3,0.0,.0004,7.0,.22,.28,.5],
	"muscle":["a2414a","4f161c",.42,.45,.8,.0028,4.0,.18,.2,.15],
	"tendon":["ece6d8","bfb6a0",.32,.6,.5,.0015,6.0,.3,.12,.05],
	"fascia":["e6e1d4","b8b09c",.28,.65,.35,.001,5.0,.3,.15,.05],
	"bone":["ddcfae","9e8a63",.55,.32,0.0,.0015,10.0,.28,.03,0.0],
	"tooth":["ece5d3","c2b593",.22,.7,0.0,.0003,12.0,.25,.08,.1],
	"cartilage":["e3dccb","b0a68c",.32,.55,0.0,.0006,8.0,.3,.18,.2],
	"ligament":["e0dccb","b4ab92",.38,.55,.6,.0015,6.0,.3,.1,.05],
	"artery":["e0434a","96161f",.3,.65,0.0,.0006,6.0,.3,.25,.1],
	"vein":["5a80cc","27407e",.32,.6,0.0,.0006,6.0,.3,.25,.1],
	"nerve":["f7d66a","c79a2a",.4,.5,0.0,.001,6.0,.3,.2,.1],
	"gland":["e2b28e","b07a58",.5,.4,0.0,.0025,14.0,.7,.15,.25],
	"organ":["d98d8d","a5545a",.4,.5,0.0,.0012,8.0,.45,.2,.25],
	"tongue":["d47c80","9c434c",.38,.5,0.0,.0025,16.0,.6,.2,.25],
	"thyroid":["b8505a","7c2731",.4,.5,0.0,.0015,12.0,.5,.2,.2],
	"gum":["e59aa0","b8636d",.35,.5,0.0,.0006,10.0,.4,.2,.2],
	"lymph":["7ccf62","3f8f3a",.45,.45,0.0,.0012,10.0,.5,.15,.15],
	"lymph_vessel":["4fb257","1f6a2c",.35,.5,0.0,.0006,8.0,.3,.3,.1],
	"sclera":["f4f1ea","d8d2c4",.18,.7,0.0,.0002,10.0,.2,.1,.15],
	"iris":["5d7f8c","2a3d47",.3,.6,0.0,.0008,40.0,.8,.0,.0],
	"glass":["d8eef2","a8c8d0",.05,.9,0.0,0.0,1.0,0.0,.4,0.0],
	"hair":["2b2019","120c08",.7,.3,0.0,0.0,20.0,.5,.0,.0]}

var catalog = []
var records = {}
var meshes = {}
var bodies = {}
var looks = {}
var loaded = {}
var visible_system = {}
var opacity = {}
var hidden = {}
var materials = {}
var ghost_material
var highlight_material
var selected = ""
var hovered = ""
var isolated = ""
var side_filter = "all"
var xray = false
var current_preset = ""
var anchor_local = Vector3.ZERO
var anchor_visible = true
var pins = []
var pin_rects = []
var ghost_ids = {}
var focus_bounds = null
var dental_buttons = []
var pin_side = 0
var outlines = {}
var outline_shader
var auto_pins = []
var auto_labels = false
var labels_button
var auto_labels_check
var quiz_pointer = null
var auto_dirty = true
var settle_time = 0.0
var last_view = []
var overlay_dirty = true
var auto_job = 0
var sample_cache = {}
var view_bar_right = -1
var quiz_active = false
var specimens = []
var specimen_active = false
var specimen_id = ""
var specimen_node
var specimen_picker
var specimen_card
var specimen_kind
var specimen_title
var specimen_text
var specimen_credit
var specimen_spin
var quiz_answered = false
var quiz_mode = "name"
var quiz_questions = []
var quiz_all = []
var quiz_index = 0
var quiz_correct = 0
var quiz_wrong = []
var quiz_marks = {}
var quiz_materials = {}
var quiz_tissue_id = "all"
var quiz_region_id = "all"
var quiz_setup
var quiz_run
var quiz_result
var quiz_region
var quiz_tissue
var quiz_format
var quiz_count
var quiz_pool_label
var quiz_progress
var quiz_bar
var quiz_prompt
var quiz_options
var quiz_feedback
var quiz_skip
var quiz_next
var quiz_score
var quiz_verdict
var quiz_mistakes
var quiz_retry

var orbit = Quat()
var orbit_goal = Quat()
var target = Vector3(0,.3,0)
var target_goal = Vector3(0,.3,0)
var distance = 11.0
var distance_goal = 11.0
var dragging = false
var panning = false
var drag_moved = false
var pressed_at = Vector2.ZERO
var previous_mouse = Vector2.ZERO
var mouse_position = Vector2.ZERO
var last_click_time = 0
var hover_dirty = false

var camera
var world
var environment
var key_light
var plinth
var overlay
var tree
var search
var layer_rows = {}
var preset_buttons = {}
var card
var card_system
var card_title
var card_latin
var card_side
var card_xray
var side_button
var xray_button
var toast
var toast_time = 0.0
var status_label
var window_frame
var view_bar
var header_panel
var status_panel
var sidebar_panel
var maximize_button
var frame_drag = false
var frame_offset = Vector2.ZERO
var resize_dir = Vector2.ZERO
var resizing = false
var resize_start = []
var text_scale = 1.0
var text_scale_index = 0
const TEXT_SCALES = [1.0,1.15,1.3]
var loader
var loader_label
var settings
var settings_tabs
var tabs
var font_data
var fonts = {}

var quality = 2
var orthographic = false
var show_leader = true
var sensitivity = 1.0
var light_background = false
var test_mode = false
var shots_mode = false
var busy = false
var tissue_shader
var tissue_shader_alpha
var backdrop_material
var time = 0.0
var highlight_time = 0.0

func _ready():
	test_mode = "--smoke-test" in OS.get_cmdline_args()
	shots_mode = "--shots" in OS.get_cmdline_args()
	if shots_mode and get_parent() == get_tree().root:
		# Screenshots render off screen so they never depend on the window being visible.
		call_deferred("move_offscreen")
		return
	init()

func move_offscreen():
	var vp = Viewport.new()
	vp.size = Vector2(1440,900)
	vp.own_world = true
	vp.render_target_update_mode = Viewport.UPDATE_ALWAYS
	vp.render_target_v_flip = true
	get_tree().root.add_child(vp)
	get_parent().remove_child(self)
	vp.add_child(self)
	set_anchors_and_margins_preset(Control.PRESET_WIDE)
	# Keep a tiny window: a minimized window stops all rendering.
	OS.window_size = Vector2(160,90)
	OS.window_position = OS.get_screen_size()-Vector2(170,130)
	init()

func init():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The app is DPI-aware (allow_hidpi), so Windows no longer stretches a blurry bitmap;
	# the interface is scaled here instead, e.g. 1.25 on a 125 % display.
	if not shots_mode and not test_mode:
		ui_scale = clamp(OS.get_screen_dpi()/96.0,1.0,3.0)
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--ui-scale="): ui_scale = float(arg.split("=")[1])
	load_preferences()
	layout_sizes()
	if not shots_mode and not test_mode:
		OS.window_borderless = true
		OS.window_maximized = true
	font_data = load("res://fonts/NotoSans.ttf")
	build_shaders()
	build_world()
	build_theme()
	build_ui()
	apply_quality()
	call_deferred("start")

# style helpers

func font(size):
	if fonts.has(size): return fonts[size]
	var f = DynamicFont.new()
	f.font_data = font_data
	f.size = int(round(size*text_scale*ui_scale))
	f.use_filter = true
	fonts[size] = f
	return f

func box(color, radius=4, border=Color(0,0,0,0), margin=10):
	var s = StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = border
	if border.a > 0: s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.corner_detail = 6
	s.anti_aliasing = true
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin*.6
	s.content_margin_bottom = margin*.6
	return s

func flat(color,borders=[0,0,0,0],border=LINE):
	# Docked panel: square corners, hairline borders on the given sides (left, top, right, bottom).
	var st = StyleBoxFlat.new()
	st.bg_color = color
	st.border_color = border
	st.border_width_left = borders[0]
	st.border_width_top = borders[1]
	st.border_width_right = borders[2]
	st.border_width_bottom = borders[3]
	return st

func build_theme():
	var t = Theme.new()
	t.default_font = font(14)
	for cls in ["Button","CheckBox","OptionButton"]:
		t.set_color("font_color",cls,Color("c9d0d5"))
		t.set_color("font_color_hover",cls,Color("ffffff"))
		t.set_color("font_color_pressed",cls,ACCENT)
		t.set_color("font_color_disabled",cls,Color("5d656b"))
		t.set_stylebox("normal",cls,box(Color(1,1,1,.045),4,Color(1,1,1,.06)))
		t.set_stylebox("hover",cls,box(Color(1,1,1,.085),4,Color(1,1,1,.10)))
		t.set_stylebox("pressed",cls,box(Color(ACCENT.r,ACCENT.g,ACCENT.b,.16),4,Color(ACCENT.r,ACCENT.g,ACCENT.b,.6)))
		t.set_stylebox("disabled",cls,box(Color(1,1,1,.02),4))
		t.set_stylebox("focus",cls,StyleBoxEmpty.new())
	for cls in ["CheckBox"]:
		t.set_stylebox("normal",cls,StyleBoxEmpty.new())
		t.set_stylebox("hover",cls,StyleBoxEmpty.new())
		t.set_stylebox("pressed",cls,StyleBoxEmpty.new())
		t.set_color("font_color_pressed",cls,Color("c9d0d5"))
	t.set_color("font_color","Label",INK)
	t.set_color("font_color","LineEdit",INK)
	t.set_color("cursor_color","LineEdit",ACCENT)
	t.set_color("selection_color","LineEdit",Color(ACCENT.r,ACCENT.g,ACCENT.b,.35))
	t.set_color("font_color_uneditable","LineEdit",MUTED)
	t.set_stylebox("normal","LineEdit",box(Color(0,0,0,.25),4,Color(1,1,1,.09),10))
	t.set_stylebox("focus","LineEdit",box(Color(0,0,0,.3),4,Color(ACCENT.r,ACCENT.g,ACCENT.b,.7),10))
	t.set_stylebox("bg","Tree",StyleBoxEmpty.new())
	t.set_stylebox("selected","Tree",box(Color(ACCENT.r,ACCENT.g,ACCENT.b,.18),3))
	t.set_stylebox("selected_focus","Tree",box(Color(ACCENT.r,ACCENT.g,ACCENT.b,.22),3))
	t.set_stylebox("cursor","Tree",StyleBoxEmpty.new())
	t.set_stylebox("cursor_unfocused","Tree",StyleBoxEmpty.new())
	t.set_stylebox("hover","Tree",box(Color(1,1,1,.04),3))
	t.set_color("font_color","Tree",Color("c3cace"))
	t.set_color("font_color_selected","Tree",Color("ffffff"))
	t.set_color("guide_color","Tree",Color(0,0,0,0))
	t.set_color("relationship_line_color","Tree",Color(0,0,0,0))
	t.set_constant("vseparation","Tree",4)
	t.set_constant("hseparation","Tree",6)
	t.set_constant("item_margin","Tree",14)
	t.set_constant("draw_relationship_lines","Tree",0)
	t.set_constant("draw_guides","Tree",0)
	var scroll_bg = box(Color(1,1,1,.03),4,Color(0,0,0,0),0)
	var grabber = box(Color(1,1,1,.16),4,Color(0,0,0,0),0)
	var grabber_hi = box(Color(1,1,1,.28),4,Color(0,0,0,0),0)
	for cls in ["VScrollBar","HScrollBar"]:
		t.set_stylebox("scroll",cls,scroll_bg)
		t.set_stylebox("scroll_focus",cls,scroll_bg)
		t.set_stylebox("grabber",cls,grabber)
		t.set_stylebox("grabber_highlight",cls,grabber_hi)
		t.set_stylebox("grabber_pressed",cls,grabber_hi)
	var slider = box(Color(1,1,1,.12),2,Color(0,0,0,0),0)
	slider.content_margin_top = 2
	slider.content_margin_bottom = 2
	t.set_stylebox("slider","HSlider",slider)
	var filled = box(Color(1,1,1,.42),2,Color(0,0,0,0),0)
	t.set_stylebox("grabber_area","HSlider",filled)
	t.set_stylebox("grabber_area_highlight","HSlider",filled)
	t.set_icon("grabber","HSlider",circle_icon(10,Color("d9dcdf")))
	t.set_icon("grabber_highlight","HSlider",circle_icon(10,Color("ffffff")))
	t.set_icon("checked","CheckBox",toggle_icon(true))
	t.set_icon("unchecked","CheckBox",toggle_icon(false))
	var popup = box(Color("1f2226"),4,Color(1,1,1,.08),14)
	t.set_stylebox("panel","PopupPanel",popup)
	t.set_stylebox("panel","PopupMenu",box(Color("1f2226"),3,Color(1,1,1,.08),6))
	t.set_stylebox("hover","PopupMenu",box(Color(ACCENT.r,ACCENT.g,ACCENT.b,.2),2))
	t.set_color("font_color","PopupMenu",Color("c9d0d5"))
	t.set_color("font_color_hover","PopupMenu",Color("ffffff"))
	var dialog = box(Color("1b1d21"),4,Color(1,1,1,.09),0)
	dialog.expand_margin_top = 34
	dialog.shadow_size = 18
	dialog.shadow_color = Color(0,0,0,.45)
	t.set_stylebox("panel","WindowDialog",dialog)
	t.set_color("title_color","WindowDialog",INK)
	t.set_font("title_font","WindowDialog",font(14))
	t.set_constant("title_height","WindowDialog",22)
	t.set_stylebox("panel","TabContainer",StyleBoxEmpty.new())
	var tab_fg = box(Color(1,1,1,.0),0,Color(0,0,0,0),10)
	tab_fg.border_color = ACCENT
	tab_fg.border_width_bottom = 2
	t.set_stylebox("tab_fg","TabContainer",tab_fg)
	t.set_stylebox("tab_bg","TabContainer",box(Color(0,0,0,0),0,Color(0,0,0,0),9))
	t.set_color("font_color_fg","TabContainer",INK)
	t.set_color("font_color_bg","TabContainer",MUTED)
	t.set_stylebox("panel","Panel",flat(PANEL))
	t.set_stylebox("panel","PanelContainer",flat(PANEL))
	t.set_color("font_color","TooltipLabel",INK)
	t.set_stylebox("panel","TooltipPanel",box(Color("25282c"),3,Color(1,1,1,.08),7))
	theme = t

func circle_icon(size,color):
	var image = Image.new()
	image.create(size,size,false,Image.FORMAT_RGBA8)
	image.lock()
	var c = (size-1)*.5
	for y in range(size):
		for x in range(size):
			var d = Vector2(x-c,y-c).length()
			image.set_pixel(x,y,Color(color.r,color.g,color.b,clamp(c-d+.5,0,1)))
	image.unlock()
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

func toggle_icon(on):
	# Plain square checkbox: filled with the accent and ticked when on.
	var n = 16
	var image = Image.new()
	image.create(n,n,false,Image.FORMAT_RGBA8)
	image.lock()
	for y in range(n):
		for x in range(n):
			var inside = x >= 1 and y >= 1 and x <= n-2 and y <= n-2
			var edge = inside and (x == 1 or y == 1 or x == n-2 or y == n-2)
			var col = Color(0,0,0,0)
			if on and inside: col = ACCENT
			elif edge: col = Color(1,1,1,.38)
			elif inside: col = Color(0,0,0,.25)
			image.set_pixel(x,y,col)
	if on:
		# tick
		var ink = Color("181a1d")
		for i in range(4):
			image.set_pixel(4+i,7+i,ink)
			image.set_pixel(4+i,8+i,ink)
		for i in range(6):
			image.set_pixel(7+i,9-i,ink)
			image.set_pixel(7+i,10-i,ink)
	image.unlock()
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

func label(text,size=14,color=INK):
	var l = Label.new()
	l.text = text
	l.add_font_override("font",font(size))
	l.add_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func button(parent,text,method,args=[],min_width=0):
	var b = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.rect_min_size = Vector2(min_width,34)
	b.connect("pressed",self,method,args)
	parent.add_child(b)
	return b

func floating(parent,margin_left,margin_top,margin_right,margin_bottom,anchors=[0,0,0,0],style=null):
	var p = PanelContainer.new()
	p.anchor_left = anchors[0]
	p.anchor_top = anchors[1]
	p.anchor_right = anchors[2]
	p.anchor_bottom = anchors[3]
	p.margin_left = margin_left
	p.margin_top = margin_top
	p.margin_right = margin_right
	p.margin_bottom = margin_bottom
	if style != null: p.add_stylebox_override("panel",style)
	parent.add_child(p)
	return p

# shaders

func build_shaders():
	var common = """
uniform vec4 albedo : hint_color = vec4(0.8,0.8,0.8,1.0);
uniform vec4 albedo_b : hint_color = vec4(0.6,0.6,0.6,1.0);
uniform float roughness = 0.6;
uniform float specular_amount = 0.5;
uniform float fibre = 0.0;
uniform float fibre_scale = 70.0;
uniform float bump = 0.0;
uniform float noise_scale = 6.0;
uniform float noise_amount = 0.3;
uniform float rim = 0.0;
uniform float sss = 0.0;
uniform float back_dark = 0.28;
uniform float alpha = 1.0;
uniform vec4 highlight : hint_color = vec4(0.3,0.77,0.88,1.0);
uniform float highlight_amount = 0.0;
varying vec3 p_obj;
varying vec3 f_axis;

float hash(vec3 p){ p = fract(p*0.3183099+vec3(0.71,0.113,0.419)); p *= 17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float vnoise(vec3 x){
	vec3 i = floor(x); vec3 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1.0,0.0,0.0)),f.x),mix(hash(i+vec3(0.0,1.0,0.0)),hash(i+vec3(1.0,1.0,0.0)),f.x),f.y),
		mix(mix(hash(i+vec3(0.0,0.0,1.0)),hash(i+vec3(1.0,0.0,1.0)),f.x),mix(hash(i+vec3(0.0,1.0,1.0)),hash(i+vec3(1.0,1.0,1.0)),f.x),f.y),f.z);
}
float fbm(vec3 p){ return vnoise(p)*0.5+vnoise(p*2.07)*0.3+vnoise(p*4.13)*0.2; }

void vertex(){
	p_obj = VERTEX;
	f_axis = COLOR.rgb*2.0-1.0;
}

void fragment(){
	float n = fbm(p_obj*noise_scale);
	float fine = vnoise(p_obj*noise_scale*7.0);
	float h = 0.5;
	float fade = 1.0;
	if (fibre > 0.0) {
		vec3 a = f_axis;
		if (dot(a,a) < 0.01 || dot(a,a) > 2.5) a = vec3(0.0,1.0,0.0);
		a = normalize(a);
		float along = dot(p_obj,a);
		vec3 q = (p_obj - a*along)*fibre_scale + a*along*fibre_scale*0.05;
		fade = 1.0 - smoothstep(0.45,1.4,length(fwidth(q)));
		float s = vnoise(q)*0.6 + vnoise(q*2.3+vec3(5.1))*0.4;
		h = mix(0.5,s,fade);
	}
	float t = clamp(0.5 + (n-0.5)*noise_amount*2.0 + (h-0.5)*fibre*1.4 + (fine-0.5)*0.08, 0.0, 1.0);
	vec3 col = mix(albedo.rgb, albedo_b.rgb, t);
	vec3 N = NORMAL;
	if (bump > 0.0) {
		float hb = (h-0.5)*fibre + (n-0.5)*0.6 + (fine-0.5)*0.25;
		vec3 dpdx = dFdx(VERTEX);
		vec3 dpdy = dFdy(VERTEX);
		float dhx = dFdx(hb);
		float dhy = dFdy(hb);
		vec3 r1 = cross(dpdy,N);
		vec3 r2 = cross(N,dpdx);
		float det = dot(dpdx,r1);
		vec3 grad = sign(det)*(dhx*r1+dhy*r2);
		N = normalize(abs(det)*N - grad*bump);
	}
	float face = FRONT_FACING ? 1.0 : back_dark;
	float fres = pow(1.0-clamp(dot(N,VIEW),0.0,1.0),3.0);
	col = mix(col, highlight.rgb, highlight_amount*0.45);
	ALBEDO = col*face;
	NORMAL = N;
	ROUGHNESS = clamp(roughness*(0.8+0.4*n),0.05,1.0);
	SPECULAR = specular_amount*face;
	EMISSION = albedo.rgb*fres*rim*0.35*face + highlight.rgb*(fres*1.1+0.16)*highlight_amount;
	SSS_STRENGTH = sss;
	ALPHA_LINE
}
"""
	tissue_shader = Shader.new()
	tissue_shader.code = "shader_type spatial;\nrender_mode cull_disabled,diffuse_burley,specular_schlick_ggx;\n"+common.replace("ALPHA_LINE","")
	tissue_shader_alpha = Shader.new()
	tissue_shader_alpha.code = "shader_type spatial;\nrender_mode cull_disabled,depth_draw_alpha_prepass,diffuse_burley,specular_schlick_ggx;\n"+common.replace("ALPHA_LINE","ALPHA = alpha;")
	var ghost = Shader.new()
	ghost.code = """shader_type spatial;
render_mode unshaded,cull_back,depth_draw_never,blend_mix;
uniform vec4 tint : hint_color = vec4(0.62,0.8,0.9,1.0);
uniform float strength = 1.0;
void fragment(){
	float f = pow(1.0-abs(dot(NORMAL,VIEW)),2.2);
	ALBEDO = tint.rgb;
	ALPHA = (0.018+0.30*f)*strength;
}
"""
	ghost_material = ShaderMaterial.new()
	ghost_material.shader = ghost

func look_for(rec):
	var e = rec.english.to_lower()
	match rec.system:
		"surface":
			if e in ["eyelashes","hairs of eyebrow"]: return "hair"
			return "skin"
		"muscles":
			if "tendon" in e or "tarsus" in e or "trochlea" in e or "raphe" in e: return "tendon"
			return "muscle"
		"fascia": return "fascia"
		"bones": return "bone"
		"teeth": return "tooth"
		"cartilage": return "cartilage"
		"joints":
			if "disc" in e or "cartilage" in e: return "cartilage"
			return "ligament"
		"arteries": return "artery"
		"veins": return "vein"
		"nerves": return "nerve"
		"lymph": return "lymph_vessel" if rec.source_file.begins_with("Dundee") else "lymph"
		"organs":
			if e == "sclera": return "sclera"
			if e == "iris": return "iris"
			if e in ["cornea","lens"]: return "glass"
			if "gland" in e and "thyroid" in e: return "thyroid"
			if "parathyroid" in e: return "thyroid"
			if "gland" in e: return "gland"
			if e == "tongue": return "tongue"
			if e == "gingiva": return "gum"
			return "organ"
	return "organ"

func make_material(look,transparent):
	var spec = LOOKS[look]
	var m = ShaderMaterial.new()
	m.shader = tissue_shader_alpha if transparent or look == "glass" else tissue_shader
	m.set_shader_param("albedo",Color(spec[0]))
	m.set_shader_param("albedo_b",Color(spec[1]))
	m.set_shader_param("roughness",spec[2])
	m.set_shader_param("specular_amount",spec[3])
	m.set_shader_param("fibre",spec[4])
	m.set_shader_param("bump",spec[5])
	m.set_shader_param("noise_scale",spec[6])
	m.set_shader_param("noise_amount",spec[7])
	m.set_shader_param("rim",spec[8])
	m.set_shader_param("sss",spec[9])
	m.set_shader_param("highlight",ACCENT)
	if look == "glass": m.set_shader_param("alpha",.12)
	if look == "skin": m.set_shader_param("back_dark",.75)
	return m

func material(look,system):
	var alpha = opacity.get(system,1.0)
	var transparent = alpha < .99
	var key = look+"|"+system+"|"+str(transparent)
	if not materials.has(key):
		materials[key] = make_material(look,transparent)
	var m = materials[key]
	if transparent and look != "glass": m.set_shader_param("alpha",alpha)
	return m

# 3D world

func build_world():
	world = Spatial.new()
	add_child(world)
	camera = Camera.new()
	camera.near = .05
	camera.far = 120
	camera.fov = 24
	world.add_child(camera)
	camera.current = true
	var backdrop_layer = CanvasLayer.new()
	backdrop_layer.layer = -1
	add_child(backdrop_layer)
	var backdrop = ColorRect.new()
	backdrop.anchor_right = 1
	backdrop.anchor_bottom = 1
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var backdrop_shader = Shader.new()
	backdrop_shader.code = """shader_type canvas_item;
uniform vec4 inner : hint_color = vec4(0.20,0.22,0.25,1.0);
uniform vec4 outer : hint_color = vec4(0.05,0.055,0.065,1.0);
uniform vec2 centre = vec2(0.56,0.44);
float hash(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
void fragment(){
	vec2 aspect = vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.0);
	float d = length((UV-centre)*aspect*vec2(0.6,1.0));
	float t = clamp(UV.y*0.75 + smoothstep(0.2,1.2,d)*0.45, 0.0, 1.0);
	vec3 c = mix(inner.rgb,outer.rgb,t);
	c += (hash(UV*1000.0)-0.5)/255.0*1.5;
	COLOR = vec4(c,1.0);
}
"""
	backdrop_material = ShaderMaterial.new()
	backdrop_material.shader = backdrop_shader
	backdrop.material = backdrop_material
	backdrop_layer.add_child(backdrop)
	var we = WorldEnvironment.new()
	environment = Environment.new()
	environment.background_mode = Environment.BG_CANVAS
	environment.background_canvas_max_layer = -1
	environment.ambient_light_color = Color("8e99a6")
	environment.ambient_light_energy = .24
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES_FITTED
	environment.tonemap_exposure = .92
	environment.tonemap_white = 4.0
	environment.ssao_radius = .25
	environment.ssao_intensity = 2.4
	environment.ssao_radius2 = 0.0
	environment.ssao_intensity2 = 0.0
	environment.ssao_bias = .02
	environment.ssao_light_affect = .15
	environment.ssao_color = Color("0b0606")
	environment.ssao_blur = Environment.SSAO_BLUR_3x3
	environment.ssao_quality = Environment.SSAO_QUALITY_HIGH
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.06
	environment.adjustment_saturation = .96
	we.environment = environment
	world.add_child(we)
	# Key, fill, rim and a soft bounce from below: a studio portrait setup.
	# Key from the upper side for modelling, weak cool fill, strong back rim, faint bounce.
	for spec in [[Vector3(-7,6,4),1.65,Color("fff0df"),true],[Vector3(6,1,5),.30,Color("cfe0ff"),false],
			[Vector3(2,5,-7),1.25,Color("dff1ff"),false],[Vector3(0,-6,3),.14,Color("ffd9c2"),false]]:
		var light = DirectionalLight.new()
		world.add_child(light)
		light.translation = spec[0]
		light.look_at(Vector3(0,.3,0),Vector3.UP if abs(spec[0].normalized().y) < .95 else Vector3.FORWARD)
		light.light_energy = spec[1]
		light.light_color = spec[2]
		light.light_specular = .9 if spec[3] else .45
		light.shadow_enabled = spec[3]
		if spec[3]:
			key_light = light
			light.directional_shadow_mode = DirectionalLight.SHADOW_ORTHOGONAL
			light.directional_shadow_max_distance = 26
			light.directional_shadow_normal_bias = 1.4
			light.shadow_bias = .04
			light.shadow_color = Color("4a3d39")
			light.directional_shadow_blend_splits = false
	reset_camera(true)

func build_plinth(bounds):
	# Rounded graphite base under the cut plane, like the classroom bust stand.
	if plinth != null: plinth.queue_free()
	var top = bounds.position.y + .01
	var h = .32
	var half = Vector2(bounds.size.x*.5+.14, bounds.size.z*.5+.16)
	var centre = Vector2(bounds.position.x+bounds.size.x*.5, bounds.position.z+bounds.size.z*.5)
	var radius = min(.55, min(half.x,half.y)*.6)
	var outline = PoolVector2Array()
	var steps = 10
	for corner in range(4):
		var cx = (half.x-radius)*(1 if corner in [0,3] else -1)
		var cz = (half.y-radius)*(1 if corner in [0,1] else -1)
		for i in range(steps+1):
			var a = PI*.5*corner + PI*.5*i/steps
			outline.append(centre+Vector2(cx+cos(a)*radius,cz+sin(a)*radius))
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.add_smooth_group(false)
	var n = outline.size()
	var bevel = .035
	var cen = Vector3(centre.x,top,centre.y)
	for i in range(n):
		var a = outline[i]
		var b = outline[(i+1)%n]
		var ai = centre+(a-centre).normalized()*((a-centre).length()-bevel)
		var bi = centre+(b-centre).normalized()*((b-centre).length()-bevel)
		st.add_normal(Vector3.UP)
		st.add_vertex(cen)
		st.add_vertex(Vector3(bi.x,top,bi.y))
		st.add_vertex(Vector3(ai.x,top,ai.y))
		var out_a = Vector3(a.x-centre.x,0,a.y-centre.y).normalized()
		var out_b = Vector3(b.x-centre.x,0,b.y-centre.y).normalized()
		var na = (out_a+Vector3.UP).normalized()
		var nb = (out_b+Vector3.UP).normalized()
		quad(st,Vector3(ai.x,top,ai.y),Vector3(bi.x,top,bi.y),Vector3(b.x,top-bevel,b.y),Vector3(a.x,top-bevel,a.y),na,nb)
		quad(st,Vector3(a.x,top-bevel,a.y),Vector3(b.x,top-bevel,b.y),Vector3(b.x,top-h,b.y),Vector3(a.x,top-h,a.y),out_a,out_b)
	var mesh = st.commit()
	plinth = MeshInstance.new()
	plinth.mesh = mesh
	var m = SpatialMaterial.new()
	m.params_cull_mode = SpatialMaterial.CULL_DISABLED
	m.albedo_color = Color("2c2f34")
	m.roughness = .55
	m.metallic_specular = .35
	plinth.material_override = m
	plinth.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	world.add_child(plinth)

func quad(st,a,b,c,d,na,nb):
	for v in [[a,na],[b,nb],[c,nb],[a,na],[c,nb],[d,na]]:
		st.add_normal(v[1])
		st.add_vertex(v[0])

# UI

func build_ui():
	overlay = Control.new()
	overlay.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.connect("draw",self,"draw_overlay")
	add_child(overlay)
	# Header: name, layer sets as tabs, settings.
	window_frame = Panel.new()
	window_frame.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	window_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window_frame.add_stylebox_override("panel",flat(Color(0,0,0,0),[1,1,1,1],Color(1,1,1,.14)))
	header_panel = floating(self,0,0,0,HEADER,[0,0,1,0],flat(PANEL,[0,0,0,1]))
	var header = header_panel
	var hrow = HBoxContainer.new()
	hrow.add_constant_override("separation",0)
	header.add_child(hrow)
	hrow.add_child(spacer_w(16))
	var logo = TextureRect.new()
	logo.texture = load("res://brand/icon.svg")
	logo.expand = true
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.rect_min_size = Vector2(24,24)
	logo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hrow.add_child(logo)
	hrow.add_child(spacer_w(10))
	var brand = label("OroCranium",16,Color("eef0f2"))
	brand.valign = Label.VALIGN_CENTER
	brand.size_flags_vertical = Control.SIZE_FILL
	hrow.add_child(brand)
	hrow.add_child(spacer_w(SIDEBAR-150))
	for p in PRESETS:
		var b = header_tab(hrow,p[1],"preset",[p[0]])
		preset_buttons[p[0]] = b
	var hfill = Control.new()
	hfill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hfill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hrow.add_child(hfill)
	if GREETING != "":
		var greeting = label(GREETING,13,Color("e9cf9f"))
		greeting.valign = Label.VALIGN_CENTER
		greeting.size_flags_vertical = Control.SIZE_FILL
		hrow.add_child(greeting)
		hrow.add_child(spacer_w(16))
	header_tab(hrow,"Настройки","open_settings",[]).toggle_mode = false
	hrow.add_child(spacer_w(6))
	window_button(hrow,"minimize","window_minimize")
	maximize_button = window_button(hrow,"maximize","window_toggle_maximize")
	window_button(hrow,"close","window_close")
	header.connect("gui_input",self,"header_input")
	# Status bar
	status_panel = floating(self,0,-STATUS,0,0,[0,1,1,1],flat(PANEL,[0,1,0,0]))
	var srow = HBoxContainer.new()
	status_panel.add_child(srow)
	srow.add_child(spacer_w(14))
	status_label = label("Голова и шея",12,MUTED)
	status_label.valign = Label.VALIGN_CENTER
	status_label.size_flags_vertical = Control.SIZE_FILL
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srow.add_child(status_label)
	var keys = label("ЛКМ — вращение    ПКМ — сдвиг    колесо — масштаб    R — исходный вид",12,Color("6f757b"))
	keys.valign = Label.VALIGN_CENTER
	keys.size_flags_vertical = Control.SIZE_FILL
	srow.add_child(keys)
	srow.add_child(spacer_w(14))
	# Sidebar with layers, search, dental views and self-test
	sidebar_panel = floating(self,0,HEADER,SIDEBAR,-STATUS,[0,0,0,1],flat(PANEL,[0,0,1,0]))
	var left = sidebar_panel
	var lm = MarginContainer.new()
	for edge in ["left","right"]: lm.add_constant_override("margin_"+edge,12)
	lm.add_constant_override("margin_top",6)
	lm.add_constant_override("margin_bottom",10)
	left.add_child(lm)
	tabs = TabContainer.new()
	tabs.tab_align = TabContainer.ALIGN_LEFT
	tabs.add_font_override("font",font(13))
	lm.add_child(tabs)
	var layers = VBoxContainer.new()
	layers.name = "Слои"
	layers.add_constant_override("separation",2)
	tabs.add_child(layers)
	layers.add_child(spacer_px(6))
	var heading = HBoxContainer.new()
	layers.add_child(heading)
	var h1 = label("Слой",12,MUTED)
	h1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(spacer_w(24))
	heading.add_child(h1)
	var h2 = label("Прозрачность",12,MUTED)
	h2.rect_min_size.x = 120*ui_scale
	heading.add_child(h2)
	heading.add_child(spacer_w(30*ui_scale))
	var lscroll = ScrollContainer.new()
	lscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lscroll.scroll_horizontal_enabled = false
	layers.add_child(lscroll)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_constant_override("separation",0)
	lscroll.add_child(list)
	for s in SYSTEMS:
		list.add_child(layer_row(s))
	var lfoot = HBoxContainer.new()
	lfoot.add_constant_override("separation",6)
	layers.add_child(lfoot)
	var b1 = button(lfoot,"Показать всё","restore_all")
	b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b2 = button(lfoot,"Непрозрачно","reset_opacity")
	b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var structures = VBoxContainer.new()
	structures.name = "Поиск"
	structures.add_constant_override("separation",10)
	tabs.add_child(structures)
	var spacer2 = Control.new()
	spacer2.rect_min_size.y = 2
	structures.add_child(spacer2)
	search = LineEdit.new()
	search.placeholder_text = "Поиск: рус., лат. или англ."
	search.placeholder_alpha = .45
	search.rect_min_size.y = 38
	search.clear_button_enabled = true
	search.connect("text_changed",self,"refresh_tree")
	structures.add_child(search)
	tree = Tree.new()
	tree.hide_root = true
	tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree.add_font_override("font",font(13))
	tree.connect("item_selected",self,"tree_selected")
	tree.connect("item_activated",self,"focus_selected")
	structures.add_child(tree)

	var dental = VBoxContainer.new()
	dental.name = "Стоматология"
	dental.add_constant_override("separation",8)
	tabs.add_child(dental)
	dental.add_child(spacer_px(6))
	dental.add_child(label("Виды с подписями",12,MUTED))
	for i in range(DENTAL_VIEWS.size()):
		var v = DENTAL_VIEWS[i]
		var b = Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.rect_min_size.y = int(56*ui_scale*text_scale)
		b.connect("pressed",self,"apply_dental",[i])
		b.add_stylebox_override("normal",box(Color(1,1,1,.03),4,Color(1,1,1,.06),12))
		b.add_stylebox_override("hover",box(Color(1,1,1,.06),4,Color(1,1,1,.10),12))
		b.add_stylebox_override("pressed",box(Color(ACCENT.r,ACCENT.g,ACCENT.b,.12),4,Color(ACCENT.r,ACCENT.g,ACCENT.b,.6),12))
		dental.add_child(b)
		var inner = VBoxContainer.new()
		inner.set_anchors_and_margins_preset(Control.PRESET_WIDE)
		inner.margin_left = 12
		inner.margin_right = -12
		inner.margin_top = 7
		inner.add_constant_override("separation",2)
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(inner)
		inner.add_child(label(v.title,14,Color("eceef0")))
		var sub = label(v.sub,12,Color("9aa3aa"))
		sub.autowrap = true
		sub.rect_min_size.x = 290
		inner.add_child(sub)
		dental_buttons.append(b)
	var clear_pins = button(dental,"Убрать подписи","clear_dental")
	clear_pins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_specimen_ui(dental)

	build_quiz_tab()
	# Bottom toolbar
	var half = 236*ui_scale
	view_bar = floating(self,-half+SIDEBAR/2,HEADER+10*ui_scale,half+SIDEBAR/2,HEADER+46*ui_scale,[.5,0,.5,0],box(Color(.094,.102,.114,.94),4,Color(1,1,1,.08),3))
	var brow = HBoxContainer.new()
	brow.add_constant_override("separation",2)
	view_bar.add_child(brow)
	call_deferred("fit_view_bar")
	for v in [["Спереди","view",["front"]],["Слева","view",["left"]],["Справа","view",["right"]],["Сзади","view",["back"]],["Сверху","view",["top"]]]:
		toolbar_button(brow,v[0],v[1],v[2])
	var sep = ColorRect.new()
	sep.color = Color(1,1,1,.1)
	sep.rect_min_size = Vector2(1,22)
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brow.add_child(sep)
	side_button = toolbar_button(brow,"Обе стороны","toggle_side",[])
	labels_button = toolbar_button(brow,"Подписи","toggle_auto_labels",[])
	labels_button.toggle_mode = true
	labels_button.hint_tooltip = "Подписать видимые структуры (L)"
	toolbar_button(brow,"Сброс","reset_camera",[]).hint_tooltip = "Исходный вид (R)"
	# Selection card, right
	card = floating(self,-INSPECTOR,HEADER,0,0,[1,0,1,0],flat(PANEL,[1,0,0,1]))
	var cm = MarginContainer.new()
	for edge in ["left","right","top","bottom"]: cm.add_constant_override("margin_"+edge,18)
	card.add_child(cm)
	var cc = VBoxContainer.new()
	cc.add_constant_override("separation",6)
	cm.add_child(cc)
	var head = HBoxContainer.new()
	cc.add_child(head)
	card_system = label("Мышцы",12,MUTED)
	card_system.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(card_system)
	var close = button(head,"×","deselect",[],30)
	close.rect_min_size = Vector2(28,24)
	close.add_stylebox_override("normal",box(Color(0,0,0,0),3,Color(0,0,0,0),4))
	card_title = label("",19,Color("f1f3f4"))
	card_title.autowrap = true
	card_title.rect_min_size.x = INSPECTOR-50
	cc.add_child(card_title)
	card_latin = label("",15,Color("aab3b9"))
	card_latin.autowrap = true
	card_latin.rect_min_size.x = INSPECTOR-50
	cc.add_child(card_latin)
	card_side = label("",12,MUTED)
	cc.add_child(card_side)
	var gap = Control.new()
	gap.rect_min_size.y = 8
	cc.add_child(gap)
	var grid = GridContainer.new()
	grid.columns = 2
	grid.add_constant_override("hseparation",6)
	grid.add_constant_override("vseparation",6)
	cc.add_child(grid)
	for a in [["Приблизить","focus_selected"],["Только это","isolate_selected"],["Скрыть","hide_selected"],["Сквозь ткани","toggle_xray"]]:
		var cb = button(grid,a[0],a[1])
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if a[1] == "toggle_xray":
			cb.toggle_mode = true
			card_xray = cb
	card.hide()
	# Help line and toast
	toast = label("",13,INK)
	toast.anchor_left = .5
	toast.anchor_right = .5
	toast.anchor_top = 1
	toast.anchor_bottom = 1
	toast.margin_left = -300+SIDEBAR/2
	toast.margin_right = 300+SIDEBAR/2
	toast.margin_top = -STATUS-80
	toast.align = Label.ALIGN_CENTER
	toast.visible = false
	add_child(toast)
	# Loader
	loader = floating(self,-170+SIDEBAR/2,-30,170+SIDEBAR/2,30,[.5,.5,.5,.5],box(PANEL_2,4,LINE,16))
	loader_label = label("Подготовка модели…",14,INK)
	loader_label.align = Label.ALIGN_CENTER
	loader.add_child(loader_label)
	build_settings()
	call_deferred("apply_layout")
	labels_button.pressed = auto_labels
	add_child(window_frame)
	call_deferred("update_maximize_icon")

func toolbar_button(parent,text,method,args):
	var b = button(parent,text,method,args,0)
	b.rect_min_size.y = 30
	b.add_stylebox_override("normal",box(Color(0,0,0,0),3,Color(0,0,0,0),10))
	b.add_stylebox_override("hover",box(Color(1,1,1,.07),3,Color(0,0,0,0),10))
	b.add_stylebox_override("pressed",box(Color(1,1,1,.1),3,Color(0,0,0,0),10))
	b.add_font_override("font",font(12))
	return b

func header_tab(parent,text,method,args):
	# Flat header tab; the active one gets an accent underline.
	var b = button(parent,text,method,args,0)
	b.toggle_mode = true
	b.rect_min_size.y = HEADER
	b.add_font_override("font",font(13))
	var normal = flat(Color(0,0,0,0))
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	b.add_stylebox_override("normal",normal)
	var hover = flat(Color(1,1,1,.04))
	hover.content_margin_left = 14
	hover.content_margin_right = 14
	b.add_stylebox_override("hover",hover)
	var on = flat(Color(1,1,1,.035),[0,0,0,2],ACCENT)
	on.content_margin_left = 14
	on.content_margin_right = 14
	b.add_stylebox_override("pressed",on)
	b.add_color_override("font_color_pressed",Color("f3f4f5"))
	return b

func window_icon(kind,color):
	# 12 px line icons for the custom title buttons.
	var n = 12
	var image = Image.new()
	image.create(n,n,false,Image.FORMAT_RGBA8)
	image.lock()
	for i in range(n):
		match kind:
			"minimize":
				image.set_pixel(i,6,color)
			"maximize":
				if i >= 1 and i <= n-2:
					image.set_pixel(i,1,color)
					image.set_pixel(i,n-2,color)
					image.set_pixel(1,i,color)
					image.set_pixel(n-2,i,color)
			"restore":
				if i >= 2:
					image.set_pixel(i-2,3,color)
					image.set_pixel(i-2,n-1,color)
					image.set_pixel(0,i,color)
					image.set_pixel(n-3,i,color)
				if i <= n-3:
					image.set_pixel(i+2,0,color)
					image.set_pixel(n-1,i,color)
			"close":
				image.set_pixel(i,i,color)
				image.set_pixel(n-1-i,i,color)
	image.unlock()
	var texture = ImageTexture.new()
	texture.create_from_image(image,0)
	return texture

func window_button(parent,kind,method):
	var b = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	# Godot 3 draws a button icon at the left edge; a centred child keeps the glyph in the middle.
	var glyph = TextureRect.new()
	glyph.texture = window_icon(kind,Color("c9cdd1"))
	glyph.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	glyph.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(glyph)
	b.rect_min_size = Vector2(46*ui_scale,HEADER)
	b.size_flags_vertical = Control.SIZE_FILL
	b.connect("pressed",self,method)
	var normal = flat(Color(0,0,0,0))
	b.add_stylebox_override("normal",normal)
	b.add_stylebox_override("pressed",flat(Color(1,1,1,.12)))
	b.add_stylebox_override("hover",flat(Color("c42b1c") if kind == "close" else Color(1,1,1,.07)))
	b.set_meta("kind",kind)
	parent.add_child(b)
	return b

func window_minimize(): OS.window_minimized = true
func window_close(): get_tree().quit()
func window_toggle_maximize():
	OS.window_maximized = not OS.window_maximized
	# The button stays under the cursor while the window changes size; drop its hover state.
	if maximize_button != null:
		maximize_button.disabled = true
		maximize_button.set_deferred("disabled",false)
	call_deferred("update_maximize_icon")
func update_maximize_icon():
	if window_frame != null: window_frame.visible = not OS.window_maximized and not shots_mode and not test_mode
	if maximize_button != null:
		maximize_button.get_child(0).texture = window_icon("restore" if OS.window_maximized else "maximize",Color("c9cdd1"))

func header_input(event):
	# The header doubles as the title bar: drag to move, double-click to maximise.
	if event is InputEventMouseButton and event.button_index == BUTTON_LEFT:
		if event.pressed and event.doubleclick:
			frame_drag = false
			window_toggle_maximize()
		elif event.pressed:
			frame_drag = true
			frame_offset = event.global_position
		else:
			frame_drag = false
	elif event is InputEventMouseMotion and frame_drag:
		if OS.window_maximized:
			# Pull the window out of the maximised state under the cursor.
			var ratio = event.global_position.x/max(1.0,get_viewport_rect().size.x)
			OS.window_maximized = false
			update_maximize_icon()
			frame_offset = Vector2(OS.window_size.x*ratio,frame_offset.y)
		OS.window_position += event.global_position-frame_offset

func frame_input(event):
	# Resize the borderless window by its edges.
	if window_frame != null and not shots_mode and not test_mode and window_frame.visible == OS.window_maximized: update_maximize_icon()
	if OS.window_maximized or OS.window_fullscreen or shots_mode or test_mode: return false
	var size = get_viewport_rect().size
	if event is InputEventMouseMotion and not resizing:
		var p = event.position
		var edge = 6
		resize_dir = Vector2(-1 if p.x < edge else 1 if p.x > size.x-edge else 0, -1 if p.y < edge else 1 if p.y > size.y-edge else 0)
		var shapes = {Vector2(-1,0):Control.CURSOR_HSIZE,Vector2(1,0):Control.CURSOR_HSIZE,Vector2(0,-1):Control.CURSOR_VSIZE,Vector2(0,1):Control.CURSOR_VSIZE,
			Vector2(-1,-1):Control.CURSOR_FDIAGSIZE,Vector2(1,1):Control.CURSOR_FDIAGSIZE,Vector2(1,-1):Control.CURSOR_BDIAGSIZE,Vector2(-1,1):Control.CURSOR_BDIAGSIZE}
		Input.set_default_cursor_shape(shapes.get(resize_dir,Control.CURSOR_ARROW))
		return false
	if event is InputEventMouseButton and event.button_index == BUTTON_LEFT:
		if event.pressed and resize_dir != Vector2.ZERO:
			resizing = true
			resize_start = [OS.window_position+event.position,OS.window_position,OS.window_size]
			return true
		if not event.pressed and resizing:
			resizing = false
			return true
	if event is InputEventMouseMotion and resizing:
		var delta = OS.window_position+event.position-resize_start[0]
		var minimum = Vector2(1100,720)
		var pos = resize_start[1]
		var sz = resize_start[2]
		if resize_dir.x > 0: sz.x = max(minimum.x,resize_start[2].x+delta.x)
		if resize_dir.y > 0: sz.y = max(minimum.y,resize_start[2].y+delta.y)
		if resize_dir.x < 0:
			sz.x = max(minimum.x,resize_start[2].x-delta.x)
			pos.x = resize_start[1].x+resize_start[2].x-sz.x
		if resize_dir.y < 0:
			sz.y = max(minimum.y,resize_start[2].y-delta.y)
			pos.y = resize_start[1].y+resize_start[2].y-sz.y
		OS.window_position = pos
		OS.window_size = sz
		return true
	return false

func spacer_w(w):
	var c = Control.new()
	c.rect_min_size.x = w
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func layer_row(system):
	var line = HBoxContainer.new()
	line.add_constant_override("separation",8)
	line.rect_min_size.y = 32
	var swatch = Panel.new()
	swatch.rect_min_size = Vector2(10,10)
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	swatch.add_stylebox_override("panel",box(Color(SWATCH[system]),2,Color(0,0,0,0),0))
	swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(spacer_w(6))
	line.add_child(swatch)
	var name_label = label(TITLES[system],13,Color("dfe3e6"))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.valign = Label.VALIGN_CENTER
	name_label.size_flags_vertical = Control.SIZE_FILL
	line.add_child(name_label)
	var count = label("",12,Color("6b7177"))
	var slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = 1
	slider.step = .01
	slider.value = 0
	slider.focus_mode = Control.FOCUS_NONE
	slider.rect_min_size = Vector2(84,16)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.connect("value_changed",self,"layer_transparency",[system])
	line.add_child(slider)
	var pct = label("0%",12,Color("8b9197"))
	pct.rect_min_size.x = 38*ui_scale
	pct.align = Label.ALIGN_RIGHT
	pct.valign = Label.VALIGN_CENTER
	pct.size_flags_vertical = Control.SIZE_FILL
	line.add_child(pct)
	var toggle = CheckBox.new()
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.hint_tooltip = "Показать слой"
	toggle.connect("toggled",self,"layer_toggled",[system])
	line.add_child(toggle)
	layer_rows[system] = {"toggle":toggle,"slider":slider,"count":count,"name":name_label,"pct":pct}
	return line

func sync_layer_rows():
	for s in SYSTEMS:
		if not layer_rows.has(s): continue
		var r = layer_rows[s]
		r.toggle.set_block_signals(true)
		r.toggle.pressed = visible_system.get(s,false)
		r.toggle.set_block_signals(false)
		r.slider.set_block_signals(true)
		r.slider.value = 1.0-opacity.get(s,1.0)
		r.slider.set_block_signals(false)
		r.pct.text = str(int(round((1.0-opacity.get(s,1.0))*100)))+"%"
		r.slider.modulate.a = 1.0 if visible_system.get(s,false) else .3
		r.pct.modulate.a = 1.0 if visible_system.get(s,false) else .4
		r.name.add_color_override("font_color",Color("e6eaed") if visible_system.get(s,false) else Color("7d878e"))
	for p in preset_buttons:
		preset_buttons[p].pressed = p == current_preset

func build_settings():
	settings = WindowDialog.new()
	settings.window_title = "Настройки"
	settings.rect_min_size = settings_size()
	add_child(settings)
	settings_tabs = TabContainer.new()
	settings_tabs.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	settings_tabs.margin_left = 22
	settings_tabs.margin_right = -22
	settings_tabs.margin_top = 8
	settings_tabs.margin_bottom = -20
	settings_tabs.tab_align = TabContainer.ALIGN_LEFT
	settings.add_child(settings_tabs)
	var display = VBoxContainer.new()
	display.name = "Изображение"
	display.add_constant_override("separation",14)
	settings_tabs.add_child(display)
	display.add_child(spacer_px(6))
	display.add_child(label("Качество",13,MUTED))
	var quality_option = OptionButton.new()
	for name_text in ["Экономное — для слабых компьютеров","Стандартное","Высокое — сглаживание и мягкие тени"]:
		quality_option.add_item(name_text)
	quality_option.select(quality)
	quality_option.connect("item_selected",self,"change_quality")
	display.add_child(quality_option)
	display.add_child(label("Размер текста",13,MUTED))
	var text_option = OptionButton.new()
	for name_text in ["Обычный","Крупнее","Крупный"]:
		text_option.add_item(name_text)
	text_option.select(text_scale_index)
	text_option.connect("item_selected",self,"set_text_scale")
	display.add_child(text_option)
	display.add_child(setting_check("Ортографическая камера (без перспективы)",orthographic,"change_orthographic"))
	display.add_child(setting_check("Подпись с линией к выбранной структуре",show_leader,"change_leader"))
	auto_labels_check = setting_check("Подписи видимых структур на модели",auto_labels,"change_auto_labels")
	display.add_child(auto_labels_check)
	display.add_child(setting_check("Светлый фон",light_background,"change_background"))
	var controls = VBoxContainer.new()
	controls.name = "Управление"
	controls.add_constant_override("separation",12)
	settings_tabs.add_child(controls)
	controls.add_child(spacer_px(6))
	controls.add_child(label("Левая кнопка — свободное вращение вокруг любой оси\nПравая или средняя кнопка — сдвиг   ·   колесо — масштаб\nЩелчок — выбор   ·   двойной щелчок — приблизить\nR — исходный вид   ·   H — скрыть   ·   I — только выбранное\nX — сквозь ткани   ·   Esc — снять выбор   ·   F — приблизить",13,Color("c3cace")))
	controls.add_child(spacer_px(6))
	controls.add_child(label("Чувствительность вращения",13,MUTED))
	var slider = HSlider.new()
	slider.min_value = .4
	slider.max_value = 2
	slider.step = .05
	slider.value = sensitivity
	slider.connect("value_changed",self,"change_sensitivity")
	controls.add_child(slider)
	var about = VBoxContainer.new()
	about.name = "О программе"
	about.add_constant_override("separation",8)
	settings_tabs.add_child(about)
	about.add_child(spacer_px(10))
	about.add_child(label("OroCranium",28,Color("f4f6f8")))
	about.add_child(label("Атлас анатомии головы и шеи для стоматологии  ·  версия "+VERSION,13,MUTED))
	about.add_child(spacer_px(14))
	about.add_child(label("Автор приложения",12,MUTED))
	var author_row = HBoxContainer.new()
	author_row.add_constant_override("separation",int(10*ui_scale))
	about.add_child(author_row)
	var mark = TextureButton.new()
	mark.texture_normal = load("res://brand/github.svg")
	mark.expand = true
	mark.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	mark.rect_min_size = Vector2(26,26)*ui_scale*text_scale
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mark.hint_tooltip = AUTHOR_URL
	mark.focus_mode = Control.FOCUS_NONE
	mark.connect("pressed",OS,"shell_open",[AUTHOR_URL])
	author_row.add_child(mark)
	var nick = LinkButton.new()
	nick.text = AUTHOR
	nick.underline = LinkButton.UNDERLINE_MODE_ON_HOVER
	nick.focus_mode = Control.FOCUS_NONE
	nick.add_font_override("font",font(20))
	nick.add_color_override("font_color",INK)
	nick.add_color_override("font_color_hover",ACCENT)
	nick.add_color_override("font_color_pressed",ACCENT)
	nick.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	nick.hint_tooltip = AUTHOR_URL
	nick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nick.connect("pressed",OS,"shell_open",[AUTHOR_URL])
	author_row.add_child(nick)
	if GREETING != "":
		about.add_child(spacer_px(10))
		about.add_child(label(GREETING,15,Color("9be3f2")))
	about.add_child(spacer_px(10))
	var note = label("Работает без интернета. Анатомическая геометрия основана на открытых\nмоделях Z-Anatomy / BodyParts3D; лимфатические сосуды — University of Dundee\n(CC BY-NC-SA 4.0). Источники и лицензии — в README.\nРусские подписи — черновик, проходят проверку преподавателем.",12,MUTED)
	about.add_child(note)

func spacer_px(h):
	var c = Control.new()
	c.rect_min_size.y = h
	return c

func setting_check(text,value,method):
	var c = CheckBox.new()
	c.text = "  "+text
	c.pressed = value
	c.focus_mode = Control.FOCUS_NONE
	c.connect("toggled",self,method)
	return c

# loading

func start():
	var file = File.new()
	if file.open("res://assets/catalog.json",File.READ) != OK:
		loader_label.text = "Каталог модели не найден"
		return
	catalog = parse_json(file.get_as_text())
	file.close()
	for rec in catalog:
		records[rec.id] = rec
		looks[rec.id] = look_for(rec)
	for s in SYSTEMS:
		visible_system[s] = false
		opacity[s] = 1.0
		var n = 0
		for rec in catalog:
			if rec.system == s: n += 1
		layer_rows[s].name.hint_tooltip = TITLES[s]+": "+str(n)+" структур"
		layer_rows[s].name.mouse_filter = Control.MOUSE_FILTER_STOP
	refresh_tree("")
	busy = true
	quiz_pool_label.text = ""
	var started = OS.get_ticks_msec()
	for s in ["bones","teeth","cartilage","muscles","fascia","organs","surface"]:
		loader_label.text = "Загрузка: "+TITLES[s].to_lower()+"…"
		yield(get_tree(),"idle_frame")
		yield(get_tree(),"idle_frame")
		ensure_system(s)
	var bounds = null
	for sid in meshes:
		if records[sid].system in ["surface","bones","muscles"]:
			var b = meshes[sid].get_transformed_aabb()
			bounds = b if bounds == null else bounds.merge(b)
	if bounds != null: build_plinth(bounds)
	busy = false
	print("startup load ms=",OS.get_ticks_msec()-started)
	loader.hide()
	call_deferred("quiz_update_pool")
	preset("muscles")
	if test_mode or shots_mode:
		for s in SYSTEMS: ensure_system(s)
		update_visibility()
		run_automation()

func ensure_system(system):
	if loaded.has(system): return
	var resource = load("res://assets/"+system+".glb")
	if resource == null:
		push_error("Missing system: "+system)
		return
	var instance = resource.instance()
	world.add_child(instance)
	register_meshes(instance)
	loaded[system] = true

func register_meshes(node):
	if node is MeshInstance and records.has(str(node.name)):
		var sid = str(node.name)
		var rec = records[sid]
		meshes[sid] = node
		node.material_override = material(looks[sid],rec.system)
		node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_ON if rec.system in ["surface","bones","muscles","fascia"] else GeometryInstance.SHADOW_CASTING_SETTING_OFF
		node.create_trimesh_collision()
		for child in node.get_children():
			if child is StaticBody:
				child.set_meta("sid",sid)
				bodies[sid] = child
		node.visible = false
	for child in node.get_children(): register_meshes(child)

# tree

func fdi(rec):
	# FDI two-digit tooth number: quadrant (1-4) and position from the midline (1-7).
	if rec.system != "teeth": return ""
	var e = rec.english.to_lower()
	var upper = e.begins_with("upper")
	var q = (1 if rec.side == "r" else 2) if upper else (4 if rec.side == "r" else 3)
	for i in range(TEETH_ORDER.size()):
		if TEETH_ORDER[i] in e: return str(q)+str(i+1)
	return ""

func display_name(rec):
	var name_text = rec.ru if rec.ru != "" else rec.english
	if fdi(rec) != "": name_text = fdi(rec)+" · "+name_text
	if rec.side == "l": name_text += " (лев.)"
	elif rec.side == "r": name_text += " (прав.)"
	return name_text

func refresh_tree(query=""):
	if tree == null: return
	var collapsed = {}
	var root_item = tree.get_root()
	if root_item != null:
		var g = root_item.get_children()
		while g != null:
			collapsed[g.get_metadata(0).system] = g.collapsed
			g = g.get_next()
	tree.clear()
	var root = tree.create_item()
	query = str(query).to_lower().strip_edges()
	for s in SYSTEMS:
		var matching = []
		for rec in catalog:
			if rec.system != s: continue
			if query != "" and not query in (rec.ru+" "+rec.latin+" "+rec.english).to_lower(): continue
			matching.append(rec)
		if matching.empty(): continue
		matching.sort_custom(self,"sort_records")
		var group = tree.create_item(root)
		group.set_text(0,TITLES[s]+"   "+str(matching.size()))
		group.set_metadata(0,{"system":s})
		group.set_selectable(0,false)
		group.set_custom_color(0,Color(SWATCH[s]).linear_interpolate(Color("ffffff"),.35))
		group.collapsed = collapsed.get(s,true) if query == "" else false
		for rec in matching:
			var item = tree.create_item(group)
			item.set_text(0,display_name(rec))
			item.set_metadata(0,{"sid":rec.id})
			item.set_tooltip(0,display_name(rec)+("\n"+rec.latin if rec.latin != "" else ""))
			if hidden.has(rec.id): item.set_custom_color(0,Color("6a737a"))
			if rec.id == selected: item.select(0)

func sort_records(a,b): return display_name(a).to_lower() < display_name(b).to_lower()

func tree_selected():
	var item = tree.get_selected()
	if item == null: return
	var meta = item.get_metadata(0)
	if meta != null and meta.has("sid") and meta.sid != selected: select_structure(meta.sid,true)

# visibility and layers

func preset(which):
	if catalog.empty() or busy: return
	exit_specimen()
	if quiz_active:
		show_toast("Во время теста наборы слоёв недоступны — завершите тест")
		return
	clear_dental()
	current_preset = which
	isolated = ""
	hidden.clear()
	side_filter = "all"
	xray = false
	var show = []
	match which:
		"skin": show = ["surface","bones","teeth","organs"]
		"muscles": show = ["bones","cartilage","teeth","muscles","fascia","organs","surface"]
		"bust": show = ["bones","cartilage","teeth","muscles","fascia","organs","surface","arteries","veins","nerves"]
		"skull": show = ["bones","teeth","cartilage"]
		"vessels": show = ["bones","teeth","arteries","veins"]
		"nerves": show = ["bones","teeth","nerves"]
		_: show = SYSTEMS
	for s in SYSTEMS:
		visible_system[s] = s in show
		opacity[s] = 1.0
		if visible_system[s]: ensure_system(s)
	for rec in catalog:
		var e = rec.english.to_lower()
		if which == "muscles" and rec.system == "surface" and not rec.get("surface_default",false): hidden[rec.id] = true
		if which == "muscles" and rec.system == "fascia" and e != "epicranial aponeurosis": hidden[rec.id] = true
		if which == "bust":
			# Half dissection like the classroom bust: right half muscles, left half bare skull.
			if rec.system == "surface" and not rec.get("surface_default",false): hidden[rec.id] = true
			if rec.system == "fascia" and e != "epicranial aponeurosis": hidden[rec.id] = true
			if rec.system in ["muscles","fascia","surface","arteries","veins","nerves"] and rec.side == "l": hidden[rec.id] = true
			if rec.system in ["arteries","veins","nerves"] and rec.side == "": hidden[rec.id] = true
		if rec.system == "surface" and e in ["eyelashes","hairs of eyebrow"]: hidden[rec.id] = true
		if rec.get("overlay",false) and which in ["skin","all",""]: hidden[rec.id] = true
	refresh_materials()
	update_visibility()
	refresh_tree(search.text)
	sync_layer_rows()

func layer_toggled(on,system):
	exit_specimen()
	visible_system[system] = on
	if on:
		ensure_system(system)
		# Switching a layer on shows the whole layer, not a preset's partial selection.
		for rec in catalog:
			if rec.system != system: continue
			var e = rec.english.to_lower()
			if e in ["eyelashes","hairs of eyebrow"] or rec.get("overlay",false): hidden[rec.id] = true
			else: hidden.erase(rec.id)
	isolated = ""
	current_preset = ""
	update_visibility()
	sync_layer_rows()

func layer_transparency(value,system):
	layer_opacity(1.0-value,system)

func layer_opacity(value,system):
	opacity[system] = value
	if value > .01 and not visible_system[system]:
		visible_system[system] = true
		ensure_system(system)
	current_preset = ""
	refresh_materials()
	update_visibility()
	sync_layer_rows()

func reset_opacity():
	for s in SYSTEMS: opacity[s] = 1.0
	refresh_materials()
	update_visibility()
	sync_layer_rows()

func refresh_materials():
	for sid in meshes:
		var rec = records[sid]
		if quiz_marks.has(sid) and quiz_marks[sid] != "":
			meshes[sid].material_override = quiz_material(sid,quiz_marks[sid])
		elif sid == selected:
			meshes[sid].material_override = highlight_for(sid)
		elif (xray and selected != "") or ghost_ids.has(sid):
			meshes[sid].material_override = ghost_material
		else:
			meshes[sid].material_override = material(looks[sid],rec.system)

func highlight_for(sid):
	if highlight_material == null or highlight_material.get_meta("sid") != sid:
		highlight_material = make_material(looks[sid],false)
		highlight_material.set_meta("sid",sid)
	return highlight_material

func update_visibility():
	for sid in meshes:
		var rec = records[sid]
		var on = visible_system[rec.system] and not hidden.has(sid) and opacity[rec.system] > .01
		if isolated != "": on = sid == isolated
		if side_filter != "all" and rec.side != "" and rec.side != side_filter: on = false
		if sid == selected and isolated == "" and not hidden.has(sid): on = on or visible_system[rec.system]
		meshes[sid].visible = on
		var pickable = on and (sid == selected or not xray) and (opacity[rec.system] > .45 or isolated != "") and not ghost_ids.has(sid)
		if bodies.has(sid): bodies[sid].collision_layer = 1 if pickable else 0
	if specimen_active:
		for sid in meshes:
			meshes[sid].visible = false
			if bodies.has(sid): bodies[sid].collision_layer = 0
	var merged = null
	for sid in meshes:
		if meshes[sid].visible:
			var b = meshes[sid].get_transformed_aabb()
			merged = b if merged == null else merged.merge(b)
	if merged != null: visible_bounds = merged
	auto_dirty = true
	overlay.update()

func hide_selected():
	if selected == "": return
	var sid = selected
	deselect()
	hidden[sid] = true
	update_visibility()
	refresh_tree(search.text)
	show_toast("Структура скрыта  ·  «Показать всё» вернёт её")

func isolate_selected():
	if selected == "": return
	isolated = "" if isolated == selected else selected
	xray = false
	if card_xray: card_xray.pressed = false
	refresh_materials()
	update_visibility()
	if isolated != "": focus_selected()

func restore_all():
	hidden.clear()
	isolated = ""
	side_filter = "all"
	side_button.text = "Обе стороны"
	for s in SYSTEMS:
		if opacity[s] < .02: opacity[s] = 1.0
	refresh_materials()
	update_visibility()
	refresh_tree(search.text)
	sync_layer_rows()

func toggle_side():
	side_filter = "r" if side_filter == "all" else "l" if side_filter == "r" else "all"
	side_button.text = {"all":"Обе стороны","r":"Правая половина","l":"Левая половина"}[side_filter]
	update_visibility()

func toggle_xray():
	if selected == "":
		if card_xray: card_xray.pressed = false
		return
	xray = not xray
	if card_xray: card_xray.pressed = xray
	refresh_materials()
	update_visibility()

# selection

func select_structure(sid,from_tree=false,hit_position=null):
	if not records.has(sid): return
	var rec = records[sid]
	ensure_system(rec.system)
	if not meshes.has(sid): return
	var previous = selected
	selected = sid
	highlight_time = 0.0
	if from_tree:
		hidden.erase(sid)
		visible_system[rec.system] = true
		if opacity[rec.system] < .3: opacity[rec.system] = 1.0
		if isolated != "" and isolated != sid: isolated = ""
		if side_filter != "all" and rec.side != "" and rec.side != side_filter:
			side_filter = "all"
			side_button.text = "Обе стороны"
	if previous != "" and meshes.has(previous):
		meshes[previous].material_override = material(looks[previous],records[previous].system)
	clear_outlines()
	add_outline(sid,ACCENT)
	update_visibility()
	if hit_position != null:
		anchor_local = meshes[sid].global_transform.affine_inverse().xform(hit_position)
		anchor_visible = true
	else:
		choose_anchor(sid)
	if from_tree:
		xray = not anchor_visible
		if not anchor_visible:
			show_toast("Структура скрыта другими тканями — включён режим «сквозь ткани»")
	refresh_materials()
	update_visibility()
	card_system.text = TITLES[rec.system]
	card_system.add_color_override("font_color",Color(SWATCH[rec.system]).linear_interpolate(Color("ffffff"),.25))
	card_title.text = rec.ru if rec.ru != "" else rec.english
	card_latin.text = rec.latin if rec.latin != "" else rec.english
	card_side.text = {"l":"Левая сторона","r":"Правая сторона"}.get(rec.side,"Непарная структура")
	if card_xray: card_xray.pressed = xray
	card.show()
	card.rect_size = Vector2(INSPECTOR,0)
	sync_layer_rows()
	if not from_tree:
		var item = find_tree_item(sid)
		if item != null:
			tree.set_block_signals(true)
			item.get_parent().collapsed = false
			item.select(0)
			tree.scroll_to_item(item)
			tree.set_block_signals(false)

func find_tree_item(sid):
	var root = tree.get_root()
	if root == null: return null
	var g = root.get_children()
	while g != null:
		var c = g.get_children()
		while c != null:
			if c.get_metadata(0).sid == sid: return c
			c = c.get_next()
		g = g.get_next()
	return null

func ray(from,to,exclude=[]):
	return camera.get_world().direct_space_state.intersect_ray(from,to,exclude,1)

func point_visible(sid,point):
	var origin = camera.global_transform.origin
	if orthographic:
		origin = point+camera.global_transform.basis.z*40
	var hit = ray(origin,point+(point-origin).normalized()*.02)
	return not hit.empty() and hit.collider.has_meta("sid") and hit.collider.get_meta("sid") == sid

func choose_anchor(sid):
	var found = find_anchor(sid)
	anchor_local = found[0]
	anchor_visible = found[1]

func find_anchor(sid,hint=null):
	# Prefer the catalog anchor; otherwise the visible surface sample nearest the visible centroid
	# (or nearest the hint point). Returns [local point, visible].
	var anchor_local = Vector3.ZERO
	var anchor_visible = false
	var mesh = meshes[sid]
	var rec = records[sid]
	var body = bodies.get(sid)
	var was_layer = body.collision_layer if body != null else 0
	if body != null: body.collision_layer = 1
	var candidates = []
	if rec.has("anchor"): candidates.append(Vector3(rec.anchor[0],rec.anchor[1],rec.anchor[2]))
	candidates += surface_samples(sid,160)
	var visible_points = []
	for c in candidates:
		if point_visible(sid,mesh.global_transform.xform(c)): visible_points.append(c)
	if visible_points.empty():
		anchor_visible = false
		anchor_local = candidates[0] if rec.has("anchor") else mesh.get_aabb().position+mesh.get_aabb().size*.5
	else:
		anchor_visible = true
		var mean = Vector2.ZERO
		for p in visible_points: mean += camera.unproject_position(mesh.global_transform.xform(p))
		mean /= visible_points.size()
		var best = visible_points[0]
		var best_d = INF
		for p in visible_points:
			var d = camera.unproject_position(mesh.global_transform.xform(p)).distance_to(mean)
			if hint != null: d = mesh.global_transform.xform(p).distance_to(hint)
			if d < best_d:
				best_d = d
				best = p
		anchor_local = best
	if body != null: body.collision_layer = was_layer
	return [anchor_local,anchor_visible]

func deselect():
	if selected != "" and meshes.has(selected):
		meshes[selected].material_override = material(looks[selected],records[selected].system)
	selected = ""
	xray = false
	if isolated != "": isolated = ""
	if not quiz_active: clear_outlines()
	card.hide()
	tree.set_block_signals(true)
	var item = tree.get_selected()
	if item != null: item.deselect(0)
	tree.set_block_signals(false)
	refresh_materials()
	update_visibility()

func focus_selected():
	if selected == "": return
	var bounds = meshes[selected].get_transformed_aabb()
	target_goal = bounds.position+bounds.size*.5
	distance_goal = clamp(bounds.size.length()*2.6/tan(deg2rad(camera.fov*.5))*.18,1.6,12)

func pick(point):
	var origin = camera.project_ray_origin(point)
	var hit = ray(origin,origin+camera.project_ray_normal(point)*200)
	if not hit.empty() and hit.collider.has_meta("sid"):
		return [hit.collider.get_meta("sid"),hit.position]
	return null

# camera

func view(which):
	var yaw = {"front":0.0,"left":PI*.5,"right":-PI*.5,"back":PI,"top":0.0}[which]
	var pitch = -PI*.5+.001 if which == "top" else -.06
	orbit_goal = (Quat(Vector3.UP,yaw)*Quat(Vector3.RIGHT,pitch)).normalized()

func reset_camera(instant=false):
	target_goal = Vector3(0,.32,0)
	orbit_goal = (Quat(Vector3.UP,.42)*Quat(Vector3.RIGHT,-.10)).normalized()
	distance_goal = 13.5
	if instant:
		orbit = orbit_goal
		target = target_goal
		distance = distance_goal
		update_camera()

func update_camera():
	var basis = Basis(orbit)
	camera.projection = Camera.PROJECTION_ORTHOGONAL if orthographic else Camera.PROJECTION_PERSPECTIVE
	camera.size = distance*tan(deg2rad(camera.fov*.5))*2
	camera.global_transform = Transform(basis,target+basis.z*(distance if not orthographic else 40.0))
	# Centre the model in the area not covered by the left panel.
	var screen = get_viewport_rect().size
	# A specimen sits between the sidebar and its info card; the head only clears the sidebar.
	var right = INSPECTOR if specimen_active else 0
	if screen.y > 0: camera.h_offset = -((SIDEBAR-right)*.5)*camera.size/screen.y

func arcball(point):
	var size = get_viewport_rect().size
	var p = (point-size*.5)/min(size.x,size.y)*2
	var v = Vector3(p.x,-p.y,0)
	var radius = v.length_squared()
	if radius <= 1: v.z = sqrt(1-radius)
	else: v = v.normalized()
	return v

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.scancode:
			KEY_R: reset_camera()
			KEY_H: hide_selected()
			KEY_I: isolate_selected()
			KEY_X: toggle_xray()
			KEY_F: focus_selected()
			KEY_L: toggle_auto_labels()
			KEY_ESCAPE: deselect()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == BUTTON_WHEEL_UP:
			distance_goal = max(.8,distance_goal*.88)
			zoom_towards(event.position,.12)
		elif event.button_index == BUTTON_WHEEL_DOWN:
			distance_goal = min(30,distance_goal*1.12)
		elif event.button_index == BUTTON_LEFT:
			dragging = true
			drag_moved = false
			pressed_at = event.position
			previous_mouse = event.position
		elif event.button_index in [BUTTON_RIGHT,BUTTON_MIDDLE]:
			panning = true
			previous_mouse = event.position

func zoom_towards(point,amount):
	# Zoom slightly towards the cursor so the user can dive into a region.
	var hit = pick(point)
	if hit != null:
		target_goal = target_goal.linear_interpolate(hit[1],amount)

func _input(event):
	if frame_input(event):
		get_tree().set_input_as_handled()
		return
	if event is InputEventMouseMotion:
		mouse_position = event.position
		hover_dirty = true
		if dragging:
			if event.position.distance_to(pressed_at) > 3: drag_moved = true
			if drag_moved:
				var a = arcball(previous_mouse)
				var b = arcball(event.position)
				var axis = a.cross(b)
				if axis.length() > .00001:
					var angle = acos(clamp(a.dot(b),-1,1))*sensitivity*1.15
					orbit_goal = (orbit_goal*Quat(axis.normalized(),-angle)).normalized()
			previous_mouse = event.position
		elif panning:
			var scale_factor = distance*tan(deg2rad(camera.fov*.5))*2/get_viewport_rect().size.y
			var basis = Basis(orbit)
			target_goal += (-basis.x*event.relative.x+basis.y*event.relative.y)*scale_factor
	if event is InputEventMouseButton and not event.pressed:
		if event.button_index == BUTTON_LEFT and dragging:
			dragging = false
			if not drag_moved:
				if quiz_active:
					var answer = pick(event.position)
					if answer != null: quiz_click(answer[0])
					return
				for entry in pin_rects:
					if entry[0].has_point(event.position):
						select_structure(entry[1],true)
						return
				var now = OS.get_ticks_msec()
				var hit = pick(event.position)
				if hit != null:
					if hit[0] == selected and now-last_click_time < 380: focus_selected()
					else: select_structure(hit[0],false,hit[1])
				elif selected != "":
					deselect()
				last_click_time = now
		elif event.button_index in [BUTTON_RIGHT,BUTTON_MIDDLE]:
			panning = false

# per frame

func _process(delta):
	time += delta
	highlight_time += delta
	var k = 1.0-exp(-delta*14.0)
	if orbit.dot(orbit_goal) < 0: orbit_goal = -orbit_goal
	orbit = orbit.slerp(orbit_goal,k).normalized()
	target = target.linear_interpolate(target_goal,k)
	distance = lerp(distance,distance_goal,k)
	update_camera()
	if highlight_material != null and selected != "" and highlight_time < 3.0:
		var pulse = .55+.45*exp(-highlight_time*2.2)*abs(cos(highlight_time*5.0))
		highlight_material.set_shader_param("highlight_amount",pulse)
	if hover_dirty and not dragging and not panning and Engine.get_frames_drawn()%2 == 0:
		hover_dirty = false
		var over_ui = false
		for c in [header_panel,sidebar_panel,status_panel,card,specimen_card,view_bar,settings,loader]:
			if c != null and c.visible and c.get_global_rect().has_point(mouse_position): over_ui = true
		var h = null if over_ui else pick(mouse_position)
		var now_hovered = h[0] if h != null else ""
		if now_hovered != hovered: overlay_dirty = true
		hovered = now_hovered
	if not pins.empty() and Engine.get_frames_drawn()%12 == 0 and not dragging:
		for pin in pins:
			if meshes[pin.sid].visible and bodies.has(pin.sid):
				var body = bodies[pin.sid]
				var was = body.collision_layer
				body.collision_layer = 1
				pin.visible = point_visible(pin.sid,meshes[pin.sid].global_transform.xform(pin.local))
				body.collision_layer = was
	var right_now = INSPECTOR if (card.visible or (specimen_card != null and specimen_card.visible)) else 0
	if right_now != view_bar_right: fit_view_bar()
	if not outlines.empty():
		var w = distance*.0021
		for sid in outlines: outlines[sid].material_override.set_shader_param("width",w)
	var view_now = [orbit,target,distance]
	if last_view.empty() or orbit.dot(last_view[0]) < .99999 or target.distance_to(last_view[1]) > .002 or abs(distance-last_view[2]) > .002:
		settle_time = 0.0
		auto_dirty = true
		auto_job += 1
	else:
		settle_time += delta
	last_view = view_now
	if auto_dirty and settle_time > .3 and not dragging:
		auto_dirty = false
		compute_auto_labels()
	if not auto_pins.empty() and Engine.get_frames_drawn()%12 == 6 and not dragging:
		for pin in auto_pins:
			if meshes[pin.sid].visible and bodies.has(pin.sid):
				var body = bodies[pin.sid]
				var was = body.collision_layer
				body.collision_layer = 1
				var v = point_visible(pin.sid,meshes[pin.sid].global_transform.xform(pin.local))
				if v != pin.visible: overlay_dirty = true
				pin.visible = v
				body.collision_layer = was
	if specimen_active and specimen_spin.pressed and not dragging and not panning:
		orbit_goal = (Quat(Vector3.UP,delta*.25)*orbit_goal).normalized()
	if toast_time > 0:
		toast_time -= delta
		overlay_dirty = true
	if settle_time < .05 or overlay_dirty or highlight_time < 3.0:
		overlay_dirty = false
		overlay.update()

var visible_bounds = AABB()

func model_screen_rect():
	var r = null
	var bounds = focus_bounds if focus_bounds != null else visible_bounds
	for i in range(8):
		var corner = bounds.get_endpoint(i)
		if camera.is_position_behind(corner): continue
		var q = camera.unproject_position(corner)
		r = Rect2(q,Vector2.ZERO) if r == null else r.expand(q)
	if r == null: r = Rect2(get_viewport_rect().size*.5,Vector2.ZERO)
	# Corners of a box overestimate the silhouette; pull the frame in a little.
	return r.grow_individual(-r.size.x*.1,0,-r.size.x*.1,0)

func show_toast(text):
	toast.text = text
	toast_time = 3.5

# callout overlay

func leader_line(points,shadow,color,width,rect=null):
	# Separate segments: Godot 3 antialiased polylines break up on nearly straight joints.
	# A line that is almost level is made exactly level, otherwise thin lines show stair steps.
	if rect != null and points[0].y > rect.position.y+2 and points[0].y < rect.end.y-2:
		points[1].y = points[0].y
		points[2].y = points[0].y
	for i in range(points.size()-1):
		if points[i].distance_to(points[i+1]) < .5: continue
		overlay.draw_line(points[i],points[i+1],shadow,(width+2)*ui_scale,true)
	for i in range(points.size()-1):
		if points[i].distance_to(points[i+1]) < .5: continue
		overlay.draw_line(points[i],points[i+1],color,width*ui_scale,true)

func draw_quiz_pointer():
	# Line with an arrow head from a "?" plate to the structure; the name stays hidden.
	if not quiz_active or quiz_answered or quiz_pointer == null: return
	var sid = quiz_pointer.sid
	if not meshes.has(sid) or not meshes[sid].visible: return
	var w = meshes[sid].global_transform.xform(quiz_pointer.local)
	if camera.is_position_behind(w): return
	var p = camera.unproject_position(w)
	var screen = get_viewport_rect().size
	var f = font(15)
	var size = Vector2(44,34)*ui_scale*text_scale
	# The plate sits beside the whole visible model, not on top of it.
	var saved = focus_bounds
	focus_bounds = null
	var model = model_screen_rect()
	focus_bounds = saved
	var room_left = model.position.x-(SIDEBAR+16)
	var room_right = screen.x-16-model.end.x
	var side = -1.0 if room_left > room_right else 1.0
	var x = model.position.x-40*ui_scale-size.x if side < 0 else model.end.x+40*ui_scale
	x = clamp(x,SIDEBAR+16,screen.x-16-size.x)
	var rect = Rect2(Vector2(x,clamp(p.y-size.y*.5,HEADER+20,screen.y-STATUS-120)),size)
	var start = Vector2(rect.end.x if side < 0 else rect.position.x,rect.position.y+size.y*.5)
	var col = ACCENT
	leader_line([start,p,p],Color(0,0,0,.4),col,2.2)
	var dir = (p-start).normalized()
	var n = Vector2(-dir.y,dir.x)
	var head = 13*ui_scale
	var base = p-dir*(head+3)
	overlay.draw_colored_polygon(PoolVector2Array([p-dir*3,base+n*head*.5,base-n*head*.5]),col)
	overlay.draw_style_box(box(Color(.09,.1,.11,.96),3,col,0),rect)
	var q = "?"
	overlay.draw_string(f,rect.position+Vector2((size.x-f.get_string_size(q).x)*.5,(size.y-f.get_height())*.5+f.get_ascent()),q,Color(1,1,1))

func draw_toast():
	# Short notice on a solid plate just above the view toolbar.
	if toast_time <= 0 or toast.text == "": return
	var f = font(13)
	var a = clamp(toast_time*2,0,1)
	var pad = Vector2(14,7)*ui_scale*text_scale
	var size = f.get_string_size(toast.text)+pad*2
	var bar = view_bar.get_global_rect()
	var pos = Vector2(bar.position.x+bar.size.x*.5-size.x*.5,get_viewport_rect().size.y-STATUS-size.y-18*ui_scale)
	overlay.draw_style_box(box(Color(.12,.13,.145,.96*a),3,Color(1,1,1,.12*a),0),Rect2(pos,size))
	overlay.draw_string(f,pos+Vector2(pad.x,pad.y+f.get_ascent()),toast.text,Color(.93,.94,.95,a))

func draw_overlay():
	draw_toast()
	if hovered != "" and hovered != selected and records.has(hovered) and not dragging and not quiz_active:
		var rec = records[hovered]
		var text = display_name(rec)
		var f = font(13)
		var size = f.get_string_size(text)+Vector2(18,10)
		var pos = mouse_position+Vector2(16,18)
		pos.x = min(pos.x,get_viewport_rect().size.x-size.x-8)
		overlay.draw_style_box(box(Color(.1,.11,.12,.94),3,Color(1,1,1,.1),0),Rect2(pos,size))
		overlay.draw_string(f,pos+Vector2(9,5+f.get_ascent()),text,Color("e6eaed"))
	draw_pins()
	draw_quiz_pointer()
	if auto_labels_allowed() and pins.empty(): return
	if selected == "" or not show_leader or not meshes.has(selected) or not meshes[selected].visible: return
	for pin in pins:
		if pin.sid == selected: return
	var mesh = meshes[selected]
	var anchor = mesh.global_transform.xform(anchor_local)
	if camera.is_position_behind(anchor): return
	var p = camera.unproject_position(anchor)
	var rec = records[selected]
	var screen = get_viewport_rect().size
	var model = model_screen_rect()
	var side = 1.0 if p.x >= model.position.x+model.size.x*.5 else -1.0
	var title = rec.ru if rec.ru != "" else rec.english
	if rec.side != "": title += "  ·  "+("лев." if rec.side == "l" else "прав.")
	var sub = rec.latin
	var tf = font(15)
	var sf = font(12)
	var lines = wrap_text(title,tf,250)
	var tw = 0.0
	for line in lines: tw = max(tw,tf.get_string_size(line).x)
	var sw = sf.get_string_size(sub).x if sub != "" else 0.0
	var w = max(tw,sw)+28
	var lh = tf.get_height()
	var h = 14+lines.size()*lh+(sf.get_height()+2 if sub != "" else 0)
	var ly = clamp(p.y-h*.5,96,screen.y-h-96)
	var left_limit = SIDEBAR+16.0
	var right_limit = screen.x-20.0
	if card.visible and ly < card.get_global_rect().end.y+12: right_limit = card.get_global_rect().position.x-16
	var lx = model.end.x+30 if side > 0 else model.position.x-30-w
	if side > 0 and lx+w > right_limit:
		lx = right_limit-w
	if side < 0 and lx < left_limit:
		lx = left_limit
	var rect = Rect2(Vector2(lx,ly),Vector2(w,h))
	var join = Vector2(rect.position.x if side > 0 else rect.end.x, rect.position.y+min(h*.5,24))
	var elbow = Vector2(join.x-side*36,join.y)
	if (elbow.x-p.x)*side < 0: elbow.x = p.x
	var alpha = 1.0 if anchor_visible or xray else .55
	var line_col = Color(ACCENT.r,ACCENT.g,ACCENT.b,.95*alpha)
	leader_line([p,elbow,join],Color(0,0,0,.35*alpha),line_col,1.6,rect)
	overlay.draw_circle(p,6.5,Color(0,0,0,.35*alpha))
	overlay.draw_circle(p,5.0,Color(1,1,1,alpha))
	overlay.draw_circle(p,3.0,line_col)
	overlay.draw_style_box(box(Color(.09,.1,.11,.95),3,Color(1,1,1,.12*alpha),0),rect)
	for i in range(lines.size()):
		overlay.draw_string(tf,rect.position+Vector2(14,7+i*lh+tf.get_ascent()),lines[i],Color(1,1,1,alpha))
	if sub != "":
		overlay.draw_string(sf,rect.position+Vector2(14,7+lines.size()*lh+sf.get_ascent()),sub,Color(.65,.71,.75,alpha))

func wrap_text(text,f,max_width):
	var lines = []
	var current = ""
	for word in text.split(" ",false):
		var attempt = word if current == "" else current+" "+word
		if current != "" and f.get_string_size(attempt).x > max_width:
			lines.append(current)
			current = word
		else:
			current = attempt
	if current != "": lines.append(current)
	return lines

# settings

func fit_view_bar():
	# Size the view toolbar to its buttons, centred in the free viewport area.
	var w = view_bar.get_child(0).get_combined_minimum_size().x+8
	var right = INSPECTOR if (card.visible or (specimen_card != null and specimen_card.visible)) else 0
	var shift = (SIDEBAR-right)*.5
	view_bar.margin_left = -w*.5+shift
	view_bar.margin_right = w*.5+shift
	view_bar_right = right

func set_text_scale(index):
	text_scale_index = index
	text_scale = TEXT_SCALES[index]
	for base in fonts: fonts[base].size = int(round(base*text_scale*ui_scale))
	call_deferred("apply_layout")
	if settings != null:
		settings.rect_min_size = settings_size()
		if settings.visible: settings.popup_centered(settings_size())
	save_preferences()

func settings_size():
	var wanted = Vector2(560,430)*ui_scale*text_scale
	var room = get_viewport_rect().size-Vector2(40,80)
	return Vector2(min(wanted.x,room.x),min(wanted.y,room.y)) if room.x > 0 else wanted

func layout_sizes():
	# Panels grow with the monitor scale and with the chosen text size.
	var k = ui_scale*text_scale
	HEADER = int(round(46*k))
	STATUS = int(round(26*k))
	SIDEBAR = int(round(340*k))
	INSPECTOR = int(round(330*k))

func apply_layout():
	layout_sizes()
	header_panel.margin_bottom = HEADER
	for c in header_panel.get_child(0).get_children():
		if c is Button: c.rect_min_size.y = HEADER
	status_panel.margin_top = -STATUS
	sidebar_panel.margin_top = HEADER
	sidebar_panel.margin_right = SIDEBAR
	sidebar_panel.margin_bottom = -STATUS
	for c in [card,specimen_card]:
		c.margin_left = -INSPECTOR
		c.margin_top = HEADER
		c.rect_size = Vector2(INSPECTOR,0)
	for l in [card_title,card_latin,specimen_title,specimen_text,specimen_credit]:
		l.rect_min_size.x = INSPECTOR-50
	view_bar.margin_top = HEADER+10*ui_scale
	view_bar.margin_bottom = HEADER+10*ui_scale+36*ui_scale*text_scale
	# Notices sit just above the view toolbar, centred in the free area.
	toast.margin_left = -300*ui_scale*text_scale+SIDEBAR/2
	toast.margin_right = 300*ui_scale*text_scale+SIDEBAR/2
	toast.margin_top = view_bar.margin_top-30*ui_scale*text_scale
	toast.margin_bottom = view_bar.margin_top-6*ui_scale*text_scale
	fit_view_bar()

func open_settings(): settings.popup_centered(settings_size())
func change_quality(value):
	quality = value
	apply_quality()
	save_preferences()
func change_orthographic(value):
	orthographic = value
	save_preferences()
func change_auto_labels(value):
	auto_labels = value
	auto_dirty = true
	auto_job += 1
	auto_pins.clear()
	overlay_dirty = true
	if labels_button != null:
		labels_button.set_block_signals(true)
		labels_button.pressed = value
		labels_button.set_block_signals(false)
	if auto_labels_check != null:
		auto_labels_check.set_block_signals(true)
		auto_labels_check.pressed = value
		auto_labels_check.set_block_signals(false)
	save_preferences()

func toggle_auto_labels():
	change_auto_labels(not auto_labels)

func change_leader(value):
	show_leader = value
	save_preferences()
func change_sensitivity(value):
	sensitivity = value
	save_preferences()
func change_background(value):
	light_background = value
	apply_quality()
	save_preferences()

func apply_quality():
	if environment == null: return
	get_viewport().msaa = Viewport.MSAA_4X if quality == 2 else Viewport.MSAA_2X if quality == 1 else Viewport.MSAA_DISABLED
	environment.ssao_enabled = quality >= 1
	environment.ssao_quality = Environment.SSAO_QUALITY_MEDIUM if quality == 2 else Environment.SSAO_QUALITY_LOW
	key_light.shadow_enabled = quality >= 1
	if light_background:
		backdrop_material.set_shader_param("inner",Color("f2f1ee"))
		backdrop_material.set_shader_param("outer",Color("c9cbcd"))
	else:
		backdrop_material.set_shader_param("inner",Color("34383d"))
		backdrop_material.set_shader_param("outer",Color("17191b"))
	Engine.target_fps = 30 if quality == 0 else 60
	# Redraw only when something changes; an idle atlas then costs almost nothing.
	OS.low_processor_usage_mode = not shots_mode and not test_mode

func load_preferences():
	if "--smoke-test" in OS.get_cmdline_args() or "--shots" in OS.get_cmdline_args(): return
	var config = ConfigFile.new()
	if config.load("user://settings.cfg") != OK: return
	if config.get_value("meta","version","") != VERSION: return
	quality = int(clamp(int(config.get_value("view","quality",2)),0,2))
	orthographic = config.get_value("view","orthographic",false)
	show_leader = config.get_value("view","leader",true)
	auto_labels = config.get_value("view","auto_labels",false)
	sensitivity = config.get_value("controls","sensitivity",1.0)
	light_background = config.get_value("view","light",false)
	text_scale_index = int(clamp(int(config.get_value("view","text_scale",0)),0,TEXT_SCALES.size()-1))
	text_scale = TEXT_SCALES[clamp(text_scale_index,0,TEXT_SCALES.size()-1)]

func save_preferences():
	if test_mode or shots_mode: return
	var config = ConfigFile.new()
	config.set_value("meta","version",VERSION)
	config.set_value("view","quality",quality)
	config.set_value("view","orthographic",orthographic)
	config.set_value("view","leader",show_leader)
	config.set_value("view","auto_labels",auto_labels)
	config.set_value("view","light",light_background)
	config.set_value("view","text_scale",text_scale_index)
	config.set_value("controls","sensitivity",sensitivity)
	config.save("user://settings.cfg")

# automation (smoke test and screenshots)

var checks = {}

func check(key,value):
	checks[key] = value
	if not value: push_error("CHECK FAILED: "+key)

func settle(frames=40):
	for i in range(frames): yield(get_tree(),"idle_frame")

func capture(name_text):
	yield(get_tree(),"idle_frame")
	yield(get_tree(),"idle_frame")
	var directory = Directory.new()
	var dir = OS.get_user_data_dir()+"/qa"
	directory.make_dir_recursive(dir)
	var image = get_viewport().get_texture().get_data()
	if get_viewport() == get_tree().root: image.flip_y()
	check("capture_"+name_text,image.save_png(dir+"/"+name_text)==OK)

func set_view(yaw,pitch,dist,tgt=Vector3(0,.32,0)):
	orbit_goal = (Quat(Vector3.UP,yaw)*Quat(Vector3.RIGHT,pitch)).normalized()
	orbit = orbit_goal
	distance_goal = dist
	distance = dist
	target_goal = tgt
	target = tgt
	update_camera()

func send_event(event):
	if get_viewport() == get_tree().root:
		Input.parse_input_event(event)
	else:
		_input(event)
		if event is InputEventMouseButton and event.pressed: _unhandled_input(event)

func find_id(english,side=""):
	for rec in catalog:
		if rec.english == english and (side == "" or rec.side == side): return rec.id
	return ""

func run_automation():
	yield(settle(30),"completed")
	check("catalog_matches_meshes",meshes.size()==catalog.size())
	check("all_colliders",bodies.size()==meshes.size())
	preset("muscles")
	reset_camera(true)
	yield(settle(),"completed")
	yield(capture("01-muscles.png"),"completed")
	set_view(0,-.05,12.5)
	yield(settle(),"completed")
	yield(capture("02-muscles-front.png"),"completed")
	set_view(PI*.5,-.05,12.5)
	yield(settle(),"completed")
	yield(capture("03-muscles-side.png"),"completed")
	preset("skin")
	reset_camera(true)
	yield(settle(),"completed")
	yield(capture("04-skin.png"),"completed")
	set_view(0,-.05,12.5)
	yield(settle(),"completed")
	yield(capture("05-skin-front.png"),"completed")
	set_view(PI*.5,-.05,12.5)
	yield(settle(),"completed")
	yield(capture("06-skin-side.png"),"completed")
	for sys_name in ["bones","teeth","organs"]: visible_system[sys_name] = false
	update_visibility()
	set_view(0,-.05,5.5,Vector3(0,1.1,.3))
	yield(settle(),"completed")
	yield(capture("06b-skin-only-close.png"),"completed")
	preset("bust")
	set_view(-.55,-.08,13.5)
	yield(settle(),"completed")
	yield(capture("07-bust.png"),"completed")
	preset("skull")
	reset_camera(true)
	yield(settle(),"completed")
	yield(capture("08-skull.png"),"completed")
	preset("vessels")
	reset_camera(true)
	yield(settle(),"completed")
	yield(capture("09-vessels.png"),"completed")
	preset("nerves")
	reset_camera(true)
	yield(settle(),"completed")
	yield(capture("10-nerves.png"),"completed")
	preset("muscles")
	set_view(PI*.42,-.05,5.2,Vector3(.9,.55,.2))
	yield(settle(),"completed")
	yield(capture("11-muscles-closeup.png"),"completed")
	reset_camera(true)
	var masseter = find_id("Superficial part of masseter","l")
	if masseter == "": masseter = find_id("Sternocleidomastoid muscle","l")
	select_structure(masseter,true)
	yield(settle(),"completed")
	check("callout_anchor_visible",anchor_visible)
	yield(capture("12-callout.png"),"completed")
	var tongue = find_id("Tongue")
	if tongue != "":
		select_structure(tongue,true)
		yield(settle(),"completed")
		check("xray_for_hidden",xray)
		yield(capture("13-xray.png"),"completed")
	deselect()
	for i in range(DENTAL_VIEWS.size()):
		tabs.current_tab = 2
		apply_dental(i)
		yield(settle(50),"completed")
		check("dental_pins_"+str(i),pins.size() >= 4)
		yield(capture("2"+str(i)+"-dental.png"),"completed")
	for id in ["u26c","l36","p75","set"]:
		tabs.current_tab = 2
		open_specimen(id)
		yield(settle(45),"completed")
		check("specimen_"+id,specimen_active and specimen_node != null)
		yield(capture("4"+str(["u26c","l36","p75","set"].find(id))+"-specimen.png"),"completed")
	exit_specimen()
	tabs.current_tab = 3
	quiz_format.select(1)
	quiz_tissue.select(3)
	quiz_count.select(0)
	quiz_start()
	yield(settle(50),"completed")
	check("quiz_started",quiz_active and quiz_questions.size() == 10 and quiz_options.get_child_count() == 4)
	yield(capture("30-quiz-name.png"),"completed")
	quiz_choose(quiz_options.get_child(0).get_meta("sid") if quiz_options.get_child(0).has_meta("sid") else "")
	quiz_dont_know()
	yield(settle(30),"completed")
	yield(capture("31-quiz-answer.png"),"completed")
	quiz_format.select(2)
	quiz_tissue.select(1)
	quiz_start()
	yield(settle(50),"completed")
	var q = quiz_questions[quiz_index]
	var qp = camera.unproject_position(meshes[q].global_transform.xform(find_anchor(q)[0]))
	yield(capture("32-quiz-find.png"),"completed")
	var hit_q = pick(qp)
	if hit_q != null: quiz_click(hit_q[0])
	# A deep target may have been turned into a "name it" question; answer it then.
	if not quiz_answered: quiz_dont_know()
	check("quiz_find_click",quiz_answered)
	yield(settle(30),"completed")
	yield(capture("33-quiz-find-answer.png"),"completed")
	for i in range(30):
		if not quiz_active: break
		if not quiz_answered: quiz_dont_know()
		quiz_advance()
	yield(settle(20),"completed")
	check("quiz_finished",not quiz_active and quiz_result.visible)
	yield(capture("34-quiz-result.png"),"completed")
	quiz_reset()
	tabs.current_tab = 0
	preset("muscles")
	# Real picking through the camera ray.
	var mandible = find_id("Mandible")
	preset("skull")
	set_view(0,-.05,12.5)
	yield(settle(),"completed")
	var p = camera.unproject_position(meshes[mandible].global_transform.xform(Vector3(records[mandible].anchor[0],records[mandible].anchor[1],records[mandible].anchor[2])))
	var hit = pick(p)
	check("ray_pick",hit != null and hit[0] == mandible)
	select_structure(mandible)
	isolate_selected()
	var visible_count = 0
	for m in meshes.values():
		if m.visible: visible_count += 1
	check("isolation",visible_count == 1)
	isolate_selected()
	hide_selected()
	check("hidden_collision_off",not meshes[mandible].visible and bodies[mandible].collision_layer == 0)
	restore_all()
	preset("muscles")
	layer_opacity(.3,"muscles")
	check("opacity_transparent",meshes[find_id("Temporalis muscle","r")].material_override.shader == tissue_shader_alpha)
	reset_opacity()
	var before = orbit_goal
	var start = get_viewport_rect().size*Vector2(.5,.55)
	for e in [[true,start],[false,start+Vector2(160,90)]]:
		if e[0]:
			var press = InputEventMouseButton.new()
			press.button_index = BUTTON_LEFT
			press.pressed = true
			press.position = e[1]
			send_event(press)
			yield(get_tree(),"idle_frame")
		var motion = InputEventMouseMotion.new()
		motion.position = start+Vector2(160,90)
		motion.relative = Vector2(160,90)
		motion.button_mask = BUTTON_MASK_LEFT
		send_event(motion)
		yield(get_tree(),"idle_frame")
		if not e[0]:
			var release = InputEventMouseButton.new()
			release.button_index = BUTTON_LEFT
			release.position = motion.position
			send_event(release)
			yield(get_tree(),"idle_frame")
	check("native_mouse_drag",abs(before.dot(orbit_goal)) < .999)
	orbit_goal = (orbit_goal*Quat(Vector3.RIGHT,PI)).normalized()
	orbit = orbit_goal
	update_camera()
	check("unrestricted_orbit",camera.global_transform.basis.y.y < 0)
	reset_camera(true)
	set_text_scale(2)
	open_settings()
	yield(settle(10),"completed")
	check("settings_open",settings.visible)
	yield(capture("14-settings.png"),"completed")
	settings_tabs.current_tab = 2
	yield(settle(5),"completed")
	yield(capture("15-about.png"),"completed")
	settings.hide()
	yield(capture("15b-large-text.png"),"completed")
	set_text_scale(0)
	tabs.current_tab = 1
	search.text = "Mandibula"
	refresh_tree("Mandibula")
	check("latin_search",find_tree_item(mandible) != null)
	yield(settle(5),"completed")
	yield(capture("16-search.png"),"completed")
	change_quality(0)
	check("economy_mode",get_viewport().msaa == Viewport.MSAA_DISABLED)
	change_auto_labels(true)
	preset("muscles")
	reset_camera(true)
	yield(settle(60),"completed")
	check("auto_labels_on",not auto_pins.empty())
	yield(capture("17-auto-labels.png"),"completed")
	change_auto_labels(false)
	check("auto_labels_off",auto_pins.empty() and not auto_labels_allowed())
	var file = File.new()
	file.open(OS.get_user_data_dir()+"/qa/smoke-results.json",File.WRITE)
	file.store_string(JSON.print(checks,"  "))
	file.close()
	print("OROCRANIUM_TESTS ",JSON.print(checks))
	var ok = true
	for value in checks.values(): ok = ok and value
	get_tree().quit(0 if ok else 1)

# dental views

func ids_for(english,side):
	var out = []
	for rec in catalog:
		if rec.english == english and (side == "" or rec.side == "" or rec.side == side): out.append(rec.id)
	return out

func clear_dental():
	pins.clear()
	pin_rects.clear()
	focus_bounds = null
	pin_side = 0
	if not ghost_ids.empty():
		ghost_ids.clear()
		refresh_materials()
		update_visibility()
	for b in dental_buttons: b.pressed = false

func apply_dental(index):
	if busy or catalog.empty() or quiz_active: return
	exit_specimen()
	var v = DENTAL_VIEWS[index]
	deselect()
	clear_dental()
	current_preset = ""
	isolated = ""
	hidden.clear()
	side_filter = "all"
	side_button.text = "Обе стороны"
	for s in SYSTEMS:
		visible_system[s] = s in v.systems
		opacity[s] = v.opacity.get(s,1.0)
		if visible_system[s]: ensure_system(s)
	for rec in catalog:
		var only = v.only.get(rec.system)
		if only != null and not rec.english in only: hidden[rec.id] = true
		if v.side != "" and rec.side != "" and rec.side != v.side and rec.system != "bones" and rec.system != "teeth": hidden[rec.id] = true
		if rec.english.to_lower() in ["eyelashes","hairs of eyebrow"] or rec.get("overlay",false): hidden[rec.id] = true
	for name in v.ghost:
		for id in ids_for(name,v.side): ghost_ids[id] = true
	refresh_materials()
	update_visibility()
	var bounds = null
	for name in v.focus:
		for id in ids_for(name,v.side):
			if meshes.has(id):
				var b = meshes[id].get_transformed_aabb()
				bounds = b if bounds == null else bounds.merge(b)
	focus_bounds = bounds
	pin_side = v.get("label_side",0)
	target_goal = bounds.position+bounds.size*.5 if bounds != null else Vector3(0,.3,0)
	orbit_goal = (Quat(Vector3.UP,v.yaw)*Quat(Vector3.RIGHT,v.pitch)).normalized()
	distance_goal = v.dist
	# Anchors are chosen from the final camera position, then the camera glides there.
	var current = [orbit,target,distance]
	orbit = orbit_goal
	target = target_goal
	distance = distance_goal
	update_camera()
	var labels = v.labels
	if typeof(labels) == TYPE_STRING:
		labels = []
		for arch in ["Upper ","Lower "]:
			for t in TEETH_ORDER:
				labels.append([arch+t+(" tooth" if "molar" in t else ""),"",[0,0,0]])
	for entry in labels:
		var ids = ids_for(entry[0],"l" if v.side == "" else v.side)
		if ids.empty() or not meshes.has(ids[0]) or not meshes[ids[0]].visible: continue
		var hint = null
		if entry[1] != "":
			var hint_ids = ids_for(entry[1],v.side)
			if not hint_ids.empty():
				var hb = meshes[hint_ids[0]].get_transformed_aabb()
				hint = hb.position+hb.size*.5+Vector3(entry[2][0],entry[2][1],entry[2][2])
		var found = find_anchor(ids[0],hint)
		pins.append({"sid":ids[0],"local":found[0],"visible":found[1]})
	orbit = current[0]
	target = current[1]
	distance = current[2]
	update_camera()
	for i in range(dental_buttons.size()): dental_buttons[i].pressed = i == index
	sync_layer_rows()
	refresh_tree(search.text)
	show_toast(v.title)

func pin_title(rec):
	var t = rec.ru if rec.ru != "" else rec.english
	if fdi(rec) != "": t = fdi(rec)+"  "+t
	return t

func draw_pins():
	pin_rects.clear()
	var source = pins
	if pins.empty():
		if not auto_labels_allowed(): return
		source = []
		if selected != "" and show_leader and meshes.has(selected) and meshes[selected].visible:
			# The selected structure joins the same column, marked with the accent.
			source.append({"sid":selected,"local":anchor_local,"visible":anchor_visible,"selected":true})
		for pin in auto_pins:
			# Automatic labels never point at something hidden behind other tissue.
			if pin.visible and pin.sid != selected: source.append(pin)
	if source.empty(): return
	var screen = get_viewport_rect().size
	var model = model_screen_rect()
	var centre_x = model.position.x+model.size.x*.5
	var f = font(13)
	var h = f.get_height()+8
	var gap = 5.0
	var top = view_bar.get_global_rect().end.y+12
	var bottom = screen.y-STATUS-60.0*ui_scale
	var left_limit = SIDEBAR+16.0
	var right_limit = screen.x-20.0
	if card.visible: right_limit = card.get_global_rect().position.x-16
	var groups = {-1:[],1:[]}
	for pin in source:
		var m = meshes[pin.sid]
		if not m.visible: continue
		var w = m.global_transform.xform(pin.local)
		if camera.is_position_behind(w): continue
		var p = camera.unproject_position(w)
		var rec = records[pin.sid]
		var text = pin_title(rec)
		# Long names wrap onto two lines so the columns stay narrow.
		var lines = wrap_text(text,f,210*ui_scale*text_scale)
		var tw = 0.0
		for line in lines: tw = max(tw,f.get_string_size(line).x)
		var item = {"p":p,"lines":lines,"visible":pin.visible,"sid":pin.sid,"w":tw+24,"h":lines.size()*f.get_height()+8,"selected":pin.get("selected",false)}
		var side_key = pin_side if pin_side != 0 else (1 if p.x >= centre_x else -1)
		groups[side_key].append(item)
	# A column with no room beside the model (e.g. the inspector is open) moves to the other side.
	var widest = {-1:0.0,1:0.0}
	for side in [-1,1]:
		for item in groups[side]: widest[side] = max(widest[side],item.w)
	var room_right = right_limit-max(model.end.x,centre_x)-46 >= widest[1]
	var room_left = min(model.position.x,centre_x)-46-left_limit >= widest[-1]
	var space_right = right_limit-max(model.end.x,centre_x)-46
	var space_left = min(model.position.x,centre_x)-46-left_limit
	if pin_side == 0 and not room_right and (room_left or space_left > space_right):
		groups[-1] += groups[1]
		groups[1] = []
	elif pin_side == 0 and not room_left and (room_right or space_right > space_left):
		groups[1] += groups[-1]
		groups[-1] = []
	for side in [-1,1]:
		var group = groups[side]
		if group.empty(): continue
		group.sort_custom(self,"sort_by_y")
		var ys = []
		var y = -INF
		var previous_h = 0.0
		for item in group:
			y = max(item.p.y-item.h*.5,y+previous_h+gap)
			previous_h = item.h
			ys.append(y)
		var last = group.size()-1
		var overflow = ys[last]+group[last].h-bottom
		var floor_y = top
		for i in range(ys.size()):
			if overflow > 0: ys[i] -= overflow
			ys[i] = max(ys[i],floor_y)
			floor_y = ys[i]+group[i].h+gap
		var maxw = 0.0
		var extent = centre_x+side*170
		for item in group:
			maxw = max(maxw,item.w)
			extent = max(extent,item.p.x) if side > 0 else min(extent,item.p.x)
		# Columns sit beyond both the focus frame and every anchor, so labels never cover them.
		var column = 0.0
		if side > 0: column = clamp(max(model.end.x,extent)+46,left_limit,right_limit-maxw)
		else: column = clamp(min(model.position.x,extent)-46,left_limit+maxw,right_limit)
		for i in range(group.size()):
			var item = group[i]
			var rect = Rect2(Vector2(column if side > 0 else column-item.w,ys[i]),Vector2(item.w,item.h))
			var join = Vector2(rect.position.x if side > 0 else rect.end.x,rect.position.y+min(item.h*.5,h*.5))
			var elbow = Vector2(join.x-side*22,join.y)
			var a = 1.0 if item.visible else .45
			var col = Color(ACCENT.r,ACCENT.g,ACCENT.b,.9*a)
			leader_line([item.p,elbow,join],Color(0,0,0,.3*a),col,1.3,rect)
			overlay.draw_circle(item.p,4.5,Color(0,0,0,.35*a))
			overlay.draw_circle(item.p,3.4,Color(1,1,1,a))
			overlay.draw_circle(item.p,1.9,col)
			var hover = rect.has_point(mouse_position) or item.selected
			overlay.draw_style_box(box(Color(.09,.1,.11,.95 if hover else .88),3,Color(ACCENT.r,ACCENT.g,ACCENT.b,.8*a) if hover else Color(1,1,1,.1*a),0),rect)
			for li in range(item.lines.size()):
				overlay.draw_string(f,rect.position+Vector2(12,4+li*f.get_height()+f.get_ascent()),item.lines[li],Color(1,1,1,a))
			pin_rects.append([rect,item.sid])

func sort_by_y(a,b): return a.p.y < b.p.y

# self-test

func build_quiz_tab():
	var page = VBoxContainer.new()
	page.name = "Тест"
	page.add_constant_override("separation",8)
	tabs.add_child(page)
	page.add_child(spacer_px(6))
	quiz_setup = VBoxContainer.new()
	quiz_setup.add_constant_override("separation",7)
	page.add_child(quiz_setup)
	quiz_setup.add_child(label("Самопроверка",16,Color("eceef0")))
	quiz_setup.add_child(spacer_px(4))
	quiz_region = quiz_option("Область",QUIZ_REGIONS)
	quiz_tissue = quiz_option("Ткани",QUIZ_TISSUES)
	quiz_format = quiz_option("Формат",QUIZ_FORMATS)
	quiz_count = quiz_option("Вопросов",[["10","10"],["15","15"],["20","20"]])
	quiz_count.select(1)
	quiz_pool_label = label("",12,MUTED)
	quiz_setup.add_child(quiz_pool_label)
	var start_button = button(quiz_setup,"Начать","quiz_start")
	start_button.add_stylebox_override("normal",box(Color(ACCENT.r,ACCENT.g,ACCENT.b,.22),8,Color(ACCENT.r,ACCENT.g,ACCENT.b,.6)))
	start_button.add_stylebox_override("hover",box(Color(ACCENT.r,ACCENT.g,ACCENT.b,.32),8,Color(ACCENT.r,ACCENT.g,ACCENT.b,.8)))
	start_button.rect_min_size.y = 40
	quiz_run = VBoxContainer.new()
	quiz_run.add_constant_override("separation",8)
	quiz_run.hide()
	page.add_child(quiz_run)
	quiz_progress = label("",12,MUTED)
	quiz_run.add_child(quiz_progress)
	var bar_bg = Panel.new()
	bar_bg.rect_min_size.y = 4
	bar_bg.add_stylebox_override("panel",box(Color(1,1,1,.08),2,Color(0,0,0,0),0))
	quiz_run.add_child(bar_bg)
	quiz_bar = Panel.new()
	quiz_bar.add_stylebox_override("panel",box(ACCENT,2,Color(0,0,0,0),0))
	bar_bg.add_child(quiz_bar)
	quiz_prompt = label("",17,Color("f2f5f7"))
	quiz_prompt.autowrap = true
	quiz_prompt.rect_min_size.x = 300
	quiz_run.add_child(quiz_prompt)
	quiz_options = VBoxContainer.new()
	quiz_options.add_constant_override("separation",6)
	quiz_run.add_child(quiz_options)
	quiz_feedback = label("",14,INK)
	quiz_feedback.autowrap = true
	quiz_feedback.rect_min_size.x = 300
	quiz_run.add_child(quiz_feedback)
	var row = HBoxContainer.new()
	row.add_constant_override("separation",6)
	quiz_run.add_child(row)
	quiz_skip = button(row,"Не знаю","quiz_dont_know")
	quiz_skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quiz_next = button(row,"Дальше","quiz_advance")
	quiz_next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quiz_run.add_child(spacer_px(4))
	button(quiz_run,"Завершить тест","quiz_finish")
	quiz_result = VBoxContainer.new()
	quiz_result.add_constant_override("separation",8)
	quiz_result.hide()
	page.add_child(quiz_result)
	quiz_score = label("",30,Color("f2f5f7"))
	quiz_result.add_child(quiz_score)
	quiz_verdict = label("",13,MUTED)
	quiz_verdict.autowrap = true
	quiz_verdict.rect_min_size.x = 300
	quiz_result.add_child(quiz_verdict)
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.rect_min_size.y = 220
	scroll.scroll_horizontal_enabled = false
	quiz_result.add_child(scroll)
	quiz_mistakes = VBoxContainer.new()
	quiz_mistakes.add_constant_override("separation",3)
	quiz_mistakes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(quiz_mistakes)
	var result_row = HBoxContainer.new()
	result_row.add_constant_override("separation",6)
	quiz_result.add_child(result_row)
	quiz_retry = button(result_row,"Повторить ошибки","quiz_retry_mistakes")
	quiz_retry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var again = button(result_row,"Новый тест","quiz_reset")
	again.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for o in [quiz_region,quiz_tissue]: o.connect("item_selected",self,"quiz_update_pool")

func quiz_option(title,items):
	quiz_setup.add_child(label(title,12,MUTED))
	var o = OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	o.rect_min_size.y = 34
	for item in items: o.add_item(item[1])
	quiz_setup.add_child(o)
	return o

func quiz_in_region(rec,region):
	var c = rec.center
	match region:
		"head": return c[1] > -.2
		"neck": return c[1] <= -.2 and c[1] > -1.4
		"mouth": return abs(c[0]) < .75 and c[1] > -.55 and c[1] < .55 and c[2] > -.1
	return true

func quiz_pool(region,tissue):
	var systems = QUIZ_TISSUE_SYSTEMS[tissue]
	var out = []
	var seen = {}
	for rec in catalog:
		if not rec.system in systems: continue
		if rec.get("overlay",false): continue
		var e = rec.english.to_lower()
		if e in QUIZ_EXCLUDE or "cells of ethmoid" in e or "sinus of" in e: continue
		if not quiz_in_region(rec,region): continue
		if not meshes.has(rec.id): continue
		if meshes[rec.id].get_aabb().size.length() < .12: continue
		# One side per pair: the same question twice teaches nothing.
		if seen.has(rec.english): continue
		seen[rec.english] = true
		out.append(rec.id)
	return out

func quiz_update_pool(_index=0):
	if catalog.empty(): return
	for s in SYSTEMS: ensure_system(s)
	var n = quiz_pool(QUIZ_REGIONS[quiz_region.selected][0],QUIZ_TISSUES[quiz_tissue.selected][0]).size()
	quiz_pool_label.text = "Подходящих структур: "+str(n)+("" if n >= 4 else " — выберите другую область или ткани")

func quiz_start(ids=null):
	if busy or catalog.empty(): return
	exit_specimen()
	for s in SYSTEMS: ensure_system(s)
	randomize()
	quiz_tissue_id = QUIZ_TISSUES[quiz_tissue.selected][0]
	quiz_region_id = QUIZ_REGIONS[quiz_region.selected][0]
	var pool = quiz_pool(quiz_region_id,quiz_tissue_id)
	if pool.size() < 4:
		show_toast("Слишком мало структур для теста")
		return
	quiz_all = pool
	var order = ids if ids != null else pool.duplicate()
	if ids == null:
		order.shuffle()
		order.resize(min(int(QUIZ_COUNTS[quiz_count.selected]),order.size()))
	quiz_questions = order
	quiz_index = -1
	quiz_correct = 0
	quiz_wrong = []
	quiz_active = true
	toast_time = 0
	deselect()
	clear_dental()
	for i in range(tabs.get_tab_count()): tabs.set_tab_disabled(i,i != 3)
	quiz_setup.hide()
	quiz_result.hide()
	quiz_run.show()
	quiz_advance()

func quiz_scene():
	# Layers for the chosen tissue type, with skin and partial overlays out of the way.
	var show = ["bones","teeth"]
	match quiz_tissue_id:
		"muscles": show = ["bones","teeth","cartilage","muscles"]
		"vessels": show = ["bones","teeth","arteries","veins"]
		"nerves": show = ["bones","teeth","nerves"]
		"organs": show = ["bones","teeth","cartilage","organs"]
		"bones": show = ["bones","teeth","cartilage"]
		"joints": show = ["bones","teeth","joints","cartilage"]
		"all": show = ["bones","teeth","cartilage","muscles","organs","arteries","veins","nerves","joints"]
	isolated = ""
	hidden.clear()
	side_filter = "all"
	xray = false
	for s in SYSTEMS:
		visible_system[s] = s in show
		opacity[s] = 1.0
	if quiz_tissue_id == "teeth": opacity["bones"] = .38
	if quiz_tissue_id in ["nerves","vessels"]: opacity["bones"] = .45
	for rec in catalog:
		if rec.system == "bones" and quiz_tissue_id == "teeth" and not rec.english in ["Mandible","Maxilla"]: hidden[rec.id] = true
		if rec.english.to_lower() in ["eyelashes","hairs of eyebrow"] or rec.get("overlay",false): hidden[rec.id] = true

func quiz_advance():
	if not quiz_active: return
	quiz_index += 1
	if quiz_index >= quiz_questions.size():
		quiz_finish()
		return
	quiz_answered = false
	quiz_pointer = null
	quiz_marks.clear()
	pins.clear()
	ghost_ids.clear()
	quiz_scene()
	var sid = quiz_questions[quiz_index]
	var rec = records[sid]
	quiz_mode = QUIZ_FORMATS[quiz_format.selected][0]
	if quiz_mode == "mixed": quiz_mode = "name" if randi()%2 == 0 else "find"
	refresh_materials()
	update_visibility()
	var framed = quiz_frame(sid)
	if quiz_mode == "find" and framed[0] < .45:
		# Something to click must be visible: swap in another structure of the same pool.
		var spare = quiz_all.duplicate()
		spare.shuffle()
		var tries = 0
		var swapped = false
		for cand in spare:
			if cand in quiz_questions: continue
			tries += 1
			if tries > 14: break
			var f = quiz_frame(cand)
			if f[0] >= .45:
				quiz_questions[quiz_index] = cand
				sid = cand
				rec = records[sid]
				framed = f
				swapped = true
				break
		if not swapped:
			quiz_mode = "name"
			framed = quiz_frame(sid)
	var bounds = framed[1]
	if quiz_mode == "name" and framed[0] < .7:
		# Layers change by themselves: whatever covers the target from this view is taken away.
		var current = [orbit,target,distance]
		orbit = orbit_goal
		target = target_goal
		distance = distance_goal
		update_camera()
		for other in occluders(sid): hidden[other] = true
		orbit = current[0]
		target = current[1]
		distance = current[2]
		update_camera()
	focus_bounds = bounds
	clear_outlines()
	if quiz_mode == "name":
		quiz_marks[sid] = "target"
		# Arrow to the structure in question, anchored on its visible surface at the final view.
		var current = [orbit,target,distance]
		orbit = orbit_goal
		target = target_goal
		distance = distance_goal
		update_camera()
		var found = find_anchor(sid)
		quiz_pointer = {"sid":sid,"local":found[0]}
		orbit = current[0]
		target = current[1]
		distance = current[2]
		update_camera()
		add_outline(sid,ACCENT)
	refresh_materials()
	update_visibility()
	quiz_progress.text = "Вопрос "+str(quiz_index+1)+" из "+str(quiz_questions.size())+"   ·   верно "+str(quiz_correct)
	quiz_bar.rect_size = Vector2(max(4,(quiz_bar.get_parent().rect_size.x)*float(quiz_index)/quiz_questions.size()),4)
	for c in quiz_options.get_children(): c.queue_free()
	quiz_feedback.text = ""
	quiz_skip.disabled = false
	quiz_next.disabled = true
	if quiz_mode == "name":
		quiz_prompt.text = "Как называется выделенная структура?"
		var options = [sid]
		var candidates = []
		for other in quiz_all:
			if other != sid and records[other].ru != rec.ru: candidates.append(other)
		candidates.shuffle()
		# Prefer distractors of the same system: they are the plausible confusions.
		candidates.sort_custom(self,"same_system_first")
		for other in candidates:
			if options.size() >= 4: break
			var dup = false
			for o in options:
				if records[o].ru == records[other].ru: dup = true
			if not dup: options.append(other)
		options.shuffle()
		for o in options:
			# Long Russian terms wrap inside the button instead of being cut off.
			var b = button(quiz_options,"","quiz_choose",[o])
			b.set_meta("answer",quiz_answer_text(records[o]))
			b.rect_min_size.y = 46
			var text = label(quiz_answer_text(records[o]),13,Color("dfe5e8"))
			text.autowrap = true
			text.valign = Label.VALIGN_CENTER
			text.set_anchors_and_margins_preset(Control.PRESET_WIDE)
			text.margin_left = 12
			text.margin_right = -10
			b.add_child(text)
	else:
		quiz_prompt.text = "Покажите на модели:\n"+quiz_answer_text(rec)+("" if rec.side == "" else (" — слева" if rec.side == "l" else " — справа"))
		var hint = label("Щёлкните по структуре. Модель можно вращать и приближать.",12,MUTED)
		hint.autowrap = true
		hint.rect_min_size.x = 290
		quiz_options.add_child(hint)

func same_system_first(a,b):
	var s = records[quiz_questions[quiz_index]].system
	return records[a].system == s and records[b].system != s

func quiz_answer_text(rec):
	var t = rec.ru if rec.ru != "" else rec.english
	if fdi(rec) != "": t = fdi(rec)+" · "+t
	return t

func quiz_frame(sid):
	# Camera for a question: close up for "name it", wider for "show it". Returns [visible share, bounds].
	var bounds = meshes[sid].get_transformed_aabb()
	var centre = bounds.position+bounds.size*.5
	var close = clamp(bounds.size.length()*2.0+2.6,3.4,8.5)
	var dist = close if quiz_mode == "name" else clamp(close*1.7,5.0,12.0)
	var seen = quiz_view_for(sid,centre if quiz_mode == "name" else centre.linear_interpolate(Vector3(0,.3,0),.35),dist)
	return [seen,bounds]

func quiz_view_for(sid,centre,dist):
	# Find a viewing direction from which the structure is actually visible.
	var body = bodies[sid]
	# Front three-quarter views first, on the structure's own side; the back view last.
	# Negative pitch looks from above; views from below would show the cut base of the bust.
	var directions = [[.5,-.1],[0.0,-.05],[1.3,-.08],[.6,-.5],[-.5,-.1],[-1.3,-.08],[2.3,-.1],[-.6,-.5],[-2.3,-.1],[PI,-.1],[0.0,-.9]]
	if records[sid].side == "r":
		for d in directions: d[0] = -d[0]
	var current = [orbit,target,distance]
	var best = directions[0]
	var best_score = 0.0
	for d in directions:
		orbit = (Quat(Vector3.UP,d[0])*Quat(Vector3.RIGHT,d[1])).normalized()
		target = centre
		distance = dist
		update_camera()
		var score = visible_fraction(sid)
		if score > best_score+.05:
			best_score = score
			best = d
		if score > .55: break
	orbit = (Quat(Vector3.UP,best[0])*Quat(Vector3.RIGHT,best[1])).normalized()
	orbit_goal = orbit
	target_goal = target
	distance_goal = distance
	orbit = current[0]
	target = current[1]
	distance = current[2]
	update_camera()
	return best_score

func visible_fraction(sid):
	var mesh = meshes[sid]
	var body = bodies[sid]
	var was = body.collision_layer
	body.collision_layer = 1
	var seen = 0
	var total = 0
	for c in surface_samples(sid,36):
		total += 1
		if point_visible(sid,mesh.global_transform.xform(c)): seen += 1
	body.collision_layer = was
	return float(seen)/max(total,1)

func occluders(sid):
	# Structures lying between the camera and the target, for a local see-through view.
	var found = {}
	var mesh = meshes[sid]
	var origin = camera.global_transform.origin
	var body = bodies[sid]
	var was = body.collision_layer
	body.collision_layer = 1
	for c in surface_samples(sid,40):
		var point = mesh.global_transform.xform(c)
		var exclude = []
		for _j in range(8):
			var hit = ray(origin,point+(point-origin).normalized()*.02,exclude)
			if hit.empty() or not hit.collider.has_meta("sid"): break
			var other = hit.collider.get_meta("sid")
			if other == sid: break
			found[other] = true
			exclude.append(hit.collider)
	body.collision_layer = was
	return found

func quiz_choose(choice):
	if quiz_answered: return
	quiz_resolve(choice)

func quiz_dont_know():
	if quiz_answered: return
	quiz_resolve("")

func quiz_click(sid):
	if quiz_answered or quiz_mode != "find": return
	quiz_resolve(sid)

func quiz_resolve(choice):
	quiz_answered = true
	var sid = quiz_questions[quiz_index]
	var rec = records[sid]
	var ok = choice == sid
	if choice != "" and not ok and quiz_mode == "find" and records[choice].english == rec.english: ok = false
	if ok: quiz_correct += 1
	else: quiz_wrong.append(sid)
	quiz_marks.clear()
	quiz_marks[sid] = "right"
	clear_outlines()
	add_outline(sid,Color("5fd38d"))
	if choice != "" and not ok and quiz_mode == "find":
		quiz_marks[choice] = "wrong"
		add_outline(choice,Color("f07178"))
	for b in quiz_options.get_children():
		if b is Button:
			b.disabled = true
			var answer = b.get_meta("answer") if b.has_meta("answer") else ""
			var correct_option = answer == quiz_answer_text(rec)
			if correct_option: b.add_stylebox_override("disabled",box(Color(.37,.83,.55,.22),7,Color(.37,.83,.55,.8)))
			elif choice != "" and answer == quiz_answer_text(records[choice]): b.add_stylebox_override("disabled",box(Color(.94,.44,.47,.2),7,Color(.94,.44,.47,.8)))
			b.add_color_override("font_color_disabled",Color("e9edf0"))
	if ok:
		quiz_feedback.text = "Верно!"
		quiz_feedback.add_color_override("font_color",Color("5fd38d"))
	else:
		var said = ""
		if choice != "": said = "\nВы указали: "+display_name(records[choice])
		quiz_feedback.text = ("Неверно." if choice != "" else "Ответ:")+" Это "+display_name(rec)+("\n"+rec.latin if rec.latin != "" else "")+said
		quiz_feedback.add_color_override("font_color",Color("f07178") if choice != "" else INK)
	var found = find_anchor(sid)
	pins = [{"sid":sid,"local":found[0],"visible":found[1]}]
	if choice != "" and not ok and quiz_mode == "find":
		var wrong = find_anchor(choice)
		pins.append({"sid":choice,"local":wrong[0],"visible":wrong[1]})
	refresh_materials()
	quiz_progress.text = "Вопрос "+str(quiz_index+1)+" из "+str(quiz_questions.size())+"   ·   верно "+str(quiz_correct)
	quiz_skip.disabled = true
	quiz_next.disabled = false
	quiz_next.text = "Результат" if quiz_index+1 >= quiz_questions.size() else "Дальше"

func quiz_finish():
	if not quiz_active: return
	var asked = min(quiz_index+(1 if quiz_answered else 0),quiz_questions.size())
	clear_outlines()
	quiz_materials.clear()
	quiz_active = false
	quiz_marks.clear()
	pins.clear()
	ghost_ids.clear()
	focus_bounds = null
	for i in range(tabs.get_tab_count()): tabs.set_tab_disabled(i,false)
	quiz_run.hide()
	quiz_result.show()
	asked = max(asked,1)
	var percent = int(round(100.0*quiz_correct/asked))
	quiz_score.text = str(quiz_correct)+" из "+str(asked)+"  ·  "+str(percent)+"%"
	quiz_verdict.text = "Отлично!" if percent >= 90 else "Хорошо, но стоит повторить ошибки." if percent >= 70 else "Нужно повторить материал."
	for c in quiz_mistakes.get_children(): c.queue_free()
	if quiz_wrong.empty():
		quiz_mistakes.add_child(label("Ошибок нет.",13,Color("5fd38d")))
	else:
		quiz_mistakes.add_child(label("Ошибки:",12,MUTED))
		for sid in quiz_wrong:
			var l = label("•  "+display_name(records[sid]),13,Color("e3e8eb"))
			l.autowrap = true
			l.rect_min_size.x = 290
			quiz_mistakes.add_child(l)
	quiz_retry.disabled = quiz_wrong.empty()
	refresh_materials()
	preset("muscles")

func quiz_retry_mistakes():
	var ids = quiz_wrong.duplicate()
	ids.shuffle()
	quiz_start(ids)

func quiz_reset():
	quiz_result.hide()
	quiz_run.hide()
	quiz_setup.show()
	quiz_update_pool()

func quiz_material(sid,kind):
	var key = sid+"|"+kind
	if not quiz_materials.has(key):
		var m = make_material(looks[sid],false)
		m.set_shader_param("highlight",{"target":ACCENT,"right":Color("5fd38d"),"wrong":Color("f07178")}[kind])
		m.set_shader_param("highlight_amount",.75)
		quiz_materials[key] = m
	return quiz_materials[key]

# tooth atlas (specimens)

func build_specimen_ui(parent):
	parent.add_child(spacer_px(4))
	parent.add_child(label("Атлас зубов",12,MUTED))
	specimen_picker = OptionButton.new()
	specimen_picker.focus_mode = Control.FOCUS_NONE
	specimen_picker.rect_min_size.y = 36
	specimen_picker.connect("item_selected",self,"specimen_picked")
	parent.add_child(specimen_picker)
	var file = File.new()
	if file.open("res://assets/specimens.json",File.READ) == OK:
		specimens = parse_json(file.get_as_text())
		file.close()
	specimen_picker.add_item("Выберите зуб…")
	var group = ""
	for s in specimens:
		if s.group != group:
			group = s.group
			specimen_picker.add_separator()
			specimen_picker.add_item({"permanent":"— Постоянные зубы —","primary":"— Временные зубы —","set":"— Зубные ряды —"}[group])
			specimen_picker.set_item_disabled(specimen_picker.get_item_count()-1,true)
		specimen_picker.add_item(specimen_label(s))
		specimen_picker.set_item_metadata(specimen_picker.get_item_count()-1,s.id)
	# Info card for the opened specimen.
	specimen_card = floating(self,-INSPECTOR,HEADER,0,0,[1,0,1,0],flat(PANEL,[1,0,0,1]))
	var m = MarginContainer.new()
	for edge in ["left","right","top","bottom"]: m.add_constant_override("margin_"+edge,18)
	specimen_card.add_child(m)
	var col = VBoxContainer.new()
	col.add_constant_override("separation",7)
	m.add_child(col)
	specimen_kind = label("",12,MUTED)
	col.add_child(specimen_kind)
	specimen_title = label("",21,Color("f4f6f8"))
	specimen_title.autowrap = true
	specimen_title.rect_min_size.x = INSPECTOR-50
	col.add_child(specimen_title)
	specimen_text = label("",14,Color("c9cfd3"))
	specimen_text.autowrap = true
	specimen_text.rect_min_size.x = INSPECTOR-50
	col.add_child(specimen_text)
	specimen_credit = label("",10,MUTED)
	specimen_credit.autowrap = true
	specimen_credit.rect_min_size.x = INSPECTOR-50
	col.add_child(specimen_credit)
	col.add_child(spacer_px(4))
	var row = HBoxContainer.new()
	row.add_constant_override("separation",6)
	col.add_child(row)
	var prev = button(row,"‹ Предыдущий","specimen_step",[-1])
	prev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var next = button(row,"Следующий ›","specimen_step",[1])
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	specimen_spin = CheckBox.new()
	specimen_spin.text = "  Медленное вращение"
	specimen_spin.pressed = true
	specimen_spin.focus_mode = Control.FOCUS_NONE
	col.add_child(specimen_spin)
	var back = button(col,"Вернуться к модели головы","exit_specimen")
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	specimen_card.hide()

func specimen_label(s):
	return (s.fdi+" · " if s.fdi != "" else "")+s.title

func specimen_picked(index):
	var id = specimen_picker.get_item_metadata(index)
	if id != null: open_specimen(id)

func specimen_index(id):
	for i in range(specimens.size()):
		if specimens[i].id == id: return i
	return -1

func specimen_step(direction):
	var i = specimen_index(specimen_id)
	if i < 0: return
	open_specimen(specimens[(i+direction+specimens.size())%specimens.size()].id)

func open_specimen(id):
	if busy or quiz_active: return
	var i = specimen_index(id)
	if i < 0: return
	var s = specimens[i]
	deselect()
	clear_dental()
	if specimen_node != null:
		specimen_node.queue_free()
		specimen_node = null
	var resource = load("res://assets/specimens/"+id+".glb")
	if resource == null:
		show_toast("Модель зуба не найдена")
		return
	specimen_node = resource.instance()
	world.add_child(specimen_node)
	tune_specimen_materials(specimen_node)
	specimen_node.translation = Vector3(0,.15,0)
	specimen_id = id
	specimen_active = true
	if plinth != null: plinth.visible = false
	update_visibility()
	specimen_kind.text = {"permanent":"Постоянный зуб","primary":"Временный зуб","set":"Зубной ряд"}[s.group]+("  ·  FDI "+s.fdi if s.fdi != "" else "")
	specimen_title.text = s.title
	specimen_text.text = s.description
	specimen_credit.text = "Модель: University of Dundee, School of Dentistry — "+s.licence+". Описание — черновик для проверки преподавателем."
	specimen_card.show()
	specimen_card.rect_size = Vector2(INSPECTOR,0)
	card.hide()
	for p in range(specimen_picker.get_item_count()):
		if specimen_picker.get_item_metadata(p) == id: specimen_picker.select(p)
	target_goal = Vector3(0,.15,0)
	distance_goal = 10.5 if s.group != "set" else 11.0
	orbit_goal = (Quat(Vector3.UP,.5)*Quat(Vector3.RIGHT,-.12)).normalized()
	current_preset = ""
	sync_layer_rows()

func tune_specimen_materials(node):
	# Colours come from the sculpt's texture, baked into vertex colours: enamel, cementum, roots.
	if node is MeshInstance:
		node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_ON
		var m = SpatialMaterial.new()
		m.vertex_color_use_as_albedo = true
		# Baked colours are display values; treating them as sRGB keeps enamel and root apart.
		m.vertex_color_is_srgb = true
		m.albedo_color = Color(.92,.9,.87)
		m.roughness = .36
		m.metallic_specular = .55
		m.rim_enabled = true
		m.rim = .2
		m.rim_tint = .6
		m.params_diffuse_mode = SpatialMaterial.DIFFUSE_BURLEY
		node.material_override = m
	for child in node.get_children(): tune_specimen_materials(child)

func exit_specimen():
	if not specimen_active: return
	specimen_active = false
	specimen_id = ""
	if plinth != null: plinth.visible = true
	if specimen_node != null:
		specimen_node.queue_free()
		specimen_node = null
	specimen_card.hide()
	specimen_picker.select(0)
	update_visibility()
	reset_camera()

# outlines and automatic labels

func add_outline(sid,color):
	# Hard border: an inverted hull just outside the surface, drawn in a flat colour.
	if not meshes.has(sid): return
	if outline_shader == null:
		outline_shader = Shader.new()
		outline_shader.code = """shader_type spatial;
render_mode unshaded,cull_front,shadows_disabled;
uniform vec4 color : hint_color = vec4(1.0);
uniform float width = 0.02;
void vertex(){ VERTEX += NORMAL*width; }
void fragment(){ ALBEDO = color.rgb; }
"""
	remove_outline(sid)
	var hull = MeshInstance.new()
	hull.mesh = meshes[sid].mesh
	hull.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	var m = ShaderMaterial.new()
	m.shader = outline_shader
	m.set_shader_param("color",color)
	m.set_shader_param("width",distance*.0021)
	hull.material_override = m
	meshes[sid].add_child(hull)
	outlines[sid] = hull

func remove_outline(sid):
	if outlines.has(sid):
		outlines[sid].queue_free()
		outlines.erase(sid)

func clear_outlines():
	for sid in outlines.keys(): remove_outline(sid)

func auto_labels_allowed():
	return auto_labels and pins.empty() and not quiz_active and not specimen_active and not dragging and not (xray and selected != "")

func surface_samples(sid,count):
	# Face centres in local space, computed once per structure (get_faces copies the whole mesh).
	var key = sid+"|"+str(count)
	if not sample_cache.has(key):
		var faces = meshes[sid].mesh.get_faces()
		var stride = max(3,int(faces.size()/3/count)*3)
		var out = []
		for i in range(0,faces.size()-2,stride): out.append((faces[i]+faces[i+1]+faces[i+2])/3.0)
		sample_cache[key] = out
	return sample_cache[key]

func compute_auto_labels():
	# Label what is actually in view: sample the free viewport with rays and keep the
	# structures covering the most area, each anchored at its own visible centre.
	# The work is spread over frames and abandoned as soon as the view changes.
	auto_job += 1
	var job = auto_job
	auto_pins.clear()
	overlay_dirty = true
	if not auto_labels_allowed(): return
	var screen = get_viewport_rect().size
	var x0 = SIDEBAR+40.0
	var x1 = screen.x-40.0-(INSPECTOR if card.visible else 0)
	var y0 = HEADER+40.0
	var y1 = screen.y-STATUS-90.0*ui_scale
	if x1-x0 < 100 or y1-y0 < 100: return
	# Dense enough to catch thin nerves and vessels; runs once after the camera settles.
	var cols = 36
	var rows = 24
	var hits = {}
	for j in range(rows):
		if j%4 == 3:
			yield(get_tree(),"idle_frame")
			if job != auto_job: return
		for i in range(cols):
			var point = Vector2(lerp(x0,x1,(i+.5)/cols),lerp(y0,y1,(j+.5)/rows))
			var hit = pick(point)
			if hit == null: continue
			if not hits.has(hit[0]): hits[hit[0]] = []
			hits[hit[0]].append([point,hit[1]])
	# Thin nerves and vessels are mostly missed by the screen grid: sample their own surfaces.
	var view_rect = Rect2(Vector2(x0,y0),Vector2(x1-x0,y1-y0))
	var rays = 0
	for sid in meshes:
		var m = meshes[sid]
		if not m.visible or not records[sid].system in ["nerves","arteries","veins","lymph"]: continue
		if not bodies.has(sid) or bodies[sid].collision_layer == 0: continue
		if rays > 250:
			rays = 0
			yield(get_tree(),"idle_frame")
			if job != auto_job or not meshes[sid].visible: return
		for c in surface_samples(sid,16):
			rays += 1
			var w = m.global_transform.xform(c)
			if camera.is_position_behind(w): continue
			var sp = camera.unproject_position(w)
			if not view_rect.has_point(sp): continue
			if point_visible(sid,w):
				if not hits.has(sid): hits[sid] = []
				hits[sid].append([sp,w])
	# When soft tissue, vessels or nerves are shown, the skeleton is background: label it last.
	var foreground = false
	for s in ["muscles","arteries","veins","nerves","organs","lymph","joints","fascia"]:
		if visible_system.get(s,false): foreground = true
	var ranked = []
	for sid in hits:
		var rec = records[sid]
		var thin = rec.system in ["nerves","arteries","veins","lymph"]
		if sid == selected or hits[sid].size() < (2 if thin else 6): continue
		if rec.english.to_lower() in ["eyelashes","hairs of eyebrow","sclera","cornea","lens","iris"]: continue
		# Foreground tissue fills the label slots first; the skeleton only takes what is left.
		var tier = 0 if foreground and rec.system in ["bones","teeth","cartilage"] else 1
		ranked.append([tier*100000+hits[sid].size()*(4 if thin else 1),sid])
	ranked.sort_custom(self,"by_count")
	var limit = 9
	var used_names = {}
	for entry in ranked:
		if auto_pins.size() >= limit: break
		var sid = entry[1]
		var name_key = records[sid].ru
		if used_names.has(name_key): continue
		used_names[name_key] = true
		var list = hits[sid]
		var mean = Vector2.ZERO
		for h in list: mean += h[0]
		mean /= list.size()
		var best = list[0]
		for h in list:
			if h[0].distance_to(mean) < best[0].distance_to(mean): best = h
		var local = meshes[sid].global_transform.affine_inverse().xform(best[1])
		auto_pins.append({"sid":sid,"local":local,"visible":true})
	overlay_dirty = true

func by_count(a,b): return a[0] > b[0]
