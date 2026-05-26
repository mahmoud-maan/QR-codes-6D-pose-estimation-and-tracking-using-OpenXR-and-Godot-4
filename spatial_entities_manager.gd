class_name SpatialEntitiesManager
extends Node3D
## Manages QR code marker tracking.

## Signals a new spatial entity node was added.
signal added_spatial_entity(node: XRNode3D)

## Signals a spatial entity node is about to be removed.
signal removed_spatial_entity(node: XRNode3D)

## Scene to instantiate for QR code marker tracking.
@export var marker_tracker_scene: PackedScene

# Trackers we manage nodes for.
var _managed_nodes: Dictionary = {}

# Enter tree is called whenever our node is added to our scene.
func _enter_tree():
	# Connect to signals that inform us about tracker changes.
	XRServer.tracker_added.connect(_on_tracker_added)
	XRServer.tracker_updated.connect(_on_tracker_updated)
	XRServer.tracker_removed.connect(_on_tracker_removed)

	# Set up existing trackers.
	var trackers: Dictionary = XRServer.get_trackers(XRServer.TRACKER_ANCHOR)
	for tracker_name in trackers:
		var tracker: XRTracker = trackers[tracker_name]
		if tracker and tracker is OpenXRSpatialEntityTracker:
			_add_tracker(tracker)


# Exit tree is called whenever our node is removed from our scene.
func _exit_tree():
	# Clean up our signals.
	XRServer.tracker_added.disconnect(_on_tracker_added)
	XRServer.tracker_updated.disconnect(_on_tracker_updated)
	XRServer.tracker_removed.disconnect(_on_tracker_removed)

	# Clean up trackers.
	for tracker in _managed_nodes:
		removed_spatial_entity.emit(_managed_nodes[tracker])
		remove_child(_managed_nodes[tracker])
		_managed_nodes[tracker].queue_free()

	_managed_nodes.clear()


# Add a QR code marker tracker.
func _add_tracker(spatial_tracker: OpenXRSpatialEntityTracker):
	if _managed_nodes.has(spatial_tracker):
		return  # Already being managed

	# Only handle QR code markers
	if not spatial_tracker is OpenXRMarkerTracker:
		return

	if not marker_tracker_scene:
		return  # No scene configured

	# Create an XRAnchor3D parent
	var new_node: XRAnchor3D = XRAnchor3D.new()

	# Instantiate the coordinate display scene as a child
	var coordinate_display = marker_tracker_scene.instantiate()
	new_node.add_child(coordinate_display)

	# Set up and add to our scene.
	new_node.tracker = spatial_tracker.name
	print("Setting up QR code marker: ", spatial_tracker.name)
	new_node.pose = "default"
	_managed_nodes[spatial_tracker] = new_node
	add_child(new_node)

	print("SpatialEntitiesManager: Added tracker ", spatial_tracker.name)
	added_spatial_entity.emit(new_node)


# A new tracker was added to our XRServer.
func _on_tracker_added(tracker_name: StringName, type: int):
	if type == XRServer.TRACKER_ANCHOR:
		var tracker: XRTracker = XRServer.get_tracker(tracker_name)
		if tracker and tracker is OpenXRSpatialEntityTracker:
			_add_tracker(tracker)


# A tracker managed by XRServer was changed.
func _on_tracker_updated(_tracker_name: StringName, _type: int):
	# For now we ignore this, there aren't any changes here we need to react
	# to and the instanced scene can react to this itself if needed.
	pass


# A tracker was removed from our XRServer.
func _on_tracker_removed(tracker_name: StringName, type: int):
	print("Tracker removed: ", tracker_name, " of type ", type)
	if type == XRServer.TRACKER_ANCHOR:
		var tracker: XRTracker = XRServer.get_tracker(tracker_name)
		if _managed_nodes.has(tracker):
			# We emit this right before we remove it!
			removed_spatial_entity.emit(_managed_nodes[tracker])

			print("SpatialEntitiesManager: Removed tracker ", tracker_name)

			# Remove the node.
			remove_child(_managed_nodes[tracker])

			# Queue free the node.
			_managed_nodes[tracker].queue_free()

			# And remove from our managed nodes.
			_managed_nodes.erase(tracker)
