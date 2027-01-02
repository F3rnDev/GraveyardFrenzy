extends Node

const PlayerStates = PlayerStateMachine.States
const SectionTypes = SongSection.Types

#Dependencies
@onready var player: Player = $".."
@onready var sprite: AnimatedSprite2D = $"../PlayerSprite"
@onready var afterImageSpawner: AfterImageSpawner = $"../AfterImageSpawner"
@onready var stateMachine: PlayerStateMachine = $"../PlayerStateMachine"
@onready var physics: Node = $"../PlayerPhysics"

#Transition between runner and rhythm sections
var initPos:Vector2 #Player start position, go to this position when runner section is over
var runninTransitionTween: Tween

#Player animations
var rythmMovementTween:Tween

var missAnimations = []
var hitAnimations = []
var lastAnimIndex := -1

#gameOver
var deadRotateTween:Tween

##SETUP
func _ready():
	initPos = player.global_position
	
	player.visible = false
	
	setupAnimations()

func setupAnimations():
	var allAnim = sprite.sprite_frames.get_animation_names()
	
	for animation:String in allAnim:
		if animation.begins_with("Attack0"): hitAnimations.append(animation)
		elif animation.begins_with("Miss0"): missAnimations.append(animation)

##RUNNER/RHYTHM TRANSITION
func runnerRhythmTransition():
	if player.curSection != SectionTypes.RHYTHM or player.global_position == initPos:
		if player.is_on_floor(): stateMachine.setState(PlayerStates.IDLEWALK)
		else: stateMachine.setState(PlayerStates.FALL)
		
		return
	
	runninTransitionTween = create_tween()
	runninTransitionTween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	runninTransitionTween.tween_property(player, "global_position", initPos, 0.5)
	
	#Animate While tweening
	if player.is_on_floor():
		if player.global_position.x >= initPos.x: sprite.play("Stop")
		elif player.global_position.x < initPos.x: sprite.play("Run")
	else: sprite.play("transitionToRhythm")
	
	afterImageSpawner.setActive(true)
	
	await runninTransitionTween.finished
	
	afterImageSpawner.setActive(false)
	if stateMachine.curState != PlayerStates.TRANSITION: return
	
	stateMachine.setState(PlayerStates.LAND)

##START PLAYER ANIMATIONS
func _on_player_state_machine_state_changed(newState: PlayerStates) -> void:
	startAnimation(newState)

func startAnimation(newState: PlayerStates):
	match newState:
		PlayerStates.IDLEWALK: sprite.play("Walk")
		PlayerStates.RUN: sprite.play("Run")
		PlayerStates.STOP: sprite.play("Stop")
		
		PlayerStates.JUMP: sprite.play("jump")
		PlayerStates.FALL: sprite.play("fall")
		#Landing gets treated in process
		
		PlayerStates.NOHIT:
			playNoHitAnim(player.curHitPress)
			player.lastHitPress = player.curHitPress
		PlayerStates.HITNORMAL:
			playNormalHitAnim(player.curHitPress)
			player.lastHitPress = player.curHitPress
		PlayerStates.HITHOLD:
			playHoldHitAnim()
			player.lastHitPress = player.curHitPress
		
		PlayerStates.TRANSITION: runnerRhythmTransition()
		
		PlayerStates.HURT: sprite.play("Hurt")
		PlayerStates.MISS: playMissAnimation()
		PlayerStates.DEAD: playerKilled()

##ANIMATIONS PROCESSED EVERY FRAME
func _physics_process(delta: float) -> void:
	match stateMachine.curState:
		PlayerStates.LAND: processLandingAnim()

##PLAYER LAND ANIMATIONS
func processLandingAnim():
	var curAnimation = sprite.animation
	var curFrame = sprite.frame
	var curFrameProgress = sprite.frame_progress
	
	var desiredAnimation = "landWalk"
	if physics.moveDirection.x > 0.0: desiredAnimation = "landRun"
	elif physics.moveDirection.x < 0.0: desiredAnimation = "landStop"
	
	#If first time, play the animtion
	if !curAnimation.begins_with("land"):
		sprite.play(desiredAnimation)
		return
	
	#Transition to other animation
	if desiredAnimation != curAnimation:
		var maxAnimFrames = sprite.sprite_frames.get_frame_count(desiredAnimation) - 1
		var desiredFrame = min(curFrame, maxAnimFrames)
		
		sprite.play(desiredAnimation)
		sprite.set_frame_and_progress(desiredFrame, curFrameProgress)

##PLAYER HIT/NOHIT ANIMATIONS
func playNoHitAnim(note):
	sprite.stop()
	sprite.frame = 0
	
	var downHit = (note == 1 and player.lastHitPress == 0)
	
	if downHit:
		sprite.play("AttackDown")
	else:
		sprite.play("jump")

func playNormalHitAnim(note):
	sprite.stop()
	sprite.frame = 0
	
	var downHit = (note == 1 and player.lastHitPress == 0)
	
	if downHit:
		sprite.play("AttackDown")
		return
	
	if sprite.animation == "AttackHold":
		sprite.play("Attack01")
	else:
		sprite.play(getRandomAnimation(hitAnimations))

func playHoldHitAnim():
	sprite.play("AttackHold")

##PLAYER MISS ANIMATIONS
func playMissAnimation():
	sprite.stop()
	sprite.frame = 0
	
	var animationToPlay = "Miss01"
	if sprite.animation != "AttackHold":
		animationToPlay = getRandomAnimation(missAnimations)
	
	sprite.play(animationToPlay)

##PLAYER KILL ANIMATION
func playerKilled():
	deadRotateTween = create_tween()
	deadRotateTween.tween_property(player, "rotation", deg_to_rad(90.0), 1.0)

func resetDeadRotateTween():
	if player.rotation != 0.0:
		deadRotateTween.kill()
		player.rotation = 0.0

func playDeathSlideAnimation():
	sprite.play("deathSlide")

func playDeathFallAnimation():
	sprite.play("deathFall")

#MOVE PLAYER ON HIT/NOHIT
func movePlayerToStrumPos(note, strumLine):
	var strumPos = strumLine.get_child(note).global_position
	
	rythmMovementTween = create_tween()
	rythmMovementTween.set_ease(Tween.EASE_OUT)
	rythmMovementTween.set_trans(Tween.TRANS_BACK)

	rythmMovementTween.tween_property(player, "global_position:y", strumPos.y, 0.1)

#GET RANDOM HIT/MISS ANIMATION
func getRandomAnimation(animationArray:Array):
	var count = animationArray.size()

	var index = randi_range(0, count - 2)

	if index >= lastAnimIndex:
		index += 1

	lastAnimIndex = index
	return animationArray[index]

#SCENE Start Animation
#Set other startanimations in the future muahaha
func playStartAnimation():
	sprite.play("Run")
	
	#Reset player position to outside the screen (Countdown)
	player.global_position.x = -150.0
	player.visible = true
	
	var animTime = player.conductor.crochet * 2.0
	var tween = create_tween()
	tween.tween_property(player, "global_position", initPos, animTime)
	
	await tween.finished
	
	stateMachine.setState(PlayerStates.LAND)
