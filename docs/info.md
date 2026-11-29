<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

The circuit measures the frequency of an input digital signal by counting the number of rising edges that occur during a 1 ms gate window. Since 1 ms is exactly the period of a 1 kHz signal, each counted edge corresponds to 1 kHz. The result is presented at the outputs as a 7-bit binary number (0–100), accompanied by a strobe pulse that indicates when the data is ready to be read. The design operates with a 1 MHz clock and uses a synchronizer to process the input signal, which is asynchronous with respect to the clock.

## How to test

Input signal: a 0–3.3V square wave, conditioned off-chip. Frequency-sweep counting from 0 to 100 kHz, yielding a count of 0 to 100; for each count, an "OK" strobe is issued, indicating that the counter value matches the expected value. If no errors occur, the strobe lasts for more than one cycle. The strobe generates a 1 µs pulse every millisecond.

## External hardware

IC monostable, BCD 7 segment decoder
