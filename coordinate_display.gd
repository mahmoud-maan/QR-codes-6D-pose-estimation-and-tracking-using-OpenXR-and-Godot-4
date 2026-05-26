extends Node3D

## Updates the axis labels with the hand's live world-space coordinates.
## All visual nodes (axes, labels, sphere) are defined in coordinate_display.tscn.

## How many decimal places to show for the coordinate values.
@export var decimal_places : int = 3

@onready var _label_x : Label3D = $LabelX
@onready var _label_y : Label3D = $LabelY
@onready var _label_z : Label3D = $LabelZ


func _process(_delta: float) -> void:
	var pos := global_position
	var fmt := "%%.%df" % decimal_places

	_label_x.text = "X: %s" % (fmt % pos.x)
	_label_y.text = "Y: %s" % (fmt % pos.y)
	_label_z.text = "Z: %s" % (fmt % pos.z)
