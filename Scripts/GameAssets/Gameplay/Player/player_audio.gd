extends Node

const SectionTypes = SongSection.Types
const PlayerStates = PlayerStateMachine.States 

#Dependencies
@onready var player: Player = $".."
@onready var sprite: AnimatedSprite2D = $"../PlayerSprite"

#Sounds
@onready var noHitAndJumpSound: AudioStreamPlayer = $NoHitAndJumpSound
@onready var stopSound: AudioStreamPlayer = $Stop
@onready var runSound: AudioStreamPlayer = $Run
@onready var hurtSound: AudioStreamPlayer = $Hurt

#PLAY AUDIO
func playStopSound(playerStopping:bool):
	if !playerStopping:
		if stopSound.playing: stopSound.stop()
		return
	
	if !stopSound.playing: stopSound.play()

func playJumpSound():
	noHitAndJumpSound.pitch_scale = 1.2
	noHitAndJumpSound.play()

func playHurtSound():
	hurtSound.pitch_scale = randf_range(0.8, 1.2)
	hurtSound.play()

func playNoHitSound(lane):
	noHitAndJumpSound.pitch_scale = 1.2 if lane == 0 else 1.0
	noHitAndJumpSound.play()

#AUDIO TRIGGERED BY A CHANGE IN THE PLAYERSTATE
func _on_player_state_machine_state_changed(newState: PlayerStates) -> void:
	playStopSound(newState == PlayerStates.STOP)
	
	match newState:
		PlayerStates.JUMP: playJumpSound()
		PlayerStates.LAND: runSound.play()

#AUDIO TRIGGERED IN SPECIFIC ANIMATIONS
func _on_player_sprite_animation_changed() -> void:
	if sprite == null: return
	
	playStopSound(sprite.animation == "deathSlide")

#AUDIO TRIGGERED IN SPECIFIC FRAMES (RUN ANIMATION ONLY)
func _on_player_sprite_frame_changed() -> void:
	if sprite == null: return
	
	match sprite.animation:
		"Run":
			var runFrames = sprite.frame == 2 or sprite.frame == 5
			if runFrames: runSound.play()
		"landRun":
			if sprite.frame == 3: runSound.play()
