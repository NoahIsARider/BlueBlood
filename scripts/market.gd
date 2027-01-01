extends RefCounted

const Book := preload("res://scripts/order_book.gd")
const Print := preload("res://scripts/print_shop.gd")
const TITLES := ["The shared washroom", "Bait in the vents", "A kettle on night shift", "The foil problem"]
const STORIES := [
	"One block cleans a basin that six families use. The laundry guild will help pay for the neighbours’ share.",
	"The traps clear one berth. The lift crew has to strip the filters two decks down. Who pays for the extra shift?",
	"The canteen stays open if there is tea to serve. Even the porters who bring their own cups get a warm room.",
	"The tablets sell well before inspection. Their foil ends up in the air pumps, and the fitters have to fish it out."
]

static func receipt(week: int, level: int) -> Dictionary:
	return Book.WEEKS[week - 1].choices[level]

static func panel(parent: Control, x: int, y: int, w: int, h: int, tint: Color) -> Panel:
	var card := Panel.new()
	card.position = Vector2(x,y)
	card.size = Vector2(w,h)
	card.add_theme_stylebox_override("panel",Print.stock(tint,Print.BRASS))
	parent.add_child(card)
	return card

static func action(parent: Control, title: String, x: int, y: int, w: int, cb: Callable) -> Button:
	var b := Button.new()
	Print.button(b,25)
	b.text = title
	b.position = Vector2(x,y)
	b.size = Vector2(w,72)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

static func build(parent: Control, week: int, good: Dictionary, index: int, stock: int,
		level: int, signed_order: bool, preview: Callable, sign_order: Callable) -> void:
	var offer: Dictionary = Book.WEEKS[week-1]
	var subsidy: bool = offer.cost < 0
	var plan: Dictionary = offer.choices[level]
	var left := panel(parent,150,260,510,657,Print.PAPER)
	var item := TextureRect.new()
	item.texture = Print.art(index)
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.position = Vector2(130,24)
	item.size = Vector2(250,250)
	left.add_child(item)
	Print.label(left,"%s    /    %d in case" % [good.name,stock],Vector2(32,296),25,Print.SEA)
	Print.label(left,TITLES[week-1],Vector2(32,346),33,Print.INK)
	var story := Print.label(left,"",Vector2(32,411),24,Print.INK)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.size = Vector2(440,165)
	story.text = STORIES[week-1]
	Print.label(left,"External %s    0.12 per unit" % ("benefit" if subsidy else "cost"),Vector2(32,592),24,Print.SEA)

	for i in 3:
		var title := "No policy" if i == 0 else "%s   %.2f" % ["Subsidy" if subsidy else "Tax", i * 0.06]
		var tab := action(parent,title,700+i*360,260,342,preview.bind(i))
		if i == level:
			tab.add_theme_stylebox_override("normal",Print.stock(Print.BRASS,Print.SEA))
			tab.add_theme_color_override("font_color",Print.INK)
		tab.disabled = signed_order and i != level
		tab.add_theme_color_override("font_disabled_color",Color("82928f"))

	var bill := panel(parent,700,352,1062,459,Print.INK)
	Print.label(bill,"ORDER    /    %d units" % plan.q,Vector2(32,26),28,Print.BRASS)
	Print.label(bill,"Buyer pays   %.2f       You receive   %.2f   per unit" % [plan.buyer/100.0,plan.seller/100.0],Vector2(370,28),24)
	var fields := ["Buyer surplus","Seller surplus","Station budget","Neighbour impact","Total welfare"]
	var values := [plan.cs,plan.ps,plan.public,plan.spill,plan.welfare]
	for i in fields.size():
		var y := 105+i*53
		var value := int(values[i])
		var tint := Color("84debf") if value >= 0 else Color("ff9573")
		Print.label(bill,fields[i],Vector2(32,y),24,Print.BRASS if i == 4 else Print.PAPER)
		Print.label(bill,"%+.2f" % (value/100.0),Vector2(322,y),24,tint)
		var bar := ColorRect.new()
		bar.color = tint
		bar.size = Vector2(abs(value)*3.6,15)
		bar.position = Vector2(724+mini(0,value)*3.6,y+10)
		bill.add_child(bar)
	var axis := ColorRect.new()
	axis.color = Print.PAPER
	axis.position = Vector2(723,98)
	axis.size = Vector2(2,262)
	bill.add_child(axis)
	Print.label(bill,"Welfare lost    %.2f      /      Efficient order    %d units" % [plan.loss/100.0,offer.choices[2].q],Vector2(32,388),25,Print.BRASS)
	var amount: float = plan.seller * plan.q / 100.0
	var caption := "Sign order    /    1 hour    /    +%.2f cash and quota" % amount
	if signed_order:
		caption = "Filed    /    %d units delivered    /    %.2f received" % [plan.q,amount]
	elif stock < plan.q:
		caption = "Short by %d    /    Restock at the trade bay" % (plan.q - stock)
	var submit := action(parent,caption,700,845,1062,sign_order.bind(week,level))
	submit.disabled = signed_order or stock < plan.q
	submit.add_theme_color_override("font_disabled_color",Print.BRASS)
	Print.label(parent,"MANKIW ECONOMICS LAB     /     CH. 10     /     Externalities and social welfare",Vector2(150,957),21,Print.BRASS)
