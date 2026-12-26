extends Node

class_name Conductor

@onready var song: AudioStreamPlayer = $Song

var bpm = 120

var crochet = (60.0 / bpm)
var stepCrochet = crochet/4.0
var offset = 0

var lastSongPos = 0 #Check if music looped
var songPos = 0
var songLength = 0
var songLeft = 0

var curBeat = 0
var lastBeat = -1
var lastStep = -1
var curStep = 0

signal beatHit(position)
signal stepHit(position)

#Setting to web
var startTime = 0.0

func _ready():
	setBpm(bpm)

func playSong(restart):
	lastBeat = -1
	lastStep = -1
	curStep = floor((songPos) / stepCrochet)
	curBeat = floor(curStep/4)
	
	song.play()
	startTime = Time.get_ticks_msec()/1000.0
	if !restart and floor(songPos) < floor(song.stream.get_length()):
		song.seek(songPos)
		startTime -= songPos

func pauseSong():
	if song.playing:
		song.stop()

func setBpm(newBpm):
	bpm = newBpm
	crochet = (60.0 / bpm)
	stepCrochet = crochet/4.0

func setSong(path, fileLoaded = true):
	if fileLoaded:
		var filePath = FileSystem.getAudioFile(path)
		song.stream = load(filePath)
	else:	
		song.stream = Audio.getAudio(path)
	
	songLength = song.stream.get_length()

#Change name later
func NewSetSong(bytes:PackedByteArray):
	var newStream:AudioStreamMP3 = AudioStreamMP3.new()
	newStream.data = bytes
	
	song.stream = newStream
	songLength = song.stream.get_length()

func _physics_process(_delta):
	if song.playing:
		var timeNow = Time.get_ticks_msec() / 1000.0
		var clockTime = timeNow - startTime
		
		if OS.has_feature("web"):
			songPos = clockTime - offset
		else:
			var songTime = song.get_playback_position() + AudioServer.get_time_since_last_mix()
			songTime -= AudioServer.get_output_latency()
			songPos = (float)((songTime) - offset)
		
		songLeft = songLength - songPos
		
		updateBeat()

func updateBeat():
	curStep = floor((songPos) / stepCrochet)
	
	if curStep < lastStep:
		lastStep = -1
	
	if lastStep < curStep:
		lastStep = curStep
		emit_signal("stepHit", curStep)
		curBeat = floor(curStep/4)
		
		if curBeat < lastBeat:
			lastBeat = -1
		
		if lastBeat < curBeat:
			emit_signal("beatHit", curBeat)
			lastBeat = curBeat
