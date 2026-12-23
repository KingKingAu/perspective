extends Node

signal transition
signal refresh_blocks(target_mode)

enum Mode {SIDE_SCROLLING, TOP_DOWN, TRANSITION}
var current_mode := Mode.TOP_DOWN

var current_layer_y: int
var current_layer_z: int
