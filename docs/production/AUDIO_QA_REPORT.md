# Sound: what was tested

**Nobody has listened to any of this by ear.** The sounds were made and tested by a program that cannot hear. What is written here was measured, or looked at as a picture (a waveform over a spectrogram). Whether something is frightening, funny or annoying is not in this report, because nobody knows yet. The first person with headphones finds out; `build/listening/` holds the pieces to begin with.

## How it was measured

| Test | What it does | Command |
|---|---|---|
| Files | Reads every file: peak between the samples, offset, silence at the start, cut-off ends, clicks, the step where a loop closes, how far the variations of a family lie apart | `bash art/audio/py.sh art/audio/qc.py` |
| Names | Reads all scripts for names, loads every file once, asks for a name that does not exist | `bash tools/gd.sh --headless --script res://tests/sounds.gd` |
| Endings | Plays every ending in the real game, straight after an ordinary piece of night, and records what comes out behind the last bus; the voices a second time by themselves | `bash tools/gd.sh --headless res://tests/listen.tscn -- out=DIR ends` |
| Numbers | Loudness after ITU-R BS.1770 in steps of 0.1 seconds, each over 0.4 seconds | `bash art/audio/py.sh art/audio/listen.py DIR endings` |

The limits are in `AUDIO_DIRECTION.md`, "How loud it may get". They were written down before the endings were measured.

On a busy PC the sound engine falls behind the game, and sounds that should follow one another are recorded on top of each other. The first recordings were spoilt by that and were thrown away. The test now makes the game wait for the sound; each line it prints says how far the two were apart.

## The files

499 families, 1426 files, 73.5 minutes, 67.4 MB. 224 families are recordings that were cut and cleaned, 226 are recordings with calculated layers, 49 are calculated from start to finish.

- Highest peak between the samples: −0.75 dBTP. Highest offset: −60 dB. No clipped file, no cut-off end, no stuck tone.
- 34 files carry a remark, and all of them were left as they are. 29 leading sounds swell in or start with 53 to 314 thousandths of a second of silence. `foam_2`, `vend_flap_2` and `ding_2` begin just above silence. The loop of `lp_fridge` has a step, see the end of this page.
- Pictures of all leading sounds, of the small finds and of the drinks machine were looked at.
- Names: 473 names in the scripts, none without a recording.
- Rules test with the final sound: 4846 of 4846.

## Loudness

<!-- numbers -->
### All 156 leading sounds, as files

Read from the files that ship, without the game: the loudest 0.4 seconds, the highest point between the samples, and the gain that `game/view/leads.gd` adds. Place and distance in the room come on top and are not in these numbers.

155 endings have a leading sound, 1 is led by silence. With the gain: loudest 0.4 seconds from −25.8 to −14.5 LUFS, middle −20.0; highest point 2.6 dBFS. 17 of them have a gain. A highest point above 0 is `x_stillwarm`, which is turned up because it comes from behind the door; in the mixture its scene stays at −5.5.

| Ending | Sound | Loudest 0.4 s | Highest point | Gain | Loudest with gain |
|---|---|---|---|---|---|
| notforme | `x_notforme` | −20.1 | −7.9 |  | −20.1 |
| abandoned | `x_abandoned` | −21.9 | −5.7 |  | −21.9 |
| exemplary | `punch` | −20.8 | −5.9 |  | −20.8 |
| endofshift | `x_endofshift` | −21.0 | −9.3 |  | −21.0 |
| unpaid | `x_unpaid` | −25.0 | −12.4 | 1.0 | −24.0 |
| overtime | `x_overtime` | −19.2 | −1.6 |  | −19.2 |
| letgo | `x_letgo` | −20.0 | −5.4 |  | −20.0 |
| promotion | `x_promotion` | −22.2 | −9.6 |  | −22.2 |
| betweenfloors | `x_betweenfloors` | −21.3 | −11.0 |  | −21.3 |
| stolecat | `x_stolecat` | −19.0 | −5.2 |  | −19.0 |
| stolefish | `x_stolefish` | −18.1 | −1.5 |  | −18.1 |
| fasthands | `x_fasthands` | −20.6 | −1.1 |  | −20.6 |
| longestshift | `x_longestshift` | −24.1 | −11.5 | 0.1 | −24.0 |
| factory | `x_factory` | −19.4 | −5.5 |  | −19.4 |
| audit | `x_audit` | −20.0 | −6.9 |  | −20.0 |
| ribbon | `x_ribbon` | −23.4 | −16.1 |  | −23.4 |
| geraldsroom | `x_geraldsroom` | −20.9 | −6.4 |  | −20.9 |
| personal | `x_personal` | −23.0 | −13.4 |  | −23.0 |
| tomorrow | `x_tomorrow` | −21.0 | −9.2 |  | −21.0 |
| hell | `x_hell` | −20.0 | −7.6 |  | −20.0 |
| wronggame | `x_wronggame` | −20.9 | −9.5 |  | −20.9 |
| counting | `x_counting` | −24.0 | −9.3 |  | −24.0 |
| reunion | `x_reunion` | −17.3 | −6.0 |  | −17.3 |
| zerodays | `x_zerodays` | −18.1 | −1.1 |  | −18.1 |
| punctual | `x_punctual` | −17.3 | −1.4 |  | −17.3 |
| rollover | `x_rollover` | −22.0 | −6.6 |  | −22.0 |
| numberslady | `x_numberslady` | −21.1 | −8.5 |  | −21.1 |
| bruteforce | `x_bruteforce` | −12.8 | −1.0 | −1.7 | −14.5 |
| everynumber | `x_everynumber` | −20.3 | −11.8 |  | −20.3 |
| smallerdoor | `x_smallerdoor` | −19.1 | −2.4 |  | −19.1 |
| mops | `x_mops` | −17.1 | −2.8 |  | −17.1 |
| wetpaint | `x_wetpaint` | −20.0 | −1.1 |  | −20.0 |
| behindyou | `x_behindyou` | −21.0 | −7.1 |  | −21.0 |
| signage | `x_signage` | −13.0 | −1.6 | −1.5 | −14.5 |
| breathesin | `x_breathesin` | −15.1 | −1.7 |  | −15.1 |
| stillwarm | `x_stillwarm` | −21.5 | −1.4 | 4.0 | −17.5 |
| bothsides | `x_bothsides` | −22.1 | −13.1 |  | −22.1 |
| upperbody | `x_upperbody` | −17.0 | −1.6 |  | −17.0 |
| wrongkey | `x_wrongkey` | −17.0 | −6.7 |  | −17.0 |
| spareKey | `x_spareKey` | −19.0 | −2.9 |  | −19.0 |
| unhinged | `x_unhinged` | −11.1 | −0.9 | −3.4 | −14.5 |
| naproom | `x_naproom` | −22.2 | −13.0 |  | −22.2 |
| itsyou | `x_itsyou` | −22.4 | −13.7 |  | −22.4 |
| inward | `x_inward` | −21.0 | −1.6 |  | −21.0 |
| planetarium | `x_planetarium` | −21.1 | −8.1 |  | −21.1 |
| miso | `x_miso` | −19.0 | −7.6 |  | −19.0 |
| smallest | `x_smallest` | −27.1 | −12.0 | 3.1 | −24.0 |
| softboiled | `x_softboiled` | −18.0 | −3.1 |  | −18.0 |
| showingoff | `x_showingoff` | −19.2 | −1.3 |  | −19.2 |
| paused | `x_paused` | −24.4 | −14.2 | 0.4 | −24.0 |
| notmyproblem | `x_notmyproblem` | −20.0 | −1.1 |  | −20.0 |
| compulsion | `x_compulsion` | −19.2 | −0.8 |  | −19.2 |
| deadman | `x_deadman` | −20.0 | −3.1 |  | −20.0 |
| itwasthecat | `x_itwasthecat` | −17.0 | −8.4 |  | −17.0 |
| inorder | `x_inorder` | −17.9 | −8.3 |  | −17.9 |
| backwards | `x_backwards` | −18.9 | −3.1 |  | −18.9 |
| gold | `x_gold` | −17.3 | −4.6 |  | −17.3 |
| overkill | `x_overkill` | −12.6 | −1.0 | −1.9 | −14.5 |
| followwire | `x_followwire` | −19.0 | −6.8 |  | −19.0 |
| response | `x_response` | −20.1 | −8.1 |  | −20.1 |
| hold | `x_hold` | −21.9 | −14.9 |  | −21.9 |
| emergency | `x_emergency` | −19.9 | −9.2 |  | −19.9 |
| longdistance | `x_longdistance` | −19.9 | −8.7 |  | −19.9 |
| foryou | `x_foryou` | −21.0 | −8.9 |  | −21.0 |
| mother | `x_mother` | −22.0 | −11.2 |  | −22.0 |
| press | `x_press` | −18.9 | −1.6 |  | −18.9 |
| grievance | `x_grievance` | −19.2 | −4.5 |  | −19.2 |
| employee | `x_employee` | −20.0 | −7.5 |  | −20.0 |
| pauline | `x_pauline` | −20.9 | −11.7 |  | −20.9 |
| confession | `x_confession` | −20.3 | −8.7 |  | −20.3 |
| sudo | `relay` | −33.5 | −10.7 | 7.7 | −25.8 |
| deleted | `x_deleted` | −23.4 | −12.1 |  | −23.4 |
| nestedgame | `x_nestedgame` | −20.5 | −1.0 |  | −20.5 |
| replyall | `x_replyall` | −18.0 | −9.2 |  | −18.0 |
| roster | `x_roster` | −16.0 | −6.9 |  | −16.0 |
| channelfour | `x_channelfour` | −27.1 | −16.7 | 3.1 | −24.0 |
| nothinghappens | `x_nothinghappens` | −24.0 | −10.5 |  | −24.0 |
| disco | `lp_disco` | −15.0 | −3.7 |  | −15.0 |
| goodlistener | `x_goodlistener` | −21.4 | −10.0 |  | −21.4 |
| sideb | `x_sideb` | −21.1 | −5.1 |  | −21.1 |
| handshake | `x_handshake` | −21.4 | −6.0 |  | −21.4 |
| theirturn | `x_theirturn` | −16.0 | −1.2 |  | −16.0 |
| accepted | `x_accepted` | −21.2 | −4.9 |  | −21.2 |
| policy | `x_policy` | −20.4 | −9.6 |  | −20.4 |
| identity | `x_identity` | −22.0 | −5.6 |  | −22.0 |
| mixtape | `x_mixtape` | −18.0 | −1.9 |  | −18.0 |
| lightreading | `x_lightreading` | −23.0 | −14.9 |  | −23.0 |
| penpals | `x_penpals` | −23.0 | −12.2 |  | −23.0 |
| dingdong | `x_dingdong` | −21.0 | −9.2 |  | −21.0 |
| twobits | `x_twobits` | −12.4 | −0.9 | −2.1 | −14.5 |
| knockknock | `x_knockknock` | −20.0 | −6.7 |  | −20.0 |
| please | `x_please` | −20.0 | −8.5 |  | −20.0 |
| staring | `x_staring` | −14.9 | −1.1 |  | −14.9 |
| extralarge | `x_extralarge` | −21.0 | −10.0 |  | −21.0 |
| restofsign | `x_restofsign` | −18.1 | −1.0 |  | −18.1 |
| throughflap | `x_throughflap` | −17.0 | −8.0 |  | −17.0 |
| watchedpot | `x_watchedpot` | −22.0 | −9.2 |  | −22.0 |
| delegation | `x_delegation` | −16.5 | −1.2 |  | −16.5 |
| ow | `x_ow` | −18.0 | −7.3 |  | −18.0 |
| longway | `x_longway` | −20.0 | −4.3 |  | −20.0 |
| evacuation | `x_evacuation` | −20.2 | −5.6 |  | −20.2 |
| highwater | `x_highwater` | −19.0 | −7.5 |  | −19.0 |
| failsafe | `x_failsafe` | −20.0 | −7.2 |  | −20.0 |
| unlabelled | (silence) | | | | |
| eyesadjusted | `x_eyesadjusted` | −24.3 | −11.9 | 0.3 | −24.0 |
| freshcoat | `x_freshcoat` | −18.0 | −2.7 |  | −18.0 |
| coldstorage | `x_coldstorage` | −18.0 | −6.7 |  | −18.0 |
| stuffy | `x_stuffy` | −21.4 | −9.9 |  | −21.4 |
| naturallight | `x_naturallight` | −22.0 | −12.3 |  | −22.0 |
| conductivity | `x_conductivity` | −14.0 | −4.7 | −0.5 | −14.5 |
| looting | `x_looting` | −20.4 | −7.1 |  | −20.4 |
| camerashy | `x_camerashy` | −21.2 | −12.5 |  | −21.2 |
| dizzy | `x_dizzy` | −20.2 | −6.8 |  | −20.2 |
| asleep | `x_asleep` | −19.9 | −11.2 |  | −19.9 |
| beanstalk | `x_beanstalk` | −20.1 | −8.6 |  | −20.1 |
| review | `x_review` | −20.9 | −10.5 |  | −20.9 |
| pleaseopen | `x_pleaseopen` | −20.0 | −9.0 |  | −20.0 |
| afteryou | `x_afteryou` | −18.2 | −1.3 |  | −18.2 |
| likely | `x_likely` | −15.0 | −1.4 |  | −15.0 |
| outofstock | `x_outofstock` | −19.0 | −7.2 |  | −19.0 |
| ductwork | `x_ductwork` | −16.9 | −3.6 |  | −16.9 |
| scalemodel | `x_scalemodel` | −23.3 | −10.7 |  | −23.3 |
| underfoot | `x_underfoot` | −15.7 | −1.0 |  | −15.7 |
| lunchbreak | `x_lunchbreak` | −17.9 | −4.5 |  | −17.9 |
| fifthcup | `x_fifthcup` | −19.1 | −1.5 |  | −19.1 |
| hideseek | `x_hideseek` | −21.0 | −9.2 |  | −21.0 |
| duet | `x_duet` | −20.1 | −4.2 |  | −20.1 |
| onitsedge | `x_onitsedge` | −20.1 | −9.0 |  | −20.1 |
| everyrule | `x_everyrule` | −20.4 | −3.0 |  | −20.4 |
| allon | `x_allon` | −19.3 | −8.1 |  | −19.3 |
| drawadoor | `x_drawadoor` | −17.0 | −5.8 |  | −17.0 |
| smile | `x_smile` | −18.0 | −7.4 |  | −18.0 |
| xmarks | `x_xmarks` | −20.2 | −1.4 |  | −20.2 |
| goodpupil | `x_goodpupil` | −19.9 | −12.3 |  | −19.9 |
| simondidnt | `x_simondidnt` | −19.1 | −2.5 |  | −19.1 |
| liftoff | `x_liftoff` | −13.0 | −2.9 | −1.5 | −14.5 |
| drill | `x_drill` | −17.0 | −3.6 |  | −17.0 |
| bedrock | `x_bedrock` | −18.1 | −4.3 |  | −18.1 |
| delivery | `x_delivery` | −22.4 | −10.5 |  | −22.4 |
| rolledover | `x_rolledover` | −16.9 | −1.8 |  | −16.9 |
| yourtime | `x_yourtime` | −28.1 | −16.2 | 4.1 | −24.0 |
| museumpiece | `x_museumpiece` | −21.2 | −9.4 |  | −21.2 |
| wesaid | `x_wesaid` | −13.0 | −0.9 | −1.5 | −14.5 |
| blinkfirst | `x_blinkfirst` | −20.0 | −4.8 |  | −20.0 |
| resetting | `x_resetting` | −20.0 | −10.2 |  | −20.0 |
| behindme | `x_behindme` | −22.4 | −12.0 |  | −22.4 |
| offscreen | `x_offscreen` | −23.3 | −6.3 |  | −23.3 |
| signal | `x_signal` | −18.9 | −6.3 |  | −18.9 |
| instincts | `x_instincts` | −19.0 | −5.3 |  | −19.0 |
| statue | `x_statue` | −23.0 | −10.7 |  | −23.0 |
| lookedaway | `x_lookedaway` | −21.1 | −2.7 |  | −21.1 |
| donotquit | `x_donotquit` | −20.1 | −1.4 |  | −20.1 |
| cheater | `x_cheater` | −20.9 | −16.5 |  | −20.9 |
| coat | `x_coat` | −19.0 | −3.7 |  | −19.0 |
| habit | `x_habit` | −20.0 | −8.3 |  | −20.0 |
| nothingleft | `x_nothingleft` | −20.9 | −4.5 |  | −20.9 |

### Mixed scenes, recorded from the game

19 of 156 endings, recorded with the levels that ship. They were not drawn at random: most of them are the ones that came out worst before the levels were changed, the others those whose leading sound comes close to the end of the scene. **The other 137 were not recorded again with the final levels.**

| | lowest | middle | highest | limit |
|---|---|---|---|---|
| Loudest 0.4 seconds, LUFS | −18.7 | −16.1 | −13.8 | −12 |
| Highest sample, dBFS | −8.2 | −4.8 | −2.1 | −0.8 |
| At the limiter's ceiling, thousandths of a second | 0.0 | 0.0 | 0.0 | 25 |
| Leading sound over the second before it, dB | 1.6 | 9.5 | 20.0 | 3 |

| Ending | Loudest 0.4 s | at second | Highest sample | Leading sound at | stands out by |
|---|---|---|---|---|---|
| abandoned | −18.5 | 15.2 | −7.7 | 6.8 | 15.9 |
| audit | −18.0 | 6.3 | −6.3 | 3.4 | 11.8 |
| breathesin | −15.6 | 11.1 | −5.2 | 4.1 | 8.4 |
| bruteforce | −17.1 | 4.9 | −4.8 | 3.4 | 16.9 |
| gold | −17.1 | 5.3 | −2.6 | 2.4 | 12.1 |
| goodlistener | −15.8 | 5.3 | −5.4 | 2.5 | 8.1 |
| notmyproblem | −16.1 | 8.2 | −3.2 | 2.5 | 9.5 |
| overkill | −14.8 | 0.1 | −4.5 | 2.4 | 19.9 |
| ow | −15.3 | 4.4 | −2.5 | 4.3 | 20.0 |
| punctual | −17.6 | 6.0 | −4.1 | 4.4 | 7.0 |
| replyall | −17.5 | 4.2 | −6.2 | 2.4 | 10.5 |
| showingoff | −16.1 | 4.8 | −6.3 | 2.4 | 10.1 |
| stillwarm | −18.7 | 6.1 | −5.5 | 2.5 | 7.3 |
| sudo | −18.1 | 2.4 | −4.7 | 3.5 | 1.6 |
| throughflap | −15.8 | 5.9 | −3.4 | 4.6 | 6.8 |
| twobits | −18.4 | 8.6 | −8.2 | 2.9 | 18.4 |
| underfoot | −13.8 | 5.2 | −2.1 | 2.4 | 4.5 |
| unhinged | −15.8 | 4.0 | −2.7 | 4.4 | 3.2 |
| upperbody | −15.9 | 0.0 | −5.3 | 1.4 | 5.1 |

### Speech

Measured where people speak in the game. "Clear" is the share of the time during a line in which the voice is at least 6 dB above everything else.

| Piece | Loudest 0.4 s | Voice, LUFS | Voice over the rest | Clear |
|---|---|---|---|---|
| voices | −13.5 | −20.2 | more than 20 | 100 % |
| telephone | −13.5 | −19.9 | 19.6 | 74 % |
| door | −13.2 | −19.7 | more than 20 | 97 % |
<!-- /numbers -->

## What was found and changed

In the sound of the game:

- **The calm room was too loud.** A dozen quiet machines together made −22 LUFS, and a drawer stood 3 dB above "silence". The room was turned down by 12 dB (`CALM`), voices went up by 4 dB, effects down by 2.5 dB.
- **Softer was not softer close by.** Every sound in the room had a fixed ceiling of +3 dB. From a step away a sound asked for at −10 dB came out as loud as one at 0 dB, and beds that should make way for something did not. The ceiling now moves with the volume. This touched every sound near the listener.
- **Two endings never played their leading sound**: `bruteforce` and `upperbody` were over before it was due. In `bruteforce` the leading slam now is the slam in the picture, in `upperbody` it comes a second earlier.
- **Eight of the first 103 endings were over the limit**, the loudest at −8.1 LUFS (`unhinged`); one of the eight, `upperbody`, only in its first moment, which belonged to the scene before. Leading sounds that were too loud or too faint got a gain in `leads.gd`, `slam` and `smash` went down.
- The murmur in the places behind the door lay 20 dB under everything else. It is 10 dB louder now.
- The door's own voice was at −10.4 LUFS and went down by 5 dB.

In the test itself, which was wrong three times:

- It took the leading sound of the ending before for the present one. In 88 of the first 103 recordings the moment of the leading sound was false, and with it everything said about how it stands out. The fault had also hidden the two endings above.
- It called 51 endings "voice buried". Nobody speaks in those endings: it had caught the last line of the night before, or the murmur behind the door. One ending in 156 has a spoken line, a single "Hm.". Whether speech is clear is now measured where people speak.
- It recorded the voices in front of their fader, and so 4 dB too low.

None of the numbers from those runs are used in this report, except the loudest value of each of the 103 recordings, which these faults do not touch.

## What is still weak

- Nobody has heard it. See above.
- The voices on the telephone, the radio and behind the door are pieces of real public-domain readings by LibriVox volunteers, cut into syllables and put together again so that no word is left. A person who listens very closely may catch half a word.
- `lp_fridge`, the hum of the drinks machine, has a step of 6.3 dB where the loop closes, against 3.3 dB from moment to moment elsewhere in it. It is a deep, uneven hum, played quietly.
- 49 of 499 families are calculated from start to finish (keypad notes, bells of the telephone, the siren, the line's carrier, some hummed tunes). They are the ones most likely to sound artificial.
- **137 of 156 endings were not recorded with the final levels.** Their leading sounds were measured as files, their mixture was not. 85 of them were recorded with the levels of before, which were louder on the whole, and none of those was over the limit. The mixture of the other 52 was never recorded at all. To do it: `bash tools/gd.sh --headless res://tests/listen.tscn -- out=DIR ends`, about 45 minutes, then `listen.py DIR endings`.
- `sudo`: the leading sound does not come through (1.6 dB, the rule is 3). It is one relay, and is meant to be asked for once per letter by the scene; the scene has no director yet and gets a single click.
- On the telephone the voice is clear for 74 % of the time in the table. The rest is the bell, which rings into a line that somebody is still speaking. The conversation itself is clear.
- The levels were measured with every slider at full. The setting `night` was not measured.
- Nothing was tested on loudspeakers, in headphones, or with a real sound card.
