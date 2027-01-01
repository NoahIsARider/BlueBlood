extends Node2D

# Blue Blood — four screens.
#   DESK    the painted desk is the menu; the objects on it are hot spots
#   MAP     the same map lifted off the desk, pins choose where to go
#   PLACE   empty painted room + a portrait standing in it + dialogue and choices
#   LEDGER  the painted book over a dimmed world, live numbers on the lines
# The printed furniture is shared across the painted surfaces.

const GOODS := [
	{"id": "syrup", "name": "COUGH BALM", "price": 0.55, "tags": ["sick"]},
	{"id": "iron", "name": "IRON AMPOULES", "price": 0.75, "tags": ["tired", "sick"]},
	{"id": "salve", "name": "JOINT SALVE", "price": 0.45, "tags": ["work", "pain"]},
	{"id": "wash", "name": "BREATH TABS", "price": 0.70, "tags": ["pride"]},
	{"id": "soap", "name": "SCRUB BLOCK", "price": 0.30, "tags": ["clean", "kids"]},
	{"id": "berry", "name": "BERRY CORDIAL", "price": 0.50, "tags": ["kids", "comfort"]},
	{"id": "tea", "name": "TEA", "price": 0.40, "tags": ["comfort", "lonely"]},
	{"id": "salt", "name": "VERMIN BAIT", "price": 0.35, "tags": ["clean"]},
]

const PEOPLE := [
	{"id": "venn", "name": "MARA VENN", "berth": 12, "door": "berth_a", "por": "venn",
	 "cash": 1.10, "trust": 3, "owes": 0.00, "wants": ["sick", "comfort"],
	 "greets": ["You again. The rent went up. My wages did not.",
		"You caught me before the shift. Say it quickly.",
		"The cough is worse. The doctor wants money I have not got.",
		"I am counting, so talk while I count."],
	 "asks": {"sick": "She looks at the bottle longer than she means to.",
		"comfort": "For a moment she is going to say yes to something small.",
		"kids": "She glances at the curtain and does not answer at once.",
		"pride": "She does not like being seen wanting a thing.",
		"work": "Two shifts a day. She knows what an aching body is."},
	 "beat": {"at": 3, "text": "The curtain moves and the coughing starts again. She does not mention it, and she does not move out of the doorway.",
		"opts": [{"label": "ask about the child", "trust": 1, "flag": "knows_child"},
				 {"label": "talk about the price", "trust": -1, "flag": ""}]}},
	{"id": "pratt", "name": "THE PRATTS", "berth": 9, "door": "berth_b", "por": "pratt",
	 "cash": 2.40, "trust": 2, "owes": 0.00, "wants": ["kids", "clean"],
	 "greets": ["Mind the boots. Four of them and none of them dry.",
		"Come in a step, the door sticks in the cold.",
		"The baby has been up since four. So have I.",
		"You are the third man with a case this month."],
	 "asks": {"kids": "She looks at the sleeping bundle, then at the box in your hand.",
		"clean": "She laughs, once, without much in it.",
		"comfort": "There is not much comfort in this room she did not make herself.",
		"pride": "She keeps this room neat. It is all she has to keep."},
	 "beat": {"at": 2, "text": "The jar of coppers is on the shelf with the lid off. She does not put the lid back while you are looking.",
		"opts": [{"label": "pretend not to see it", "trust": 1, "flag": ""},
				 {"label": "offer five cents off each item", "trust": 0, "flag": "discount"}]}},
	{"id": "rok", "name": "ROK", "berth": 31, "door": "berth_c", "por": "rok",
	 "cash": 0.35, "trust": 2, "owes": 2.20, "wants": ["comfort", "lonely"],
	 "greets": ["Leave it open. It is cold in here either way.",
		"You are the only one who knocks.",
		"There is nothing in the pot. That is not a complaint.",
		"The candle is the whole of it tonight."],
	 "asks": {"comfort": "He looks at the tea, then at the one cup on the crate.",
		"sick": "He says he is fine. He says it too quickly.",
		"lonely": "He does not move out of the doorway."},
	 "beat": {"at": 2, "text": "There is a second cup on the crate, upside down, and a ring worn into the wood where it has stood for years.",
		"opts": [{"label": "ask whose cup it was", "trust": 1, "flag": "knows_cup"},
				 {"label": "say nothing", "trust": 1, "flag": ""}]}},
	{"id": "dunn", "name": "DUNN", "berth": 7, "door": "berth_a", "por": "dunn",
	 "cash": 0.80, "trust": 1, "owes": 0.00, "wants": ["work", "pain"],
	 "greets": ["Late shift. Say it quick.",
		"Hand is bad tonight. Make it worth the standing.",
		"You woke the dog. He will get over it.",
		"I have eight minutes."],
	 "asks": {"work": "He flexes the wrapped hand without looking at it.",
		"pain": "He does not answer, which is an answer.",
		"clean": "He looks at his own floor and decides not to care."},
	 "beat": {"at": 3, "text": "The bandage has been changed and it was done badly. He keeps the hand behind the door frame, out of the light.",
		"opts": [{"label": "offer to wrap it properly", "trust": 2, "flag": "wrapped"},
				 {"label": "sell him the salve", "trust": 0, "flag": ""}]}},
	{"id": "halloran", "name": "OLD HALLORAN", "berth": 2, "door": "berth_b", "por": "halloran",
	 "cash": 3.20, "trust": 0, "owes": 0.00, "wants": ["pride", "tired"],
	 "greets": ["I have had a lifetime of men with cases.",
		"You are younger than the last one. He died.",
		"I am not buying. You may still say your piece.",
		"Say it from the step. The mat is clean."],
	 "asks": {"pride": "He looks at the bottle as though it had asked him a personal question.",
		"tired": "He is seventy and he has not sat down all day."},
	 "beat": {"at": 2, "text": "There is an iron tonic bottle on the shelf behind him, empty, put back in its proper place.",
		"opts": [{"label": "ask about the bottle", "trust": 1, "flag": "knows_wife"},
				 {"label": "say nothing", "trust": 0, "flag": ""}]}},
]

const REACT := {
	"venn": {
		"credit": "She counts it out of a tin behind the door. \"Not a word about this.\"",
		"cash": "Coins on the step, counted twice, before she takes the bottle.",
		"refuse": "She looks at the label, then at the curtain behind her. \"I cannot pay for that.\"",
		"debt": "She does not look up. \"Chalk it. And do not look at me like that.\"",
	},
	"pratt": {
		"credit": "She pays from a jar of coppers and asks whether you will be back before the ration runs out.",
		"cash": "The baby shifts on her shoulder while she finds the money.",
		"refuse": "She shakes her head, almost apologetic. \"The children eat first.\"",
		"debt": "\"I know,\" she says, before you ask. \"I know what is chalked.\"",
	},
	"rok": {
		"credit": "He puts the coin in your palm and holds it a moment longer than he needs to.",
		"cash": "He pays in small coin, arranged in a neat line on the crate.",
		"refuse": "He does not take it. \"Keep it for someone with money.\"",
		"debt": "\"It is in the book,\" he says. \"I have not forgotten. I have not got it.\"",
	},
	"dunn": {
		"credit": "He tells you to chalk it and goes back to the sink.",
		"cash": "He drops the coins in the case and shuts the door with his boot.",
		"refuse": "He does not bother to answer.",
		"debt": "\"You will get it Friday,\" he says, and means it no more than last Friday.",
	},
	"halloran": {
		"credit": "He pays from a fold of notes and does not thank you.",
		"cash": "The notes are old and crisp. He counts them twice as a reproach.",
		"refuse": "He lets the pause do the work.",
		"debt": "\"Men with cases always come back,\" he says. \"How tiresome.\"",
	},
}

const PLACES := [
	{"id": "berth_a", "bg": "berth_a", "name": "THE DOORS", "pin": Vector2(0.105, 0.275)},
	{"id": "hub", "bg": "hub", "name": "THE JUNCTION", "pin": Vector2(0.50, 0.945)},
	{"id": "bay", "bg": "bay", "name": "TRADE BAY", "pin": Vector2(0.845, 0.135)},
	{"id": "home", "bg": "home", "name": "YOUR ROOM", "pin": Vector2(0.135, 0.865)},
	{"id": "lift", "bg": "lift", "name": "LIFT MOUTH", "pin": Vector2(0.845, 0.865)},
]

const HOTSPOTS := [
	{"id": "map", "r": Rect2(0.015, 0.030, 0.445, 0.395), "label": "the route"},
	{"id": "book", "r": Rect2(0.470, 0.185, 0.480, 0.455), "label": "the book"},
	{"id": "case", "r": Rect2(0.010, 0.445, 0.295, 0.535), "label": "the case"},
	{"id": "comms", "r": Rect2(0.720, 0.680, 0.150, 0.250), "label": "who is home"},
	{"id": "mug", "r": Rect2(0.800, 0.005, 0.190, 0.215), "label": "end the day"},
	{"id": "coin", "r": Rect2(0.600, 0.660, 0.115, 0.245), "label": "market office"},
]

var st := {}
var screen := "desk"

var desk_layer: Control
var map_layer: Control
var place_layer: Control
var ledger_layer: Control
var desk_targets: Array[Button] = []
var place_bg: TextureRect
var place_por: TextureRect
var cap: Label
var dlg_text: Label
var dlg_opts: GridContainer
var dlg_col: VBoxContainer
var end_layer: Control
var end_title: Label
var end_body: Label
var led_left: Label
var led_right: Label
var toast: Label
var at_who := -1
var acts := 0
var sheet_rect := Vector2(1920, 1080)
var door_i := 0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var testing := args.has("--selftest") or args.has("--flowtest") or args.has("--shot") or args.has("--clicktest")
	if args.has("--playtest") or args.has("--savetest") or args.has("--routetest") or args.has("--markettest"):
		save_path = "res://.godot/blueblood_test_%d.json" % OS.get_process_id()
		testing = false
	suppress_save = testing
	_reset()
	if not testing:
		_load()
	_build()
	_show_desk()
	for a in args:
		if a == "--market":
			_show_market(1)
		elif a == "--samples":
			_show_case()
		elif a == "--radio":
			_show_comms()
		elif a == "--map":
			_show_map()
		elif a == "--ledger":
			_show_ledger()
		elif a.begins_with("--care="):
			var n := int(a.substr(7))
			for p in st["people"]:
				var w: Array = p["wants"]
				p["helped"] = []
				for i in mini(n, w.size()):
					p["helped"].append(w[i])
			_goto_place(1)
		elif a == "--ending":
			for p in st["people"]:
				p["helped"] = ["sick", "comfort", "work"]
			_show_end()
		elif a == "--labels":
			_show_desk()
			for h in HOTSPOTS:
				var r: Rect2 = h["r"]
				var lb := _text(desk_layer, 30, Color(1, 0.96, 0.88))
				lb.text = String(h["label"])
				lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				lb.position = Vector2(r.position.x * 1920.0, r.position.y * 1080.0)
				lb.size = Vector2(r.size.x * 1920.0, r.size.y * 1080.0)
		elif a == "--hotspots":
			_show_desk()
			_debug_boxes()
		elif a == "--bay":
			_goto_place(2)
		elif a == "--place":
			_goto_place(0)
		elif a.begins_with("--beat="):
			door_i = int(a.substr(7))
			_goto_place(0)
			_show_beat(at_who)
		elif a.begins_with("--who="):
			door_i = int(a.substr(6))
			_goto_place(0)
		elif a == "--pitch":
			_goto_place(0)
			_pitch(at_who)
	if args.has("--markettest"):
		_market_test()
	if args.has("--routetest"):
		_route_test()
	if args.has("--playtest"):
		_playtest()
	if args.has("--clicktest"):
		_clicktest()
	if args.has("--savetest"):
		_savetest()
	if args.has("--flowtest"):
		_flowtest()
	if args.has("--selftest"):
		_selftest()
	if args.has("--shot"):
		_shot()



func _playtest() -> void:
	var fails := 0
	var notes := []

	# --- 1. fresh desk, every hot spot responds and lands somewhere sensible
	_wipe()
	_show_desk()
	var expect := {"map": "map", "book": "ledger", "case": "desk", "comms": "desk", "mug": "desk", "coin": "desk"}
	for id in expect:
		_show_desk()
		_desk_action(String(id))
		await get_tree().process_frame
		var want := String(expect[id])
		if screen != want:
			fails += 1
			notes.append("hot spot %s landed on %s, wanted %s" % [id, screen, want])
		print("  desk/%s -> %s" % [id, screen])

	# --- 2. every place loads a plate and says something
	_show_desk()
	for i in PLACES.size():
		_goto_place(i)
		await get_tree().process_frame
		if place_bg.texture == null:
			fails += 1
			notes.append("place %s has no plate" % PLACES[i]["id"])
		if dlg_text.text == "":
			fails += 1
			notes.append("place %s says nothing" % PLACES[i]["id"])
		print("  place %-8s bg=%s line=%s" % [PLACES[i]["id"],
			PLACES[i]["bg"], dlg_text.text.split("
")[0].left(44)])

	# --- 3. one full door in detail: greet, beat, sell, ledger
	_wipe()
	door_i = 0
	_goto_place(0)
	await get_tree().process_frame
	var venn: Dictionary = st["people"][0]
	print("  door greet: ", dlg_text.text.split("
")[0].left(50))
	var before_stock := int(st["stock"]["syrup"])
	var before_delivered := float(st["delivered"])
	_offer(0, "syrup")
	await get_tree().process_frame
	print("  sold: ", dlg_text.text.split("
")[0].left(50))
	if int(st["stock"]["syrup"]) != before_stock - 1:
		fails += 1
		notes.append("stock did not drop on a sale")
	if float(st["delivered"]) <= before_delivered:
		fails += 1
		notes.append("delivered did not rise on a cash sale")
	if int(st["hour"]) != 1:
		fails += 1
		notes.append("the clock did not move on a sale")

	# a wrong good is refused and costs trust
	var t_before := int(st["people"][2]["trust"])
	_offer(2, "wash")
	await get_tree().process_frame
	print("  refused: ", dlg_text.text.split("
")[0].left(50))
	if int(st["people"][2]["trust"]) >= t_before:
		fails += 1
		notes.append("a refusal did not cost trust")

	# giving costs stock and buys trust
	var t2 := int(st["people"][2]["trust"])
	_gift(2)
	await get_tree().process_frame
	if int(st["people"][2]["trust"]) <= t2:
		fails += 1
		notes.append("a gift did not raise trust")

	# --- 4. the depot: draw stock on the account
	_wipe()
	_goto_place(2)
	await get_tree().process_frame
	var tea_before := int(st["stock"]["tea"])
	var adv_before := float(st.get("advanced", 0.0))
	_buy("tea", cost_of({"price": 0.40}))
	await get_tree().process_frame
	if int(st["stock"]["tea"]) != tea_before + 2:
		fails += 1
		notes.append("the depot did not add stock")
	if float(st.get("advanced", 0.0)) <= adv_before:
		fails += 1
		notes.append("the depot did not charge the account")

	# --- 5. ledger numbers agree with the state
	_show_ledger()
	await get_tree().process_frame
	if not led_left.text.contains("%.2f" % float(st["pocket"])):
		fails += 1
		notes.append("the ledger pocket does not match")
	print("  ledger: ", led_left.text.replace("
", " | ").left(70))

	# --- 6. save, wipe, load: the run survives
	var day_before := int(st["day"])
	var pocket_before := float(st["pocket"])
	_save()
	_reset()
	_load()
	if int(st["day"]) != day_before or abs(float(st["pocket"]) - pocket_before) > 0.001:
		fails += 1
		notes.append("the save did not restore")

	# --- 7. four weeks to the closing screen
	_wipe()
	for i in 40:
		if int(st["week"]) >= 5:
			break
		_end_day()
		await get_tree().process_frame
	if not end_layer.visible:
		fails += 1
		notes.append("the closing screen never appeared")
	print("  closing screen visible: ", end_layer.visible, "  week ", st["week"])


	# --- 8. beats fire once, and their options move trust
	_wipe()
	for wi in st["people"].size():
		var person: Dictionary = st["people"][wi]
		var beat_at := int(person["beat"]["at"])
		var fired := 0
		for visit in 4:
			door_i = wi
			_goto_place(0)
			await get_tree().process_frame
			if dlg_text.text.contains(String(person["beat"]["text"]).left(30)):
				fired += 1
				var before_trust := int(st["people"][wi]["trust"])
				_beat_take(wi, person["beat"]["opts"][0])
				await get_tree().process_frame
				print("  beat %-8s visit %d, trust %d -> %d" % [person["id"], visit + 1,
					before_trust, int(st["people"][wi]["trust"])])
		if fired != 1:
			fails += 1
			notes.append("%s played its scene %d times" % [person["id"], fired])

	# --- 9. asking for money moves coin or costs trust, never crashes
	_wipe()
	st["people"][2]["owes"] = 1.50
	st["people"][2]["cash"] = 1.50
	var owed_before := float(st["people"][2]["owes"])
	_collect(2)
	await get_tree().process_frame
	print("  collect: owed %.2f -> %.2f, pocket %.2f" % [owed_before,
		float(st["people"][2]["owes"]), float(st["pocket"])])
	if float(st["people"][2]["owes"]) > owed_before:
		fails += 1
		notes.append("collecting made the debt bigger")

	# --- 10. four hours close a day, and the day closes the door
	_wipe()
	_goto_place(0)
	await get_tree().process_frame
	for h in 4:
		_offer(0, "syrup")
		await get_tree().process_frame
	if int(st["hour"]) != 0 or int(st["day"]) != 2:
		fails += 1
		notes.append("four calls did not close the day")
	print("  after four calls: day %d hour %d place %s" % [st["day"], st["hour"], screen])

	# --- 11. the closing screen appears once, not every week after
	_wipe()
	for i in 60:
		if end_layer.visible:
			break
		_end_day()
		await get_tree().process_frame
	var seen := 0
	for i in 3:
		_show_desk()
		await get_tree().process_frame
		_end_day()
		await get_tree().process_frame
		if end_layer.visible:
			seen += 1
	if seen > 0:
		fails += 1
		notes.append("the closing screen came back %d more times" % seen)

	print("=== PLAYTEST %s ===" % ("PASS" if fails == 0 else "FAIL"))
	for n in notes:
		print("   ! ", n)
	get_tree().quit()

func _clicktest() -> void:
	print("=== click test: does the desk respond? ===")
	var fails := 0
	for h in HOTSPOTS:
		var r: Rect2 = h["r"]
		var at := Vector2((r.position.x + r.size.x * 0.5) * 1920.0, (r.position.y + r.size.y * 0.5) * 1080.0)
		_show_desk()
		await get_tree().process_frame
		var before := acts
		for pressed in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = pressed
			ev.position = at
			ev.global_position = at
			get_viewport().push_input(ev, true)
			await get_tree().process_frame
		await get_tree().process_frame
		var fired := acts > before
		print("  %-6s at %4d,%4d  fired=%s" % [h["id"], int(at.x), int(at.y), str(fired)])
		if not fired:
			fails += 1
	_show_desk()
	print("=== %s (%d of %d did nothing) ===" % ["PASS" if fails == 0 else "FAIL", fails, HOTSPOTS.size()])
	get_tree().quit()

func _savetest() -> void:
	print("=== save round trip ===")
	_wipe()
	st["day"] = 4
	st["pocket"] = 12.75
	st["delivered"] = 3.40
	st["stock"]["tea"] = 2
	st["people"][2]["owes"] = 1.85
	st["people"][2]["trust"] = 4
	st["people"][2]["visits"] = 3
	st["people"][2]["beat_done"] = true
	st["people"][2]["flags"] = ["knows_cup"]
	_save()
	var before := "%d/%.2f/%.2f/%d/%s" % [st["day"], st["pocket"], st["delivered"],
		int(st["stock"]["tea"]), str(st["people"][2]["flags"])]
	_reset()
	var ok := _load()
	var after := "%d/%.2f/%.2f/%d/%s" % [st["day"], st["pocket"], st["delivered"],
		int(st["stock"]["tea"]), str(st["people"][2]["flags"])]
	print("  before ", before)
	print("  after  ", after, "  loaded=", ok)
	print("  owes %.2f  trust %d  visits %d  beat %s" % [float(st["people"][2]["owes"]),
		int(st["people"][2]["trust"]), int(st["people"][2]["visits"]), str(st["people"][2]["beat_done"])])
	var pass_: bool = bool(ok) and before == after and abs(float(st["people"][2]["owes"]) - 1.85) < 0.001
	print("=== %s ===" % ("PASS" if pass_ else "FAIL"))
	_wipe()
	get_tree().quit()

func _flowtest() -> void:
	var fails := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	print("=== two weeks of knocking ===")
	for day in range(14):
		for h in range(4):
			var who := rng.randi_range(0, st["people"].size() - 1)
			at_who = who
			var wanted: Array = st["people"][who]["wants"]
			var pick := ""
			for g in GOODS:
				if int(st["stock"][g["id"]]) <= 0:
					continue
				for t in g["tags"]:
					if wanted.has(t):
						pick = g["id"]
			if pick == "":
				for g in GOODS:
					if int(st["stock"][g["id"]]) > 0:
						pick = g["id"]
			if pick == "":
				pick = "tea"
			if float(st["people"][who]["owes"]) > 0.4 and rng.randf() < 0.5:
				_collect(who)
			else:
				_offer(who, pick)
			for gid in st["stock"]:
				if int(st["stock"][gid]) < 0:
					print("  FAIL negative stock ", gid)
					fails += 1
			if float(st["delivered"]) < 0.0:
				print("  FAIL negative delivered")
				fails += 1
			if float(st["pocket"]) < -0.01:
				print("  FAIL pocket negative ", st["pocket"])
				fails += 1
		print("  day %d done: delivered %.2f pocket %.2f owed %.2f" % [
			st["day"], st["delivered"], st["pocket"], _total_owed()])
	var owed := _total_owed()
	var chalked := 0.0
	for p in st["people"]:
		chalked += float(p["owes"])
	var cond := []
	for p in st["people"]:
		cond.append("%s %s" % [String(p["name"]).split(" ")[0], _condition(p)])
	print("  care avg %.2f  |  %s" % [_avg_care(), ", ".join(cond)])
	print("  owed %.2f  chalked %.2f  week %d quota %.0f" % [owed, chalked, st["week"], st["quota"]])
	if abs(owed - chalked) > 0.001:
		print("  FAIL owed mismatch"); fails += 1
	if int(st["week"]) < 2:
		print("  FAIL weeks did not advance"); fails += 1
	print("=== %s (%d failures) ===" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit()

func _total_owed() -> float:
	var t := 0.0
	for p in st["people"]:
		t += float(p["owes"])
	return t

func _selftest() -> void:
	print("--- three pitches ---")
	for who in [0, 1, 2]:
		at_who = who
		_offer(who, "syrup")
		print("  ", dlg_text.text)
	print("  delivered=%.2f pocket=%.2f hour=%d" % [st["delivered"], st["pocket"], st["hour"]])
	print("--- right goods for the right room ---")
	at_who = 1
	_offer(1, "soap")
	print("  ", dlg_text.text)
	at_who = 3
	_offer(3, "salve")
	print("  ", dlg_text.text)
	_draw_ledger()
	print("--- ledger ---")
	print(led_left.text.replace("
", " | "))
	print(led_right.text.replace("
", " | "))
	print("--- days ---")
	for i in 8:
		_end_day()
	print("  day=%d hour=%d week=%d quota=%.0f" % [st["day"], st["hour"], st["week"], st["quota"]])
	get_tree().quit()

func _reset() -> void:
	var stock := {}
	for g in GOODS:
		stock[g["id"]] = 6
	st = {"orders": [-1,-1,-1,-1], "day": 1, "hour": 0, "week": 1, "quota": 6.0, "delivered": 0.0,
		"pocket": 6.0, "advanced": 0.0, "stock": stock, "people": PEOPLE.duplicate(true), "ledger": []}
	for p in st["people"]:
		p["visits"] = 0
		p["beat_done"] = false
		p["flags"] = []
		p["helped"] = []

func _build() -> void:
	desk_layer = _layer(1)
	place_layer = _layer(3)
	map_layer = _layer(4)
	ledger_layer = _layer(5)
	var ui := _layer(6)

	_art(desk_layer, "res://art/ui/desk.png")

	cap = _text(ui, 28, Color(1, 0.95, 0.88))
	cap.position = Vector2(48, 30)

	toast = _text(ui, 24, Color(1, 0.93, 0.78))
	toast.position = Vector2(48, 992)
	toast.size = Vector2(1800, 60)
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD
	toast.modulate.a = 0.0

	_build_desk_hotspots()
	_build_map()
	_build_place()
	_build_ledger()
	_build_end()
	_fit_out(ui)

func _layer(n: int) -> Control:
	var cl := CanvasLayer.new()
	cl.layer = n
	add_child(cl)
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(c)
	return c

func _art(parent: Control, path: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path)
	t.ignore_texture_size = true
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t

func _text(parent_: Control, size: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.03, 0.92))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_.add_child(l)
	return l


# ------------------------------------------------------------ save
var save_path := "user://blueblood_save.json"

var suppress_save := false

func _save() -> void:
	if suppress_save:
		return
	var people := []
	for p in st["people"]:
		people.append({"id": p["id"], "cash": p["cash"], "trust": p["trust"], "owes": p["owes"],
			"visits": p["visits"], "beat_done": p["beat_done"], "flags": p["flags"], "helped": p["helped"]})
	var data := {"version": 3, "orders": st.orders, "posted": st.get("posted", 0), "day": st["day"], "hour": st["hour"], "week": st["week"],
		"quota": st["quota"], "delivered": st["delivered"], "pocket": st["pocket"],
		"stock": st["stock"], "people": people, "ledger": st["ledger"],
		"advanced": st.get("advanced", 0.0), "ended": st.get("ended", false)}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "	"))
		f.close()

func _has_save() -> bool:
	return FileAccess.file_exists(save_path)

func _load() -> bool:
	if not _has_save():
		return false
	var f := FileAccess.open(save_path, FileAccess.READ)
	if not f:
		return false
	var txt := f.get_as_text()
	f.close()
	var data = JSON.parse_string(txt)
	if typeof(data) != TYPE_DICTIONARY:
		return false
	_reset()
	var orders = data.get("orders",[])
	if orders is Array:
		for i in mini(4,orders.size()):
			st.orders[i] = clampi(int(orders[i]),-1,2)
	st["posted"] = int(data.get("posted", 0))
	st["ended"] = bool(data.get("ended", false))
	st["day"] = int(data.get("day", 1))
	st["hour"] = int(data.get("hour", 0))
	st["week"] = int(data.get("week", 1))
	st["quota"] = float(data.get("quota", 6.0))
	st["delivered"] = float(data.get("delivered", 0.0))
	st["pocket"] = float(data.get("pocket", 6.0))
	st["advanced"] = float(data.get("advanced", 0.0))
	var stock: Dictionary = data.get("stock", {})
	for gid in stock:
		if st["stock"].has(gid):
			st["stock"][gid] = int(stock[gid])
	for saved in data.get("people", []):
		for p in st["people"]:
			if String(p["id"]) == String(saved.get("id", "")):
				p["cash"] = float(saved.get("cash", p["cash"]))
				p["trust"] = int(saved.get("trust", p["trust"]))
				p["owes"] = float(saved.get("owes", p["owes"]))
				p["visits"] = int(saved.get("visits", 0))
				p["beat_done"] = bool(saved.get("beat_done", false))
				p["flags"] = saved.get("flags", [])
				p["helped"] = saved.get("helped", [])
	var led = data.get("ledger", [])
	st["ledger"] = led if typeof(led) == TYPE_ARRAY else []
	return true

func _wipe() -> void:
	if _has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	_reset()
	_save()
	_show_desk()
	_say("a clean book. day one, and the same six credits.")

# ------------------------------------------------------------ desk
func _build_desk_hotspots() -> void:
	for h in HOTSPOTS:
		var r: Rect2 = h["r"]
		var b := Button.new()
		b.flat = true
		b.position = Vector2(r.position.x * 1920.0, r.position.y * 1080.0)
		b.size = Vector2(r.size.x * 1920.0, r.size.y * 1080.0)
		var sid := String(h["id"])
		b.pressed.connect(func() -> void:
			_desk_action(sid))
		desk_targets.append(b)
		desk_layer.add_child(b)

func _debug_boxes() -> void:
	for h in HOTSPOTS:
		var r: Rect2 = h["r"]
		var box := ColorRect.new()
		box.color = Color(1, 0.1, 0.1, 0.28)
		box.position = Vector2(r.position.x * 1920.0, r.position.y * 1080.0)
		box.size = Vector2(r.size.x * 1920.0, r.size.y * 1080.0)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desk_layer.add_child(box)
		var tag := _text(desk_layer, 22, Color(1, 0.95, 0.4))
		tag.text = String(h["id"])
		tag.position = box.position + Vector2(8, 4)

func _desk_action(id: String) -> void:
	acts += 1
	match id:
		"map":
			_show_map()
		"book":
			_show_ledger()
		"case":
			_show_case()
		"comms":
			_show_comms()
		"mug":
			_end_day()
		"coin":
			_show_market()

func _show_desk() -> void:
	if fade:
		fade.kill()
	toast.modulate.a = 0.0
	screen = "desk"
	cap.visible = true
	if end_layer:
		end_layer.visible = false
	desk_layer.visible = true
	map_layer.visible = false
	place_layer.visible = false
	ledger_layer.visible = false
	tray.hide()
	cap.text = "BLUE BLOOD    /    RING 03"
	_update_strip()

func _say(t: String) -> void:
	if fade:
		fade.kill()
	toast.text = t
	fade = create_tween()
	var tw := fade
	tw.tween_property(toast, "modulate:a", 1.0, 0.12)
	tw.tween_interval(3.6)
	tw.tween_property(toast, "modulate:a", 0.0, 0.6)

# ------------------------------------------------------------ map
func _build_map() -> void:
	var dark := ColorRect.new()
	dark.color = Color(0.03, 0.04, 0.05, 0.9)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_layer.add_child(dark)

	# the opened map is its own painting; if it is not there yet, fall back to the desk crop
	var sheet := TextureRect.new()
	sheet.texture = load("res://art/ui/map_full.png")
	sheet.ignore_texture_size = true
	sheet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sheet.position = Vector2(0, 0)
	sheet.size = Vector2(1920, 1080)
	map_layer.add_child(sheet)
	sheet_rect = Vector2(1920, 1080)

	for i in PLACES.size():
		var pin := Button.new()
		pin.flat = true
		pin.text = String(PLACES[i]["name"])
		pin.add_theme_font_size_override("font_size", 21)
		pin.add_theme_color_override("font_color", Color(0.13, 0.09, 0.06, 0.92))
		pin.add_theme_color_override("font_hover_color", Color(0.62, 0.20, 0.08))
		pin.add_theme_color_override("font_hover_pressed_color", Color(0.62, 0.20, 0.08))
		pin.add_theme_color_override("font_outline_color", Color(0.98, 0.94, 0.85, 0.95))
		pin.add_theme_constant_override("outline_size", 6)
		var pp: Vector2 = PLACES[i]["pin"]
		pin.position = Vector2(sheet_rect.x * pp.x - 110.0, sheet_rect.y * pp.y - 20.0)
		pin.size = Vector2(220, 46)
		var idx := i
		pin.pressed.connect(func() -> void: _goto_place(idx))
		Print.button(pin, 21)
		map_layer.add_child(pin)

	var back := Button.new()
	back.flat = true
	back.text = "back to the desk"
	back.add_theme_font_size_override("font_size", 22)
	back.add_theme_color_override("font_color", Color(1, 0.9, 0.75, 0.75))
	back.position = Vector2(250, 986)
	back.pressed.connect(_show_desk)
	Print.button(back, 22)
	map_layer.add_child(back)


func _build_end() -> void:
	end_layer = _layer(7)
	end_layer.visible = false

	var dark := ColorRect.new()
	dark.color = Color(0.02, 0.03, 0.04, 0.94)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	end_layer.add_child(dark)

	end_title = _text(end_layer, 38, Color(1, 0.94, 0.84))
	end_title.position = Vector2(180, 150)
	end_title.size = Vector2(1500, 60)

	end_body = _text(end_layer, 26, Color(0.92, 0.9, 0.84))
	end_body.position = Vector2(180, 236)
	end_body.size = Vector2(1280, 640)
	end_body.autowrap_mode = TextServer.AUTOWRAP_WORD

	var again := Button.new()
	again.flat = true
	again.text = "begin the route again"
	again.add_theme_font_size_override("font_size", 24)
	again.add_theme_color_override("font_color", Color(1, 0.84, 0.5))
	again.position = Vector2(180, 972)
	again.pressed.connect(_wipe)
	end_layer.add_child(again)

func _show_end() -> void:
	end_title.text = "THE ROUTE, AFTER FOUR WEEKS"
	var lines := []
	for p in st["people"]:
		lines.append("%s, berth %d — %s" % [p["name"], p["berth"], _condition(p)])
	lines.append("")
	var looked := 0
	for p in st["people"]:
		if _care(p) >= 3:
			looked += 1
	if looked >= 4:
		lines.append("Almost every door on this ring is warmer than it was. They do not thank you, and you would not know what to say if they did.")
	elif looked >= 2:
		lines.append("Two or three rooms are better than they were. The rest still count their coins twice. It is not nothing.")
	elif looked >= 1:
		lines.append("One room is warmer. You will take that.")
	else:
		lines.append("The book is full of names and the rooms are the same. You sold things. That is all you did.")
	lines.append("")
	var welfare := 0
	var count := 0
	for i in st.orders.size():
		if st.orders[i] >= 0:
			count += 1
			welfare += int(Market.receipt(i+1,st.orders[i]).welfare)
	if count:
		lines.append("Public orders filled    %d / 4     •     Net welfare on those orders    %+.2f" % [count,welfare/100.0])
	lines.append("The company has posted a new quota to your desk. It does not know any of this.")
	end_body.text = "
".join(lines)
	desk_layer.visible = false
	map_layer.visible = false
	place_layer.visible = false
	ledger_layer.visible = false
	screen = "ending"
	end_layer.visible = true
	cap.visible = false
	_update_strip()
	toast.modulate.a = 0.0

func _show_map() -> void:
	tray.hide()
	screen = "map"
	cap.visible = true
	desk_layer.visible = false
	map_layer.visible = true
	cap.text = "RING 03    /    ROUTE MAP"
	_update_strip()

func _goto_place(i: int) -> void:
	tray.hide()
	cap.visible = true
	var pl: Dictionary = PLACES[i]
	at_who = _who_here(String(pl["id"]))
	var bg_id := String(pl["bg"])
	if String(pl["id"]) == "hub" and _avg_care() >= 1.5:
		bg_id = "hub_late"
	if at_who >= 0:
		bg_id = String(st["people"][at_who]["door"])
	place_bg.texture = load("res://art/bg/%s.png" % bg_id)
	map_layer.visible = false
	ledger_layer.visible = false
	desk_layer.visible = false
	place_layer.visible = true
	screen = "place"
	at_who = _who_here(String(pl["id"]))
	if at_who >= 0:
		var who_p: Dictionary = st["people"][at_who]
		cap.text = "BERTH %d   ·   %s" % [who_p["berth"], who_p["name"]]
	else:
		cap.text = String(pl["name"])
	if at_who >= 0:
		var p: Dictionary = st["people"][at_who]
		place_por.texture = load("res://art/por/%s.png" % p["por"])
		place_por.visible = true
		p["visits"] = int(p["visits"]) + 1
		var beat: Dictionary = p["beat"]
		if int(p["visits"]) >= int(beat["at"]) and not bool(p["beat_done"]):
			_show_beat(at_who)
		else:
			_speak(_greet_line(p), p)
		_save()
	else:
		place_por.visible = false
		match String(pl["id"]):
			"bay":
				_bay_menu()
			"home":
				_home_menu()
			"hub":
				_notice()
			"lift":
				_say_at("The cage is down. It smells of oil and somebody's dinner. A folded note is caught in the grille.")
				dlg_opts.add_child(_opt("Read the junction notice", func(): _goto_place(1)))
				dlg_opts.add_child(_opt("Ride up to the doors", func(): _goto_place(0)))
			_:
				_say_at("")

	_update_strip()

func _who_here(place: String) -> int:
	if place != "berth_a":
		return -1
	door_i = wrapi(door_i, 0, st["people"].size())
	return door_i

func _next_door() -> void:
	door_i = wrapi(door_i + 1, 0, st["people"].size())
	_goto_place(0)

# ------------------------------------------------------------ place
func _build_place() -> void:
	place_bg = _art(place_layer, "res://art/bg/hub.png")

	place_por = TextureRect.new()
	place_por.ignore_texture_size = true
	place_por.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var por_h := 1075.0
	place_por.size = Vector2(por_h * 2.0 / 3.0, por_h)
	place_por.position = Vector2(1120, 1080.0 - por_h + 18.0)
	place_layer.add_child(place_por)

	var scrim := TextureRect.new()
	scrim.texture = load("res://art/ui/scrim_bottom.png")
	scrim.ignore_texture_size = true
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_layer.add_child(scrim)

	# text and choices share one column, so long lines push the choices down
	dlg_col = VBoxContainer.new()
	dlg_col.position = Vector2(64, 128)
	dlg_col.size = Vector2(1040, 900)
	dlg_col.alignment = BoxContainer.ALIGNMENT_END
	dlg_col.add_theme_constant_override("separation", 14)
	place_layer.add_child(dlg_col)

	dlg_text = _text(dlg_col, 30, Color(1, 0.96, 0.9))
	dlg_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	dlg_text.custom_minimum_size = Vector2(1040, 0)
	dlg_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	dlg_opts = GridContainer.new()
	dlg_opts.columns = 1
	dlg_opts.custom_minimum_size = Vector2(1040, 0)
	dlg_opts.add_theme_constant_override("h_separation", 24)
	dlg_opts.add_theme_constant_override("v_separation", 9)
	dlg_col.add_child(dlg_opts)

	var back := Button.new()
	back.flat = true
	back.text = "back to the desk"
	back.add_theme_font_size_override("font_size", 22)
	back.add_theme_color_override("font_color", Color(1, 0.9, 0.75, 0.7))
	back.position = Vector2(1650, 30)
	back.pressed.connect(_show_desk)
	Print.button(back, 22)
	place_layer.add_child(back)

func _opt(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.flat = true
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(470, 56)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Print.button(b)
	b.pressed.connect(cb)
	return b

func _layout_opts(cols: int) -> void:
	dlg_opts.columns = cols
	dlg_opts.add_theme_constant_override("h_separation", 26 if cols == 1 else 18)

func _clear_opts() -> void:
	_layout_opts(1)
	for c in dlg_opts.get_children():
		dlg_opts.remove_child(c)
		c.queue_free()

func _greet_line(p: Dictionary) -> String:
	if int(p.visits) % 4 == 0:
		for key in p.flags:
			if RETURN_LINES.has(key):
				return RETURN_LINES[key]
	var gs: Array = p["greets"]
	if gs.is_empty():
		return ""
	return String(gs[(int(p["visits"]) - 1) % gs.size()])

func _show_beat(who: int) -> void:
	var p: Dictionary = st["people"][who]
	var beat: Dictionary = p["beat"]
	dlg_text.text = "%s
— %s" % [String(beat["text"]), p["name"]]
	_clear_opts()
	for o in beat["opts"]:
		var opt: Dictionary = o
		dlg_opts.add_child(_opt(String(opt["label"]), func() -> void: _beat_take(who, opt)))

func _beat_take(who: int, opt: Dictionary) -> void:
	var p: Dictionary = st["people"][who]
	p["beat_done"] = true
	p["trust"] = clampi(int(p["trust"]) + int(opt["trust"]), 0, 5)
	var flag := String(opt["flag"])
	if flag != "":
		var flags: Array = p["flags"]
		if not flags.has(flag):
			flags.append(flag)
	_save()
	_speak(_greet_line(p), p)

func _speak(line: String, p: Dictionary) -> void:
	dlg_text.text = "%s\n— %s" % [line, String(p["name"])]
	_clear_opts()
	var who := at_who
	dlg_opts.add_child(_opt("show what is in the case", func() -> void: _pitch(who)))
	dlg_opts.add_child(_opt("ask about what is chalked in the book", func() -> void: _ask_debt(who)))
	dlg_opts.add_child(_opt("leave it for today", func() -> void: _show_desk()))
	dlg_opts.add_child(_opt("knock at the next door", func() -> void: _next_door()))

func _say_at(line: String) -> void:
	dlg_text.text = line
	_clear_opts()
	dlg_opts.add_child(_opt("back to the desk", func() -> void: _show_desk()))

func _ask_line(p: Dictionary, tag: String) -> String:
	var table: Dictionary = p.get("asks", {})
	return String(table.get(tag, ""))

func _voice(p: Dictionary, key: String) -> String:
	var table: Dictionary = REACT.get(String(p["id"]), {})
	return String(table.get(key, ""))

func _ask_debt(who: int) -> void:
	var p: Dictionary = st["people"][who]
	if float(p["owes"]) <= 0.0:
		dlg_text.text = "Nothing on the slate. %s watches to see whether that is good news." % p["name"]
	else:
		dlg_text.text = "%s   ·   %.2f

%s" % [p["name"], p["owes"], _voice(p, "debt")]
	_clear_opts()
	if float(p["owes"]) > 0.0:
		dlg_opts.add_child(_opt("ask for what is owed", func() -> void: _collect(who)))
	dlg_opts.add_child(_opt("show the case anyway", func() -> void: _pitch(who)))
	dlg_opts.add_child(_opt("leave", func() -> void: _show_desk()))

func _collect(who: int) -> void:
	var p: Dictionary = st["people"][who]
	var owed := float(p["owes"])
	var cash := float(p["cash"])
	var paid: float = min(owed, cash)
	var odds := 0.18 + 0.12 * float(p["trust"])
	var got: float = paid if randf() < odds else 0.0
	if got > 0.0:
		p["owes"] = owed - got
		p["cash"] = cash - got
		st["pocket"] = float(st["pocket"]) + got
		st["delivered"] = float(st["delivered"]) + got
		dlg_text.text = "%.2f, counted out slowly and without a word about it." % got
		if float(p["owes"]) < 0.01:
			p["owes"] = 0.0
	else:
		p["trust"] = max(0, int(p["trust"]) - 1)
		dlg_text.text = _voice(p, "debt")
	_tick()
	_clear_opts()
	dlg_opts.add_child(_opt("go on", func() -> void: _show_desk()))
	dlg_opts.add_child(_opt("knock at the next door", func() -> void: _next_door()))

func _quote(who: int, g: Dictionary) -> float:
	var discount := 0.05 if st.people[who].flags.has("discount") else 0.0
	return snappedf(float(g.price) - discount, 0.01)

func _pitch(who: int, giving := false) -> void:
	var p: Dictionary = st.people[who]
	dlg_text.text = "Choose a gift for %s. No money changes hands." % p.name if giving else "%s waits.    /    Price per item    /    1 hour" % p.name
	_clear_opts()
	_layout_opts(2)
	for i in GOODS.size():
		var g: Dictionary = GOODS[i]
		var gid: String = g.id
		var b := _opt("%s    %.2f    ×%d" % [g.name, _quote(who,g), st.stock[gid]], func():
			if giving:
				_gift(who, gid)
			else:
				_offer(who, gid))
		Print.sample(b,i)
		b.disabled = st.stock[gid] <= 0
		b.tooltip_text = USES[i]
		dlg_opts.add_child(b)
	dlg_opts.add_child(_opt("Sell instead" if giving else "Choose a gift", func(): _pitch(who, not giving)))
	dlg_opts.add_child(_opt("Close the case", func(): _speak(_greet_line(p),p)))

func _offer(who: int, gid: String) -> void:
	if st.stock.get(gid,0) <= 0:
		return
	var p: Dictionary = st["people"][who]
	var g := {}
	for x in GOODS:
		if x["id"] == gid:
			g = x
	var fit := 0
	var hit := ""
	for t in g["tags"]:
		if p["wants"].has(t):
			fit += 3
			if hit == "" or (p.helped.has(hit) and not p.helped.has(t)):
				hit = String(t)
	var price: float = _quote(who,g)
	var cash: float = float(p["cash"])
	var line := ""
	if fit >= 3 and cash >= price:
		_note_care(p, hit)
		st["stock"][gid] = int(st["stock"][gid]) - 1
		st["delivered"] = float(st["delivered"]) + price
		st["pocket"] = float(st["pocket"]) + price
		p["cash"] = cash - price
		p["trust"] = min(5, int(p["trust"]) + 1)
		line = "%s

%s

The case is lighter by one." % [_ask_line(p, hit), _voice(p, "cash")]
	elif fit >= 3:
		_note_care(p, hit)
		st["stock"][gid] = int(st["stock"][gid]) - 1
		p["owes"] = float(p["owes"]) + price
		st["ledger"].append({"who": p["name"], "amount": price})
		line = "%s

%s

%.2f chalked in the book." % [_ask_line(p, hit), _voice(p, "credit"), price]
	elif fit > 0:
		p["trust"] = max(0, int(p["trust"]) - 1)
		line = _voice(p, "refuse")
	else:
		p["trust"] = max(0, int(p["trust"]) - 1)
		line = "%s

That was the wrong thing to bring out." % _voice(p, "refuse")
	_tick()
	_after(line, p)

func _note_care(p: Dictionary, tag: String) -> void:
	var helped: Array = p["helped"]
	if tag != "" and not helped.has(tag):
		helped.append(tag)

func _care(p: Dictionary) -> int:
	return (p.get("helped", []) as Array).size()

func _condition(p: Dictionary) -> String:
	var c := _care(p)
	if c <= 0:
		return "cold"
	elif c == 1:
		return "barely holding"
	elif c == 2:
		return "steadier"
	return "looked after"

func _avg_care() -> float:
	var t := 0.0
	for p in st["people"]:
		t += float(_care(p))
	return t / max(1.0, float(st["people"].size()))

func _gift(who: int, gid := "") -> void:
	if gid == "":
		for item in st.stock:
			if st.stock[item] > 0:
				gid = item
				break
	if st.stock.get(gid,0) <= 0:
		return
	var p: Dictionary = st.people[who]
	st.stock[gid] -= 1
	_note_care(p, "gift")
	p.trust = mini(5, int(p.trust) + 2)
	_tick()
	_after("You hand it over and say nothing about money. %s looks at the floor." % p["name"], p)

func _after(line: String, p: Dictionary) -> void:
	if screen != "place":
		if screen == "desk" and int(st.day) % 7 != 1:
			_say("Day %d    /    %s" % [st.day, line.split("\n")[-1]])
		return
	dlg_text.text = line
	_clear_opts()
	dlg_opts.add_child(_opt("go on", func() -> void: _show_desk()))
	dlg_opts.add_child(_opt("stay a moment", func() -> void: _speak(_greet_line(p), p)))
	dlg_opts.add_child(_opt("knock at the next door", func() -> void: _next_door()))

func _bay_menu() -> void:
	place_por.texture = load("res://art/por/keeper.png")
	place_por.visible = true
	cap.text = "DEPOT   ·   RING 3   ·   WALKER & SONS"
	dlg_text.text = "The clerk does not look up from the clipboard.
\"Drawn against your account, same as everyone. Sign here.\"
— THE DEPOT CLERK"
	_depot_stock()

func _depot_stock() -> void:
	_clear_opts()
	_layout_opts(2)
	for i in GOODS.size():
		var g: Dictionary = GOODS[i]
		var gid: String = g.id
		var cost := cost_of(g)
		var b := _opt("%s  +2    %.2f" % [g.name, cost], func(): _buy(gid,cost))
		Print.sample(b,i)
		b.tooltip_text = "%d in case" % st.stock[gid]
		dlg_opts.add_child(b)
	dlg_opts.add_child(_opt("Done    /    Back to desk", _show_desk))
	Print.label(dlg_opts, "Credit used    %.2f / %.2f" % [st.advanced, st.quota * 1.5], Vector2.ZERO, 24, Print.BRASS)

func cost_of(g: Dictionary) -> float:
	return snappedf(float(g["price"]) * 0.4, 0.01)

func _buy(gid: String, cost: float) -> void:
	if float(st.get("advanced", 0.0)) + cost <= float(st["quota"]) * 1.5:
		st["advanced"] = float(st.get("advanced", 0.0)) + cost
		st["stock"][gid] = int(st["stock"][gid]) + 2
		_tick()
		if screen != "place":
			return
		_refresh_after_buy("%s into the case. Charged to your account, not paid for." % _good_name(gid))
	else:
		_refresh_after_buy("Your account is at its limit. The clerk says nothing, which is the company's way of saying it.")

func _good_name(gid: String) -> String:
	for g in GOODS:
		if String(g["id"]) == gid:
			return String(g["name"])
	return gid

func _refresh_after_buy(line: String) -> void:
	dlg_text.text = line + "
— THE DEPOT CLERK"
	_depot_stock()

func _home_menu() -> void:
	dlg_text.text = "Your own room. The book is on the desk and the case is by the door.\nDay %d, hour %d of four." % [st["day"], st["hour"]]
	_clear_opts()
	dlg_opts.add_child(_opt("open the book", func() -> void: _show_ledger()))
	dlg_opts.add_child(_opt("sleep, end the day", func() -> void: _end_day()))

# ------------------------------------------------------------ ledger
func _build_ledger() -> void:
	var dark := ColorRect.new()
	dark.color = Color(0.03, 0.04, 0.05, 0.86)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	ledger_layer.add_child(dark)

	var book := TextureRect.new()
	book.texture = load("res://art/ui/book.png")
	book.ignore_texture_size = true
	book.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	book.position = Vector2(200, 54)
	book.size = Vector2(1520, 972)
	ledger_layer.add_child(book)

	led_left = _ink(ledger_layer, Vector2(372, 186), Vector2(500, 780))
	led_right = _ink(ledger_layer, Vector2(1032, 186), Vector2(410, 780))

	var wipe := Button.new()
	Print.button(wipe,21)
	wipe.text = "burn the book and start again"
	wipe.position = Vector2(1180, 1000)
	var confirm := ConfirmationDialog.new()
	confirm.title = "Start again?"
	confirm.dialog_text = "Erase this route and all four weeks of progress?"
	confirm.confirmed.connect(_wipe)
	ledger_layer.add_child(confirm)
	wipe.pressed.connect(func(): confirm.popup_centered())
	ledger_layer.add_child(wipe)

	var back := Button.new()
	back.flat = true
	back.text = "close the book"
	back.add_theme_font_size_override("font_size", 22)
	back.add_theme_color_override("font_color", Color(1, 0.92, 0.8, 0.8))
	back.position = Vector2(240, 1000)
	back.pressed.connect(_show_desk)
	Print.button(back, 22)
	ledger_layer.add_child(back)

func _ink(parent_: Control, pos: Vector2, size: Vector2) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.add_theme_font_override("font", load("res://art/fonts/Inkfree.ttf"))
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color(0.17, 0.11, 0.08))
	parent_.add_child(l)
	return l

func _show_ledger() -> void:
	tray.hide()
	screen = "ledger"
	cap.visible = false
	_update_strip()
	_draw_ledger()
	desk_layer.visible = false
	map_layer.visible = false
	place_layer.visible = false
	ledger_layer.visible = true

func _draw_ledger() -> void:
	led_left.text = "WEEK %d     DAY %d     HOUR %d\n\nQUOTA      %.0f\nDELIVERED  %.2f\nSHORT      %.2f\n\nPOCKET     %.2f
ADVANCED   %.2f" % [
		st["week"], st["day"], st["hour"], st["quota"], st["delivered"],
		max(0.0, float(st["quota"]) - float(st["delivered"])), st["pocket"],
		float(st.get("advanced", 0.0))]
	var r := "ACCOUNTS\n\n"
	var any := false
	for p in st["people"]:
		if float(p["owes"]) > 0.0:
			r += "%-9s %5.2f\n" % [String(p["name"]).split(" ")[-1], p["owes"]]
			any = true
	if not any:
		r += "nothing owed.\nnot yet."
	led_right.text = r + "\nTOTAL   %.2f" % _total_owed()
	if st.week <= NOTES.size():
		var note: Array = NOTES[int(st.week)-1]
		var status := "Delivered" if st.get("posted",0) == st.week else "At the junction"
		led_left.text += "\n\nBOARD   /   %s\n%s\n%s" % [status, note[2], _good_name(note[0])]
	led_left.text += "\n\nMARKET"
	for i in st.orders.size():
		if st.orders[i] >= 0:
			var deal := Market.receipt(i+1,st.orders[i])
			led_left.text += "\nW%d    %d units    +%.2f" % [i+1,deal.q,deal.seller*deal.q/100.0]
		elif i+1 == st.week:
			led_left.text += "\nW%d    Open at the coins" % st.week
	led_right.text += "\n\nCALLS"
	for person in st.people:
		led_right.text += "\n%02d    %s    %d" % [person.berth,person.name,person.visits]

# ------------------------------------------------------------ time
func _tick() -> void:
	st["hour"] = int(st["hour"]) + 1
	if int(st["hour"]) >= 4:
		_end_day()
	else:
		_save()
		_update_strip()

func _end_day() -> void:
	var made: bool = float(st.delivered) + 0.00001 >= float(st.quota)
	st["day"] = int(st["day"]) + 1
	st["hour"] = 0
	for p in st["people"]:
		p["cash"] = float(p["cash"]) + randf_range(0.30, 0.95) + 0.12 * float(_care(p))
	if int(st["day"]) % 7 == 1:
		st["week"] = int(st["week"]) + 1
		st["quota"] = 6.0 + 2.0 * (int(st["week"]) - 1)
		st["delivered"] = 0.0
		st["advanced"] = 0.0
		if int(st["week"]) >= 5 and not bool(st.get("ended", false)):
			st["ended"] = true
			_save()
			_show_end()
			return
	_save()
	var week_over: bool = int(st["hour"]) == 0 and int(st["day"]) % 7 == 1
	_show_desk()
	if week_over:
		_say("the week closes. %s" % ("the number is made. the company says nothing, which is praise." if made else "short. it goes in a letter, and the letter goes in a file."))
	else:
		_say("day %d. %.2f of %.0f. the station does not care either way." % [st["day"], st["delivered"], st["quota"]])

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		_show_desk()

func _shot() -> void:
	get_viewport().gui_disable_input = true
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var dest := "user://shot.png"
	if not OS.has_feature("template"):
		dest = ProjectSettings.globalize_path("res://shot.png")
	img.save_png(dest)
	print("shot ", screen, " -> ", ProjectSettings.globalize_path(dest))
	get_tree().quit()

const Print := preload("res://scripts/print_shop.gd")
const RETURN_LINES := {
	"knows_child": "He asks after the man with the little bottles. You have a name now, of sorts.",
	"discount": "I put the difference in the boot jar. Another inch of rain and we will need it.",
	"knows_cup": "My brother used to turn his cup over like that. Keeps the filings out, he said.",
	"wrapped": "Held through a double shift, that knot of yours. Show me again before you go.",
	"knows_wife": "She kept buttons in the tonic bottles. Shake that one and you will hear her good coat."
}
const USES := ["A night cough", "Long shifts", "Stiff joints", "Before inspection", "Laundry day", "A treat for the little ones", "Company for one", "For the vents"]
var tray: Control
var strip: HBoxContainer
var clock: Label
var till: Label
var quota: Label
var fade: Tween
var meter: ColorRect
var shifts: Array[ColorRect] = []

func _fit_out(ui: Control) -> void:
	tray = _layer(8)
	tray.hide()
	strip = HBoxContainer.new()
	strip.position = Vector2(40, 26)
	strip.add_theme_constant_override("separation", 5)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(strip)
	cap.reparent(strip)
	clock = Print.label(strip, "", Vector2.ZERO, 23)
	till = Print.label(strip, "", Vector2.ZERO, 23)
	quota = Print.label(strip, "", Vector2.ZERO, 23)
	for l in [cap, clock, till, quota, toast]:
		l.add_theme_constant_override("outline_size", 0)
		l.add_theme_color_override("font_color", Print.BRASS if l == cap else Print.PAPER)
		l.add_theme_stylebox_override("normal", Print.stock(Print.INK, Print.BRASS if l == cap else Print.SEA))
	for i in 4:
		var tick := ColorRect.new()
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clock.add_child(tick)
		tick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		tick.offset_left = 12 + i * 62
		tick.offset_right = tick.offset_left + 58
		tick.offset_top = -4
		shifts.append(tick)
	meter = ColorRect.new()
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meter.color = Color("81dabe")
	quota.add_child(meter)
	meter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	meter.offset_top = -4
	cap.add_theme_font_size_override("font_size", 24)
	toast.position = Vector2(40, 991)
	toast.size = Vector2(1470, 58)
	toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dlg_text.add_theme_stylebox_override("normal", Print.stock(Color("10252aef"), Print.BRASS, 9))
	dlg_text.add_theme_constant_override("outline_size", 0)
	for i in HOTSPOTS.size():
		var tag := Print.label(desk_layer, ["ROUTE MAP", "LEDGER", "SAMPLES", "RESIDENTS", "END DAY", "MARKET"][i], [Vector2(282,347), Vector2(1270,507), Vector2(165,900), Vector2(1430,912), Vector2(1610,166), Vector2(1174,860)][i], 21)
		tag.add_theme_stylebox_override("normal", Print.stock(Print.INK, Print.BRASS))
		var b := desk_targets[i]
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.mouse_entered.connect(func(): tag.add_theme_stylebox_override("normal", Print.stock(Print.SEA, Print.PAPER)))
		b.mouse_exited.connect(func(): tag.add_theme_stylebox_override("normal", Print.stock(Print.INK, Print.BRASS)))

func _update_strip() -> void:
	strip.visible = cap.visible
	var hours := clampi(4 - int(st.hour), 0, 4)
	for i in 4:
		shifts[i].color = Print.BRASS if i < hours else Print.SEA
	meter.anchor_right = clampf(float(st.delivered)/float(st.quota), 0, 1)
	clock.text = "W%02d   /   DAY %02d     %d h left" % [st.week, st.day, hours]
	till.text = "CASH   %.2f" % st.pocket
	quota.text = "QUOTA   %.2f / %.2f" % [st.delivered, st.quota]
	quota.add_theme_color_override("font_color", Color("91e7ba") if st.delivered >= st.quota else Print.PAPER)

func _tray(title: String, subtitle: String) -> void:
	for child in tray.get_children():
		tray.remove_child(child)
		child.queue_free()
	tray.show()
	var shade := ColorRect.new()
	shade.color = Color("07151be0")
	shade.size = Vector2(1920,1080)
	tray.add_child(shade)
	Print.label(tray, title, Vector2(148,119), 44, Print.BRASS)
	Print.label(tray, subtitle, Vector2(150,189), 25)
	var close := _opt("Close    /    Esc", _show_desk)
	close.custom_minimum_size = Vector2(200,55)
	close.position = Vector2(1565,136)
	tray.add_child(close)

func _show_case() -> void:
	_tray("WALKER & SONS    /    SAMPLE CASE", "Selling price and stock on hand. Choose a resident at the radio to make a call.")
	for i in GOODS.size():
		var g: Dictionary = GOODS[i]
		var pos := Vector2(150 + (i % 4) * 410, 264 + floori(i / 4.0) * 360)
		var card := Panel.new()
		card.position = pos
		card.size = Vector2(382,330)
		card.add_theme_stylebox_override("panel", Print.stock(Color("fff5dd"), Print.BRASS))
		tray.add_child(card)
		var item := TextureRect.new()
		item.texture = Print.art(i)
		item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		item.position = Vector2(92,7)
		item.size = Vector2(198,198)
		card.add_child(item)
		Print.label(card, g.name, Vector2(24,208), 26, Print.INK)
		Print.label(card, USES[i], Vector2(24,245), 21, Print.SEA)
		Print.label(card, "%.2f     /     %d in case" % [g.price,st.stock[g.id]], Vector2(24,284), 23, Color("993a21"))

func _show_comms() -> void:
	_tray("RING 03    /    RESIDENTS", "Select a berth to knock. The radio carries voices farther than the lift.")
	for i in st.people.size():
		var p: Dictionary = st.people[i]
		var b := Button.new()
		Print.button(b)
		b.position = Vector2(150 + i * 328,285)
		b.size = Vector2(304,625)
		tray.add_child(b)
		var face := TextureRect.new()
		face.texture = load("res://art/por/%s.png" % p.por)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.size = Vector2(280,420)
		face.position = Vector2(12,8)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(face)
		var ticket := Print.label(b, "BERTH %02d\n%s\n%s\nOwed   %.2f" % [p.berth,p.name,_condition(p),p.owes], Vector2(10,428), 26, Print.INK)
		ticket.size = Vector2(284,186)
		ticket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ticket.add_theme_stylebox_override("normal",Print.stock(Print.PAPER,Print.SEA))
		b.pressed.connect(func():
			tray.hide()
			door_i = i
			_goto_place(0))

# A different request is pinned to the junction every week.
const NOTES := [
	["tea", 2, "The night porter", "Rok has taken to riding the lift down and up again. He says it saves heating his room. Leave tea for two and I will get him to sit a while.", "At the foot of the lift, two cups knock together as the cage comes to rest."],
	["soap", 1, "Mrs Pratt", "The laundry shut at noon. I have a basin, four shirts and a child who has just discovered jam. Could you spare a block?", "Four small sleeves wave from a pipe over the landing. The other two shirts are already on somebody."],
	["salve", 3, "A fitter on B shift", "Dunn has been doing the bolts with his left hand. I can finish his side tonight if you can find him something for the swelling.", "Someone has tightened the loose screw in your case handle. There is a smear of salve on the latch."],
	["syrup", 0, "M. Venn", "We are sleeping in turns. If you have any balm left, leave it with the porter. Please do not ring.", "For the first time in a month you can hear the little clock behind her door."]
]

func _notice() -> void:
	if st.week > NOTES.size():
		_say_at("Four pale rectangles on the board. The porter has taken the notices home.")
		return
	var row: Array = NOTES[clampi(int(st.week)-1,0,3)]
	dlg_text.text = "%s\n— %s" % [row[4] if st.get("posted",0) == st.week else row[3], row[2]]
	_clear_opts()
	var gid: String = row[0]
	if st.get("posted",0) != st.week:
		var send := _opt("Leave %s    /    1 hour    /    %d left" % [_good_name(gid), st.stock[gid]], _deliver)
		send.disabled = st.stock[gid] < 1
		dlg_opts.add_child(send)
	dlg_opts.add_child(_opt("Take the lift", func(): _goto_place(4)))
	dlg_opts.add_child(_opt("Back to the desk", _show_desk))

func _deliver() -> void:
	var row: Array = NOTES[clampi(int(st.week)-1,0,3)]
	var gid: String = row[0]
	if st.week > NOTES.size() or st.stock[gid] <= 0 or st.get("posted",0) == st.week:
		return
	st.posted = st.week
	st.stock[gid] -= 1
	var p: Dictionary = st.people[row[1]]
	_note_care(p, "notice")
	p.trust = mini(5, p.trust + 1)
	_tick()
	if screen == "place":
		_notice()


func _route_test() -> void:
	_reset()
	for w in 4:
		st.week = w + 1
		st.day = w * 7 + 1
		_goto_place(1)
		var row: Array = NOTES[w]
		var n := int(st.stock[row[0]])
		_deliver()
		_deliver()
		_reset()
		var restored := _load()
		assert(restored)
		assert(st.posted == w + 1 and st.stock[row[0]] == n - 1)
		assert(st.people[row[1]].helped.has("notice"))
		st.hour = 0
	_reset()
	st.day = 7
	st.delivered = 6
	_end_day()
	assert(toast.text.contains("made"))
	_reset()
	_goto_place(0)
	_gift(0,"tea")
	assert(st.stock.tea == 5 and st.stock.syrup == 6)
	_beat_take(1,st.people[1].beat.opts[1])
	assert(is_equal_approx(_quote(1,GOODS[4]),0.25))
	_show_comms()
	(tray.get_child(6) as Button).pressed.emit()
	assert(at_who == 2 and screen == "place" and not tray.visible)
	print("ROUTE PASS")
	get_tree().quit()

const Market := preload("res://scripts/market.gd")

func _show_market(level := 0) -> void:
	var week := int(st.week)
	if week > Market.Book.WEEKS.size():
		_say("All four orders have closed. The ring office is dark.")
		return
	var saved := int(st.orders[week-1])
	if saved >= 0:
		level = saved
	var gid: String = Market.Book.WEEKS[week-1].good
	_tray("RING 03    /    MARKET OFFICE     •     WEEK %02d" % week,
		"One public order per week. Compare terms before signing. Your case supplies the entire order.")
	for i in GOODS.size():
		if GOODS[i].id == gid:
			Market.build(tray, week, GOODS[i], i, st.stock[gid], level, saved >= 0, _show_market, _sign_order)
			return

func _sign_order(week: int, level: int) -> void:
	if week != st.week or week < 1 or week > 4 or level < 0 or level > 2 or st.orders[week-1] >= 0:
		return
	var deal := Market.receipt(week,level)
	var gid: String = Market.Book.WEEKS[week-1].good
	if st.stock[gid] < deal.q:
		return
	var amount: float = deal.q * deal.seller / 100.0
	st.stock[gid] -= deal.q
	st.pocket += amount
	st.delivered += amount
	st.orders[week-1] = level
	tray.hide()
	_tick()
	if st.hour != 0:
		_show_market(level)

func _market_test() -> void:
	for week in range(1,5):
		for level in 3:
			_reset()
			st.week = week
			st.day = 7*(week-1)+1
			var deal := Market.receipt(week,level)
			var gid: String = Market.Book.WEEKS[week-1].good
			_desk_action("coin")
			var tab := tray.get_child(5+level) as Button
			tab.pressed.emit()
			st.stock[gid] = deal.q-1
			_sign_order(week, level)
			assert(st.hour == 0 and st.orders[week-1] == -1)
			st.stock[gid] = 6
			var submit := tray.get_child(9) as Button
			assert(not submit.disabled)
			submit.pressed.emit()
			_sign_order(week, level)
			_reset()
			var loaded := _load()
			assert(loaded and st.orders[week-1] == level and st.hour == 1)
			assert(st.stock[gid] == 6-deal.q)
			assert(is_equal_approx(st.delivered,deal.seller*deal.q/100.0))
			assert(is_equal_approx(st.pocket,6.0+st.delivered))
			assert(deal.welfare == deal.cs+deal.ps+deal.public+deal.spill)
			assert(deal.welfare+deal.loss == Market.receipt(week,2).welfare)
	_reset()
	st.day = 7
	st.hour = 3
	st.delivered = 5.0
	_sign_order(1,2)
	assert(st.week == 2 and st.hour == 0 and st.delivered == 0 and toast.text.contains("made"))
	assert(not tray.visible and st.orders[1] == -1)
	_sign_order(1,1)
	assert(st.hour == 0)
	st.week = 4
	st.day = 28
	st.hour = 3
	_sign_order(4,2)
	assert(screen == "ending" and not tray.visible and end_body.text.contains("Public orders"))
	print("MARKET PASS")
	get_tree().quit()
