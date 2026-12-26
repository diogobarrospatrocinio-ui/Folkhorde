class_name ScrapCard
extends RefCounted
## The card of two triangles that shows a Retalho on the ground (LuzPickups). The drawing comes
## from assets/textures/scraps.png, painted with these same measures by tools/paint_scraps.sh.

## Half of a cell of the picture in units of LuzPickupConfig.size, and how far the card leans
## back to face the camera.
const REACH: float = 1.75
const LEAN: float = 0.85


static func build(size: float) -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var reach: float = size * REACH
	for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, 1.0), Vector2(1.0, -1.0), Vector2(-1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, 1.0)] as Array[Vector2]:
		tool.set_uv(Vector2(0.5 + 0.5 * corner.x, 0.5 - 0.5 * corner.y))
		tool.set_normal(Vector3.UP)
		tool.add_vertex(Vector3(corner.x * reach, corner.y * reach * cos(LEAN), -corner.y * reach * sin(LEAN)))
	return tool.commit()
