class_name SockPose
extends CharacterPose
## The movements of a heroine: a sock turned into a puppet. She breathes at rest and hops like an
## inchworm, both with her mouth shut; a blow, the call and the victory open it. At rest she looks
## at the player. One matrix per bone, read by toy_character.gdshader, where each vertex follows
## two bones, so the knit bends like cloth.

enum Part { CUFF, LOW, MIDDLE, NECK, HEAD, UPPER, LOWER, TUFT, BROW_BIG, BROW_SMALL, EYE_BIG, EYE_SMALL, DANGLE }
const PART_PARENTS: PackedInt32Array = [-1, 0, 1, 2, 3, 4, 4, 4, 5, 5, 5, 5, 3]
const TO_RADIANS: float = PI / 180.0
const IDLE_SECONDS: float = 2.4
## Seconds for a movement to take over the walk and to give it back.
const EASE_IN: float = 0.05
const EASE_OUT: float = 0.14
## At rest she comes round to the player, but never quite all the way; during a blow she keeps
## this part of the turn, so that the face can still be seen.
const ASIDE_LEFT: float = 0.35
const ASIDE_IN_BLOW: float = 0.4
const TURN_BACK: float = 9.0

## Channels. squash: height of the body (1 = as knitted); lift, push: metres; low, middle, neck,
## head: degrees, positive = back / up; up, down: how far each jaw opens; yaw, roll: the whole
## body; twist: the head; brow: positive = angry, negative = worried; brow_up: metres; stays =
## the last pose is kept (a fall), loop = again and again until something else plays.
const IDLE: Dictionary = {
	"squash": [Vector2(0.0, 1.0), Vector2(1.2, 1.035), Vector2(2.4, 1.0)],
	"low": [Vector2(0.0, -3.0), Vector2(1.2, 3.0), Vector2(2.4, -3.0)],
	"neck": [Vector2(0.0, 6.0), Vector2(1.2, 2.0), Vector2(2.4, 6.0)],
	"head": [Vector2(0.0, 13.0), Vector2(1.2, 17.0), Vector2(2.4, 13.0)],
	"roll": [Vector2(0.0, -2.0), Vector2(1.2, 2.0), Vector2(2.4, -2.0)]}
## One hop; the time goes from 0 to 1.
const WALK: Dictionary = {
	"squash": [Vector2(0.0, 0.8), Vector2(0.23, 1.2), Vector2(0.54, 1.08), Vector2(0.81, 1.12), Vector2(1.0, 0.8)],
	"lift": [Vector2(0.0, 0.0), Vector2(0.19, 0.03), Vector2(0.52, 0.36), Vector2(0.85, 0.02), Vector2(1.0, 0.0)],
	"low": [Vector2(0.0, 8.0), Vector2(0.23, -24.0), Vector2(0.58, -10.0), Vector2(0.85, 16.0), Vector2(1.0, 8.0)],
	"middle": [Vector2(0.0, 12.0), Vector2(0.27, -12.0), Vector2(0.62, -4.0), Vector2(1.0, 12.0)],
	"neck": [Vector2(0.0, -10.0), Vector2(0.31, 14.0), Vector2(0.69, 8.0), Vector2(1.0, -10.0)],
	"head": [Vector2(0.0, 0.0), Vector2(0.38, 20.0), Vector2(0.77, 9.0), Vector2(1.0, 0.0)],
	"tuft": [Vector2(0.0, 26.0), Vector2(0.27, -14.0), Vector2(0.69, 20.0), Vector2(1.0, 26.0)]}
const CLIPS: Dictionary[StringName, Dictionary] = {
	# A bite forwards: a spear, a dart, a needle.
	&"thrust": {"length": 0.42, "keys": {
		"squash": [Vector2(0.0, 0.86), Vector2(0.1, 1.3), Vector2(0.2, 1.2), Vector2(0.42, 1.0)],
		"push": [Vector2(0.0, 0.14), Vector2(0.1, -0.4), Vector2(0.2, -0.3), Vector2(0.42, 0.0)],
		"low": [Vector2(0.0, 14.0), Vector2(0.1, -30.0), Vector2(0.2, -22.0), Vector2(0.42, 0.0)],
		"middle": [Vector2(0.0, 12.0), Vector2(0.1, -14.0), Vector2(0.42, 0.0)],
		"neck": [Vector2(0.0, -4.0), Vector2(0.1, 14.0), Vector2(0.42, 4.0)],
		"head": [Vector2(0.0, -8.0), Vector2(0.1, 28.0), Vector2(0.2, 18.0), Vector2(0.42, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.09, 32.0), Vector2(0.17, 32.0), Vector2(0.26, 0.0), Vector2(0.42, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.09, 42.0), Vector2(0.17, 42.0), Vector2(0.26, 0.0), Vector2(0.42, 0.0)],
		"brow": [Vector2(0.0, 24.0), Vector2(0.28, 24.0), Vector2(0.42, 0.0)],
		"tuft": [Vector2(0.0, -14.0), Vector2(0.13, 42.0), Vector2(0.42, 0.0)]}},
	&"strike": {"length": 0.46, "keys": {
		"squash": [Vector2(0.0, 0.9), Vector2(0.12, 1.26), Vector2(0.24, 1.1), Vector2(0.46, 1.0)],
		"push": [Vector2(0.0, 0.1), Vector2(0.12, -0.32), Vector2(0.46, 0.0)],
		"low": [Vector2(0.0, 12.0), Vector2(0.12, -26.0), Vector2(0.46, 0.0)],
		"neck": [Vector2(0.0, -6.0), Vector2(0.12, 12.0), Vector2(0.46, 4.0)],
		"head": [Vector2(0.0, -6.0), Vector2(0.12, 26.0), Vector2(0.46, 13.0)],
		"twist": [Vector2(0.0, 30.0), Vector2(0.14, -34.0), Vector2(0.46, 0.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.1, 28.0), Vector2(0.2, 26.0), Vector2(0.3, 0.0), Vector2(0.46, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.1, 38.0), Vector2(0.2, 34.0), Vector2(0.3, 0.0), Vector2(0.46, 0.0)],
		"brow": [Vector2(0.0, 24.0), Vector2(0.3, 24.0), Vector2(0.46, 0.0)],
		"tuft": [Vector2(0.0, -20.0), Vector2(0.16, 40.0), Vector2(0.46, 0.0)]}},
	# A whole turn on her cuff.
	&"spin": {"length": 0.56, "keys": {
		"squash": [Vector2(0.0, 0.86), Vector2(0.14, 1.16), Vector2(0.4, 1.12), Vector2(0.56, 1.0)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.22, 0.24), Vector2(0.46, 0.0), Vector2(0.56, 0.0)],
		"yaw": [Vector2(0.0, 0.0), Vector2(0.46, 360.0), Vector2(0.56, 360.0)],
		"low": [Vector2(0.0, 6.0), Vector2(0.2, -16.0), Vector2(0.56, 0.0)],
		"neck": [Vector2(0.0, 0.0), Vector2(0.2, 12.0), Vector2(0.56, 4.0)],
		"head": [Vector2(0.0, 0.0), Vector2(0.2, 18.0), Vector2(0.56, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.12, 24.0), Vector2(0.38, 24.0), Vector2(0.5, 0.0), Vector2(0.56, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.12, 34.0), Vector2(0.38, 34.0), Vector2(0.5, 0.0), Vector2(0.56, 0.0)],
		"brow": [Vector2(0.0, 22.0), Vector2(0.4, 22.0), Vector2(0.56, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.2, 46.0), Vector2(0.56, 0.0)]}},
	# Up on her toes and down with her whole head.
	&"pound": {"length": 0.62, "keys": {
		"squash": [Vector2(0.0, 0.9), Vector2(0.16, 1.36), Vector2(0.28, 0.66), Vector2(0.42, 1.08), Vector2(0.62, 1.0)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.17, 0.42), Vector2(0.27, 0.0), Vector2(0.62, 0.0)],
		"low": [Vector2(0.0, 6.0), Vector2(0.16, 14.0), Vector2(0.28, -22.0), Vector2(0.62, 0.0)],
		"neck": [Vector2(0.0, 0.0), Vector2(0.16, 20.0), Vector2(0.28, -24.0), Vector2(0.62, 4.0)],
		"head": [Vector2(0.0, 0.0), Vector2(0.16, 34.0), Vector2(0.28, -14.0), Vector2(0.62, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.14, 30.0), Vector2(0.25, 22.0), Vector2(0.32, 0.0), Vector2(0.62, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.14, 44.0), Vector2(0.25, 26.0), Vector2(0.32, 0.0), Vector2(0.62, 0.0)],
		"brow": [Vector2(0.0, 26.0), Vector2(0.45, 26.0), Vector2(0.62, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.16, -30.0), Vector2(0.3, 50.0), Vector2(0.62, 0.0)]}},
	# The head goes back and whips something away.
	&"throw": {"length": 0.5, "keys": {
		"squash": [Vector2(0.0, 0.92), Vector2(0.14, 1.12), Vector2(0.24, 1.2), Vector2(0.5, 1.0)],
		"push": [Vector2(0.0, 0.0), Vector2(0.12, 0.16), Vector2(0.24, -0.2), Vector2(0.5, 0.0)],
		"low": [Vector2(0.0, 0.0), Vector2(0.12, 20.0), Vector2(0.24, -20.0), Vector2(0.5, 0.0)],
		"middle": [Vector2(0.0, 0.0), Vector2(0.12, 14.0), Vector2(0.24, -12.0), Vector2(0.5, 0.0)],
		"neck": [Vector2(0.0, 4.0), Vector2(0.12, 16.0), Vector2(0.24, 4.0), Vector2(0.5, 4.0)],
		"head": [Vector2(0.0, 8.0), Vector2(0.12, 34.0), Vector2(0.24, 6.0), Vector2(0.5, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.18, 6.0), Vector2(0.24, 30.0), Vector2(0.34, 10.0), Vector2(0.42, 0.0), Vector2(0.5, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.18, 6.0), Vector2(0.24, 42.0), Vector2(0.34, 10.0), Vector2(0.42, 0.0), Vector2(0.5, 0.0)],
		"brow": [Vector2(0.0, 18.0), Vector2(0.3, 24.0), Vector2(0.5, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.12, -26.0), Vector2(0.26, 44.0), Vector2(0.5, 0.0)]}},
	&"hurt": {"length": 0.55, "keys": {
		"squash": [Vector2(0.0, 0.8), Vector2(0.06, 0.66), Vector2(0.22, 1.12), Vector2(0.36, 0.94), Vector2(0.55, 1.0)],
		"push": [Vector2(0.0, 0.1), Vector2(0.1, 0.38), Vector2(0.55, 0.0)],
		"low": [Vector2(0.0, 6.0), Vector2(0.1, 26.0), Vector2(0.28, 12.0), Vector2(0.55, 0.0)],
		"middle": [Vector2(0.0, 0.0), Vector2(0.1, 16.0), Vector2(0.55, 0.0)],
		"neck": [Vector2(0.0, -6.0), Vector2(0.1, -20.0), Vector2(0.3, 10.0), Vector2(0.55, 4.0)],
		"head": [Vector2(0.0, -6.0), Vector2(0.1, -22.0), Vector2(0.3, 12.0), Vector2(0.55, 13.0)],
		"twist": [Vector2(0.0, 0.0), Vector2(0.1, 26.0), Vector2(0.26, -18.0), Vector2(0.4, 8.0), Vector2(0.55, 0.0)],
		"roll": [Vector2(0.0, 0.0), Vector2(0.1, 14.0), Vector2(0.3, -6.0), Vector2(0.55, 0.0)],
		"up": [Vector2(0.0, 4.0), Vector2(0.08, 14.0), Vector2(0.36, 4.0), Vector2(0.55, 0.0)],
		"down": [Vector2(0.0, 6.0), Vector2(0.08, 26.0), Vector2(0.36, 8.0), Vector2(0.55, 0.0)],
		"jaw_slide": [Vector2(0.0, 0.0), Vector2(0.08, 0.1), Vector2(0.22, -0.08), Vector2(0.42, 0.0)],
		"brow": [Vector2(0.0, -30.0), Vector2(0.4, -26.0), Vector2(0.55, 0.0)],
		"brow_up": [Vector2(0.0, 0.06), Vector2(0.55, 0.0)]}},
	# The Truques. Chulé: she squats, swells and blows from below.
	&"stink": {"length": 0.7, "keys": {
		"squash": [Vector2(0.0, 0.84), Vector2(0.16, 0.62), Vector2(0.3, 1.34), Vector2(0.46, 1.14), Vector2(0.7, 1.0)],
		"push": [Vector2(0.0, 0.1), Vector2(0.16, 0.2), Vector2(0.3, -0.2), Vector2(0.7, 0.0)],
		"low": [Vector2(0.0, 10.0), Vector2(0.16, 24.0), Vector2(0.3, -26.0), Vector2(0.7, 0.0)],
		"head": [Vector2(0.0, 4.0), Vector2(0.16, 30.0), Vector2(0.3, -4.0), Vector2(0.7, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.22, 0.0), Vector2(0.3, 24.0), Vector2(0.52, 20.0), Vector2(0.62, 0.0), Vector2(0.7, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.22, 0.0), Vector2(0.3, 40.0), Vector2(0.52, 32.0), Vector2(0.62, 0.0), Vector2(0.7, 0.0)],
		"brow": [Vector2(0.0, -20.0), Vector2(0.3, 24.0), Vector2(0.7, 0.0)],
		"tuft": [Vector2(0.0, -20.0), Vector2(0.3, 50.0), Vector2(0.7, 0.0)]}},
	# Elástico: long and thin, flat over the floor.
	&"stretch": {"length": 0.55, "keys": {
		"squash": [Vector2(0.0, 0.7), Vector2(0.08, 1.75), Vector2(0.3, 1.6), Vector2(0.4, 0.72), Vector2(0.55, 1.0)],
		"push": [Vector2(0.0, 0.2), Vector2(0.08, -0.6), Vector2(0.3, -0.5), Vector2(0.4, 0.0), Vector2(0.55, 0.0)],
		"low": [Vector2(0.0, 18.0), Vector2(0.08, -52.0), Vector2(0.3, -48.0), Vector2(0.42, 10.0), Vector2(0.55, 0.0)],
		"middle": [Vector2(0.0, 10.0), Vector2(0.08, -18.0), Vector2(0.3, -16.0), Vector2(0.55, 0.0)],
		"head": [Vector2(0.0, 0.0), Vector2(0.08, 46.0), Vector2(0.3, 42.0), Vector2(0.55, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.07, 38.0), Vector2(0.14, 2.0), Vector2(0.4, 2.0), Vector2(0.55, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.07, 48.0), Vector2(0.14, 4.0), Vector2(0.4, 4.0), Vector2(0.55, 0.0)],
		"brow": [Vector2(0.0, 26.0), Vector2(0.4, 26.0), Vector2(0.55, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.1, 60.0), Vector2(0.4, -20.0), Vector2(0.55, 0.0)]}},
	# Atacar!: she stands up straight and points with her whole head.
	&"order": {"length": 0.8, "keys": {
		"squash": [Vector2(0.0, 1.0), Vector2(0.18, 1.34), Vector2(0.3, 1.18), Vector2(0.62, 1.2), Vector2(0.8, 1.0)],
		"low": [Vector2(0.0, 0.0), Vector2(0.18, 16.0), Vector2(0.3, -24.0), Vector2(0.62, -20.0), Vector2(0.8, 0.0)],
		"neck": [Vector2(0.0, 0.0), Vector2(0.18, 14.0), Vector2(0.3, -6.0), Vector2(0.8, 4.0)],
		"head": [Vector2(0.0, 8.0), Vector2(0.18, 40.0), Vector2(0.3, 16.0), Vector2(0.8, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.2, 6.0), Vector2(0.28, 36.0), Vector2(0.4, 26.0), Vector2(0.52, 36.0), Vector2(0.68, 0.0), Vector2(0.8, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.2, 6.0), Vector2(0.28, 48.0), Vector2(0.4, 32.0), Vector2(0.52, 48.0), Vector2(0.68, 0.0), Vector2(0.8, 0.0)],
		"brow": [Vector2(0.0, 24.0), Vector2(0.65, 30.0), Vector2(0.8, 0.0)],
		"tuft": [Vector2(0.0, -20.0), Vector2(0.3, 40.0), Vector2(0.8, 0.0)]}},
	# Trincheira: down behind the wall, shaking, one eye over it.
	&"dig": {"length": 1.0, "keys": {
		"squash": [Vector2(0.0, 1.0), Vector2(0.1, 0.62), Vector2(0.2, 0.7), Vector2(0.3, 0.6), Vector2(0.4, 0.7), Vector2(0.8, 0.66), Vector2(1.0, 1.0)],
		"low": [Vector2(0.0, 0.0), Vector2(0.12, 20.0), Vector2(0.8, 16.0), Vector2(1.0, 0.0)],
		"neck": [Vector2(0.0, 4.0), Vector2(0.12, -14.0), Vector2(0.8, -10.0), Vector2(1.0, 4.0)],
		"twist": [Vector2(0.0, 0.0), Vector2(0.2, 16.0), Vector2(0.4, -16.0), Vector2(0.6, 14.0), Vector2(0.8, -8.0), Vector2(1.0, 0.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.1, 20.0), Vector2(0.24, 0.0), Vector2(1.0, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.1, 30.0), Vector2(0.24, 0.0), Vector2(1.0, 0.0)],
		"brow": [Vector2(0.0, 30.0), Vector2(0.8, 30.0), Vector2(1.0, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.12, -40.0), Vector2(1.0, 0.0)]}},
	# Puxão: she bites every thread around her and jerks back.
	&"yank": {"length": 0.6, "keys": {
		"squash": [Vector2(0.0, 1.1), Vector2(0.1, 1.3), Vector2(0.24, 0.78), Vector2(0.42, 1.04), Vector2(0.6, 1.0)],
		"push": [Vector2(0.0, -0.1), Vector2(0.1, -0.34), Vector2(0.24, 0.4), Vector2(0.6, 0.0)],
		"low": [Vector2(0.0, -8.0), Vector2(0.1, -26.0), Vector2(0.24, 34.0), Vector2(0.6, 0.0)],
		"middle": [Vector2(0.0, 0.0), Vector2(0.24, 16.0), Vector2(0.6, 0.0)],
		"head": [Vector2(0.0, 10.0), Vector2(0.1, 18.0), Vector2(0.24, -20.0), Vector2(0.6, 13.0)],
		"twist": [Vector2(0.0, 0.0), Vector2(0.24, 22.0), Vector2(0.4, -10.0), Vector2(0.6, 0.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.08, 30.0), Vector2(0.14, 2.0), Vector2(0.6, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.08, 42.0), Vector2(0.14, 4.0), Vector2(0.6, 0.0)],
		"brow": [Vector2(0.0, 26.0), Vector2(0.4, 28.0), Vector2(0.6, 0.0)],
		"tuft": [Vector2(0.0, -30.0), Vector2(0.24, 56.0), Vector2(0.6, 0.0)]}},
	# Linha Solta: a quick twirl that pulls a thread out of her cuff.
	&"unravel": {"length": 0.6, "keys": {
		"squash": [Vector2(0.0, 0.8), Vector2(0.14, 1.2), Vector2(0.6, 1.0)],
		"yaw": [Vector2(0.0, 0.0), Vector2(0.42, -360.0), Vector2(0.6, -360.0)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.2, 0.18), Vector2(0.4, 0.0), Vector2(0.6, 0.0)],
		"roll": [Vector2(0.0, 0.0), Vector2(0.2, 14.0), Vector2(0.6, 0.0)],
		"neck": [Vector2(0.0, 0.0), Vector2(0.2, 18.0), Vector2(0.6, 4.0)],
		"brow": [Vector2(0.0, 14.0), Vector2(0.4, 14.0), Vector2(0.6, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.2, 50.0), Vector2(0.6, 0.0)]}},
	# Cambalhota: a ball that goes head over cuff.
	&"tumble": {"length": 0.42, "keys": {
		"squash": [Vector2(0.0, 0.7), Vector2(0.1, 0.55), Vector2(0.32, 0.58), Vector2(0.42, 1.0)],
		"lift": [Vector2(0.0, 0.1), Vector2(0.2, 0.42), Vector2(0.36, 0.05), Vector2(0.42, 0.0)],
		"roll": [Vector2(0.0, 0.0), Vector2(0.36, -360.0), Vector2(0.42, -360.0)],
		"middle": [Vector2(0.0, -30.0), Vector2(0.32, -30.0), Vector2(0.42, 0.0)],
		"neck": [Vector2(0.0, -34.0), Vector2(0.32, -34.0), Vector2(0.42, 4.0)],
		"brow": [Vector2(0.0, 20.0), Vector2(0.42, 0.0)],
		"tuft": [Vector2(0.0, 40.0), Vector2(0.42, 0.0)]}},
	# Chupeta-Bomba: up from below, a high throw.
	&"lob": {"length": 0.55, "keys": {
		"squash": [Vector2(0.0, 0.8), Vector2(0.14, 0.66), Vector2(0.26, 1.4), Vector2(0.55, 1.0)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.14, 0.0), Vector2(0.28, 0.26), Vector2(0.42, 0.0), Vector2(0.55, 0.0)],
		"low": [Vector2(0.0, -10.0), Vector2(0.14, -28.0), Vector2(0.26, 18.0), Vector2(0.55, 0.0)],
		"head": [Vector2(0.0, 0.0), Vector2(0.14, -16.0), Vector2(0.26, 44.0), Vector2(0.55, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.18, 6.0), Vector2(0.25, 40.0), Vector2(0.4, 0.0), Vector2(0.55, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.18, 6.0), Vector2(0.25, 50.0), Vector2(0.4, 0.0), Vector2(0.55, 0.0)],
		"brow": [Vector2(0.0, 20.0), Vector2(0.3, 26.0), Vector2(0.55, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.14, 40.0), Vector2(0.3, -40.0), Vector2(0.55, 0.0)]}},
	# Birra: one stomp of a giant.
	&"stomp": {"length": 0.7, "keys": {
		"squash": [Vector2(0.0, 1.0), Vector2(0.22, 1.3), Vector2(0.36, 0.56), Vector2(0.5, 1.12), Vector2(0.7, 1.0)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.22, 0.6), Vector2(0.36, 0.0), Vector2(0.7, 0.0)],
		"low": [Vector2(0.0, 0.0), Vector2(0.22, 12.0), Vector2(0.36, -12.0), Vector2(0.7, 0.0)],
		"twist": [Vector2(0.0, -20.0), Vector2(0.18, 24.0), Vector2(0.34, -24.0), Vector2(0.52, 20.0), Vector2(0.7, 0.0)],
		"up": [Vector2(0.0, 26.0), Vector2(0.35, 38.0), Vector2(0.7, 24.0)],
		"down": [Vector2(0.0, 36.0), Vector2(0.35, 50.0), Vector2(0.7, 34.0)],
		"brow": [Vector2(0.0, 32.0), Vector2(0.7, 30.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.24, -40.0), Vector2(0.4, 50.0), Vector2(0.7, 0.0)]}},
	# The ability: she fills herself with air and calls the toys.
	&"call": {"length": 1.0, "keys": {
		"squash": [Vector2(0.0, 0.8), Vector2(0.2, 1.24), Vector2(0.7, 1.2), Vector2(1.0, 1.0)],
		"low": [Vector2(0.0, 10.0), Vector2(0.2, 6.0), Vector2(1.0, 0.0)],
		"neck": [Vector2(0.0, -14.0), Vector2(0.2, 22.0), Vector2(0.7, 20.0), Vector2(1.0, 4.0)],
		"head": [Vector2(0.0, -14.0), Vector2(0.2, 40.0), Vector2(0.7, 36.0), Vector2(1.0, 13.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.2, 30.0), Vector2(0.45, 24.0), Vector2(0.7, 32.0), Vector2(0.86, 0.0), Vector2(1.0, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.2, 46.0), Vector2(0.45, 38.0), Vector2(0.7, 48.0), Vector2(0.86, 0.0), Vector2(1.0, 0.0)],
		"brow": [Vector2(0.0, 10.0), Vector2(0.7, 16.0), Vector2(1.0, 0.0)],
		"tuft": [Vector2(0.0, 30.0), Vector2(0.24, -26.0), Vector2(0.7, 10.0), Vector2(1.0, 0.0)]}},
	&"cheer": {"length": 1.1, "loop": true, "keys": {
		"squash": [Vector2(0.0, 0.76), Vector2(0.18, 1.3), Vector2(0.45, 1.12), Vector2(0.7, 1.16), Vector2(0.84, 0.82), Vector2(1.0, 1.04), Vector2(1.1, 0.76)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.16, 0.08), Vector2(0.45, 0.95), Vector2(0.74, 0.04), Vector2(0.84, 0.0), Vector2(1.1, 0.0)],
		"yaw": [Vector2(0.0, 0.0), Vector2(0.18, -24.0), Vector2(0.45, 18.0), Vector2(0.75, 0.0), Vector2(1.1, 0.0)],
		"low": [Vector2(0.0, 6.0), Vector2(0.2, -8.0), Vector2(0.45, 10.0), Vector2(0.84, 6.0), Vector2(1.1, 6.0)],
		"middle": [Vector2(0.0, 6.0), Vector2(0.45, 10.0), Vector2(1.1, 6.0)],
		"neck": [Vector2(0.0, -14.0), Vector2(0.2, 14.0), Vector2(0.5, 16.0), Vector2(0.84, -8.0), Vector2(1.1, -14.0)],
		"head": [Vector2(0.0, -6.0), Vector2(0.24, 34.0), Vector2(0.55, 30.0), Vector2(0.84, 8.0), Vector2(1.1, -6.0)],
		"up": [Vector2(0.0, 6.0), Vector2(0.24, 24.0), Vector2(0.6, 26.0), Vector2(0.84, 10.0), Vector2(1.1, 6.0)],
		"down": [Vector2(0.0, 10.0), Vector2(0.24, 42.0), Vector2(0.6, 44.0), Vector2(0.84, 16.0), Vector2(1.1, 10.0)],
		"brow": [Vector2(0.0, 0.0), Vector2(0.3, -14.0), Vector2(1.1, 0.0)],
		"brow_up": [Vector2(0.0, 0.0), Vector2(0.24, 0.09), Vector2(0.8, 0.05), Vector2(1.1, 0.0)],
		"tuft": [Vector2(0.0, 24.0), Vector2(0.2, -26.0), Vector2(0.5, 18.0), Vector2(0.84, -16.0), Vector2(1.1, 24.0)]}},
	# The hand that was never there leaves her: she sways and falls flat, an ordinary sock.
	# On the clothesline (seen upside down): the head is heavy and the mouth hangs open.
	&"hang": {"length": 0.1, "stays": true, "keys": {
		"squash": [Vector2(0.0, 1.1)],
		"neck": [Vector2(0.0, 10.0)],
		"head": [Vector2(0.0, 24.0)],
		"up": [Vector2(0.0, 6.0)],
		"down": [Vector2(0.0, 0.0)],
		"brow": [Vector2(0.0, -20.0)],
		"tuft": [Vector2(0.0, 60.0)]}},
	&"fall": {"length": 1.0, "stays": true, "keys": {
		"squash": [Vector2(0.0, 1.0), Vector2(0.22, 1.12), Vector2(0.62, 0.5), Vector2(0.74, 0.56), Vector2(1.0, 0.46)],
		"push": [Vector2(0.0, 0.0), Vector2(0.62, 0.1), Vector2(1.0, 0.1)],
		"low": [Vector2(0.0, 0.0), Vector2(0.22, 16.0), Vector2(0.62, -56.0), Vector2(1.0, -62.0)],
		"middle": [Vector2(0.0, 0.0), Vector2(0.22, 10.0), Vector2(0.62, -40.0), Vector2(1.0, -36.0)],
		"neck": [Vector2(0.0, 0.0), Vector2(0.22, 10.0), Vector2(0.62, 24.0), Vector2(1.0, 28.0)],
		"head": [Vector2(0.0, 10.0), Vector2(0.22, 20.0), Vector2(0.62, 56.0), Vector2(1.0, 62.0)],
		"roll": [Vector2(0.0, 0.0), Vector2(0.3, 8.0), Vector2(0.62, 16.0), Vector2(1.0, 14.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.3, 10.0), Vector2(1.0, 0.0)],
		"down": [Vector2(0.0, 0.0), Vector2(0.3, 20.0), Vector2(1.0, 4.0)],
		"brow": [Vector2(0.0, -26.0), Vector2(1.0, -30.0)],
		"brow_up": [Vector2(0.0, 0.05), Vector2(1.0, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.5, 40.0), Vector2(1.0, 20.0)]}},
}
## What a channel is worth when nothing moves it.
const CHANNELS: Dictionary[String, float] = {"squash": 1.0, "lift": 0.0, "push": 0.0, "low": 0.0, "middle": 0.0, "neck": 0.0, "head": 0.0, "up": 0.0, "down": 0.0,
	"yaw": 0.0, "roll": 0.0, "twist": 0.0, "brow": 0.0, "brow_up": 0.0, "tuft": 0.0, "jaw_slide": 0.0}

var _values: Dictionary[String, float] = {}
var _keys: Dictionary[StringName, Dictionary] = {}
var _clip: StringName = &""
var _clip_time: float = 0.0
## How the body was when another clip was cut short.
var _cut: Dictionary[String, float] = {}
var _aside: float = 0.0
var _moves: PackedVector3Array = PackedVector3Array()
var _sizes: PackedVector3Array = PackedVector3Array()


func _init(rig_data: RigData) -> void:
	_moves.resize(RigData.BONE_COUNT)
	_sizes.resize(RigData.BONE_COUNT)
	_keys[&"idle"] = _packed(IDLE)
	_keys[&"walk"] = _packed(WALK)
	for id: StringName in CLIPS:
		_keys[id] = _packed(CLIPS[id]["keys"] as Dictionary)
	super._init(rig_data)


static func _packed(keys: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for channel: String in keys:
		out[channel] = PackedVector2Array(keys[channel] as Array)
	return out


func play(id: StringName) -> void:
	if not CLIPS.has(id) or (_clip == &"fall" and id == &"hurt"):
		return
	_cut.clear()
	if _clip != &"":
		_cut.merge(_values)
	_clip = id
	_clip_time = 0.0


func is_playing() -> bool:
	return _clip != &""


## A sock has no held poses.
func hold(_id: StringName, _amount: float, _seconds: float = 0.1) -> void:
	pass


func step(delta: float, phase: float, walking: float) -> void:
	_time += delta
	_phase = phase
	_walking = walking
	var hop: float = fposmod(phase, TAU) / TAU
	var rest: float = fmod(_time, IDLE_SECONDS)
	for channel: String in CHANNELS:
		var still: float = _value(&"idle", channel, rest)
		_values[channel] = lerpf(still, _value(&"walk", channel, hop), walking) if walking > 0.0 else still
	var free: float = 1.0 - walking
	if _clip != &"":
		free *= 1.0 - _step_clip(delta) * (1.0 - ASIDE_IN_BLOW)
	var yaw: float = wrapf(camera_yaw, -PI, PI)
	# Exactly behind her: she always comes round by the same side.
	if yaw < -PI + 0.2:
		yaw += TAU
	var wanted: float = signf(yaw) * maxf(absf(yaw) - ASIDE_LEFT, 0.0) * free
	_aside = lerpf(_aside, wanted, 1.0 - exp(-TURN_BACK * delta))
	_pose_bones()
	_write_bones()


## Mixes the clip over the walk and returns how much of the body it owns now.
func _step_clip(delta: float) -> float:
	var clip: Dictionary = CLIPS[_clip]
	var length: float = clip["length"]
	_clip_time += delta
	var loops: bool = clip.has("loop")
	var at: float = fmod(_clip_time, length) if loops else minf(_clip_time, length)
	var share: float = clampf(_clip_time / EASE_IN, 0.0, 1.0) if _clip_time > 0.0 else 0.0
	if not loops and not clip.has("stays"):
		if _clip_time >= length:
			_clip = &""
			_cut.clear()
			return 0.0
		share *= clampf((length - _clip_time) / EASE_OUT, 0.0, 1.0)
	for channel: String in CHANNELS:
		var wanted: float = _value(_clip, channel, at) if (clip["keys"] as Dictionary).has(channel) else CHANNELS[channel]
		var from: float = _cut[channel] if _cut.has(channel) and _clip_time < EASE_IN else _values[channel]
		_values[channel] = lerpf(from, wanted, share)
	return share


func _value(clip: StringName, channel: String, time: float) -> float:
	var keys: Dictionary = _keys[clip]
	if not keys.has(channel):
		return CHANNELS[channel]
	var points: PackedVector2Array = keys[channel]
	if time <= points[0].x:
		return points[0].y
	for k: int in range(1, points.size()):
		if time <= points[k].x:
			var u: float = (time - points[k - 1].x) / maxf(points[k].x - points[k - 1].x, 0.0001)
			return lerpf(points[k - 1].y, points[k].y, smoothstep(0.0, 1.0, u))
	return points[points.size() - 1].y


func _pose_bones() -> void:
	_turns.fill(Vector3.ZERO)
	_moves.fill(Vector3.ZERO)
	_sizes.fill(Vector3.ONE)
	var v: Dictionary[String, float] = _values
	var squash: float = maxf(v["squash"], 0.2)
	var thin: float = 1.0 / sqrt(squash)
	_sizes[Part.CUFF] = Vector3(thin, squash, thin)
	# The head keeps most of its shape while the leg stretches.
	var wide: float = lerpf(1.0, 1.0 / thin, 0.75)
	_sizes[Part.HEAD] = Vector3(wide, wide, lerpf(1.0, 1.0 / squash, 0.75))
	_moves[Part.CUFF] = Vector3(0.0, v["lift"], v["push"])
	_turns[Part.CUFF] = Vector3(0.0, v["yaw"] * TO_RADIANS + _aside * 0.6, v["roll"] * TO_RADIANS)
	_turns[Part.LOW] = Vector3(v["low"] * TO_RADIANS, _aside * 0.1, 0.0)
	_turns[Part.MIDDLE] = Vector3(v["middle"] * TO_RADIANS, _aside * 0.1, v["roll"] * TO_RADIANS)
	_turns[Part.NECK] = Vector3(v["neck"] * TO_RADIANS, v["twist"] * 0.4 * TO_RADIANS + _aside * 0.1, 0.0)
	_turns[Part.HEAD] = Vector3(v["head"] * TO_RADIANS, v["twist"] * 0.6 * TO_RADIANS + _aside * 0.1, -v["roll"] * 0.8 * TO_RADIANS)
	_turns[Part.UPPER] = Vector3(v["up"], 0.0, 0.0) * TO_RADIANS
	_turns[Part.LOWER] = Vector3(-v["down"], 0.0, 0.0) * TO_RADIANS
	_moves[Part.LOWER] = Vector3(v["jaw_slide"], 0.0, 0.0)
	_turns[Part.TUFT] = Vector3(v["tuft"], 0.0, 0.0) * TO_RADIANS
	var brow: float = v["brow"]
	for side: int in [Part.BROW_BIG, Part.BROW_SMALL]:
		var right: float = 1.0 if rig.joints[side].x > 0.0 else -1.0
		# Angry: the inner ends come down towards the mouth.
		_turns[side] = Vector3(0.0, brow * right, 0.0) * TO_RADIANS
		_moves[side] = Vector3(0.0, v["brow_up"], -0.08 * maxf(brow, 0.0) / 26.0)
	_turns[Part.DANGLE] = Vector3(v["tuft"] * 0.6, 0.0, 6.0 * sin(_time * 2.6)) * TO_RADIANS


func _write_bones() -> void:
	for k: int in RigData.BONE_COUNT:
		var joint: Vector3 = rig.joints[k] if k < rig.joints.size() else Vector3.ZERO
		var basis: Basis = Basis.from_euler(_turns[k]) * Basis.from_scale(_sizes[k])
		var f: Transform3D = Transform3D(basis, joint - basis * joint + _moves[k])
		var parent: int = PART_PARENTS[k]
		if k == Part.DANGLE:
			parent = (rig as SockRigData).dangle_from
		if parent >= 0:
			f = _frames[parent] * f
		_frames[k] = f
		_store(k, f)
