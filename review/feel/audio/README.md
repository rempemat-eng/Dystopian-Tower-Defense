# Deadwater Pass • dispatch and breach

[Listen to the 12-second stereo WAV](Dispatch.wav)

This is a short sequence of scripted events played through the game's mixer. The score and effects use the profile defaults of 65 and 85. The two vehicle losses and both arrivals use the Pass simulation. The clock compresses two wave transitions into the reel.

| Time in seconds | What to listen for |
| --- | --- |
| 0.1–1.1 | A latch, air release and two descending station bells open the gate. |
| 1.1–3.6 | Short reports, return strokes, a ringing hit on armour and the separate landing of a Stovepipe shot. Loose parts bounce more quietly each time. |
| 3.6–5.6 | A Bowser leaves a recoverable tank. Its retaining chain settles. A Picker takes up slack, gunfire recedes under the hook, then the chain drops. |
| 5.6–7.7 | Scrap hits the tray. The same station bells answer in ascending order. |
| 7.7–12.0 | The next dispatch starts with two water left. The first breach gets a siren. A jam horn occupies the foreground for the last arrival, so only the valve slam and returning pressure pulse lead into the pump winding down. |

Godot captured the master output at 44.1 kHz with a 230 ms fade at the cut. No gain boost or postmix compression was applied. To record another take from the project root, run

```sh
godot --headless -s test/audio_reel.gd -- "$PWD/review/feel/audio/Dispatch.wav"
```
