extends Node

@export_category("Dependencies")
@export var gameplay:GameplayScene

@onready var countdownControl: Node = $"../CountdownControl"


var chartRef:Chart = null
var untriggeredEvents:Array[ChartEvent] = []

var triggeredCountdowns:Array[ChartEvent] = []

func setEventsToTrigger(chart:Chart):
	chartRef = chart
	
	for event in chartRef.events:
		untriggeredEvents.append(event)
	
	untriggeredEvents.sort_custom(func(a, b):
		return a.position < b.position
	)

func _physics_process(_delta: float) -> void:
	if chartRef == null or untriggeredEvents.is_empty():
		return
	
	checkEvents()

func checkEvents():
	var curSongTime = gameplay.conductor.songPos
	var lookahead = gameplay.conductor.crochet * countdownControl.totalSteps
	
	#Check for countdowns (setSectionOnly)
	for event:ChartEvent in untriggeredEvents:
		if event.position > curSongTime + lookahead:
			break
		
		if event.eventType == ChartEvent.Types.SetSection and event not in triggeredCountdowns:
			countdownControl.setCountdown(false, event.position)
			triggeredCountdowns.append(event)
	
	#Check trigger events
	while not untriggeredEvents.is_empty():
		var event:ChartEvent = untriggeredEvents[0]
		if event.position <= curSongTime:
			untriggeredEvents.pop_front()
			triggerEvent(event)
		else:
			break

func triggerEvent(event:ChartEvent):
	match event.eventType:
		ChartEvent.Types.SetSection:
			tgrSetSection(event)

func tgrSetSection(event:ChartEvent):
	var sectionType = EventParams.getParam(event, EventParams.ParameterKey.SECTION_ID)
	
	#Change in the future, after adding other types of sections
	gameplay.setSection(sectionType)
