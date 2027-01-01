extends Node

enum Status{DISABLED, ENABLED}
var currentStatus:Status = Status.DISABLED

@onready var conductor: Conductor = $"../Conductor"
@onready var comboCounter: MarginContainer = $"../UIGrp/ComboCounter"
@onready var progressBar: TextureProgressBar = $"../UIGrp/ProgressBar"
@onready var player: Player = $"../player"
@onready var noteStrum: Node2D = $"../ElementGrp/NoteStrum"

@export var totalSteps:int = 4
var curStep:int = 0

#Audios
@onready var countdownReadyAud: AudioStreamPlayer = $CountdownReady
@onready var countdownGetAud: AudioStreamPlayer = $CountdownGet
@onready var countdownSetAud: AudioStreamPlayer = $CountdownSet
@onready var countdownGoAud: AudioStreamPlayer = $CountdownGo


#CountdownLogic
var targetSongPosition:float = 0.0

signal finishedCountdown(startSong:bool)

#Setup
func setCountdown(songStart:bool, finalPos:float = 0.0):
	if songStart:
		conductor.songPos = -conductor.crochet * totalSteps
		targetSongPosition = 0.0
	else:
		targetSongPosition = finalPos
	
	curStep = totalSteps
	
	updateAssets()
	currentStatus = Status.ENABLED

#Process logic
func _physics_process(delta: float) -> void:
	if currentStatus == Status.DISABLED:
		return
	
	if targetSongPosition == 0.0:
		conductor.songPos += delta
	
	var nextStepTime = targetSongPosition - ((curStep - 1) * conductor.crochet)
	
	while conductor.songPos >= nextStepTime and currentStatus != Status.DISABLED:
		countdownStep()
		nextStepTime = targetSongPosition - ((curStep - 1) * conductor.crochet)

#Functions
func countdownStep():
	curStep -= 1
	
	if curStep <= 0:
		countdownFinish()
		return
	
	updateAssets()

func updateAssets():
	if targetSongPosition == 0.0: updateAssetsStart()
	else: updateAssetsMid()

func updateAssetsStart():
	match curStep:
		totalSteps: assetReady()
		2: assetGet(true)
		1: assetSet()
 
func updateAssetsMid():
	var halfSteps:int = totalSteps/2
	match curStep:
		totalSteps: assetGet(false)
		halfSteps: assetSet()

func assetReady():
	countdownReadyAud.play()
	comboCounter.updateCountdown("3")
	
	#if intro == default
	player.playerAnimation.playStartAnimation()

func assetGet(songStart:bool):
	countdownGetAud.play()
	comboCounter.updateCountdown("2")
	
	if !songStart: return
	
	progressBar.appear()
	#Appear the note stuff, Change to animation
	#PLACEHOLDER
	noteStrum.visible = true

func assetSet():
	countdownSetAud.play()
	comboCounter.updateCountdown("1")

func countdownFinish():
	finishedCountdown.emit(targetSongPosition == 0.0)
	currentStatus = Status.DISABLED
	
	countdownGoAud.play()
