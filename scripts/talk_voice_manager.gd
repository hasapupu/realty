class_name TalkVoiceMan extends Node

var voices:Dictionary[String,AudioStream] = {"default":preload("res://audio/sfx/def_talkvoice.wav")}

func set_voice(name:String):
	DialogueManager.set
