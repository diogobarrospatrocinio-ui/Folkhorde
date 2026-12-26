class_name FindPieceData
extends Resource
## What a find puts on the sock (SockFinds): only looks. The mesh is made by assets/brinquedos/
## workshop/find_toys.gd; its pure white parts take the colour of the find (RelicData.piece_color),
## so several finds share one piece.

## The newest find of each place is the one in sight.
enum Place { HEAD, EYES, NECK, BODY, BACK }

@export var id: StringName = &""
@export var place: Place = Place.HEAD
@export var mesh: ArrayMesh
