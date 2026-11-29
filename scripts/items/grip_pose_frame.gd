class_name GripPoseFrame
extends Resource

## Metadados anatômicos de um quadro específico para composição de empunhadura.
## Coordenadas de âncora e recortes pertencem ao espaço nativo do sprite do herói (ex: 220x300).

@export var animation_name: StringName = &""
@export var frame_index: int = 0
@export var primary_hand_anchor: Vector2 = Vector2.ZERO
@export var secondary_hand_anchor: Vector2 = Vector2.ZERO
@export var primary_hand_rect: Rect2i = Rect2i()
@export var secondary_hand_rect: Rect2i = Rect2i()
@export var item_z_order: int = 0
@export var primary_hand_on_top: bool = true
@export var secondary_hand_on_top: bool = true
@export_range(-180.0, 180.0, 0.5) var grip_angle_degrees: float = 0.0
