extends AudioStreamPlayer

# Pequena frase original. A envolvente começa e termina em silêncio.
func _ready() -> void:
	var rate := 22050
	var notes := [523.25, 659.25, 783.99, 1046.50]
	var samples_per_note := int(rate * 0.20)
	var pcm := PackedByteArray()
	pcm.resize(notes.size() * samples_per_note * 2)
	for n in range(notes.size()):
		for i in range(samples_per_note):
			var t := float(i) / rate
			var envelope := minf(1.0, t / 0.012) * exp(-15.0 * t) * minf(1.0, (samples_per_note - 1 - i) / 150.0)
			var sample := sin(TAU * float(notes[n]) * t) * envelope
			pcm.encode_s16(2 * (n * samples_per_note + i), roundi(4000.0 * sample))
	var melody := AudioStreamWAV.new()
	melody.format = AudioStreamWAV.FORMAT_16_BITS
	melody.mix_rate = rate
	melody.data = pcm
	stream = melody
	play()
