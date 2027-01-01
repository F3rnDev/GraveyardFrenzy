extends Node2D

@onready var strumUp: StrumSprite = $StrumUp
@onready var strumDown: StrumSprite = $StrumDown
@onready var judment: ReferenceRect = $judment

enum notePress {StrumUp, StrumDown}

signal notePressed(note)
signal noteReleased(note)

func _ready():
	for curNote in notePress:
		get_node(curNote).play("idle")
		get_node(curNote).frame = 1
	
	#PLACEHOLDER, Testing the start song
	visible = false

func setDebug(active):
	judment.editor_only = !active

func getStrumDownYPosLocal():
	return strumDown.position.y

func _input(event):
	for curNote in notePress:
		if event.is_action_pressed(curNote):
			get_node(curNote).play("note_press")
			emit_signal("notePressed", curNote)
			
		elif event.is_action_released(curNote):
			get_node(curNote).play("idle")
			emit_signal("noteReleased", curNote)

func spawnHoldParticle(noteData:int, rating:NoteRating.Ratings):
	var strumHit:StrumSprite = get_child(noteData)
	strumHit.setHoldActive(rating == NoteRating.Ratings.Perfect)

func removeHoldParticle(noteData:int):
	var strumHit:StrumSprite = get_child(noteData)
	strumHit.setHoldInactive()

func playHit(noteData:int, isPerfect, releasedHit = false):
	var strumHit:StrumSprite = get_child(noteData)
	strumHit.noteHit(isPerfect, releasedHit)

func getJudgment() -> Rect2:
	return $judment.get_global_rect()
