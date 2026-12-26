class_name CrewPosts
extends Node
## Runs GuardianData.crew_posts (the General): with enough allies the crew rises to a post, its
## flag goes up behind her, a bugle plays and everybody marches in step and hits harder. When the
## crew shrinks the flag comes down first; the post is only lost a little later (CrewPostData.grace).

const WORD_SIZE: int = 54
## The crew hangs around the number of a post in a fight: it is only shrinking after this long, and
## the words are not said again for a while.
const SHAKY_SECONDS: float = 0.5
const QUIET_SECONDS: float = 8.0
const WARNING_COLOR: Color = Color(1.0, 0.5, 0.35)

var posts: Array[CrewPostData] = []
var crowd: CrowdManager
var effects: Effects
## Post of now: 0 = none yet, 1 = the first one.
var post: int = 0
## Seconds until the post is lost (0 = it is safe).
var falling: float = 0.0
## Posts won (tests, run log).
var risen: int = 0

var _shaky: float = 0.0
var _quiet: float = 0.0


func setup(guardian: Guardian, crowd_manager: CrowdManager, effects_node: Effects) -> void:
	posts = guardian.data.crew_posts
	crowd = crowd_manager
	effects = effects_node
	set_physics_process(not posts.is_empty())


func _physics_process(delta: float) -> void:
	step(delta)


## Friends that count: the number of the panel.
func count() -> int:
	return crowd.ally_count - crowd.sewn_count if crowd != null else 0


func deserved() -> int:
	var now: int = count()
	var most: int = 0
	for k: int in posts.size():
		if now >= posts[k].allies:
			most = k + 1
	return most


func current() -> CrewPostData:
	return posts[post - 1] if post > 0 else null


func next() -> CrewPostData:
	return posts[post] if post < posts.size() else null


## Crew damage of the post (0.09 = +9%).
func bonus() -> float:
	return current().damage if post > 0 else 0.0


## Public so tests can drive it.
func step(delta: float) -> void:
	var due: int = deserved()
	_quiet = maxf(_quiet - delta, 0.0)
	if due >= post:
		_shaky = 0.0
	if due > post:
		falling = 0.0
		_rise(due)
	elif due == post:
		if falling > 0.0:
			falling = 0.0
			_fly()
	elif falling <= 0.0:
		_shaky += delta
		if _shaky < SHAKY_SECONDS:
			return
		falling = current().grace
		_warn()
	else:
		falling -= delta
		if falling <= 0.0:
			falling = 0.0
			post = due
			_apply()
			_fly()


func _rise(due: int) -> void:
	post = due
	risen += 1
	_apply()
	_fly()
	print("[post] %d with %d allies" % [post, count()])
	AudioManager.play_sfx(&"bugle")
	if effects != null:
		effects.words.say(tr(&"POWER_POST") % tr(current().name_key), current().color, WORD_SIZE)


func _warn() -> void:
	if effects != null:
		effects.bits.fly_flag(0, Color.WHITE)
	if _quiet > 0.0:
		return
	_quiet = QUIET_SECONDS
	AudioManager.play_sfx(&"flag_fall")
	if effects != null:
		effects.words.say(tr(&"POWER_POST_FALLING"), WARNING_COLOR, WORD_SIZE)


func _fly() -> void:
	if effects != null:
		effects.bits.fly_flag(post, current().color if post > 0 else Color.WHITE)


func _apply() -> void:
	crowd.post_bonus = bonus()
	crowd.march_post = post
