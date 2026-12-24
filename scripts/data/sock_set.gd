class_name SockSet
extends Resource
## The clothesline of the choice of the sock, from left to right. A new sock is one more
## GuardianData in this list (and in data/challenge_code.tres, always at the end).

## The first one is chosen in a new game.
@export var socks: Array[GuardianData] = []
## Socks already announced, with their looks, that cannot be played yet.
@export var soon: Array[SockPreviewData] = []
## Empty pegs after them ("coming soon").
@export_range(0, 40, 1) var empty_pegs: int = 3
