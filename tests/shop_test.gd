extends SceneTree

const Shop = preload("res://shop_model.gd")
const Catalog = preload("res://catalog.json")


func _initialize() -> void:
	var shop := Shop.new(Catalog.data)
	assert(shop.items.size() == 4 and shop.wallet == 30)
	assert(shop.buy("pear") and shop.buy("pear"))
	assert(shop.stock.pear == 0 and shop.basket.pear == 2 and shop.wallet == 22)
	assert(not shop.buy("pear") and not shop.buy("unknown"))
	assert(not shop.receive_delivery("pear") and shop.request_delivery("pear"))
	assert(not shop.request_delivery("pear") and shop.receive_delivery("pear"))
	assert(shop.stock.pear == 2 and shop.basket.pear == 2 and shop.wallet == 22)
	assert(shop.sell("pear") and shop.basket.pear == 1 and shop.stock.pear == 3 and shop.wallet == 24)
	assert(not shop.deliver_order("pear") and shop.buy("pear"))
	assert(shop.deliver_order("pear") and shop.basket.pear == 0 and shop.wallet == 31)
	assert(not shop.deliver_order("pear") and shop.filled.has("pear"))
	shop.reset()
	assert(shop.stock.pear == 2 and shop.basket.pear == 0 and shop.wallet == 30)
	assert(shop.buy("pear") and shop.buy("pear") and shop.request_delivery("pear"))
	assert(shop.sell("pear") and not shop.pending.has("pear"))
	assert(not shop.receive_delivery("pear") and shop.stock.pear == 1)
	print("PASS: four products, buy, sold out, delivery, sale back, order, duplicate guard and reset")
	quit()
