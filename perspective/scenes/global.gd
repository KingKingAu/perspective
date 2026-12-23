extends Node

signal transition
signal transitioned

enum Mode {SIDE_SCROLLING, TOP_DOWN, TRANSITION}
var current_mode := Mode.SIDE_SCROLLING

var current_layer_z: float
