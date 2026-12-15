extends Node

var is_in_inventory_area: bool = false
var inventory: Control
var start_items
var SMOOTHING_FACTOR: float = 0.1

enum FurnitureType {
    BED
}