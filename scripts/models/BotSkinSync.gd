extends Node

## Copies bot rig pivot transforms (animated by FpsGameController) onto the skinned model's skeleton bones.

var _skel: Skeleton3D
var _pivots: Array[Node3D] = []
var _bones := PackedInt32Array()

func setup(skel: Skeleton3D, pivots: Array[Node3D], bones: PackedInt32Array) -> void:
	_skel = skel
	_pivots = pivots
	_bones = bones
	sync_now()

func _process(_delta: float) -> void:
	sync_now()

func sync_now() -> void:
	for i in range(_pivots.size()):
		var p: Node3D = _pivots[i]
		_skel.set_bone_pose_position(_bones[i], p.position)
		_skel.set_bone_pose_rotation(_bones[i], p.quaternion)
