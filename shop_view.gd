extends Control

const Catalog = preload("res://catalog.json")
const ShopModel = preload("res://shop_model.gd")
const GeometryMark = preload("res://geometry_mark.gd")
const INK := Color("#fff5dc")
const SOFT := Color("#c5d0b8")
const GREEN := Color("#a7d6a0")
const GOLD := Color("#f3c378")
const PANEL := Color("#23392f")

var shop := ShopModel.new(Catalog.data)
var selection := "pear"
var choices: Dictionary = {}
var metrics: Dictionary = {}
var controls: Dictionary = {}
var wallet_label: Label
var detail: Label
var status: Label
var marker: Control


func _ready() -> void:
	build_screen()
	refresh()


func text(parent: Node, value: String, size_px: int, color: Color = INK) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func style(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(8)
	box.content_margin_left = 16
	box.content_margin_right = 16
	return box


func button(parent: Node, title: String, callback: Callable) -> Button:
	var result := Button.new()
	result.text = title
	result.custom_minimum_size.y = 52
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.add_theme_font_size_override("font_size", 17)
	result.add_theme_stylebox_override("normal", style(PANEL, Color("#577264")))
	result.add_theme_stylebox_override("hover", style(Color("#365849"), GREEN))
	result.add_theme_stylebox_override("pressed", style(Color("#41614e"), GREEN))
	result.add_theme_stylebox_override("disabled", style(Color("#202a24"), Color("#3f5044")))
	result.pressed.connect(callback)
	parent.add_child(result)
	return result


func row(parent: Node, gap: int) -> HBoxContainer:
	var result := HBoxContainer.new()
	result.add_theme_constant_override("separation", gap)
	parent.add_child(result)
	return result


func build_screen() -> void:
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 38)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	margin.add_child(layout)
	var header := row(layout, 16)
	var title := text(header, "Orchard Shop", 43)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wallet_label = text(header, "", 28, GOLD)
	wallet_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text(layout, "Four-item shop and inventory example", 19, SOFT)

	var item_row := row(layout, 12)
	var group := ButtonGroup.new()
	for id: String in shop.items:
		var choice := button(item_row, shop.items[id].label, select_item.bind(id))
		choice.toggle_mode = true
		choice.button_group = group
		choices[id] = choice

	var summary := row(layout, 18)
	marker = GeometryMark.new()
	marker.custom_minimum_size = Vector2(75, 76)
	summary.add_child(marker)
	detail = text(summary, "", 25)
	detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var counters := row(layout, 14)
	for name: String in ["Shelf stock", "In your basket", "Order"]:
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		counters.add_child(box)
		text(box, name, 16, SOFT)
		metrics[name] = text(box, "", 22, GREEN)

	var actions := row(layout, 12)
	for action: String in ["Buy", "Sell", "Restock", "Deliver"]:
		controls[action] = button(actions, action, perform.bind(action))
	status = text(layout, "Choose a product to get started.", 19, SOFT)

	var bottom := row(layout, 14)
	var hint := text(bottom, "Tab to move between controls. Enter to activate.", 16, SOFT)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var reset := button(bottom, "Reset demo", reset_demo)
	reset.size_flags_horizontal = Control.SIZE_SHRINK_END


func select_item(id: String) -> void:
	selection = id
	status.text = "Selected " + shop.items[id].label + "."
	refresh()


func reset_demo() -> void:
	shop.reset()
	selection = "pear"
	status.text = "Shop reset."
	refresh()


func perform(action: String) -> void:
	var message := ""
	match action:
		"Buy":
			if shop.buy(selection):
				message = "Bought one item."
		"Sell":
			if shop.sell(selection):
				message = "Sold one item back to the shelf."
		"Restock":
			if shop.pending.has(selection):
				if shop.receive_delivery(selection):
					message = "Delivery received."
			elif shop.request_delivery(selection):
				message = "Delivery requested. Receive it when ready."
		"Deliver":
			if shop.deliver_order(selection):
				message = "Order filled. Reward added to the wallet."
	if not message.is_empty():
		status.text = message
	refresh()


func refresh() -> void:
	for id: String in choices:
		choices[id].set_pressed_no_signal(id == selection)
	var product: Dictionary = shop.items[selection]
	var on_shelf: int = shop.stock[selection]
	var in_basket: int = shop.basket[selection]
	var delivery_pending: bool = shop.pending.has(selection)
	wallet_label.text = "%d coins" % shop.wallet
	marker.set_item(selection)
	detail.text = "%s  ·  %d coins each" % [product.label, product.price]
	metrics["Shelf stock"].text = str(on_shelf) if on_shelf > 0 else (
		"Delivery pending" if delivery_pending else "Sold out"
	)
	metrics["In your basket"].text = str(in_basket)
	metrics["Order"].text = "Filled" if shop.filled.has(selection) else "%d / %d items" % [mini(in_basket, ShopModel.ORDER_SIZE), ShopModel.ORDER_SIZE]
	controls.Buy.disabled = not shop.can_buy(selection)
	controls.Sell.disabled = in_basket == 0
	controls.Sell.text = "Sell (+%d)" % shop.sell_price(selection)
	controls.Restock.text = "Receive delivery" if delivery_pending else "Request delivery"
	controls.Restock.disabled = on_shelf > 0
	controls.Deliver.text = "Deliver (+%d)" % shop.order_reward(selection)
	controls.Deliver.disabled = not shop.can_deliver(selection)
