extends Node2D

@onready var groundTex: TextureRect = $ground/groundTexture
@onready var bgTex: TextureRect = $bgTexture

#debug control
@export var debugStageData:StageData
@export var debug:bool = false

var stageData:StageData

#ground
var groundOffset := 0.0
@export var groundSpeed := 5.0

var canMove:bool = true

# Called when the node enters the scene tree for the first time.
func _ready():
	if debug:
		stageData = debugStageData
		setStage()

func _process(delta):
	if !canMove: return
	
	groundOffset += groundSpeed * delta
	groundTex.material.set_shader_parameter("offset", groundOffset)

func canMoveStage(can:bool):
	canMove = can

func setStageSpeed(bpm:float):
	pass #do smart math to set the speed based on bpm

func setStage():
	if stageData.background != null:
		bgTex.texture = stageData.background
	
	if stageData.ground != null:
		groundTex.texture = stageData.ground

#this func will get the StageData information from the songData file
func getStage(_stageKey):
	pass
