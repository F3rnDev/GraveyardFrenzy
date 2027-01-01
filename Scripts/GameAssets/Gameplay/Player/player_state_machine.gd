extends Node

class_name PlayerStateMachine

const SectionTypes = SongSection.Types

@onready var player: Player = $".."
@onready var sprite: AnimatedSprite2D = $"../PlayerSprite"
@onready var debugDisplay: Label = $"../DebugStateDisplay"
@onready var physics: Node = $"../PlayerPhysics"

enum States
{
	START,
	#Basic movement
	IDLEWALK, RUN, STOP, 
	JUMP, FALL, LAND, TRANSITION,
	#Note Hit
	HITNORMAL, HITHOLD, NOHIT,
	#Damage and Miss
	HURT, MISS, DEAD
}

#Block setting a new state on physics_process
var blockedStates:Array[States] = [States.HURT, States.DEAD, States.TRANSITION, States.START]
#States that can trigger, even if the curState was already defined
var forcedStates:Array[States] = [States.NOHIT, States.HITNORMAL, States.MISS]

var curState:States = States.START:
	set(value):
		if curState == value and !forcedStates.has(curState):
			return
		curState = value
		stateChanged.emit(value)

signal stateChanged(newState:States)

#DEBUG
func displayDebugState():
	debugDisplay.text = States.find_key(curState)

#SETUP
func setState(state:States):
	curState = state

func _physics_process(_delta: float) -> void:
	if blockedStates.has(curState):
		displayDebugState()
		return
	
	match player.curSection:
		SectionTypes.RHYTHM: processRhythmStates()
		SectionTypes.RUNNER: processRunnerStates()
	
	displayDebugState()

#RhythmSection
func processRhythmStates():
	if !player.is_on_floor():
		return
	
	match curState:
		States.FALL: curState = States.LAND

#RunnerSection
func processRunnerStates():
	if player.is_on_floor(): processGroundStates()
	else: processAerialStates()

func processGroundStates():
	match curState:
		States.FALL: 
			curState = States.LAND
			return
		States.LAND: return
	
	#Check velocity
	if physics.moveDirection.x == 0.0: curState = States.IDLEWALK
	elif physics.moveDirection.x < 0.0: curState = States.STOP
	else: curState = States.RUN

func processAerialStates():
	if player.velocity.y > 0: curState = States.FALL
	else: curState = States.JUMP

#SIGNALS
func _on_player_sprite_animation_finished() -> void:
	match curState:
		States.LAND:
			if physics.moveDirection.x > 0.0: curState = States.RUN
			elif physics.moveDirection.x < 0.0: curState = States.STOP
			else: curState = States.IDLEWALK
		States.HURT: 
			curState = States.IDLEWALK
		States.HITNORMAL, States.HITHOLD, States.NOHIT, States.MISS:
			curState = States.FALL
		States.START:
			if sprite.animation == "startSet":
				curState = States.LAND
