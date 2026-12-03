<p align="center"><img src="Resources/icon/icon_1024.png" width="160" alt="tantri icon"></p>

# tantri

**Sitar, tabla and tanpura**: physically modelled, polyphonic, and tuned in just-intonation shrutis instead of 12-TET. Three plug-ins, for macOS (universal: Apple silicon and Intel), Windows and Linux:

| | | Formats |
|---|---|---|
| **Tantri** | the stereo instrument | VST3 · AU · app |
| **Tantri Akasha** | the instrument in space: sitar, tabla and tanpura as moving Ambisonic sources (1st–7th order, 7th by default) | CLAP · VST3 · AU · app (stereo preview) |
| **Tantri Akasha FX** | the same as an effect: the input becomes a fourth moving source and rings the sitar's sympathetic strings | CLAP · VST3 · AU |

(AU on macOS only. There are no VST2 builds any more.)

Download the latest build for your system from [Releases](../../releases).

![Tantri](docs/manual/img/ui.png)

The full guide is [`docs/manual/Tantri Manual.pdf`](docs/manual/Tantri%20Manual.pdf), 15 pages, including how the waveguide strings and the modal tabla work.

## What's inside

| | Model | Highlights |
|---|---|---|
| **Sitar** | 2× oversampled digital waveguide, two polarisations, 12 voices | Passive nonlinear **jawari** bridge (Pierce–Van Duyne lattice allpasses driven by the string's own displacement); 13 **taraf** sympathetic strings tuned to the raga; 2 **chikari**; 14-mode gourd body; da/ra mizrab strokes |
| **Tabla** | Modal synthesis: complex one-pole resonators | Dayan modes pulled onto Raman's harmonic series by the **syahi** (continuous from a plain membrane to fully loaded); Bessel mode shapes set each stroke's excitation; damping fingers persist between strokes; degenerate mode pairs beat; tension modulation; bayan wrist pressure and Ghe glide |
| **Tanpura** | Four jawari strings, two polarisations each | Classic Pa–Sa–Sa–sa cycle with a pause; **Auto** first string (Pa, else Ma, else Ni, from the raga); thread jawari swirl; slow drift; humanised plucking. **Drone mode** (with **bow rate** ×0.125–×8 and **bow width**): the strings are bowed (a pulse locked to each string's period, level held by a control loop) and sound on without decay, as a **single note** or a **chord** of any of the four strings, no MIDI needed |

**Tuning.** Sa is set in Hz, and every pitch is Sa × a ratio from the chosen **scale**. There are 145: 42 Hindustani ragas (each with its own shrutis and andolan swaras), the 10 thaats, all **72 Carnatic melakartas**, and microtonal systems (all 22 shrutis, Partch 43, harmonic and subharmonic series, Pythagorean, 17/19/22/24/31/41/53/72-EDO), plus maqamat and gamelan. Incoming MIDI is **quantised** to the scale (nearest pitch), or with **Steps** each key is the next degree, which reaches every pitch of dense scales. Swara scales can be edited live on the shruti star.

**Measured** (`TantriTest --pitch`): 266 notes across ragas, a melakarta, 22 shrutis, Partch 43, 53-EDO and Rast; worst error **0.23 cents** without jawari and **1.5 cents** with it.

**Playing.** Pitch-bend gives meend (never quantised). Poly or channel aftertouch glides a note to the next raga swara, and the mod wheel adds gamak. Keys 36–47 play tabla bols, and so does channel 10. Keys below 36 strike the chikari.

**Output.** The instruments are balanced so default playing peaks at about −3 dBFS. A stereo-linked look-ahead limiter (−1 dBFS ceiling, 1.5 ms latency reported to the host) means the output never clips. The **OUT** meter shows the pre-limiter peak and any gain reduction.

## Tantri Akasha (spatial)

![Tantri Akasha](docs/manual/img/space.png)

The same space as openfield and the other spatial instruments: an ACN/SN3D (AmbiX) encoder up to 7th order, openfield's distance model (rolloff, air, near spread, blur, near radius), scene turn and tilt, and twelve motions per source: orbit, swing, rise, drift, spiral, figure 8, arc, approach, hop, flutter, **boids** (one flock of every source on it) and **Lorenz** (each source its own stretch of the attractor). The space page is a **3D view** you can turn round with the mouse (free, top, front, side and the unrolled map; auto-orbit), with trails, floor shadows, the room and each source's reflections drawn in it; drag a source to move it from any angle. **Spatial effects**: Doppler (each source delayed by its distance, gliding as it moves), first reflections (six image sources per source from a room sized by ROOM), near-field bass, a height cue, scene spin, and a size per source. **Four modulators** (sine, triangle, ramps, square, S&H, smooth random, Lorenz; 0.01–10 Hz) can move any source's direction, height, distance or size, or the field's turn, tilt, air, spread, blur, rolloff, Doppler, reflections, motion speed or the tanpura's bow rate. A look-ahead limiter on all channels with one shared gain keeps every channel under −1 dBFS.

### High resolution

The space is rendered at the highest resolution the host allows:

- **Order.** The ORDER setting starts at **7th** (64 channels) and always sends the highest order that fits the channels the track gives it, so it falls back by itself: VST3 and CLAP open with a 64-channel Ambisonic output; a CLAP host can also pick 6th to 1st order or stereo from the plug-in's port configurations; an Audio Unit opens at 3rd order (16 channels), as far as Logic's Ambisonics go, and takes any order a host asks for; REAPER's plain-channel VST3 tracks get up to 3rd order (they keep only 19 channels in order); stereo tracks and the app get a first-order stereo preview.
- **Motion.** Positions, motions and modulators are worked out every 16 samples (0.33 ms) and the gains glide per sample between: a source swung by the fastest modulator (10 Hz, half a turn each way) keeps its 7th-order channels clean (gain-step sidebands 46 dB below the sound, against 21 dB when the space moved every 64 samples; `TantriAkashaFXTest --hires`).
- **Reflections** at the full order (they were held to 3rd), read from the delay line with 4-point Hermite interpolation like the direct sound (they were read linearly).
- The strings run 2× oversampled, as before. Orders 0–3 sound exactly as they did; 4th–7th now carry the sharper image.

Cost, one core of an Apple M-series Mac, 12 sitar voices + tabla + tanpura with every source moving (`--cpu`): 10.0 % → 9.6 % at 3rd order, 11.4 % → 13.5 % at 7th.

## Build

```sh
git submodule update --init --recursive   # JUCE and clap-juce-extensions
cmake -B build-release -G Ninja -DCMAKE_BUILD_TYPE=Release -DTANTRI_COPY_AFTER_BUILD=ON
cmake --build build-release --target Tantri_All TantriAkasha_All TantriAkashaFX_All TantriAkasha_CLAP TantriAkashaFX_CLAP
```

`TANTRI_COPY_AFTER_BUILD` installs into `~/Library/Audio/Plug-Ins/{Components,VST3,CLAP}`. The apps are in `build-release/<Target>_artefacts/Release/Standalone/`, the CLAPs in `.../Release/CLAP/`. On Windows: `cmake -B build -A x64` then `cmake --build build --config Release --target Tantri_All TantriAkasha_All TantriAkashaFX_All TantriAkasha_CLAP TantriAkashaFX_CLAP`. On Linux (ALSA, JACK, X11 and FreeType headers): `cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release` and the same targets. GitHub Actions builds and tests macOS, Windows and Linux on every push; a `v*` tag makes a release.

**CLAP** comes from [clap-juce-extensions](https://github.com/free-audio/clap-juce-extensions) (JUCE 9 has no CLAP of its own), pinned as a submodule in `third_party/`. Its wrapper only knows mono and stereo ports, so `cmake/ClapAmbisonic.cmake` compiles a copy patched at configure time: Ambisonic ports (CLAP_PORT_AMBISONIC and the `clap.ambisonic` extension, ACN/SN3D), audio-ports configs from 7th order down to stereo, in-place pairs only for ports of the same width, and a parameter rescan after a state load. `-DTANTRI_BUILD_CLAP=OFF` leaves CLAP out. Checked with clap-validator 0.4.1 (no failures) and pluginval (VST3, AU) at strictness 5.

## Tests and renders

```sh
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=arm64
cmake --build build --target TantriTest TantriAkashaTest TantriAkashaFXTest
T=build/TantriTest_artefacts/Release/TantriTest
$T                    # no arguments: pitch, drone, stress (+ space in the Akasha runners)
$T --pitch            # every swara vs its just ratio, in cents
$T --drone            # the drone holds its level (no decay), single and chord
build/TantriAkashaFXTest_artefacts/Release/TantriAkashaFXTest --space   # encoding, motions, flock, ceiling, input
$T --stress           # 60 s of random MIDI: finite, bounded
$T --levels           # peak / RMS per instrument, limiter activity
$T --cpu              # real-time factor
$T --wav demos        # Yaman alap, teentaal theka, tanpura, full mix
$T --shot ui.png      # editor screenshot
```

## Layout

```
Source/Tuning.h      shrutis, swaras, ragas
Source/Scales.h      scale library (145) + quantize / steps key mapping
Source/Dsp.h         ContactString (waveguide + jawari), SympString, ModalBody, FDN reverb, Limiter, LimiterN
Source/Sitar.h       voices, meend/gamak/andolan, taraf, chikari, gourd
Source/Tabla.h       modal drums, strokes (bols), bayan pressure
Source/Tanpura.h     four-string pluck cycle and the bowed drone
Source/Space.h       Tantri Akasha: motions, flock, Lorenz, distance model, encoder (after openfield)
Source/Ambi.h        SN3D real spherical harmonics, ACN, up to 7th order
Source/PluginEditor  the E "Grace" look: shruti star, teentaal ring, tanpura flower, star knobs
docs/manual          manual.html → Tantri Manual.pdf (headless Chrome)
mockups              the six look options shown before the UI was designed
tests/Test.cpp       TantriTest; tests/lab = single-string experiments
```

Every request that shaped Tantri is in [REQUESTS.md](REQUESTS.md).

## References

C. V. Raman, *The Indian musical drums* (1934) · J. O. Smith, *Physical Audio Signal Processing* · J. R. Pierce & S. A. Van Duyne, *A passive nonlinear digital filter design…*, JASA 101 (1997) · S. Siddiq, *A physical model of the nonlinear sitar string*, Archives of Acoustics 37 (2012) · V. Välimäki et al., *Discrete-time modelling of musical instruments* (2006).
