---
title: "SineSynth Part I"
---

This post aims to recreate a sine wave oscillator---based off the Wien bridge oscillator topology---presented by 
[AudioPhool](https://www.patreon.com/TheAudioPhool) in the video [here](https://www.youtube.com/watch?v=9Y9yS2hhsik).
Specifically, the diode implementation in their provided schematic 
[here](https://drive.google.com/file/d/1khD2Ajdpu5866NRdZzonbIwHA7jOcTK4/view). This post is part one in a series 
of two posts. Part two of two will aim to control the frequency of this oscillator on demand by an external MIDI 
keyboard.

Let's start with the breadboard prototype I made, the oscillator tuned to around 1.30kHz, which is close to an E6 pitch 
note in scientific pitch notation. The op-amp IC used is the LM358, which comes with two op-amps inside, with the 
prototype using only the top one.

![a1.1](assets/26/7/a1.JPG)

Here you can see, the result on the oscilloscope does look like a sine wave and its frequency is 1.33kHz, close to what 
we expected. But the amplitude is only 1.72Vpp; the prototype uses a 5V supply, so theoretically the output amplitude 
should be able to reach close to 5Vpp?

![a1.2](assets/26/7/DS1Z_QuickPrint01.png)

The knob in the above photo is a 10kΩ potentiometer, which can be used if wired correctly as an adjustable resistor. 
This is because the knob controls the position of the middle pin relative to the top and bottom pins, and the distance 
between pins determines the resistance between those pins. So, using just the top and middle pins for example, leaving 
the bottom pin disconnected (notice the red x's marking no connection), forms an adjustable resistor controlled by the 
knob; move the middle pin toward the top, and the resistance decreases, move it toward the bottom, and the resistance 
increases. 

The adjustable resistor here is used to tune what I'll call the "forward gain" of the oscillator. This is necessary 
because if the forward gain is too high, then the oscillator will build up and keep building up until the system 
explodes, using up all the power the instrument's supply can provide. But if the forward gain is tuned too low, then 
oscillations will not even be able to start, the output remaining at zero and not drawing any power from the supply.

![a2.1](assets/26/7/a2_pot.JPG)

While we're here, let's look at what's going on with the two green capacitor twins, and the two older twin resistors 
next to them, the happy family right above the potentiometer in this view. I say twins because the two green capacitors 
have the same value (C = 15nF), and the two resistors have the same value (R = 8.2kΩ). Together, they dictate the 
single frequency at which the oscillator oscillates. Specifically, they dictate what signal frequency is even allowed 
to pass through from the yellow wire (output terminal) and back through to the green wire ([+] input terminal), the 
other unwanted frequencies drained to ground. 

> f = 1/(2.pi.R.C) = 1293.94Hz is the only frequency allowed through

Better yet, notice how one resistor-capacitor pair is connected in a line (aka in series; magenta) and the other twin 
pair is connected in a split (aka in parallel; cyan). It's the interplay between these differently-connected twin pairs 
that results in them being very picky about what frequency gets passed through.

![a2.2](assets/26/7/a2_series_parallel.JPG)

But I'm lying; the network doesn't pass through only the special 1.3kHz frequency, it actually passes through **all** 
frequencies it receives! The catch is that the individual frequencies are pass through in different amounts of each. 
And so what makes 1.3kHz special then is that the network passes it through with the **highest amount** relative to all 
other frequencies it receives at the yellow end of the network. 

And that highest amount, is (1/3 = 0.33) of what it receives. You read that right, it means that the network if it 
receives 6V of a 1.3kHz signal---the special frequency it's meant to select---it will only pass through 2V of it to the 
other side at the green end, a huge reduction of 67%! But still, it is the **smallest reduction** out of all possible 
frequencies, and that fact is exploited by the rest of the circuit so that from the outside it looks like only the 
1.3kHz signal is allowed through, even though we know in isolation that that is definitely not what's going on at the 
microscopic scale.

For future reference, this 1/3 number is the "reverse gain" of the oscillator circuit at this frequency, constant and 
fixed, meaning we can use the knob to tune the forward gain of the oscillator at this frequency, without worrying about 
affecting the reverse gain of the oscillator at this frequency.

That's the idea behind this circuit. The twin resistor-capacitor pairs we choose decide which single frequency is 
passed back in the loop with the highest reverse gain of 1/3. Then, the potentiometer knob adjusts the forward gain in 
the loop at this frequency. The goal is to have the product of the two, called the loop gain, very close to 1.00. The 
idea is that if it were any higher, then the loop will very quickly spiral out of control. But if it were below 1.00, 
then nothing would build up in the loop; there would be no oscillations.

But how about at exactly 1.00? That's the sweet spot, where what is **currently** in the loop will sustain, and remain 
in the loop without exploding to infinity or dying to zero. A problem arises though. It would be useless to tune the 
loop gain to exactly 1.00, if there is literally nothing in the loop to sustain. So, a basic procedure is to tune the 
loop gain to a bit **above** 1.00 to build up oscillations within the loop, and then dial the loop gain back towards 
1.00 to sustain those oscillations currently within the loop. Let's look at the schematic to review what's going on in 
the circuit. First, there was the adjustable resistor, which I said controlled the forward gain of the oscillator. Now 
we can see that the adjustable resistor, labelled POT for potentiometer, is a part of a basic non-inverting operation 
amplifier configuration that provides the forward gain. For example, if the POT was set to 4.5kΩ, then the forward gain 
(at all frequencies) would be 3.22.

![a3.1](assets/26/7/a3_pot_forward.png)

Now let's look at the reverse gain section. As previously mentioned, the reverse gain is exactly 1/3 at the special 
frequency f = 1293.94Hz. This means that the loop gain at the special frequency is 

> LoopGain = ForwardGain x ReverseGain = 3.22 x (1/3) = 1.07

which is evidently above the target 1.00. But this is intentional, because again, the idea was to first build up some 
oscillations within the loop, before tuning back the loop gain towards 1.00 to sustain those built-up oscillations. 

![a3.2](assets/26/7/a3_twin_reverse.png)

And that's actually what the diodes are for! When the size of oscillations gets large enough, the diodes will turn on 
and steal energy from the supply that could have otherwise been used to drive the oscillator, essentially preventing 
the output signal from growing any larger, in effect dialing down the loop gain towards 1.00 as required. 

So, the size of the output signal depends on when the diodes turn on, preventing the output signal from growing any 
further. For the positive end, D2 turns on when Vf = 0.6, so the positive peak of the output signal is 0.87 as 
demonstrated. For the negative end, D1 turns on when Vf = -0.6, so the negative peak of the output signal is -0.87 as 
demonstrated. So the peak-to-peak amplitude, the size of the output signal, is 1.74Vpp. This matches what we saw in the 
prototype (scrolling up, it had a peak-to-peak amplitude of 1.72Vpp). This also explains why increasing the size of the 
power supply, doesn't affect the size of the output signal, because the size of the output signal is solely dependent 
on the operation of the diodes. For example, a 15V supply instead of a 5V supply would still generate only a 1.74Vpp 
output signal!

![a3.3](assets/26/7/a3_control_diode.png)

To provide some further insight, once the diodes turn on to tune down the loop gain, reducing the size of the output 
signal preventing it from growing, eventually the voltage across them (Vf) also reduces low enough that the diodes turn 
off, resetting the loop gain back to the original 1.07 which allows the output signal to grow again, before it grows 
large enough that the diodes turn back on again and tunes down the loop gain again, and... yeah it's an infinite loop! 
Where the two diodes take turns turning on to prevent the signal from exploding in their direction, and turning off to 
allow the signal to regrow to a substantial size. 

You can see this push-pull motion in this screen capture of when the two diodes (one red, one blue) turn on and off 
relative to the size of the output signal (green), in the circuit simulation. When the output signal is small, below 
the peaks of ±0.87, the diodes remain off to let the output signal grow. And when the output signal hits the peaks of 
±0.87, then the corresponding diode (red for positive peak and blue for negative peak) turn on and let current through, 
stealing energy from the loop that tunes the loop gain down, preventing the output signal from growing any further. 
Then, they turn off once the output signal has reduced enough, allowing the output signal to re-grow to its peak, 
before turning back on to repeat the limiting process. An infinite loop!

![a4](assets/26/7/a4_control_diode.png)

The circuit demo presented in the video shows two ways of tuning the frequency of oscillation. Both involve replacing 
the fixed twin pair of resistors in the reverse gain network, with an adjustable twin pair of resistors. The first, by 
using a dual ganged potentiometer, configured to be a twin pair of adjustable resistors. The second, by using two 
opto-isolators controlled by the same control voltage, so that adjusting the control voltage adjusts the resistance of 
the two identical opto-isolators by the same amount. 

![b1](assets/26/7/b1.JPG)

For this initial prototype I have used a dual ganged potentiometer, both potentiometers configured in the same was as 
before as adjustable resistors. The top one replaces the parallel resistor (cyan in previoius photos), and the bottom 
one replaces the series resistor (magenta in previous photos), allowing the oscillator to be tuned to a wide range of 
frequencies, instead of being stuck at just one like before. Meaning, the previously pair of fixed 8.2kΩ resistors has 
been replaced with a pair of adjustable resistors that can be tuned from 0Ω all the way to 100kΩ (I used a 100kΩ 
dual-ganged potentiometer), like here where the oscillator was tuned to approximately 440Hz by adjusting the twin 
potentiometers to approximately 76kΩ.

![b2](assets/26/7/DS1Z_QuickPrint02.png)
