class_name CrewPostData
extends Resource
## A post of the crew of the General (GuardianData.crew_posts, from the smallest to the largest):
## with this many allies everybody hits harder (CrewPosts).

@export var name_key: StringName = &""
@export_range(1, 200, 1) var allies: int = 30
## Damage of the crew (0.04 = +4%).
@export_range(0.0, 2.0, 0.01) var damage: float = 0.04
## The crew got smaller: the flag falls, and the post is lost only this much later.
@export_range(0.0, 20.0, 0.1, "suffix:s") var grace: float = 3.0
## Colour of the flag.
@export var color: Color = Color(1.0, 0.8, 0.3)
