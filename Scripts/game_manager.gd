extends Node

var is_in_inventory_area: bool = false
var item_size: int = 128
var inventory: Control
var start_items
var SMOOTHING_FACTOR: float = 0.1

enum FurnitureType {
	BED
}
