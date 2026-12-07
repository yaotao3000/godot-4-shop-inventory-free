extends RefCounted

const ORDER_SIZE := 2
const OPENING_WALLET := 30
var wallet := OPENING_WALLET
var items: Dictionary = {}
var stock: Dictionary = {}
var basket: Dictionary = {}
var pending: Dictionary = {}
var filled: Dictionary = {}


func _init(catalog: Array) -> void:
	for item: Dictionary in catalog:
		items[item.id] = item
	reset()


func reset() -> void:
	wallet = OPENING_WALLET
	pending.clear()
	filled.clear()
	for id: String in items:
		stock[id] = int(items[id].opening_stock)
		basket[id] = 0


func sell_price(id: String) -> int:
	return maxi(1, floori(int(items[id].price) / 2.0))


func order_reward(id: String) -> int:
	return int(items[id].price) * ORDER_SIZE + 3


func can_buy(id: String) -> bool:
	return items.has(id) and stock[id] > 0 and wallet >= int(items[id].price)


func buy(id: String) -> bool:
	if not can_buy(id):
		return false
	wallet -= int(items[id].price)
	stock[id] -= 1
	basket[id] += 1
	return true


func sell(id: String) -> bool:
	if basket.get(id, 0) <= 0:
		return false
	wallet += sell_price(id)
	basket[id] -= 1
	stock[id] += 1
	pending.erase(id)
	return true


func request_delivery(id: String) -> bool:
	if stock.get(id, -1) != 0 or pending.has(id):
		return false
	pending[id] = true
	return true


func receive_delivery(id: String) -> bool:
	if not pending.has(id):
		return false
	stock[id] += int(items[id].delivery_size)
	pending.erase(id)
	return true


func can_deliver(id: String) -> bool:
	return basket.get(id, 0) >= ORDER_SIZE and not filled.has(id)


func deliver_order(id: String) -> bool:
	if not can_deliver(id):
		return false
	basket[id] -= ORDER_SIZE
	wallet += order_reward(id)
	filled[id] = true
	return true
