class_name LevelTexts
extends RefCounted

const RULES := {
	"hiphop_1": {
		"title": "LEVEL 1: HIP-HOP", "verb": "Crank it UP", "color": Color("19C3E6"),
		"pages": ["The louder it gets, the faster I move.\n\nUP / DOWN arrows: turn the volume from 0 to 11\nA / D: move\nW or SPACE: jump", "Careful: hitting a wall at high volume means I crash.\n\nGrab fans on the way and reach the finish as fast as I can.\n\nR: restart     ESC: level select"]},
	"hiphop_2": {
		"title": "LEVEL 2: HIP-HOP", "verb": "Crank it UP", "color": Color("19C3E6"),
		"pages": ["Someone wired the amp wrong. Everything's moved.\n\nJ / L: move\nI or SPACE: jump\nF / V: volume up / down\n\nSame rules: fast is good, walls at high speed are not."]},
	"waltz_1": {
		"title": "LEVEL 3: WALTZ", "verb": "Crank it DOWN", "color": Color("9FE870"),
		"pages": ["The rival band is watching. I have to sneak past in time with the waltz.\n\nPress 1, 2, 3, 4 ... 9 in order, one key per beat, to take a step.\nPress 0 to put up a poster and win fans.", "Missing a beat means I stop. Stop in the open and I get caught. Behind cover I'm safe.\n\nUP / DOWN arrows change the tempo. Slower is easier."]},
	"waltz_2": {
		"title": "LEVEL 4: WALTZ", "verb": "Crank it DOWN", "color": Color("9FE870"),
		"pages": ["This time the volume has to stay at 5 or higher, or I freeze.\n\nAnd once I start dancing, I can't stop: missing a whole bar (3 beats in a row) loses, even in cover.\n\n1 to 9 on the beat to step, 0 for posters."]},
	"country_1": {
		"title": "LEVEL 5: COUNTRY", "verb": "Crank it MORE", "color": Color("F4A261"),
		"pages": ["Fans walk up holding a key on their sign.\n\nPress that key when the ring closes in, right on the beat, to win them over.\n\nUP / DOWN arrows change the tempo: faster is harder."]},
	"country_2": {
		"title": "LEVEL 6: COUNTRY", "verb": "Crank it MORE", "color": Color("F4A261"),
		"pages": ["Now they come two at a time.\n\nPress both keys together, on the beat. Some of these keys you've probably never pressed before."]},
	"edm_1": {
		"title": "LEVEL 7: EDM", "verb": "Crank it AROUND", "color": Color("C77DFF"),
		"pages": ["I run on my own. I can't jump.\n\nSHIFT: flip gravity (only while I'm standing on something)\n\nDodge the spikes and blocks by flipping between the floor and the ceiling. Touching a block means I crash.\n\nUP / DOWN arrows change my speed."]},
	"edm_2": {
		"title": "LEVEL 8: EDM", "verb": "Crank it AROUND", "color": Color("C77DFF"),
		"pages": ["The PINK blocks flip with me.\n\nThey only move once, and only if they're on screen when I flip. Once a block has moved it turns GOLD and stays put.\n\nTrick: flip so the pink block jumps onto my side, then flip back past it.\n\nSHIFT: flip gravity"]},
	"rock_1": {
		"title": "LEVEL 9: ROCK", "verb": "Crank it HARDER", "color": Color("FF4D4D"),
		"pages": ["The crowd is closing in from both sides.\n\nLEFT / RIGHT arrows: choose a side\nType  .  ;  [  =  in order to blast that side back\n\nA wrong key resets the charge. Survive for 45 seconds."]},
	"rock_2": {
		"title": "LEVEL 10: ROCK", "verb": "Crank it HARDER", "color": Color("FF4D4D"),
		"pages": ["The keys burn out after every blast and switch to a new diagonal, like B H U 8 or X D R 5.\n\nWatch the CHARGE display at the top: it shows the new keys each time.\n\nLEFT / RIGHT arrows: choose a side"]}
}
