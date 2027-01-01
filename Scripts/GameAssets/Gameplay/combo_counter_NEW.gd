extends MarginContainer

enum comboUITypes
{
	Combo,
	Countdown,
	Runner
}

var curCombo = 0
@export var minCombo = 10
@export var sickCombo = 50

@onready var sickParticles: GPUParticles2D = $sickParticles
@onready var background: AnimatedSprite2D = $Background

#Combo Info/Value
@onready var comboInfo: Node2D = $Background/ComboInfo
@onready var comboValue: Label = $Background/ComboInfo/ComboValue
@onready var comboInfoAnim: AnimationPlayer = $Background/ComboInfo/ComboInfoAnim

#Runner Icon
@onready var runnerIcon: AnimatedSprite2D = $Background/RunnerIcon
@onready var runIconAnim: AnimationPlayer = $Background/RunnerIcon/RunIconAnim

#Countdown
@onready var countdownLabel: Label = $Background/CountdownLabel
@onready var countdownAnim: AnimationPlayer = $Background/CountdownLabel/CountdownAnim

var currentUIType:comboUITypes = comboUITypes.Combo
var lastUIType:comboUITypes = comboUITypes.Combo

var sickUIActive = false

func _ready() -> void:
	background.visible = false

func playBop():
	if currentUIType == comboUITypes.Runner and runnerIcon.animation != "disable":
		runIconAnim.play("bop")

#Change UI Based on SongSection
func setSection(section:SongSection.Types):
	if section == SongSection.Types.RUNNER:
		setUIType(comboUITypes.Runner)
	else:
		setUIType(comboUITypes.Combo)

#Set UI
#This will define what animation to play here
func setUIType(type:comboUITypes = comboUITypes.Combo):
	currentUIType = type
	
	match type:
		comboUITypes.Runner, comboUITypes.Countdown:
			setUI(true)
		comboUITypes.Combo:
			if curCombo >= minCombo: setUI(true)
			else: setUI(false)
	
	lastUIType = type

func setUI(show:bool = false):
	if !show:
		hideUI()
		return
	
	activateUI()

#Appear and disappear
func activateUI():
	if background.visible:
		transitionUI()
		return
	
	showUI()

func transitionUI():
	#bg
	match currentUIType:
		comboUITypes.Combo:
			background.play("NormalTransition")
		comboUITypes.Runner, comboUITypes.Countdown:
			if lastUIType == comboUITypes.Combo:
				background.play("RunnerTransition")
	
	#UI Elements
	# combo
	if currentUIType != comboUITypes.Combo:
		hideUIObject(comboInfo, comboInfoAnim)
	else:
		showUIObject(comboInfo, comboInfoAnim)
	
	# runner
	if currentUIType != comboUITypes.Runner: hideUIObject(runnerIcon)
	else: showUIObject(runnerIcon)
	
	#countdown
	if currentUIType == comboUITypes.Countdown:
		showUIObject(countdownLabel, countdownAnim)
	else:
		countdownLabel.visible = false

func showUI():
	#bg
	background.visible = true
	
	match currentUIType:
		comboUITypes.Combo:
			background.play("NormalAppear")
		comboUITypes.Runner:
			background.play("RunnerAppear")
			runnerIcon.play("show")
		comboUITypes.Countdown:
			background.play("RunnerAppear")
	
	#UI Elements
	comboInfo.visible = currentUIType == comboUITypes.Combo
	runnerIcon.visible = currentUIType == comboUITypes.Runner
	countdownLabel.visible = currentUIType == comboUITypes.Countdown

func hideUI():
	if !background.visible or background.animation.contains("Disappear"):
		return
	
	match lastUIType:
		comboUITypes.Combo: 
			background.play("NormalDisappear")
		comboUITypes.Runner, comboUITypes.Countdown:
			background.play("RunnerDisappear")

func showUIObject(object, animationPlayer:AnimationPlayer = null):
	object.visible = true
	
	if animationPlayer != null and animationPlayer.has_animation("show"):
		animationPlayer.play("show")
		return
	
	if object is AnimatedSprite2D: object.play("show")

func hideUIObject(object, animationPlayer:AnimationPlayer = null):
	if !object.visible:
		return
	
	if animationPlayer != null and animationPlayer.has_animation("hide"):
		animationPlayer.play("hide")
		return
	
	if object is AnimatedSprite2D: object.play("hide")

func updateCounter(combo:int):
	curCombo = combo
	
	setComboText(combo)
	setSickUI(combo >= sickCombo)
	
	if currentUIType != comboUITypes.Combo: return
	
	if combo < minCombo:
		setUI(false)
		return
	
	if !background.visible: setUI(true)
	animateComboText()

#Set Text and other graphics
func animateComboText():
	comboInfoAnim.stop()
	comboInfoAnim.play("updateValue")

func setComboText(combo:int):
	comboValue.text = str(combo)

func disableRunnerIcon():
	if runnerIcon.animation == "disable": return
	runnerIcon.play("disable")

#Sick UI >:D
func setSickUI(isSick:bool = false):
	if sickUIActive == isSick:
		return
	
	sickUIActive = isSick
	
	#Set Particles
	setParticles(isSick)
	
	#Color Tween
	var colorToTween:Color = Color.WHITE if !isSick else Color.RED
	if colorToTween == modulate: return
	
	var tween = get_tree().create_tween()
	tween.tween_property(self, "modulate", colorToTween, 0.5)

func setParticles(isActive:bool):
	if isActive:
		sickParticles.z_index = 0
		sickParticles.restart()
		return
	
	sickParticles.emitting = false
	
	await sickParticles.finished
	sickParticles.z_index = -1
	sickParticles.emitting = true

#Countdown mechanic
func updateCountdown(countdownTxt:String):
	if currentUIType != comboUITypes.Countdown or !background.visible:
		setUIType(comboUITypes.Countdown)
	
	countdownLabel.text = countdownTxt

#Signals
func _on_background_animation_finished() -> void:
	#After disappear animation
	if background.animation.contains("Disappear"):
		background.visible = false
	
	#Go to idle after animation
	if !background.animation.contains("Appear") and !background.animation.contains("Transition"):
		return
	
	match currentUIType:
		comboUITypes.Combo: 
			background.play("NormalIdle")
		comboUITypes.Runner, comboUITypes.Countdown:
			background.play("RunnerIdle")

func _on_runner_icon_animation_finished() -> void:
	if runnerIcon.animation == "hide": runnerIcon.visible = false

func _on_countdown_control_finished_countdown(startSong: bool) -> void:
	if startSong: setUIType(comboUITypes.Combo)
