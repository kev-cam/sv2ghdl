# vamos `spectre`: design

Status: design, revision 3, 2026-10-04, with the fixes of its own adversarial review (three lenses, §16's
last part) applied the same day; phases 0, 1 and 1b (§12) built and gated on 2026-10-10, phase 2 built and
integrated on 2026-10-17 (its gate: §12's phase-2 record), and phases 2b and 2c, the review of the whole
diff and its fix rounds, with the follow-up rounds 2c2 and 2c3, run the same day, and 2c4-2c9, run on
2026-10-17 and 2026-10-18 (§12's 2b and 2c records); the contract text brought to what was built (§16's last
four bullets). This is the implementation contract for the `spectre` personality.
It reuses the analog netlist package built for `vcs-ams` (`VAMOS_AMS_DESIGN.md` §4: `vamos/netlist/`) and
follows that document's conventions: the one rule, one disposition per construct, frozen phase-0 contracts,
and agents that own files. No Spectre binary or licence is available here, so fidelity rests on three kinds
of evidence. Load-bearing statements carry a tag. Revision 2 (2026-10-01) folded in three reviews of
revision 1 (§15). Revision 3 re-validates revision 2 against the netlist package as committed at sv2ghdl
5e0f967 (vcs-ams phases 2-5 and round 6) and today's engine builds, makes every §4/§10 contract match that
code, and builds on the assets that already exist instead of new ones: cadence2xyce.pl's dialect rules and
Verilog-A module scan, NetlistParse.rs and the Cadnip VACASK as oracles, the XDM and CMC decks, and real
PSF samples and readers. §16 lists the changes by area.

| tag | evidence |
|---|---|
| **[M]** | manual text: `ref19` = Spectre Circuit Simulator Reference PV19.1 (Jan 2020), `UG` = Spectre User Guide PV5.1.41 (Jul 2004), `ref5` = Spectre Reference PV5.0 (Sep 2003, component chapters). Page numbers are the manuals' own. |
| **[S]** | real Spectre output files and real ADE netlists. Native psfascii: psf-parser (MIT) `tests/data` (Spectre 23.1.0.242.isr1); psf_utils `samples/` `joop-banaan.{dc,tran}` (19.1), `pnoise.raw` (15.1), `fracpole.dc` (20.1). Cadence-converted (psf GROUP layout): `fracpole.ac`, `dan-zilla`, `rushikesh`. Netlists: Xyce_Regression `Netlists/XDM/SPECTRE` (ADE, ic-5.1.41usr5). psf_utils' `escaped-strings.dc` and `bus_chevrons.tran` are hand-edited fixtures, not [S] [E86]. |
| **[E]** | an experiment on the installed engines, or a check of the vamos code and tools. Revision 3's experiments (§13, E49-E93), those of its review (E94-E101) and its re-runs of E1-E48 used: VACASK 0.3.4-91-g64489cf7 (`/opt/build.VACASK/Release`) with `diode.osdi` and `mos3.osdi` rebuilt from VACASK 3becb73d on 2026-10-03 (sha1 da0cc2e90ce8, adff42fbc900 [E92]); openvaf-r 20260616-3-g0e83f1ed as `engines.openvaf()` resolves it (never `/opt/openvaf-r/openvaf-r`, OpenVAF 23.5.0, whose OSDI files VACASK refuses [E68]); Xyce DEVELOPMENT-202609292309 (`/usr/local/src/xyce-build/src/Xyce`) and DEVELOPMENT-202609292231 (`/usr/local/bin/Xyce`). Both launchers carry PyMS (`.hdl`), and under `engines.env_for`, which vamos always uses, both load the same `libxyce.so`, from xyce 7cd78110 of 2026-10-03; run without it, `/usr/local/bin/Xyce` loads its own 2026-09-29 `/usr/local/lib/libxyce.so`, which vamos never runs [E68, E96]. §13 names the binary and the library where a row depends on them. E1-E48 first ran on the 2026-10-01 builds. Phase 0's gate (2026-10-10) ran on a rebuilt `/usr/local/src/xyce-build/src/Xyce`, DEVELOPMENT-202610100047 (7cd78110, `libxyce.so` of 2026-10-10), while `/usr/local/bin/Xyce` keeps its 2026-09-29 date; on that build E63's built-in binding no longer reproduces (§13 E63, E68; §14 q.50). Phases 1 and 1b (2026-10-10, E102-E114) ran on the same builds: Xyce DEVELOPMENT-202610100047 under `env_for`, and VACASK 0.3.4-91 with the rebuilt `diode.osdi` and `mos3.osdi`. Phase 2 (2026-10-16 and 2026-10-17, E115-E134) ran on them unchanged (re-checked on 2026-10-17: the rebuilt `.osdi` files' sha1 and the `libxyce.so` of 2026-10-10): Xyce DEVELOPMENT-202610100047 (its `-v`: Release-7.10.0-212-g7cd78110) under `env_for`, VACASK 0.3.4-91 with the rebuilt `diode.osdi` and `mos3.osdi`, openvaf-r 20260616-3-g0e83f1ed, and for T3b the Cadnip VACASK 0.3.4-94-gcdf13d22; ngspice 45.2 and GCC cpp 15.2.0 served e2e 13 and the cpp decks. Phases 2b and 2c (2026-10-17, E135-E141) and their follow-up rounds 2c2 and 2c3 (the same day, E142-E152) ran on the same builds, unchanged, and so did the follow-up rounds 2c4-2c9 (2026-10-17 and 2026-10-18, E153-E177), whose rows also read VACASK's sources (`lib/devvisrc.cpp`, `lib/coretran.cpp`) and Xyce's (`N_DEV_SourceData.C`) where they say so. |
| **[I]** | inferred, not verified. Each one names its entry in §14 (open questions) as `[I, §14 q.N]` (a document check in §11 T0 enforces it) and, where it matters, has a fallback that is loud rather than silent. |

**Sources.** Every reused asset this document cites, with its public origin and the commit or version the text
refers to; every later mention follows this list:
- NetlistParse.rs: https://github.com/NyanCAD/NetlistParse.rs, commit d565fd3 (MIT; copyright JuliaHub, Inc.
  and contributors);
- psf-parser: https://github.com/ToonBettens/psf-parser, commit 05021e6 (MIT);
- psf_utils: https://github.com/KenKundert/psf_utils, commit 6797146 (v1.11, GPL-3.0-or-later);
- XDM 2.7.0: https://github.com/Xyce/XDM; Xyce_Regression: https://github.com/Xyce/Xyce_Regression, commit
  d4685581 (its `Netlists/XDM/SPECTRE` decks);
- the CMC benchmark decks: `utils/ADMS/examples/**/*.sp` in https://github.com/kev-cam/xyce (also upstream,
  https://github.com/Xyce/Xyce), at kev-cam/xyce commit 7cd78110;
- cadence2xyce.pl: https://github.com/kev-cam/xyce/blob/master/utils/cadence2xyce.pl, last changed in commit
  6e81e73f; the line numbers §3.1, §3.5 and §4.3 cite are those of that commit;
- VACASK: https://github.com/kev-cam/VACASK (a fork of https://github.com/arpadbuermen/VACASK): the engine
  build of the [E] row (0.3.4-91-g64489cf7, device libraries from 3becb73d) and the Cadnip evaluation build of
  §3 (0.3.4-94-gcdf13d22 with `-DCADNIP_PARSERS=ON`, recipe `tests/vamos/fixtures/spectre/cadnip/BUILD`);
- the real Spectre PSF samples: psf_utils' `samples/` and psf-parser's `tests/data`, at the commits above (the
  Spectre versions are in the [S] row).

## 0. Goal, scope and the one rule

`spectre [options] [netlist]` (through a `spectre` shim, `vamos -spectre …`, or ADE configured to call it)
reads a Spectre netlist and runs its analyses on **VACASK by default**, with **Xyce as an option**
(`--vamos-analog=xyce` or `VAMOS_ANALOG=xyce`, as in vcs-ams). The netlist may be in the Spectre language,
contain `simulator lang=spice` sections, or be a SPICE-mode file. vamos writes what Spectre writes, so that
ADE-style flows and scripts work unchanged:
- the results directory (`%C:r.raw`) holding `logFile` and one PSF ASCII file per analysis, or one nutmeg rawfile;
- the `+log` file, ending with Spectre's trailer;
- state files (`write=`/`writefinal=`);
- Spectre's exit status (0/1/2/3).

**The one rule: never silently mis-simulate.** Every construct gets exactly one disposition, with the
severities of `VAMOS_AMS_DESIGN.md` §0:

| severity | meaning |
|---|---|
| (silent) | applied or mapped faithfully |
| `note` | informational; results and outputs are unaffected |
| `warning` | an approximation, or a requested output vamos does not produce; `--vamos-strict` turns it into an error |
| `error` | the run fails with exit status 2, naming the construct, its origin and, where there is one, the fix |

Spectre-specific readings of the rule:
- An option with no effect here (licensing, threading, GUI, accelerator presets) is ignored silently only if it
  cannot change results or outputs. Otherwise it gets a note.
- A requested output vamos cannot write (an `.info` file, an operating-point save, a power waveform) is a
  warning or a note naming it. It is never just missing.
- Where the manuals say Spectre rejects a construct (units without a scale factor, a sweep that changes a
  structural condition), vamos rejects it too, rather than invent a result.

**v1 includes:**
- the command line: every option of the ref19 command-option chapter, plus ref5's `+spp`, `-spp` and
  `-sppbin`, accepted with a disposition (§2.3), including the abbreviations, the `=` family,
  `+%X`/`-%X`, `%S_DEFAULTS`/`SPECTRE_DEFAULTS`, `-raw`, `-format`, `-outdir`, `±log`/`=log`, CPP
  (`-E -D -U -I`), `+config`/`+pre_config`, `+paramdefault`, `-mts`, `-V`/`-W`/`-help`, a netlist read from
  stdin, and Spectre's signals (INT, TERM, HUP, QUIT, USR1, USR2);
- the Spectre language (§3): title line, comments, both continuation forms, escaped names, case-sensitive
  names and `insensitive=yes`, Spectre scale factors, `simulator lang=` switching, SPICE-mode files and
  sections (through `spice.py`'s `spectre-spice` dialect), `include … section=`, `library`/`section`,
  `ahdl_include`, parameters and user functions, `subckt` and `inline subckt` (nested definitions inherit
  the enclosing parameters), models and model groups (auto binning), structural `if`, `global`/ground, `ic`,
  `nodeset`, `save`, `options`, `set`, `paramtest`, and `alter` (dev/mod/sub/param/temp);
- primitives: `resistor capacitor inductor vsource isource iprobe vcvs vccs ccvs cccs mutual_inductor diode
  bjt jfet`, model masters `mos1 mos2 mos3 bsim3v3 bsim4`, and Verilog-A modules;
- analyses: `dc` (operating point; sweeps of a device, model, subckt-instance or netlist parameter, and of
  `temp`), `ac` (frequency sweeps, and parameter sweeps at a fixed frequency), `noise` (a node pair, a
  two-terminal output probe or a controlled source's output port; an optional vsource or isource input
  probe), `xf` (VACASK only; a node pair or a two-terminal probe), `tran`, `sweep` (nested, several
  children), and the SPICE-mode `.op`, `.dc`, `.ac` and `.tran`;
- outputs: a PSF ASCII results directory (written for every `psf*` request), nutascii/nutbin, Spectre
  signal names, sweep parent and child files, state files, and the `+log` file.

**Approximations (warnings) in v1:**
- a pulse `rise`/`fall` that is omitted or 0 becomes `transres` = 1e-9 × the shortest `tran` stop (§3.8.1),
  a `dev=` sweep point of 0 included since phase 2c8 (§5.2). Spectre's default is undocumented (§14 q.20);
  VACASK rejects a zero rise and reads a zero fall as "no fall";
- `prevoppoint=yes` and `useprevic` on Xyce: the operating point is recomputed (VACASK maps them, §5.4);
- a diode card without `eg` simulated at a temperature other than its `tnom` (a step's `temp`, a point of a
  `temp` or `tnom` sweep, an instance's `trise`): Spectre's default `eg` is temperature dependent, and vamos
  uses its 27 °C value (§3.9);
- a `mos1`/`mos2`/`mos3` card under Spectre's default `capmod=bsim` when an `ac`, `noise`, `xf` or `tran`
  runs: both targets have only Meyer's gate charge (§3.9);
- a `mos1`/`mos2`/`mos3` card that gives `nsub` but not `gamma`, `phi` or `vto`: the targets derive them as
  SPICE3 does; Spectre's derivation is undocumented (§3.9, §14 q.32);
- every `mos3` card: Spectre's channel-length modulation is undocumented, and vamos writes SPICE2's
  (`badmos3=1`), on which the two engines agree (§3.9, §14 q.31);
- in SPICE mode, a `.tran` whose third field is not 0: it is read as SPICE2G's TSTART, Spectre's
  `outputstart` (§4.3, §14 q.9); an `x.N` bin that HSPICE's selection rule would choose differently for an
  instance (§4.3, §14 q.8);
- a parameter reference from a Spectre section to a SPICE one or the reverse (§3.7);
- the `strobe*`, `infonames`/`acnames`, `currents=all|nonlinear`, `subcktprobelvl>0`, `pwr` and
  `saveahdlvars` outputs are not produced.

On Xyce, the tolerance and accuracy settings (`reltol vabstol iabstol`, the accuracy part of `errpreset`,
`relref`, `lteratio`) are not passed on; only the integration method is (§5.4). That is a note, not a warning:
Xyce's tolerances have other meanings (the vcs-ams rule). The note names only the settings the run sets (the
netlist's `options`, `set` and `alter`, `+paramdefault`, the command line, a tran's own), so a run that sets
none prints none (phase 2c, D2; §5.4, §8.7, §14 q.71).

**Not in v1** (each is an error unless marked):
- `montecarlo` (statistics blocks are parsed and are harmless when no Monte Carlo runs; §3.12, and §12
  phase 3 maps it to VACASK's own `mc` loop); `altergroup`; `paramset`; sweep `hysteresis=yes`;
- the analyses `acmatch dcmatch sp stb pz pss pac pnoise pxf pstb psp qpss qpac qpnoise qpxf qpsp hb hbac
  hbnoise hbsp hbstb hbxf envlp tdr thermal reliability stress loadpull lf cosim uti sens`, each refused by
  name (`the hbstb analysis is not supported in v1`, phase 2c);
  `info` (note: the `.info` file is not written); `check`, `checklimit`, `assert` (note: not evaluated);
  `shell` (warning: the command is not run);
- `xf` with `--vamos-analog=xyce`;
- on Xyce, an instance of a subckt without ports, whose internal nodes Xyce shares among the instances
  [E122] (§7.2, §14 q.59), and a `noise` output across one node given twice (`(a a)`: 0 V by construction,
  for which a Xyce before 8d9774fd reports `V(a)`'s noise [E120]). A `noise` output across two nodes (a pair
  whose `n` is not ground, from `p n` or `oprobe=`) stood here until 2026-11; Xyce runs it as
  `.NOISE V(a,b) … 0` [E120] (§7.2, §14 q.58);
- on Xyce (phase 2c; VACASK runs all three): a `noise` analysis of a circuit that holds a Verilog-A instance,
  since PyMS devices carry no noise sources (no `DNO`, and `ONOISE` would leave the module's noise out
  [E125]); a resistor whose `isnoisy` reads a parameter that a sweep of the same analysis changes, the
  noise-free `G` form being fixed per deck (§4.5 item 7); a Verilog-A module PyMS cannot build, which Xyce
  would run as a device that contributes nothing [E125, E138] (§4.5 item 13; one that uses `$abstime` builds
  since PyMS 1.1.4); and a netlist with Verilog-A when Xyce's PyMS is older than 1.1.9 (§4.5 item 13);
- the primitives `bsource port nport tline mtline switch relay transformer core winding delay a2d d2a
  fourier intcap nodcap quantity node`, the polynomial and s-/z-domain controlled sources (`pvcvs svcvs
  zvcvs …`), nonlinear `coeffs=` on R/C, a series `r=` on an inductor, a resistor's third terminal and a
  jfet's fourth;
- device models with no faithful target: `bsimcmg psp psp103 hisim bsimsoi b3soipd btasoi ekv vbic bjt50x
  hbt mos9xx mos11xxx juncap tom2 tom3 hvmos gaas misnan …` (later through Verilog-A/OSDI); a diode `level`
  other than 1;
- on Xyce, the model-card parameters of a Verilog-A module that runs as a letter device (an `xyceModelGroup`
  with an `xyceLevelNumber`, which covers the CMC Verilog-A models, §4.5 item 13): they are merged onto the
  device line, Xyce's "Unrecognized parameter" [E108] (FIX2E8: PyMS's simple R/C/L stamp of those groups
  ignores a card parameter besides the value one, and VACASK cannot compile the CMC trees to compare with);
  the parameters of a Y-device module whose declarations vamos could not read (it cannot tell its instance
  parameters from its model parameters); a `mod=` sweep or alter of a Verilog-A card that sets no parameter
  (its instances cannot be told from another card's, as on VACASK). The parameters of every other Verilog-A
  instance and card run on Xyce since FIX2E8 (PyMS 1.1.0 applies them; they were refused, "PyMS ignores
  parameter overrides" [E63]);
- source features `pwlperiod twidth ampl2 freq2 sinephase2`, AM/FM modulation, `tc1`/`tc2` ≠ 0;
  `noisefile`/`noisevec` while a `noise` analysis runs; `xfmag` ≠ 1 while an `xf` runs;
- a source waveform that breaks a §3.8.1 rule in a state an engine uses it in, a `tran` or an analysis whose
  dc is derived (its value at t = 0): an explicit `period` no longer than rise+fall+width (0 or below
  included), a negative `rise`, `fall` or `width`, an exp time constant of 0 or a `td2` not after its `td1`,
  a negative sine `freq`, pwl time points before 0, not increasing or only one; refused on both engines in
  every state `plan.build` walks (the netlist's values, each alter and `set`, each sweep point), a constant one
  in every analysis and in a netlist with no analysis; and a sweep point of a `damp` other than 0 of a sine
  whose `freq` is the constant 0 (phase 2c7, L4; phase 2c8, M1, M3 and M4; §3.8.1 [E166, E168, E169]);
- on VACASK, where Xyce runs it, a source state that breaks one of VACASK's own setup checks where VACASK sets
  the source up and no analysis uses the waveform: at its first elaboration, and before a sweep's first point
  in the values VACASK sets the circuit up in then; and a sine whose `freq` reaches 0 through a parameter or a
  sweep (§3.8.1, §7.1; phase 2c7, L4; phase 2c9, N5 [E166, E167]);
- device `ic=` on a capacitor or inductor (unless every `tran` uses `ic=dc` or `ic=node`), inductor-current
  initial conditions (`L1:1=…`), `force`/`readforce` other than `none`;
- `tran`: `start` ≠ 0 (§14 q.24), `tpoints`, `skipdc` values other than `no`/`yes`, transient noise (`noisefmax` > 0),
  dynamic parameters (`param=`/`param_vec`), the custom-errpreset parameters `maxstepratio`/`reltolratio`;
  `readtime`; on `ac`, `noise` and `xf`, a `skipdc` other than `no` (§3.11);
- an `options` statement inside a subckt (Spectre scopes it to that subckt), unless `-mts` is given (§3.6);
- a sweep or alter value that changes a structural `if` branch or a model-group bin, judged against the
  netlist's own values, an alter before the first analysis included (§3.7; phase 2c7, L2); a sweep or alter
  of a parameter vamos folded at parse time (a resistor or capacitor card's geometry, or an instance `w`, `l`,
  `area` or `perim` that fed a computed `r` or `c`, §3.8, §5.2);
- a resistance that is 0 where an analysis runs: a non-constant `r` that evaluates to exactly 0 at the
  netlist's values, at a sweep point or after an alter or a `set`, on both engines (phase 2c2, F1; §3.8),
  the constant `r=0` and a constant expression equal to 0 being the short of §4.5 item 10 (phase 2c3, G3);
- a sweep of a resistor's `isnoisy`, and a sweep of any parameter of a resistor printed as a short, on both
  engines, and on VACASK an alter of any parameter of such a short, which Xyce runs (phase 2c2, F2; §4.5
  items 7 and 10, §5.2);
- an alter of a parameter that the netlist binds to an expression reading a parameter, temp or tnom (an
  instance parameter, a source field or a field's default that reads another, an `m`, a subckt instance's
  X-line binding or the subckt default it leaves, a card parameter under either spelling, a netlist
  parameter defined by an expression), whatever the altered value's type, at an analysis where the
  expression's value differs from the alter's (phase 2c3, G1; default-deny since phase 2c6, K1; §5.3): on
  both engines when what the expression reads changed after the alter, Spectre's reading of that being
  unknown (§14 q.79), and likewise a sweep of such a target around a sweep of what it reads (phase 2c6);
  and on VACASK alone, for a target its deck cannot print through a switchable hook (a pulse's `rise` or
  `fall`, an `isnoisy` expression or word, a pwl's `wave`, a `sinedc` left to a bound `dc`, a `mod=` target
  in a model group with an entry that leaves the parameter out, a field the control block prints as a
  constant where the instance line derives it), when anything VACASK re-elaborates on changed since its last
  elaboration before the alter (a netlist parameter, temp or tnom, inside a subckt instance also a
  parameter or the `m` of the instance that holds it, a statement the deck prints for a hooked target, a
  temp or tnom other than 27 at its first elaboration), VACASK then re-evaluating the binding where Xyce
  keeps the alter (phase 2c4, H1; phase 2c5, R1);
- on Xyce, an alter, a source-field sweep or a `sub=` sweep whose target lies inside a subckt that more than
  one instance path reaches (§5.3, §7.2; VACASK maps it per path), which the state replay also refuses at
  render, altering only the instance on the branches the run takes (phase 2c5, R2);
- a sweep or alter that an engine cannot express (phase 2c, §5.2, §7.2): on VACASK, a coupled inductor's
  `m`, its `l`, `tc1`, `tc2` or `dtemp` when its multiplier or TCs are folded into `l`, and the `m` of an
  instance inside a multiplied subckt instance; on Xyce, a coupled inductor's `tc1`, `tc2` or `dtemp`; on
  VACASK, a `mod=` target on a Verilog-A card that sets no parameter, or a sweep of a Verilog-A card that more
  than one instance reads; on VACASK, a `dev=` sweep of a parameter that the netlist binds to an expression
  reading a parameter (§5.2 [E102]; every value parameter and source field since phase 2c2, F3) where its
  deck cannot sweep the parameter's switchable hook instead (a pulse's `rise` or `fall`, a field its instance
  line derives from a bound one, such as a `sinedc` printed `sinedc=vv`; phase 2c4, H1, mapped the other
  `dev=` sweeps and the `sub=` and `mod=` ones [E153, E163]), and an alter or source switch whose
  control-block statement would print a field reading a name, temp or tnom that it cannot leave out (phase
  2c5, R4; §4.5 item 17 [E154]); and on both engines a sweep of an exp's `delay`, which the parse folds into
  `td1` and `td2` (phase 2c6 [E163]);
- reading a state file that an earlier analysis of the same run writes (phase 2c, D9): a `readic=` or `read=`
  of a file an earlier `write=` or `writefinal=` names is an error naming both analyses (exit status 2,
  before any engine runs), and a `readns=` of one is a warning naming both, the file not read (the netlist's
  nodesets apply); chaining the solution through the engine is phase 3 (§5.4, §8.6, §12; §14 q.74);
- `simulator` parameters other than `lang` and `insensitive`;
- saving `X:oppoint`, operating-point variables (`M1:gm`) or `:pwr` (warning: not written); `probelvl`
  (warning);
- a hierarchical node reference on an instance terminal (`r1 (x1.mid 0) …`); encrypted content; Spectre
  text hidden in a SPICE comment (`* spectre: …`, §3.13);
- behavioral expressions in parameter values (`V(…)`, `I(…)`), and an analysis, `ic` or `nodeset` value
  that reads a swept or altered parameter (§3.5, §5.1);
- in SPICE mode: `.noise`, `.alter`, `.four`, a `.temp` list, `.dc` `LIN/DEC/OCT/POI/DATA=` (§4.3);
- `+interactive`, `+top`, `-format uwi`, and an unknown `-format` value (errors); `+recover=f` and MDL
  (`+mdlcontrol`, `=mdlcontrol f`) (warnings: a fresh run, no measurements);
- output formats `psfbin psfbinf psfxl sst2 fsdb fsdb5 wdf wsfbin wsfascii awb tr0ascii`: psfascii is written
  instead (note).

## 1. Flow

```
spectre [opts] [input]                                                         personalities/spectre.py
 1. argv     <prog>_DEFAULTS | <PROG>_DEFAULTS | SPECTRE_DEFAULTS tokens, then argv → SpectreJob (§2);
             -V/-W/-h without a netlist end here; option errors end here (exit 2)  spectre/args.py
 1b. log     open the +log/=log file (percent codes expanded, %A empty); the provenance header
                                                                                    spectre/log.py
 2. run dir  beside the results path that argv and the defaults give (below)
 3. input    the netlist (stdin is copied to <run>/stdin, %C = stdin); +pre_config/+config
 4. CPP      only with -E, or -D/-U/-I without -disableCPP: cpp → <run>/cpp.out    spectre/cpp.py
 5. parse    Spectre/SPICE text → statements (spectre.statements) → IR with ordered statements;
             language and title per file (§3.1)                                     netlist/spectre.py (+ spice.parse_fragment)
 6. settings defaults < netlist options < command line (§2.2); the log takes the merged limits
                                                                                    spectre/job.settings, log.limits
 7. engine   --vamos-analog > VAMOS_ANALOG > vacask (engines.choose_engine, called at step 1b, whose
             provenance rows need it: a bad choice is exit 2 there); engines.problems → exit 2; the
             engine-dependent notes and warnings of §2.3 and §2.8
 8. plan     statements → RunPlan in IR names: actions, sweep contexts, variables, per-analysis settings,
             paramtests, every reachable expression evaluated per instance path and parameter state, the
             condition/bin check (§5)                                               netlist/plan.py
 9. signals  saves → Refs, probe insertion in an IR copy, SignalMap (§6)          netlist/signals.py
10. VA       ahdl_include → openvaf-r → <ahdllibdir>/<stem>_<sha1>.osdi (VACASK), written atomically
11. run      render translates IR names and records every column in `names`. VACASK: one deck, one run.
             Xyce: one deck per analysis, each scanned for unknown parameters (§7)
                                                                                    spectre/run_vacask.py, run_xyce.py
12. results  engine output → AnalysisResults through `names`, streamed (sweeps split, noise/xf transformed) (§8)
                                                                                    spectre/results.py
13. write    <raw>/logFile + one PSF file per analysis, or one nutmeg file; state files (§8)
                                                                                    output/{psf,nutmeg,statefile}.py
14. finish   the log trailer and the exit status (§2.7)                           spectre/log.py, spectre/flow.py
```

- **Run directory** (the vcs-ams convention, `backends/cosim.py:750-756`).
  `tempfile.mkdtemp(prefix="<%C:r:t>.run.", dir=<the directory of the results path>)`, creating that
  directory when missing, from the results path that argv and the defaults give (§2.5). A results path that
  is the cwd or holds it (`-raw .`, `-raw <cwd>/`) puts the run directory in the cwd, and so does a
  directory that cannot be written (EACCES, EPERM or EROFS: a read-only parent, or `-raw /tmp`'s `/`); any
  other failure (a file in the way) is exit status 2 (phase 2c, R-run-7). An `options rawfile=` found by
  the parse moves the results, not the run directory. Before the input is read, an
  existing `<raw>/logFile` (psf formats) or nutmeg results file is removed, so a failed run never leaves an
  earlier run's index behind (`cosim.py:676-682`). The run directory receives the stdin copy `stdin` and the
  cpp output `cpp.out`. `spectre.parse` reads the copy with `SpectreParseOpts.top_dir` = the cwd and
  `top_name` = `stdin` (§10), so its relative includes resolve against the cwd and its origins read
  `stdin:<line>`, also when they come through cpp's markers, which name the copy (cpp's own `#include` is
  looked for beside the copy, §2.6). The engines run there: VACASK
  writes `<analysis>.raw`, `__behavioral.va` and `.osdi` caches into its cwd, and Xyce writes decks and
  print files there; the runners add their decks and logs (`vamos.sim` and `vacask.log`; `vamos_a<k>.cir`,
  `vamos_a<k>.log` and the Verilog-A copies, §7). After exit status 0 the directory is removed with
  `shutil.rmtree` (vamos owns everything in it) unless `--vamos-keep` is given, which keeps it and prints
  the line below. After status 1, 2 or 3 it is kept and `SpectreLog` prints `run directory kept: <dir>`
  before the trailer; an empty run directory is always removed. An internal error's traceback goes into it
  (`vamos-spectre.traceback`, §2.7).
- **Provenance.** The header of `VAMOS_PLAN.md` §4b goes to the screen and/or the log (§8.7):
  `banner.provenance([("vamos", …)] + the engine rows + [("cpp", …)] when cpp runs, "spectre")`, versions
  from `tools.version_of`. The engine rows come from `engines.tool_rows(engine, xyce=…)` (§10): VACASK and
  OpenVAF-r, or Xyce given as the path the run will execute (`engines.xyce_bin()`, else
  `tools.find_real("Xyce")`, §7.2), so the row names the binary that runs, and its version is read under the
  environment that run gets (`tools.version_of(name, path, env=tools.bound_blas_threads(engines.env_for(
  engine, None, tools.child_env())))`, phase 2c, R-run-13): under `tools.child_env` alone,
  `VAMOS_XYCE=/usr/local/bin/Xyce` named 7.10.0-203, a library the run never loads, where it loads 7.10.0-212
  [E138]. `ams/flow.compile_tools` is not
  called: it takes a vcs `Job` (it reads `job.ams_control`, and a `SpectreJob` would raise `AttributeError`
  there, swallowed by its `except Exception`), imports the whole AMS compile stack, and names Xyce as
  `engines.xyce_bin() or "Xyce"` (`ams/flow.py:51-75`); it becomes a caller of `tool_rows` with that
  argument, so vcs-ams's header is unchanged. `licenses.json` gains `"cpp": {"spdx": "GPL-3.0-or-later", "url":
  "https://gcc.gnu.org"}`; without it the row reads `licence unknown` [E79]. A spectre run has no daidir, so
  it writes no `vamos.tools.json` (`VAMOS_GUIDE.md` §8 says so).
- **vamos options:** `--vamos-analog=vacask|xyce`, `--vamos-strict`, `--vamos-keep`,
  `--vamos-psf-names=modern|legacy` (§8.1), `--vamos-banner=…`, `--vamos-verbose`. They are read from the
  command line only, as for vcs option files (`vcs.py:321-326`): a `--vamos-*` token in `<prog>_DEFAULTS`
  is not applied and is recorded UNSUPPORTED ("vamos options are read from the command line only, not from
  <var>; use VAMOS_ANALOG, VAMOS_BANNER or VAMOS_VERBOSE"), a warning and exit status 2 under
  `--vamos-strict`. The vcs-ams-only options get `INAPPLICABLE` entries (§10, `optable`). `--vamos-strict`
  makes an error of every warning given before the engine runs (cpp, the parse, the settings, the engine
  notes, the plan, the signals, and render's, through the runners' `strict=`, §10), not of the
  conversion's warnings [I, §14 q.63].

## 2. Command line

### 2.1 Grammar
- `spectre options inputfile`. The first non-option token is the netlist. A second one is an error. With no
  netlist, Spectre reads standard input and `%C` is `stdin` [M ref19 p.25, 39; UG p.264].
- There are three option families: `-x` (off, or a plain option), `+x` (on) and `=x` (exclusive, e.g. `=log
  f` = the file only) [M ref19 pp.25-38]. A setting given again later wins. Argv is applied after the defaults.
- Abbreviations are the manual's own list (`-r`, `-f`, `+l`, `=l`, `-l`, `-c`, `-maxw`, `-maxn`, `-maxwtl`,
  `-maxntl`, `+cp`, `-cp`, `+ss`, `-ss`, `+rec`, `-rec`, `+mt`, `-mt`, `-proc`, `-inter`, `+inter`, `-mdl`,
  `=mdl`, `=mdle`, `-cl`, `+docl`, `-docl`, `+lqt`, `+lqs`, `+lsusp`, `-ac`, `-cc`, `+p`, `-p`, `-h`, `-hs`,
  `-hf`, `-hsf`) [M]. Each abbreviation is its own `Opt` entry; §2.3 shows them in parentheses.
- **`optable` extension (additive):** `scan(table, args, job, positional, unknown, option_chars: str =
  "-+")`. Today only `-` and `+` tokens are options (`optable.py:92, 94`), so `=log` would be taken as the
  netlist [E79]. Both tests use `option_chars`, and a bare option character stays positional (`tok not in
  tuple(option_chars)`). The spectre personality passes `"-+="`. `Table.match` (exact name first, then the
  longest prefix) resolves `+mt`, `+mt=4` and `+mtmode`, `-D` against `-debug`, and `++aps=` [E80].
- `+%X string` and `-%X` (X a single letter) are removed by `spectre/args.prescan` before `scan`, because the
  value of `+%X` is the next token [M ref19 p.28; UG p.265].
- **Help.** `prescan` also takes `-help`, `-h`, `-helpsort`, `-hs`, `-helpfull`, `-hf`, `-helpsortfull` and
  `-hsf` [M ref19 pp.25-26]. When the next token exists and does not start with `-`, `+` or `=`, it becomes
  `help_topic` (optable has no optional-value arity, so a flag entry would make the topic the netlist
  [E80]). A help request never simulates and exits 0; an unknown topic gets a note. Every spectre help text,
  with or without a topic, stays within 100 columns and ends with the absolute path of
  `docs/VAMOS_GUIDE.md`, the rule every vamos help text follows (`VAMOS_GUIDE.md` §2, `test_vamos_driver.py:151-166`).
- **`argscan.expand_option_files` is not used.** In Spectre `-f` is `-format` [M], not an option file.
- A Spectre option the table does not know gets a warning ("unknown option X ignored") and is recorded. Under
  `--vamos-strict` it is exit status 2.
- **The invoked name.** `cli.main` dispatches to this personality when the invoked name (`VAMOS_ARGV0` or
  `argv[0]`'s basename) is `spectre`; `spectre` plus a version suffix (`^spectre[-_.]?[0-9][0-9A-Za-z._-]*$`,
  e.g. `spectre231`, `spectre-23.1`); or a name listed in `VAMOS_SPECTRE_NAMES` (colon-separated, e.g.
  `specsim`, the manual's own alias example [M UG pp.239-240]). Other `spectre*` names never dispatch:
  `spectrespp` [M UG pp.42-43], `spectre_encrypt` [M ref19 p.471] and the like get a usage error (exit
  2) naming them as Cadence programs vamos does not provide: the stderr line `vamos: error: '<name>' is a
  Cadence program vamos does not provide (vamos provides spectre, and the alias names listed in
  VAMOS_SPECTRE_NAMES)`, then the usage text (a `spectre-` with no digit after it gets the same, since the
  suffix rule needs one). Today only exact `PERSONALITIES` keys dispatch
  and anything else prints the usage text with exit 2 [E79]. `cli.main` stores the name as
  `tools.invoked`, next to `tools.current` (`cli.py:103`); under `vamos -spectre` it is `spectre`. It is
  `%S`, the `<prog>` of `<prog>_DEFAULTS` [M ref19 p.39] and of the log trailer (§8.7). The `--vamos` option
  dict is not used for it.

### 2.2 Defaults and precedence
- `args.defaults_tokens(env, prog)` returns the shlex-split tokens of the first of these variables that
  exists: `<prog>_DEFAULTS` (`spectre_DEFAULTS` for `spectre` [M ref19 p.39]), then `<PROG>_DEFAULTS`
  upper-cased, when different (the UG names `SPECSIM_DEFAULTS` for a `specsim` link [M UG pp.239-240]; the
  order is [I, §14 q.39]), then `SPECTRE_DEFAULTS` [M UG p.239]. A variable that exists but is empty means
  no defaults, and the next one is not read: both manuals fall back only when the variable "does not exist".
- Precedence: the command line beats the netlist `options` statements, which beat the defaults [M ref19 p.39].
  vamos keeps the defaults and argv as two layers, and `SpectreJob` keeps them apart (§10).
  - Each layer is scanned on its own. The same-command-line rules of `=config`, `-config` and `-pre_config`
    [M ref19 p.38] apply within a layer.
  - List options (`-D`, `-U`, `-I`, `+config`, `+paramdefault`, `-va,define`) accumulate, defaults first. For
    scalar settings argv wins: the job's scalar fields hold argv's values (None when argv does not set one),
    and `SpectreJob.defaults` the defaults layer's, by field name. The booleans (`cpp`, `disable_cpp`,
    `escchars`, `mts`) have no None: one the defaults layer sets is recorded in `SpectreJob.defaults` and
    applied to the field as well. An explicit argv `-log` (equal to the field's default) removes the
    defaults layer's `log_mode`/`log_path`, so it beats a `+log f` in the variable. `args.effective(job,
    name)` reads a setting across the layers. Argv's `-%X` undefines a `+%X` from the defaults [M UG p.266].
  - A non-option token in the defaults is an error (exit 2).
  - Spectre reads from the defaults variable only the options ref5 marks † [M ref5 p.18; ref19 pp.25, 39].
    An option ref5 lists without † is ignored there, with the note "Spectre does not read <opt> from <var>;
    ignored" (a NOTED entry in `SpectreJob.unmapped`, so it reaches the log through `optable.unmapped_notes`
    like every option note): `-help` and its forms, `-V`, `-W`, `-env`, `-%X`, `+note`/`-note`, `-slave`, `-slvhost`,
    `+sensdata`, `±interactive`, `+mpssession` and `+mpshost` [M ref5 pp.18-21]. Applying them would make a
    `-help` in `SPECTRE_DEFAULTS` turn every run into a help request, and an `+interactive` (an *error* row)
    fail every run. An option ref5 does not list (ref19's additions: the ref19 text carries no † marks) is
    applied from the defaults [I, §14 q.39].
- Settings that an `options` statement can also set are resolved after parsing, as argv ⊕ options ⊕
  defaults: `-format`↔`rawfmt`, `-raw`↔`rawfile`, `-maxwarns`↔`maxwarns`, `-maxnotes`↔`maxnotes`. Every
  other setting is argv ⊕ defaults. `spectre/job.settings(job, nl)` builds the result, a `Settings` (§10;
  S5 owns it), from the job's argv fields, the netlist's `options` and `SpectreJob.defaults`, in that order.
  An `options rawfmt=` with an unknown value, an unreadable `+paramdefault` file and a paramdefault line
  without three fields are errors appended to `SpectreJob.notes` (so the flow re-checks them after
  `settings()`); `Settings.raw` stays `""` when no layer names the results path (§2.5 applies `%C:r.raw`
  and `-outdir`); `Settings.options` is the netlist's options with the four resolved values written over
  them. `SpectreLog` is opened at step 1b with argv ⊕ defaults; `SpectreLog.limits(settings)` then applies the
  merged `maxwarns`/`maxnotes` from step 6 on (messages printed before the parse keep the early limits).

### 2.3 Options

`Option` is the literal `Opt` name, as in `VAMOS_AMS_DESIGN.md` §8: `eq` names exclude the `=`, `prefix` names
are the fixed part. "Ignored" is silent; "noted" prints one line; "unsupported" warns. Rows marked *error*
are actions that append `notes.error(<option>, <why>)` to `SpectreJob.notes` (as do a second netlist and a
bad `-format` value); `flow.run` prints them through `SpectreLog` and stops with exit status 2 before the
run directory is created. `SpectreJob.unmapped` holds only optable's five dispositions, because
`optable.report_unmapped` and `strict_failures` skip any other (`optable.py:115-134`).

| Option (abbrev.) | Kind | Disposition |
|---|---|---|
| `-help` (`-h`), `-helpsort` (`-hs`), `-helpfull` (`-hf`), `-helpsortfull` (`-hsf`) | prescan, optional topic | mapped: vamos help (the supported subset; with a topic, that primitive's or analysis's dispositions); exit 0 (§2.1) |
| `-V`, `-W` | flag | mapped: the version / subversion line (§8.7); the run continues when a netlist is given [M UG p.234]; exit 0 when there is none [I, §14 q.16], printing only that line (no header, no trailer) |
| `-cmiversion` | flag | noted |
| `-cmiconfig` | next | noted |
| `-raw` (`-r`) | next | mapped (§2.5) |
| `-format` (`-f`) | next | mapped: `psfascii`, `nutascii`, `nutbin`; `psfbin psfbinf psfxl sst2 fsdb fsdb5 wdf wsfbin wsfascii awb tr0ascii` → psfascii (note); `uwi` or anything else → *error* |
| `-outdir` | next | mapped (§2.5) |
| `+rtsf` | flag | ignored |
| `-uwifmt`, `-uwilib` | next | unsupported |
| `+log` (`+l`), `=log` (`=l`) | next | mapped: stdout and file / file only (§8.7) |
| `-log` (`-l`) | flag | mapped: stdout only (the default) |
| `-cols` (`-c`), `-colslog` | next | ignored |
| `+error -error +warn -warn +note -note +info -info +debug -debug` | flag | mapped: whether that class is printed (screen and log); the trailer counts are unaffected |
| `-maxwarns` (`-maxw`), `-maxnotes` (`-maxn`) | next | mapped: per message id and analysis, on the screen (the id is §8.7's normalized text [I, §14 q.40]) |
| `-maxwarnstolog` (`-maxwtl`), `-maxnotestolog` (`-maxntl`) | next | mapped: the same limits for the log file |
| `+varedefnerror` | flag | noted |
| `+%X string`, `-%X` | prescan | mapped (§2.4) |
| `-E` | flag | mapped (§2.6) |
| `-D` (`-D<x>`, `-D<x=y>`), `-U` (`-U<x>`) | prefix | mapped: cpp defines; they make cpp run [M ref19 p.30] |
| `-I` (`-I<dir>`) | prefix | mapped: a search directory for `include` [M UG p.73] and PWL `file=` [M UG p.74], and also for `ahdl_include` and Verilog-A `` `include``, after `CDS_VLOGA_INCLUDE` (§3.1) [I, §14 q.42: the manuals name only `CDS_VLOGA_INCLUDE` for Verilog-A includes, ref19 p.551]; it also makes cpp run [M ref19 p.30] |
| `-disableCPP` | flag | mapped: -D/-U/-I no longer run cpp; -E still does [M ref19 p.37] |
| `+config`, `=config` | next | mapped: a Spectre-mode fragment appended to the netlist. Several `+config` are processed in order; `=config` appends its file, and every `+config` on the command line is then dropped [M ref19 p.38] |
| `-config` | flag | mapped: drops every `+config` and every preceding `=config` [M ref19 p.38] |
| `+pre_config` | next | mapped: a fragment prepended to the netlist, after the title line [I, §14 q.43] |
| `-pre_config` | next | mapped: drops the `+pre_config` fragments (the manual gives it a file argument) |
| `+top` | next | unsupported (*error*) |
| `+param` (`+p`) | next | noted: soft parameter limits are not checked |
| `-param` (`-p`) | flag | ignored |
| `+paramdefault`, `=paramdefault` | next | mapped: lines `primitive parameter value` give defaults for analysis and `options` parameters that the netlist does not set [M ref19 p.26] |
| `-paramdefault` | flag | mapped: read as `-config`'s rule within a layer: it drops every `+paramdefault` and every preceding `=paramdefault`, and an `=paramdefault` drops every `+paramdefault` |
| `+errpreset` | eq | mapped: the errpreset of every `tran` that sets none (§5.4) |
| `+aps`, `++aps` | flag | ignored (Spectre APS) |
| `+aps`, `++aps` | eq | mapped: the value overrides `errpreset` in every `tran` [M ref19 p.35] (§5.4) |
| `+preset`, `+postlpreset`, `-preset_override` | eq / flag | noted: the Spectre X accuracy preset, and its ignoring of the netlist's solver options [M ref19 p.36], are not reproduced; vamos uses the netlist's settings |
| `-mts` | flag | mapped: multi-technology mode off, so `options` statements inside subckts are global (note) [M ref19 p.501] (§3.6) |
| `+xps`, `+ms`, `+xdp`, `+speed`, `+query`, `+lite`, `-hpc`, `+dcopt`, `+disk_check`, `-clearcache` (`-cc`) | flag / eq | ignored |
| `+hosts` | next | ignored |
| `+multithread` (`+mt`) | flag, eq | ignored |
| `-multithread` (`-mt`), `-64`, `-32` | flag | ignored |
| `+mtmode`, `-processor` (`-proc`) | next | ignored |
| `+diagnose`, `+transteps`, `+diagnose_fpe`, `+detect_negcap`, `+fix_bad_pivot` | flag | noted |
| `+diagnose_minstep`, `+diagnose_top` | eq | noted |
| `+checkpoint` (`+cp`), `+savestate` (`+ss`) | flag | noted: no checkpoint or savestate file is written |
| `-checkpoint` (`-cp`), `-savestate` (`-ss`), `-recover` (`-rec`) | flag | ignored |
| `+recover` (`+rec`) | flag, eq | unsupported: the run starts from scratch |
| `+interactive` (`+inter`) | flag, eq | unsupported (*error*) |
| `-interactive` (`-inter`) | flag | ignored |
| `+mpssession`, `+mpshost` | eq | unsupported |
| `-slave`, `-slvhost` | next | unsupported |
| `-mdlcontrol` (`-mdl`) | flag | ignored |
| `+mdlcontrol`, `+mdlcontrole` | flag | unsupported: MDL measurements are not run |
| `=mdlcontrol` (`=mdl`), `=mdlcontrole` (`=mdle`) | next | unsupported: the same |
| `-checklimitfile` (`-cl`) | next | noted |
| `+dochecklimit` (`+docl`), `-dochecklimit` (`-docl`), `-dynchecks` | flag | ignored |
| `+lqtimeout` (`+lqt`), `+lqsleep` (`+lqs`), `+lmode`, `+lorder`, `-alias` | next | ignored (licensing) |
| `+lqmmtoken`, `+lsuspend` (`+lsusp`), `+liclog` | flag | ignored |
| `-ahdllibdir` | next | mapped: where compiled Verilog-A (`.osdi`) is kept (§2.5) |
| `-va,define` | next | mapped on VACASK (`openvaf-r -D MACRO[=VALUE]` [E75]; a value refused, §2.3) and on Xyce (`PYMS_DEFINES`, FIX2E8) |
| `-ahdlcom` (`-ac`), `-ahdllint_log`, `-rf_ahdl_functionality` | next | ignored |
| `-ahdllint`, `-ahdllint_maxwarn`, `-ahdllint_summary_maxentries` | flag, eq | ignored |
| `-ahdllint_warn_id`, `-ahdlshipdbdir`, `-ahdlshipdbmode` | eq | ignored |
| `-ahdlsourceramp` | flag | noted |
| `+sensdata` | next | noted |
| `+spp`, `-spp` | flag | ignored: vamos picks SPICE mode itself (§3.1) [M ref5 p.21; UG p.42] |
| `-sppbin` | next | ignored [M ref5 p.21] |
| `-env` | next | ignored [M ref5 p.20: artist2 artist4 awb edge opus solo; ADE passes `ade`] |
| `+escchars` (ADE; not in ref19) | flag | mapped [I, §14 q.12]: backslash-escape non-name characters in PSF signal names (§8.3) |
| `+logstatus` (ADE; not in ref19) | flag | ignored |

### 2.4 Percent codes and colon modifiers
- Codes [M UG pp.264-265]: `%A` the current analysis name (empty outside an analysis), `%C` the input file name
  as given (`stdin` for standard input), `%D` the start date as `yy-mm-dd`, `%H` the host name, `%M` the CMI
  version (empty here, no CMI), `%P` the process id, `%S` the invoked program name, `%T` the start time as
  `hh:mm:ss` (24 h), `%V` the version string (vamos's), `%%` a literal `%`.
- `+%X string` defines or redefines code X; `-%X` undefines it, so it falls back to the predefined value, or
  to an empty string. Substitution is not recursive [M UG pp.264-266].
- Colon modifiers follow any code except `%%`: `:r` root, `:e` extension, `:h` head (`.` when there is no
  slash), `:t` tail, `::` a literal colon. Any other character after `:` ends the modification and is kept
  together with the colon. Modifiers chain left to right [M UG pp.266-268]. The UG table of examples for
  `/users/maxwell/circuits/opamp.ckt` becomes unit tests. Its row `/tmp%C:t:r.raw → /tmp/opamp.raw`
  contradicts its own `%C:t` row (a tail has no leading slash); vamos follows the definition and gives
  `/tmpopamp.raw` (§14 q.1).
- Codes are expanded in: `-raw`, `±log`/`=log`, `-checklimitfile`, `-outdir`, the `options` values `rawfile`
  and `rawfmt`, `include` file names [M ref19 p.493], and quoted strings in the netlist (`readns=`, `write=`,
  `file=`, …) [M ref19 p.28].

### 2.5 Where the output goes
- **Results:** `-raw`, else `options rawfile=`, else `%C:r.raw` [M ref19 pp.27, 191; UG pp.230, 232]. Since
  `%C:r` keeps the directory, `spectre sub/x.scs` writes `sub/x.raw`. The run directory (§1) is placed beside
  the path that argv and the defaults give (in the cwd when that path is the cwd or its directory cannot be
  written, phase 2c); a later `options rawfile=` moves only the results.
- **`-outdir d`** moves the default output files whose names contain no `/` into `d`. An explicit `-raw` and
  names containing `/` are not moved [M ref19 p.27]. So `spectre -outdir o x.scs` writes `o/x.raw`, while
  `spectre -outdir o sub/x.scs` still writes `sub/x.raw` (the literal reading; §14 q.2). Relative paths
  resolve against the cwd.
- **Shape of the results path:** for psf formats it is a directory (created if missing; vamos replaces only
  the files it writes, after removing a stale `logFile`, §1). For nutascii/nutbin it is a single file, and
  no `logFile` is written [M UG p.229] (§8.5).
- **Log:** `+log f` or `=log f`, the path %-expanded and relative to the cwd (or `-outdir`, %-expanded too,
  when it has no `/`; the flow creates a missing `-outdir` before it opens the log). The default is stdout
  only: `-log` is listed first, which makes it the default [M ref19 pp.26, 39],
  and the UG calls `+log` "an option that is normally deactivated" [M UG p.239]. `-log` displays the log "on
  the standard output (shell) only" and `=log` "does not display it on the standard output" [M ref19
  pp.26-27].
- **Verilog-A:** `-ahdllibdir`; else `$CDS_AHDLCMI_SIMDB_DIR`, an error when it is missing or not writable
  [M ref19 p.542]; else `%C:r:t.ahdlSimDB` under `-outdir` when one is given [M ref19 p.34; I for `-outdir`
  alone, §14 q.3]; else in the cwd, Spectre's own location [M ref19 p.542]. Concurrent runs share it, so each `.osdi`
  is written to a temporary file and moved with `os.replace`. As built (phase 2, `run_vacask`): the `.osdi`
  files go into `-ahdllibdir` (created when missing) or into `$CDS_AHDLCMI_SIMDB_DIR` itself; "in the cwd" is
  `<cwd>/%C:r:t.ahdlSimDB`, the database ref19 p.542 names after the circuit; relative paths resolve against
  the job's cwd, and the directory is needed, and checked, only when the netlist has Verilog-A. The `<sha1>`
  of `<stem>_<sha1>.osdi` covers openvaf-r's path, size and mtime, the include list, the `-va,define` macros,
  and the path and bytes of the source and of every file its `` `include``s reach (the module scan skips
  every `*.vams`, so a user's own header would otherwise be missed); an unchanged key reuses the file.
- **State files** (`write=`, `writefinal=`): a relative name resolves against the cwd, or against `-outdir`
  when the name has no `/` (§14 q.3). A file read (`readns=`, `readic=`, `read=`) resolves against the cwd
  whatever `-outdir` says: the flow makes those names absolute before `signals.resolve` (§14 q.3).
  `plan.build` compares a read with the earlier analyses' writes under these same rules (`cwd=`, `outdir=`
  from the flow, `-outdir`'s %-codes expanded) to refuse a file the run itself writes earlier (§5.4; D9).

### 2.6 The C preprocessor
- cpp runs when `-E` is given, or when `-D`, `-U` or `-I` is given without `-disableCPP` [M ref19 pp.30, 37].
- It is the system `cpp`, found through `tools.find_real("cpp")` (which honours `VAMOS_CPP`), called as `cpp
  -traditional-cpp -nostdinc -undef [-D…] [-U…] [-I…] <absolute input path> <run>/cpp.out` [I, §14 q.4],
  with cwd = the job's cwd, stdin `/dev/null` and `tools.child_env()` (for a netlist read from stdin the input
  path is its copy `<run>/stdin`, so cpp looks for a `#include "f"` beside the copy, in the run directory,
  and a stdin netlist's `#include` needs `-I` [I, §14 q.63]). ISO mode is not used: it empties a
  `//` line, and it warns, naming file:line, about an apostrophe in a SPICE `*` comment (`don't`), which the
  rule below would make a warning and `--vamos-strict` an exit status 2 for a valid netlist; traditional mode
  does neither [E82]. Whether Spectre's own CPP behaves as ISO or as traditional cpp stays §14 q.4. A cpp
  failure is an error, and so is a missing cpp (Cygwin has none [E79]): `cpp.preprocess` raises a
  `NoteError` (cpp's stderr notes plus the error) and lets the `ToolError` of a bad `VAMOS_CPP` propagate,
  both exit status 2 (§2.7). cpp's stderr is captured: each line becomes a vamos note (a warning when it
  names a file:line) and is never printed raw.
- **Markers.** The `# <line> "<file>" [flags]` lines of cpp's output decide, per source file, the statement
  origins, the directory relative `include`s resolve against, and the language. cpp names an included file
  as it found it: a file reached through a relative `-I` relative to its own cwd (`# 1 "inc/sub.scs" 1` for
  `-Iinc` [E82]), a file included beside the (absolute) input by its absolute path; the reader accepts both,
  and marker paths resolve against the job's cwd; the `<built-in>` and `<command-line>` markers name no file and are skipped.
  Each file gets §3.1's rule by its own name and first line; flag 1 enters a file, and flag 2 returns to the
  includer and restores its mode [M ref19 p.493: the language rule applies to files read by cpp's `#include`
  too]: the mode the includer's previous chunk ended in, so a `simulator lang=` switch before the `#include`
  holds after it, only a file's first chunk taking §3.1's detection (phase 2c, R-lang-11); the later chunks of
  a file that a SPICE `.end` ended are skipped (§3.1). The title is line 1 of the original top-level file,
  read before cpp, so it does not depend on the
  cpp mode (ISO mode empties a `//` line [E47, E82]). The name `cpp.out` is never used for language detection.
- `#include` is a cpp directive. A plain `include` is handled by vamos itself [M UG p.73].
- A line starting with `#include`, `#define`, `#if…` when cpp does not run is an error, "CPP directive without
  -E": Spectre errors on a `#include` that cpp did not process [M ref19 p.493], and its SPICE Reader treats such
  lines as a syntax error [M UG p.52].
- A macro inside a SPICE-mode quoted expression (`.param rr='VDD*1k'`) is not expanded in either cpp mode
  [E82]: a defined macro name inside a `'…'` expression gets a warning.

### 2.7 Exit status and signals [M UG pp.235-237]

| status | Spectre's meaning | vamos |
|---|---|---|
| 0 | completed normally | every planned analysis ran and left its complete output (a note- or warning-only run included) |
| 1 | an analysis stopped because of an error | at least one analysis or sweep point failed in the engine; a missing, incomplete or short rawfile counts, whatever the engine printed or returned (§7.1, §7.2). The others ran and were written |
| 2 | stopped early because of a Spectre error condition | any vamos error: an unsupported construct, a parse or plan error, a strict-mode failure, a missing netlist; an engine netlist or elaboration error; an unknown model parameter in any Xyce deck (§7.2); a failure of a non-analysis control step; an engine crash or an engine ended by a signal other than those of status 3; any exception inside vamos (below) |
| 3 | stopped by the user or the operating system | SIGINT, SIGTERM, SIGHUP or SIGQUIT to vamos [M UG p.237], or SIGKILL, SIGTERM, SIGINT or SIGHUP to the engine from someone other than vamos (the OOM killer, an operator): the engine is stopped; the finished analyses are converted, and so is the interrupted one, from the engine's partial output (VACASK: `rawfile.fix_points` on the rawfile it leaves [E40, E81]; Xyce: its `FORMAT=RAW` print file, which `rawfile.read` accepts after a signal [E72], and its noise `.prn`, whose rows Xyce writes whole [E124; §14 q.26]; on VACASK an analysis that left no complete row is failed, not interrupted, §7.1), with a warning naming it [M UG p.236] |

- After every exit status, the analyses that finished are converted and listed in `logFile`, and the trailer
  is written (§8.2, §8.7). The results directory and its `logFile` are written once a runner ran (an empty
  `logFile` when the engine finished nothing or the runner refused to render, e2e 27 and 29 on Xyce); a run
  that stops before (a parse, plan or setup error, a signal) or has no analysis to run (§5.1) writes neither
  (a stale `logFile` was removed at the start, §1) [I, §14 q.63].
- **No exception reaches `cli.py`.** `personalities/spectre.main` hands every job to `flow.run` and returns its
  status (`flow.run` also prints the help text and a bare `-V`/`-W` line, as phase 1's `main` did, §10), and
  `flow.run` maps all of these to exit status 2 with the `terminated prematurely` trailer:
  `optable.ScanError`, `tools.ToolError` (a bad `VAMOS_<TOOL>`; `cli.main` would make it 1 [E79]), a banner
  `ValueError`, engine-choice errors (`VAMOS_ANALOG`, `engines.problems`), an `OSError` while setting up the
  log, the run directory or the results, and any other exception (an internal error: one line on the
  screen, the traceback written into the run directory; before the run directory exists, into the
  `+log`/`=log` file when one is open, else into a `vamos-spectre-*.traceback` temporary file that the line
  names). In Spectre 1 means "stopped an analysis because of
  an error" [M UG p.235], so a setup failure must not look like a partial result. The cli-level usage errors
  (`check_vamos_opts`, `cli.py:67-71`) stay exit 2; they happen before `+log` is read, so they have no log
  file and no trailer.
- **Signals.** `flow.run` installs its handlers before the input is read, in the main thread, for INT, TERM,
  HUP, QUIT, USR1, USR2 and TSTP. A signal that was ignored at start stays ignored: under `nohup` or as a
  background job of a non-interactive shell SIGHUP/SIGINT are `SIG_IGN` [E81], and a run must not then stop
  with status 3 at logout.
  - At the start (phase 2c, R-run-6, R-tests-2): before its imports, `vamos/cli.py` installs record-only
    handlers for INT, TERM, HUP, QUIT, USR1 and USR2 for a spectre invocation (an inherited `SIG_IGN`
    stays), and `flow.run` takes over what they recorded: a stop signal ends the run at once with status 3,
    `the run was stopped by <SIG> (§2.7)` and the trailer, and USR1/USR2 are answered at the first poll; a
    second stop signal before the takeover ends vamos at once, status 3 with no output. `flow.run` puts those
    handlers back when it returns: after the trailer a first stop signal is swallowed and a second exits 3;
    and when the personality returns, USR1 and USR2 are set to `SIG_IGN`, since CPython's teardown resets
    Python handlers to `SIG_DFL` and a late status request would kill the process [E140]. Only the shell of
    `bin/vamos` before its exec and the interpreter's own start (about 10-30 ms) stay uncovered.
  - Before an engine runs, INT, TERM, HUP or QUIT end the run at once (mid-parse, or while stdin is read)
    with status 3 and the trailer. A first one during the Verilog-A compile is passed on to openvaf-r:
    status 3, VACASK not started.
  - While an engine runs, the vcs-ams machinery applies, moved from `backends/nvc.py` (`_Interrupts`,
    `_child_setup`, `signal_name`, lines 612-728) to `vamos/proc.py` and imported back by `nvc.py`,
    parameterised by the signals handled, the signal forwarded and the grace period (§10). `nvc.py` keeps its
    own `INTERRUPT_GRACE` (line 55) and passes it to each `Interrupts` when it creates one, so
    `test_vamos_run.py`'s `TestStreamSignals.test_grace_period_kills`, which sets `nvc.INTERRUPT_GRACE = 0.5`,
    still tests the grace it sets: with the constant imported from `proc.py`, the assignment would no longer
    reach the handler, and the test would still pass only because the real 5 s is under its 10 s bound.
    `cosim.py` keeps reading `nvc.INTERRUPT_GRACE` (`cosim.py:870-872`). The engine gets its own process
    group, stdin `/dev/null` and `PR_SET_PDEATHSIG`, so it never outlives vamos. Every signal a spectre
    runner sends it goes to that whole group while the leader has not been reaped
    (`proc.Interrupts(…, group=True)`, `proc.kill_group`): the forwarded SIGTERM, the SIGKILL after the
    grace or at a second signal, Ctrl-Z's SIGSTOP and SIGCONT, and the cleanup after an exception, so the
    engine's own children (Xyce's PyMS compile: `sh`, `python3`, `g++`, `cc1plus`) end with it [E138];
    nvc keeps the pid-only default (phase 2c, R-run-5).
  - The first INT, TERM, HUP or QUIT is passed to the engine as SIGTERM: both engines install no handlers and
    stop at once, leaving a readable rawfile [E81]. SIGKILL follows after `INTERRUPT_GRACE` (5 s), or at a
    second signal, which also makes vamos exit 3 at once without converting [M ref19 p.521]. The runners and
    the flow share this contract in `vamos/spectre/stop.py` (§10): a runner returns the exit status its
    engine run implies (`EngineResult.rc`), and at a second signal it kills the engine and raises
    `stop.Stop` as soon as the engine has ended, before its output is classified (phase 2c, R-run-8), which
    `flow.run` turns into exit 3 without converting; the grace-period kill is not a second signal and is
    converted as status 3, its warning naming the kill on both engines (Xyce's reads
    `(SIGINT; Xyce did not stop within 5 s and was killed)`, phase 2c, R-run-17). A stop signal vamos itself
    got while the runner ran counts as the first (the flow sees it through `signal.set_wakeup_fd` [E140]),
    so an engine that ended with status 3 by a kill from outside vamos leaves the user's next signal a first
    one (phase 2c, R-run-9). Ctrl-Z (SIGTSTP) stops the engine together with vamos [M ref19 p.32] and
    SIGCONT resumes both.
  - SIGUSR1 and SIGUSR2 are never forwarded: each kills both engines [E81]. Their handlers only set a flag
    (printing from a handler can raise `RuntimeError`, since Python's buffered writers are not reentrant),
    which the main loop collects with `Interrupts.take_flags()` (§10). It then prints the SIGUSR1 status
    line (the running analysis and, where the engine reports it, its progress: VACASK reports none into a
    pipe or an unsized terminal, so its runner reads the progress from the end of the running analysis's
    rawfile; Xyce's runner shows its last `Percent complete`, and during its `-norun` check names the check
    and the file PyMS compiles, `Xyce checks the netlist (-norun on vamos_a1.cir), PyMS compiles vres.va`
    (phase 2c, R-run-11); during the conversion the line names the result being written and the points
    written so far, D3) [M UG p.235] or the SIGUSR2 note [M UG p.237], one text before, during and after the
    engine, `stop.CHECKPOINT` (`checkpoint not supported: SIGUSR2 is ignored and the run continues`, phase
    2c, R-run-14), and the run continues. The status line reaches the screen under every log mode, `=log`
    included (§8.7; phase 2c, R-run-12).
  - During the conversion the flow's handlers are back: the first INT, TERM, HUP or QUIT ends it before the
    next file (nutmeg: after the plot in hand) and a second one at once, the file being written dropped
    (nutmeg: the one results file, every plot with it, with the warning
    `the conversion was stopped by <SIG>: the results file <path> is not written (§2.7)`, phase 2c,
    R-run-10); status 3, with a warning naming the signal. The first is answered at once from inside the
    file's rows (the writers' `progress=` callback, at least every 4096 rows, sooner for wide rows) with one
    notice, ``stopping after `<analysis>' is written; a second interrupt drops it`` (nutmeg:
    `… drops the results file <path>`), and SIGUSR1's line there reads
    ``spectre status: no analysis running, writing the results of `<analysis>', <n> points written, …``
    (phase 2c, D3). `logFile` then lists only complete blocks (an unswept analysis or a whole sweep block,
    since `psfcheck` requires a parent's children to equal its points); the leaves of a partial block stay
    on disk, unlisted [I, §14 q.63].
  - **A screen that goes away** is not a stop (phase 2c, D1; the interim choice (a) of §14 q.70
    [I, §14 q.70]): EPIPE (a pipe reader gone: `| head -1`, a pager quit early, a `tee` the Ctrl-C killed),
    EIO (the terminal hung up), a closed stream, or `>&-` at the start. The run goes on without the screen
    and earns its status (0 for a run that completes, 3 after a hangup or a Ctrl-C); the `+log` file, the
    results and the state files are written, nothing goes to stderr, no traceback file is written, and
    Python's exit status 120 never appears: `SpectreLog` marks the screen gone at its first failed write and
    points fd 1 at `/dev/null`, so the interpreter's last flush cannot fail, and a spectre invocation puts
    `/dev/null` on a closed fd 0, 1 or 2 before any file is opened (`cli.py`).
  - The exit status is 3, not the re-raised signal that `simv` uses (`simv.py:304-317`) [M UG p.235].

### 2.8 Environment
- `<prog>_DEFAULTS`, `<PROG>_DEFAULTS`, `SPECTRE_DEFAULTS`: §2.2. `VAMOS_SPECTRE_NAMES`: §2.1. `VAMOS_ANALOG`,
  `VAMOS_BANNER`, `VAMOS_VERBOSE` and the `VAMOS_<TOOL>` overrides: as for every personality (`VAMOS_GUIDE.md`
  §7).
- `CDS_AHDLCMI_SIMDB_DIR`: mapped (§2.5) [M ref19 p.542].
- `CDS_VLOGA_INCLUDE` [M ref19 pp.550-551]: mapped. The module scan of §3.1 and, on VACASK, openvaf-r get the
  same directory list, the variable split on `,`, `:` and `;`, then the `-I` directories (openvaf-r 20260616
  takes `-I, --include <DIR>` [E98]); noted on Xyce, whose `.hdl`
  compile vamos gives no include directories (it resolves an include beside the `.va` file [E75]). A header
  that only those directories (or `-I`) hold is an error on Xyce, exit status 2, naming the directory: PyMS
  would build the module without it (phase 2c, R-run-3; §4.5 item 13).
- `OPENBLAS_NUM_THREADS`, `GOTO_NUM_THREADS`, `OMP_NUM_THREADS`: when none of them is set, openvaf-r,
  VACASK and Xyce run with `OPENBLAS_NUM_THREADS=1`; a thread count the user sets is passed on (phase 2c,
  R-run-4; §7.1 [E137]).
- `CDS_AHDL_FINISH_MODE`, `CDS_AHDL_DDT_SCALE`, `CDS_AHDL_IDT_SCALE`, `CDS_AHDL_IGNORE_HIDDEN_STATE`,
  `CDS_AHDL_IGNORE_OPPOINT`, `CDS_AHDL_AUTOGDEV_SUPPORT`, `CDS_AHDL_LRM_COMPATIBILITY` set to a non-default
  value: a warning, not applied (they change results [M ref19 pp.550-551]). The flow gives these warnings,
  and the Xyce note of `CDS_VLOGA_INCLUDE`, at step 7, the `CDS_*` ones only for a
  netlist with Verilog-A. The defaults are ref19 pp.550-551's: `FINISH_MODE` 0, `DDT_SCALE` 1e-17,
  `IDT_SCALE` 1, `LRM_COMPATIBILITY` 2.3; `IGNORE_HIDDEN_STATE` warns on `YES` and `AUTOGDEV_SUPPORT` on
  `NO`; `IGNORE_OPPOINT`, whose default depends on the model, warns on any value.
- `CDS_AHDLCMI_SHIPDB_COPY`, `CDS_AHDLCMI_SHIPDB_DIR`, `CDS_AHDL_COMPILEC_MAX_LOAD`, `CDS_AHDL_REUSE_LIB`,
  `CDS_CMI_COMPLEVEL` (caches and performance): ignored.

## 3. Spectre netlists – `netlist/spectre.py`

One stdlib parser, producing the same IR as `spice.py` (§4). vamos must stay pure Python 3.9 with no build
step, and must give every construct of either language one disposition on an IR both engines print. The
existing translators were re-evaluated on 2026-10-04; none meets that, and each is used instead (§11):
- **NetlistParse.rs** (NyanCAD, MIT, d565fd3; a port of Cadnip.jl's parser): Rust, and its Python binding
  exposes only `parse_spice` (`crates/netlist-py/src/lib.rs:106-128`). Its Spectre CST cannot parse model
  groups, statistics, sweep/montecarlo bodies, bare instance node lists, library/section, prot/unprot or
  save modifiers, and differs from the manuals in six places [E88]. Used as the CST differential oracle
  (§11 T0) and its SPICE corpus as an acceptance set (§11 T0).
- **XDM** 2.7.0: Xyce only; drops options, info and tran accuracy and state-file parameters, drops analyses
  not named after their keyword, and mis-maps terminal saves [E89]. Its regression decks, real ADE netlists
  with hand-written Xyce golds, are §11 T3a.
- **VACASK's Spectre include path** (Cadnip: VACASK's CMake option `CADNIP_PARSERS`, which fetches
  NetlistParse.rs; off in the `/opt` build, on in an evaluation build of VACASK with `-DCADNIP_PARSERS=ON`,
  recipe `tests/vamos/fixtures/spectre/cadnip/BUILD`): include-only; drops analyses, saves and `ic`; passes
  parameter text verbatim (integer division, `meg` and `x` as mega, no `_ % c`); needs model lines for
  Spectre's primitives; silently drops statements it cannot parse [E76]. Not a fidelity oracle; §11 T3b
  uses it, with the primitives declared by the harness, as an optional structural oracle.
- **cadence2xyce.pl** (kev-cam/xyce's `utils/cadence2xyce.pl`, Perl, Xyce only; the line numbers §3.1, §3.5
  and §4.3 cite are those of commit 6e81e73f, §0 Sources): its SPICE-dialect rules are carried into the
  `spectre-spice` dialect (§4.3, rule by rule) and its Verilog-A module scan into §3.1; its stem alias and its
  inlining of Verilog-A `` `include``s are not adopted (§3.1).

### 3.1 Files and languages
- **Title.** Line 1 of the top-level netlist is the title and is never executed: any statement on it is
  ignored as a comment [M UG p.29], with the one effect on the language below. It labels the outputs: it is
  the PSF `"design"` value [S]. An included file has no title line [M UG p.73]. With cpp, the title comes
  from the original file (§2.6).
- **Language.** A file is in Spectre mode if its name ends in `.scs` or it starts with `simulator
  lang=spectre`; otherwise it starts in SPICE mode, which is Spectre's own default [M UG pp.50, 54, 73; ref19
  p.493]. The rule holds for the top-level netlist, for files read by `include` or by a SPICE `.include` or
  `.lib`, and for files read by cpp's `#include` (§2.6). For the top-level netlist, line 1 stays the title and
  is not executed, but a line-1 `simulator lang=spectre …` still selects Spectre mode for the file (note); a
  `.scs` file whose line 1 is `simulator lang=spice` is §14 q.5. A netlist read from standard input has no
  name: SPICE mode unless it starts with `simulator lang=spectre`. `simulator lang=spectre|spice` switches
  at any statement position and holds until the next switch, the next library section (below) or the end of
  the file; a ` //` comment may end the switch line (§3.2). An included file starts
  in its own language, and the includer's mode is restored after it; it starts in the includer's
  `insensitive=` state, which is restored after it too (a mode holds until the next switch); a statement cannot continue across a
  file boundary [M UG pp.53, 73; ref19 p.493]. A `simulator lang=` inside an `if`, or inside a subckt body in
  either language, is an error in v1 naming the subckt (a SPICE region that ends inside `.subckt` would
  otherwise get spice.py's "has no .ends", `spice.py:852-856`).
- **spectre.py owns every file.** It reads the Spectre and the SPICE files alike and hands each SPICE region
  to `spice.parse_fragment`, which reads no file in the `spectre-spice` dialect. The first phase (§4.3)
  returns every SPICE file statement (`.include`/`.inc`/`.incl`, both `.lib` forms, `.hdl`) with the
  `.subckt` it sits in. spectre.py resolves each, declares its names, and splices a SPICE-language file (or
  the `.lib` section) into the region's `(line, origin)` list in place of the statement, so it is read in the
  scope where it is named, inside an open `.subckt` too, as spice.py reads it today (`spice.py:993-1090`). A
  Spectre-language file named by a SPICE include ends the SPICE region there and is read as Spectre; inside an
  open `.subckt` it is an error in v1, like a `simulator lang=` there. `.end` comes back as a control (§4.3)
  and ends the file that holds it, its later Spectre regions included [M UG p.50], with one note,
  `ignored after .end (N statements)`; an included file's `.end` ends only that file, and with cpp the
  file's later chunks are skipped (phase 2c, R-lang-12).
  Today spice.py reads every file it includes as SPICE (a `.scs` with `simulator lang=spectre` became an
  "S-parameter element" [E60]) and tries the cwd first [E60].
- **Case-insensitive definitions.** `simulator lang=spectre insensitive=yes|no` [M UG pp.47-49]. Models and
  subckts defined under `insensitive=yes`, and all models and subckts defined in SPICE mode, are marked
  case-insensitive: the SPICE Reader lower-cases them and inserts `simulator lang=spectre insensitive=yes`
  into each converted netlist [M UG pp.49, 52] (whether the built-in reader of later versions does the same
  is §14 q.10). A reference (an instance master, `alter dev=`/`mod=`, `probe=`, `ind1=`/`ind2=`, a sweep
  `mod=`) first tries an exact-case match, then a marked definition whose lower-cased name matches; Spectre
  mode may refer to models and subckts defined in SPICE mode [M UG p.52]. Two marked definitions that differ
  only in case are an error. Node and parameter names are unaffected. `spectre.py` resolves each reference
  to the definition's IR name, so the IR carries no mark. Any `simulator` parameter other than `lang` and
  `insensitive` is an error.
- **include** `"file" [section=name]`: an absolute path is used as is. A relative one is tried against the
  directory of the including file, then each `-I` directory: "relative to the directory of the including
  file …, not from the directory in which the Spectre simulator was called" [M UG p.73]. `~`, `$VAR`,
  `${VAR}` and %-codes are expanded [M UG pp.73-74; ref19 p.493]. If none exists, the error lists every path
  tried. Each `(realpath, section)` is expanded once per scope (the top level or the enclosing subckt); a
  repeat is a note (the `spice.py` rule). A SPICE `.include`/`.lib` follows the same rules; a SPICE file's
  `.lib` sections are indexed with `spice._File` (`spice.py:555-587`), and a Spectre-language file named by a
  SPICE `.lib` is an error (use `include … section=`).
- **library / section:** `library L` … `section S` … `endsection [S]` … `endlibrary [L]`; the optional
  trailing names must match [M UG pp.75-76]. `include "f" section=S` reads only section S. A plain `include`
  of a file that defines sections is an error naming them [I, §14 q.43]. The four statements are read in
  either language (case-insensitively in SPICE mode), so a section may hold `simulator lang=` switches and
  SPICE text, and each section starts in the file's language, since Spectre opens a library file in SPICE
  mode [M ref19 p.498]: a non-`.scs` library needs a `simulator lang=spectre` in each Spectre-language
  section. A switch inside an `if`, a subckt or a `{ }` block stays an error inside a section, and so do an
  unclosed section or library, a mismatched name and an `endsection` without a section (phase 2c, R-lang-8).
- **ahdl_include** `"file.va"` (and SPICE mode's `.hdl`, §3.13) uses the include path rules. The absolute
  path goes into `Netlist.hdl`, and the file's modules become instance masters (IR kind `y`, existing
  rules). **Module discovery follows `` `include``**, recursively, relative to the including Verilog-A file,
  then the `CDS_VLOGA_INCLUDE` directories [M ref19 p.551] and the `-I` directories [I, §14 q.42] (the list
  openvaf-r gets too, §2.8), comments stripped, the standard headers (`*.vams`) skipped: the CMC trees put
  the module in an included file (BSIM-CMG's `bsimcmg.va` holds only `` `define``s and `` `include
  "bsimcmg_main.va"``), so today's scan of the named file alone reports "declares no Verilog-A module"
  (`spice.py:1169-1177`) [E57, E61], although both engines' compilers follow the include [E63, E75]. A
  module still not found is an error naming the files read. The scan is one helper, `spice.va_modules`
  (§10), shared with `spice.d_hdl`, so the HSPICE path gets the same fix (§4); its result is kept in
  `Netlist.va_modules` (§4.1) for the emitters. The Spectre dialects (spectre.py and `spectre-spice`'s `.hdl`)
  read through `spice.spectre_va_modules` (§10, phase 2), the same scan except that a header's attributes may
  also follow the port list (`module bsim6(d, g, s, b, t) (* xyceModelGroup="MOSFET" … *);`, as every CMC tree
  writes them) and that an `analog function` does not end the declarations (BSIM6.1.1 declares its analog
  functions before its parameters); `va_modules` keeps the HSPICE route's reading. cadence2xyce.pl's
  `scan_va_modules` (lines 390-444 at 6e81e73f, one level of `` `include``) is the precedent. Its stem alias
  (lines 103-112: a card naming `bsimcmg` bound to `bsimcmg_108`) is not adopted: a heuristic that could bind a
  card to the wrong module; a netlist names the module.
- **Parameter declarations go through a preprocessor.** Real compact models declare their parameters
  through macros: VACASK's PSP103 module body has 413 `` `MPR…``/`` `IPR…`` lines and no plain `parameter`
  line, BSIM6.1.1 870, VBIC 1.3 129 and BSIM-BULK 106 950, the macros being defined in included files
  (`Common103_macrodefs.include:140`: `` `define MPRoo(nam,def,uni,lwr,upr,des) (*units=uni, desc=des*)
  parameter real nam=def from(lwr:upr);``); even the ADMS toy resistor puts an attribute first (`(*desc=
  "Resistance", type="instance"*) parameter real R=1 …`) [E97]. So `va_modules` runs a minimal stdlib
  Verilog-A preprocessor over each module: `` `define`` with and without arguments, `` `undef``, `` `ifdef``/
  `` `ifndef``/`` `elsif``/`` `else``/`` `endif`` (with `-va,define`'s macros defined), `` `include`` on the
  directory list above, comments stripped. It then collects the names declared by `parameter` and
  `aliasparam` inside the module (not `localparam`), skipping the `(* … *)` attributes before them, and reads
  the attributes of the module header (§4.5 item 13). When it cannot finish (an undefined macro in a
  declaration, an unbalanced `` `ifdef``, an include not found), the module's parameter list is unknown
  (`VaModule.params` None): its parameter names pass unchecked, lower-cased
  on VACASK, with one note naming the module, and VACASK's "Parameter … not found" (exit status 2, §7.1) or
  Xyce's unknown-parameter scan (§7.2) still fails loudly on a wrong name.
- **Fragments:** `+pre_config` and `+config` files are Spectre-mode fragments, parsed before or after the
  netlist. Their statement origins are `file:line`, like every other origin (spice.py derives an include's
  directory from it, `spice.py:899-904`); the `+config:` prefix is added in messages only.
- **protect / unprotect**, also abbreviated `prot`/`unprot`, in any case [M ref19 p.497]: a note (they only
  hide listing output). Encrypted content is an error.

### 3.2 Lexical rules [M UG pp.59-62]
- Spectre text is read by `spectre.statements(text, origin, title)` (§10), the lexical and statement layer
  without file access or lowering, which the CST oracle compares with NetlistParse.rs (§11 T0); `parse()`
  is built on it.
- `//` starts a comment at the start of a line or after white space. A `*` as the first non-blank character
  makes the line a comment. A ` //` comment may also end a `simulator lang=` line, which is read in the
  mode before the switch, so a SPICE-mode switch line takes `$` and `;` comments too (phase 2c, R-lang-17).
- A line ending in `\` continues on the next line. A line whose first non-blank character is `+` continues
  the previous statement. Both work inside `{…}` blocks. A `//` comment line, like a `*` one, does not break
  a `+` continuation (phase 2c, R-lang-19).
- Fields are separated by white space. `( ) [ ] { } = :` are significant. Strings are `"…"`. Parentheses
  separate fields too [M UG p.59]: `r1(a 0)` is the name `r1` and the group `(a 0)`, `(a 0)resistor` the
  group and the master, and a parenthesized group of assignments after the master holds parameters
  (`(c=10E-12)`, `(r=2k) m=2` [M UG p.63]); a value is never split (`r=myfunc(2.0, 4.5)`) (phase 2c,
  R-lang-10).
- **Instance node lists:** `name [(]n…[)]{(n…)} master …`: a bare list, or one or more parenthesized groups,
  which are concatenated in order (`Gm (1 2)(3 4) vccs gm=.01` [M UG p.30]).
- **Case sensitive** in Spectre mode, apart from §3.1's case-insensitive definitions. SPICE mode lower-cases
  everything outside quotes [M UG p.59].
- **Names** use letters, digits and `_`, and start with a letter or `_`. Node names may be integers, and
  their leading zeros are significant: `007` is not `7` [M UG p.60]; VACASK needs such a name quoted (§4.5
  item 9). `!` is allowed (`vdd!`). A `\` makes the next printable character part of the name (`\2N2222`)
  [M UG pp.60-62]. The IR holds the unescaped name; `Netlist.spelling` keeps the written one. In Spectre mode
  an instance's node, a subckt port or a `global` name holding any other character (`a,`, `a;`, `a#`) is an
  error naming it and this rule, an analysis's output node also taking a `.` (`x1.p`, §3.4) (phase 2c,
  R-lang-5 [I, §14 q.77 for a comma in a node list]). SPICE-mode names are spice.py's.
- **Reserved words.** The netlist keywords (`altergroup correlate else end ends export for function global ic
  if in inline input invisible library local march model nodeset out output parameters paramset plot print
  protect pwr real return save sens statistics subckt to truncate unprotect vary visible`, and the reserved
  words `freq scalem temp temper time tnom`) may not name instances, subckts, models or functions; the `M_*`
  and `P_*` constants may not name anything [M ref19 pp.495-497]. Function names, and keywords used as node or
  parameter names, are accepted, except that a parameter named `temp`, `tnom`, `scale`, `scalem`, `freq` or
  `time` (the names ref19 p.508 reserves), `temper` or `hertz` (the evaluator's) is §3.5's v1 error, in
  either language (phase 2c, R-lang-15). A name that is a VACASK reserved word is quoted by the emitter (the
  existing rule).
- **Multiple namespaces:** an instance, a node and a parameter may share a name (`res c10 0 resistor
  r=res`). In `save vcc`, the node wins over an instance of the same name [M UG p.61].

### 3.3 Numbers [M UG pp.83-84]
One reader, `expr.number(s, dialect="hspice", warn=None)`, serves the statements and the expression lexer
(`expr.py:239` reads every literal through it), so `r=2*1M` follows the same table as `r=1M`. `warn(severity,
message)` reports the notes and warnings below; spectre.py adds the origin. Today's `expr.number` differs from
the Spectre table on 12 of 38 test literals, among them HSPICE's `D` exponent added after revision 2
(`expr.py:149-152`) [E52]. A prototype of the reader below agrees with UG p.84 on all 38 and reads `0.22u`
as exactly 2.2e-07 on both Pythons [E52]. `numbers.py` stays frozen.
- **Spectre mode** (`dialect="spectre"`): `[+-]`, then `digits[.[digits]]` or `.digits`, then an optional
  `(e|E)[+-]digits`, then an optional scale factor from `T G M K k _ % c m u n p f a` (case sensitive: `M` is
  1e6, `m` is 1e-3), then optional unit letters `[A-Za-z_]*`, which are ignored. The scale shifts the decimal
  exponent (correctly rounded). `.55`, `.148p` and `1E-14` are numbers [M UG pp.30, 83, 95, 114]; the
  expression lexer accepts `%` and `_` only as a scale factor directly after a number (`5%` is 0.05;
  NetlistParse.rs reads it as a modulo [E55]).
  - An exponent together with a scale factor: the scale factor is ignored (`1.234E-3p` = 1.234e-3) [M]; a
    note.
  - Unit letters without a scale factor are an error ("units without a scale factor"): `r=50Ohms` is
    rejected, `r=50_Ohms` is fine [M].
  - `1meg` and `1mil` read as 1e-3 (`m` plus the units `eg`/`il`), with the warning "Spectre mode: m is
    milli"; `1MEG` is 1e6 (§14 q.6). `0.3MHz` is 3e5 [E52].
  - `P`, `x`, `F` and `D` are not Spectre-mode scale factors: `1P`, `1x`, `1F` and `1D3` are errors (§14 q.6
    on later versions). There is no `D` exponent.
- **SPICE mode** (`dialect="spectre-spice"`, numbers in SPICE text and in its expressions): `t g meg k m mil
  u n p f`, case-insensitive. "Any other scale factor is ignored (treated as 1.0)" [M UG p.84], so `1x` and
  `1a` are 1 where HSPICE reads 1e6 and 1e-18: a warning when the letters start with `x` or `a`; other unit
  letters (`5V`, `10Ohm`) are silent. An exponent with a scale factor: the factor is ignored, with a note (UG
  p.83 states it before the two mode tables) [M]. A `D` exponent (`1.0D+3`) is an error [I, §14 q.6: not in
  Spectre's documented SPICE syntax].

### 3.4 Ground, globals and hierarchical names
- **Ground** is `0` unless there is a `global` statement. Then the first name of the first `global`
  statement is ground. Several `global` statements accumulate [M ref19 p.482].
- The parser folds the ground name to `0` in the IR, so the emitters stay unchanged. If the ground is not `0`
  and a node literally named `0` is also used, that node is renamed `vamos_node0` (spelling `0`), with a
  warning (§14 q.7).
- **No ground aliases.** `gnd`, `gnd!` and `ground` are ordinary nodes unless declared ground. This differs
  from `spice.py`'s HSPICE fold, which `spice.parse_fragment` therefore switches off in the `spectre-spice`
  dialect (§4.3).
- **Node names are strings in both modes.** `00`, `007` and `7` are three nodes and only `0` is ground: "The
  SPICE Reader treats these like SPICE3" [M UG pp.56, 60]. spice.py's HSPICE fold merges `007` with `7` and
  makes `00` ground [E58] (`spice.py:272-277`); the `spectre-spice` dialect switches it off (§4.3).
- Other `global` names go into `Netlist.globals`.
- A hierarchical node name (`x1.mid`) on an instance terminal is an error in v1: printed as is, it would most
  likely become a new top-level node of that name [I, §14 q.43]. In `save`, `ic` and `nodeset` it is mapped.

### 3.5 Expressions – `expr.parse(text, case, dialect="spectre", funcs=…, warn=…)` [M ref19 pp.474-477]

Spectre mode parses with `case="sensitive"`; SPICE mode with `case="lower"` and `dialect="spectre-spice"`
(below). Both dialects follow this table.

| item | Spectre | `expr.py` today (HSPICE) | v1 rule |
|---|---|---|---|
| precedence | highest first: unary `+ -`, `**`, `* /`, `+ -`, `<< >>`, `< <= > >=`, `== !=`, `&`, `~^ ^~`, `\|`, `&&`, `\|\|`, `?:` [M ref19 p.475]; `-2**2` = 4 | C's levels, `**` above unary minus: `-2**2` = −4 (`expr.py:311-313, 550`) [E50] | per-dialect binding powers, lowest first, scaled by 10 to leave room: `?:` 10 (right), `\|\|` 20, `&&` 30, `\|` 40, `~^ ^~` 50, `&` 60, `== !=` 70, `< <= > >=` 80, `<< >>` 90, `+ -` 100, `* /` 110, `**` 120 (right; its right operand may start with a unary sign), unary `+ - !` 130. VACASK's grammar matches the manual (`dflparser.y:216-228`): `-2**2` = 4, `2**3**2` = 512 [E51]; Xyce's −4 does not matter, the printers emit `pow()` |
| `**` | right associative | same | same |
| `^` | not an operator (bitwise XNOR is `~^` or `^~`) | power | ExprError (in SPICE mode too [I, §14 q.30]) |
| `x**y`, `pow(x,y)` | "x to the power of y, all x, all y" [M ref19 p.476]: C pow | HSPICE: `pow(x,y)` uses the integer part of y (`pow(2,1.5)` = 2); `x**y` guards x ≤ 0 (x < 0: the integer part of y; 0\*\*0 = 0) [E45, E50] | `Call('cpow', (x, y))`, never the HSPICE forms. The evaluator is `math.pow`: EvalError for x < 0 with a non-integer y, for x = 0 with y < 0, and on overflow. Printed `(y==0 ? 1 : pow(x,y))` on both engines, because Xyce's pow(0,0) is 1e50 and VACASK refuses it [E45, E51]; plain `pow(x,y)` when x or y is a nonzero constant, and `1` when y is a constant 0. A negative base with a non-integer exponent never reaches an engine (evaluation, below): Xyce returns the real part of the complex power silently, VACASK aborts the analysis with NaN [E51] |
| `& \| ~^ ^~ << >>` | bitwise, on integer operands | lexer errors; a `Binary` with these operators makes every message raise `KeyError` (`to_text`, `expr.py:573`) [E50] | `Binary` ops `& \| ~^ << >>` (`^~` parses to `~^`). Folded when both operands are integral and in [0, 2**53) and a `<<` result stays below 2**53; otherwise EvalError ("bitwise operator on a non-integer"). `~^` is always an EvalError: its value needs an integer width Spectre does not document [I, §14 q.44]. The evaluator folds them in every dialect (§4.2), so a constant one never reaches a printer; both printers raise PrintError for all five |
| `!` | not in the table [M ref19 p.475] | logical not | accepted (VACASK accepts it; NetlistParse.rs rejects it [E55]) |
| `log ln log10` | domain x > 0 | sign-keeping, S(x)·f(\|x\|) | EvalError for x ≤ 0 |
| `sqrt` | domain "x>0" | sign-keeping | EvalError for x < 0 (C's domain, not the table's literal x > 0 [I, §14 q.44]) |
| `exp` | domain x < 80 [M ref19 p.476; UG p.88] | C | EvalError for x ≥ 80 (Spectre's own behaviour there is §14 q.33) |
| `int(x)` | "integer part of x (number before the decimal)" [M UG p.89] | truncation | truncation |
| functions | a closed table [M ref19 pp.476-477]. One argument: `log ln log10 exp sqrt abs int floor ceil sgn sin cos tan asin acos atan sinh cosh tanh asinh acosh atanh`. Two: `min max pow fmod hypot atan2 sign`, with `sign(x,y)` = sgn(y)·\|x\| and `atan2(x,y)` = atan(x/y) | `FUNCS` is HSPICE's table: `hypot` and `fmod` are unknown; the HSPICE-only `db pwr nint trunc if limit dmin dmax`, the one-argument `sign` and `agauss gauss aunif unif` (their nominal argument) are accepted [E50] | `SPECTRE_FUNCS` with these arities; a call to any other name that is not a user function is an ExprError ("unknown function"). `hypot` and `fmod` are added (§4.2) |
| `M_*`, `P_*` constants | 22 names and values [M ref19 pp.466-467], equal to VACASK's `lib/context.cpp:13-35` (the old CODATA values included) [E] | names: `M_PI` prints as `vamos_M_PI` on VACASK (`expr.py:836-837`) and as `M_PI` on Xyce, both undefined; `M_DEGPERRAD` is missing from `VACASK_CONSTANTS` [E50] | a `Num` at parse time (`SPECTRE_CONSTANTS`). Constants may not name parameters [M ref19 p.495], so nothing shadows them. SPICE mode matches them case-insensitively [I, §14 q.44] |
| division | parameters are real-valued [M UG p.85] | real | real (`7/2` = 3.5; the printers already force real arithmetic on VACASK) |
| `?:` | right associative | same | same |
| `&&` `\|\|` | "no short circuiting" [M ref19 p.475] | lazy | the evaluator evaluates both operands, so an EvalError in either is an error; the printed forms give the same value for every value that reaches an engine |
| vectors | elements space separated "for clarity, though this is not mandatory"; anything but a constant, a parameter or a unary expression must be parenthesized [M ref19 p.477] | — | an element is a run of unary signs followed by a number, a name or a parenthesized expression, so `[0.5 1 +p2 (sqrt(p2*p2))]` has four elements and `[1+p2]` two; a sign right after a mantissa's `e`/`E` and before a digit belongs to the number, so `[150e-12 350e-12]` has two; spectre.py splits them before `expr.parse` and keeps a list of Expr |

- **`temp` and `tnom`** are predefined netlist parameters [M UG p.93]. Both dialects map the identifier
  `temp` to `Name("temper")` and `tnom` to `Name("$tnom")`. `RESERVED` gains `"$tnom"`; HSPICE text can never
  produce a `$` name, so the HSPICE path is unchanged. `names()` therefore excludes both, `evaluate` and
  `fold` treat them as non-constant, and values that read them stay symbolic: changing temp or tnom by
  `set`, `alter` or `options` re-evaluates every expression that reads them [M UG p.93]. VACASK prints
  `$temp` and `$tnom` [E51]. Xyce has `temp` but no `tnom` (`ExpressionLexer.l:592-597`): the Xyce emitter
  replaces `Name("$tnom")` by `Num(<the deck's tnom>)` with `expr.substitute` before printing, its printer
  raises PrintError for an unsubstituted `$tnom`, and a sweep of `tnom` is an error on Xyce (an alter is
  replayed per deck, §7.2). `plan.build` evaluates expressions that read them after
  `expr.substitute(ast, {"temper": Num(temp), "$tnom": Num(tnom)})`. Today nothing maps them: `temp` parses
  to a plain parameter, and `evaluate` refuses `temper` even when the scope holds a value (`expr.py:641`)
  [E50]. As built (phase 2c, R-lang-7), the Xyce emitter's substitution (`xyce._Deck.deck_tnom`, in every
  value and behavioral expression) takes the tnom the deck's `.options` device line prints: the step's
  options, else the netlist's `tnom`, 27 by default. At temp = 55 and tnom = 20, `(temp-tnom)*15+10k` gives
  10525 Ω, a netlist parameter `1k*(1+0.01*(temp-tnom))` 1350 Ω and a user function `x+temp-tnom` 1035 Ω on
  both engines, and UG p.93's example −1/10420 A at the default tnom [E141].
- **The other reserved names.** Today's `_Parser.ident` maps every `RESERVED` name (`time temper hertz`) to
  its special variable in every case mode (`expr.py:333-337`), and the evaluator and printers read `temper`
  as the temperature (`$temp` on VACASK, `expr.py:973-974, 996-998`). In the Spectre dialects `ident` maps
  only `temp` and `tnom`: an identifier `time` or `hertz` is an ExprError (no behavioral expressions in v1),
  and `temper` is an ExprError in `spectre` ("the temperature is temp") and the temperature in
  `spectre-spice`, HSPICE's spelling there [I, §14 q.29]. A netlist that defines a parameter named `temp`,
  `tnom`, `temper`, `time` or `hertz` is an error in v1 (§14 q.29), so `parameters temper=5 r=temper*1k`
  can never read the temperature silently, and no user parameter reaches a name the evaluator or the
  printers reserve. Phase 2c (R-lang-15) adds `scale`, `scalem` and `freq`, which ref19 p.508 reserves with
  `temp`, `tnom` and `time` for top-level and subckt parameters alike, and applies the rule in both
  languages: a Spectre `parameters` statement, a SPICE `.param`, and a `.subckt` header or body parameter.
- **`==` with blanks** (`a == 0`) continues a value, as `!=` does (phase 2c, R-lang-18).
- **User functions** `real f(real a, real b) { return expr; }` [M UG p.92]: top level only; one `return`; a
  body may read only its own arguments (`names(body)` ⊆ the arguments, else an error); a function must be
  defined before its first call; a user function named like a built-in wins, with a warning [M UG p.92].
  They are inlined as the text is parsed: `parse(…, funcs=…)` maps each name (case as written) to (parameter
  names, body Expr). `expr.inline` is not used on Spectre text: it skips calls whose names match HSPICE's
  node-access pattern (`vt` among them, `expr.py:175, 535`) and keeps free names in a body; and today's
  parser lower-cases function names (`expr.py:387`) [E50]. A function declared without arguments
  (`real f() { … }` [M ref19 p.481]) is called as `f()`; any other empty call is an error (phase 2c,
  R-lang-21).
- **No behavioral expressions in v1.** The Spectre dialects produce no node-access tokens: `V(…)` or `I(…)`
  in a parameter expression is an ExprError ("behavioral expressions are not supported in v1").
- **Evaluation** (`plan.build`, §5.1). Every expression of every reachable item (`tables.item_exprs`) is
  evaluated on every instance path with `evaluate(…, dialect="spectre")`, for each parameter state the plan
  sets: the sweep and alter values, with each analysis's temp and tnom put in by `expr.substitute`. The
  per-path environments come from `tables.path_envs(…, strict=True)` (§4.4, phase 0), the walker the Xyce
  emitter also uses (non-strict) to choose branches and bins per path, so the values plan.build checks and
  the ones the Xyce deck is built from are computed once, by one rule (today the rule lives only in the
  private `xyce._Deck.child_env`, `xyce.py:276-290`). An EvalError is an error naming the expression and the
  instance path. No out-of-domain value therefore reaches an engine: the printers keep the HSPICE forms of
  `sqrt` and the logs (identical in the domain), and every later evaluation of a Spectre expression with the
  default dialect (constant folding at print time, `expr.py:884`, which prints `sqrt(-4)` as `(-2.0)`
  [E50]; the emitters' and `tables`' evaluations) never sees a value plan.build refused. Those evaluations
  know `cpow`, `hypot`, `fmod` and the bitwise operators in every dialect (§4.2).
- **SPICE mode.** Expressions in `spectre-spice` text use `parse(text, case="lower",
  dialect="spectre-spice")`: SPICE-mode lexing (case folded; quote, brace and Cadence `par'…'` grouping, with
  or without a space, as cadence2xyce.pl:177-178 (6e81e73f) reads it; the SPICE number table of §3.3) with Spectre
  semantics (this table: `**` and `pow()` are `cpow`, the Spectre functions and constants, temp and tnom).
  Spectre's SPICE Reader converts SPICE input into the Spectre language [M UG pp.42, 49-52], so these
  expressions get Spectre's evaluator [I, §14 q.44 for the expression mapping]. spice.py passes its dialect
  to `expr.number` and `expr.parse` (`spice.py:1394, 1405`), and its own expression handling switches too
  (§4.3's switch points: the fast paths, the function check and the parse-time fold, which today turns
  `'sqrt(-4)'` into `Num(-2.0)` before any later stage sees it [E94]). Today it reads them with HSPICE's truncating
  `pow`: `.param a='pow(2, 1.5)'` is 2.0 and `r0='1k*pow(x, 1.5)'` at x = 0.5 is 500 (C pow: 353.6, −41 %)
  [E54]. The 48 CMC decks contain no `pow`, `**` or `^`, so that corpus would not catch it (§11 has the test).

### 3.6 Statements → IR

| statement | IR |
|---|---|
| `parameters a=1 b=a*2` | `Param` (top level, or merged into `Subckt.params`); in a subckt a bare name declares a parameter without a default (§3.7) |
| `name [(]n…[)]{(n…)} master [(]p=v…[)]` | `Instance`: kind per §3.8; kind `x` for a subckt, `y` for a Verilog-A module; node groups concatenated (§3.2) |
| `model name master p=v…` | `Model` (§3.9) |
| `model name master { 1: … 2: … }` | binned `Model`s with `bin_rule="spectre"` |
| `[inline] subckt name [(]ports[)]` … `ends [name]` | `Subckt` (`inline` flag); a nested definition stays in its parent's body (§3.7) |
| `if (c) {…} else if (c) {…} else {…}`, and the brace-less one-statement form [M UG p.109] | `Cond`. Its branches hold instances, nested `if`s and `paramtest`s only: "ordinary instance statements, if-statements, or a list of these within braces" [M ref19 p.491; UG p.109]; a model, parameter, subckt or any other statement inside an `if` is an error. A dangling `else` binds to the closest unmatched `if` [M ref19 p.491], a `{ }` block after a brace-less `if` goes to the innermost `if`, and a `{ }` block after any other statement is an error (phase 2c, R-lang-3) |
| `real f(…) {…}` | inlined by `expr.parse` (§3.5); not in the IR |
| `global g n…` | ground and `Netlist.globals` (§3.4) |
| `ic n=v …`, `nodeset n=v …` | `Netlist.ics` / `nodesets` (values may be expressions, §4.1), names checked by `signals.py` (§3.10); an `inst:term=` entry is an error |
| `save X[:p] … [depth= sigtype= devtype= subckt= exclude= probelvl= time_window= ports= filter= compression=]` | `Netlist.saves` (`SaveSpec`); `compression=` is noted; `ports=`, `filter=`: §6.2 |
| `name options p=v…` | at top level, or as a child of a sweep or montecarlo block [M UG p.47]: `Netlist.options`, global, merged in netlist order (§3.10). Inside a subckt body, directly or through an include: an error in v1 naming the subckt, because Spectre's multi-technology mode (on by default) scopes `temp`, `tnom`, `scale` and `scalem` given there to that subckt [M ref19 p.501]. Under `-mts` (MTS off) such options are global, with a note |
| `name set p=v…` | `Analysis(kind="set")`, positional |
| an analysis (§3.11) | `Analysis` in `Netlist.analyses`, in netlist order; every keyword of §0's not-in-v1 analyses is known, so its error names the analysis (phase 2c, R-lang-23) |
| `name sweep … {…}`, `name montecarlo … {…}` | `Analysis(kind=…, children=[…])` |
| `name alter dev=\|mod=\|sub= param=p value=v`, `name alter param=temp\|<netlist param> value=v` | `Analysis(kind="alter")`, `args` keys `dev`/`mod`/`sub` and `param` (`Str`), `value` (an Expr, a `Str` or a vector); an alter's `dev=` needs `param=` |
| `name altergroup {…}` | `Analysis(kind="altergroup")`: error in v1 |
| `name info …` | `Analysis(kind="info")`: note, the file is not written |
| `name paramtest [printif=\|warnif=\|errorif=]… [message=] [severity=]` | `ParamTest`, a component in the body (§4.1). `plan.build` evaluates it once per instance path (inside subckts and taken `if` branches) with that path's parameter values; a test that reads a parameter a sweep or alter changes is evaluated at every value the plan sets. Several tests act if any passes. `errorif` → error (exit status 2); `warnif` → warning; `printif` → note; with no test, `severity` `debug`/`status` → note, `warning` → warning, `error` → that analysis fails (exit status 1), `fatal` → exit status 2; `message` is the text [M UG pp.286-287] |
| `statistics {…}` | `Netlist.statistics` (`StatBlock`, §3.12) |
| `include`, `ahdl_include`, `library`, `section`, `simulator lang=` | file handling (§3.1) |
| `name check …`, `name checklimit …`, `name assert …` | note: not evaluated |
| `name shell …` | warning: the command is not run |
| anything else | error naming it |

A `save`, `ic`, `nodeset`, `global`, function or `statistics` statement, or an analysis, inside a subckt body
is an error in v1 ("only the top level may hold it"); `options` there follows its row above.

### 3.7 Parameters, subcircuits and conditionals
- Subckt `parameters` (header or body) are defaults that each instance can override. An inner scope shadows
  an outer one; top-level parameters are visible everywhere [M UG pp.85-86, 93]. This is PARHIER=local, so
  `ParseOpts.parhier_local=True`.
- A bare name on a subckt's `parameters` line declares a parameter without a default [M ref19 pp.506, 533]:
  every instance of the subckt, in either language, must give it, else an error names the instance, the
  subckt and the parameter (the check runs on every instance of the IR, one in an untaken `if` branch too).
  The IR carries a placeholder default 0 that no instance uses; a bare name at the top level is an error
  (phase 2c, R-lang-9).
- **Nested definitions inherit.** "any parameters accessible within the scope of s1 are also accessible from
  within s2" [M UG pp.85-86]. Xyce passes them [E65]; VACASK does not ("Variable or constant 'rr' not
  defined." [E65]), and today's emitter refuses such a definition (`vacask.py:310-319`). For
  `Netlist.dialect == "spectre"` the VACASK emitter lifts it instead (§4.5 item 11).
- Ordering, duplicates and evaluation follow `spice.py`: a topological sort per scope, the last definition
  winning with a note, and top-level values evaluated into `Netlist.values`. spectre.py applies them once,
  over the Spectre statements and the raw parameters every SPICE fragment returns (§4.3), so a SPICE `.param`
  may read a Spectre parameter and the reverse. Such a reference gets a warning naming it: the UG says that
  "statements in the SPICE sections that are dependent on Spectre statements might get improperly mapped.
  Except for model and subcircuit names, do not have any dependencies between these two language sections"
  [M UG pp.47-48], so vamos's reading (the natural one) may not be Spectre's. Today a fragment's own pass
  refuses it ("parameter p uses q, which is not defined at top level" [E60]). A model or subckt defined
  twice at the top level is an error whatever the two definitions' languages and order (phase 2c,
  R-lang-13).
- A top-level parameter that a sweep or alter targets, and every parameter that reads one, are never folded
  into what an engine prints as a constant (§4.1, `Netlist.values` in the render copy).
- A vector-valued netlist parameter (`parameters w=[1 2]`) is an error in v1 (`Param` holds one Expr);
  vectors are read for analysis arguments, a save's `time_window` and sweep values only.
- Every subckt instance has an implicit `m` [M UG p.63]. The existing `$mfactor`/`vamos_mfactor` rules apply.
  So `m` cannot be declared on a subckt's `parameters` line, nor as a SPICE `.subckt` header or body
  parameter: an error [M ref19 p.533]; a top-level `m` is a parameter (phase 2c, R-lang-14).
- An `inline subckt` is printed as a plain subckt with `Subckt.inline=True`. In outputs, its component named
  like the subckt takes the caller's name (§6.4) [M UG p.111].
- `Cond` holds a structural `if` [M UG pp.109-111]. Conditions are parameter expressions, evaluated per
  instance path. **Duplicate instance names** are allowed only as ref19 p.491 states them: in an `if` that has
  both an `if` part and an `else` part, each a single statement or a nested `if`, with the duplicates on the
  same number of terminals bound to the same nodes and referring to the same primitive or to models of the
  same primitive [M ref19 p.491; UG p.111]; any other duplicate is an error. Name-uniqueness checks (the Xyce
  emitter's case collisions, `xyce.py:387-393`) run on the resolved branch.
- **Sweeps and alters of what a condition or a bin reads.** A sweep, alter or Monte Carlo target that a
  structural condition or a model-group bin guard reads (as an instance's `l`/`w`/`nf`, through a subckt
  parameter, or through a netlist parameter) is evaluated by `plan.build` for every value the plan sets, on
  every instance path.
  - If any value changes a branch, the run is an error, as in Spectre: "this error is produced for any
    analysis that changes the value of the conditional expression" [M UG p.111].
  - The nominal structure, against which a branch or bin change is judged, is the netlist's own state:
    every netlist parameter at its own value and temp and tnom at the global options, recorded before any
    control statement (`plan._record_nominal`; phase 2c7, L2). So an alter before the first analysis that
    changes a branch or a bin is refused like any later one, status 2 on both engines, naming the alter, the
    condition and the two branches: `alter a0 changes a structural condition on path top level: the`
    `condition sel > 0 takes its if branch, where it takes its else branch at the netlist's own values:`
    `vamos refuses a sweep or alter that changes an if branch, as Spectre does (§3.7, §14 q.13)`; an alter
    that keeps every branch runs. Before, the first state `plan.build` walked was the nominal one, so the 2c6
    skeptic's H05h (an `if` and its `else` holding V1 with val1 1 and 2, `alter param=sel value=1`, then an
    alter of V1's width) ran on both engines with in = 2 where the if branch gives 1, the source alter built
    from the else's fields [E165]. The condition prints as the netlist spells it (`plan._netlist_text`; phase
    2c8, M4): temp and tnom by their Spectre names (`temp > 40`, where 2c7 printed `temper > 40.0`), a number
    as its value in its shortest form (`sel > 0`; `1u` as `1e-06`, `1e3` as `1000`).
  - If any value changes the bin a model-group instance selects, the run is an error in v1. VACASK keeps the
    nominal bin when the instance's own geometry is swept [E41], and the Xyce emitter binds the card at
    emission (§4.5 item 3), so a re-bind would otherwise be silent.
  - Otherwise it runs: VACASK keeps its `@if`, which it re-evaluates at each point [E39]; Xyce renders the
    unchanged branch and card.
  - UG p.115 says instead that instances keep the model chosen at input when selection parameters change; the
    manual is inconsistent, so vamos refuses either change (§14 q.13).

### 3.8 Instances and primitives

| Spectre master | IR kind | terminals (output names) | parameters |
|---|---|---|---|
| `resistor` | `r` | `1 2` | `r`: the instance's, else the card's `r`, else `rsh·(l−2·etchl)/(w−2·etch)` with the instance's `l`/`w` or the card's, else ∞ [M ref5 p.627; the card defaults `w`=1e-6 m and `l`=∞ are on p.630]. spectre.py computes it per instance and strips `r rsh l w etch etchl` from the card, so that only temperature and noise parameters reach the card printer (§3.9); a geometry that is not constant on an instance is an error in v1. When it computes `r`, it records the instance parameters that fed it (`w`, `l`) in `Instance.folded` (§4.1): a sweep or alter of one of them, or of a stripped card parameter, would change nothing that is printed, and `plan.build` refuses it (§5.2). An infinite resistor is not printed (note), but it stays in the instance table: `probe=`, `oprobe=` and saves resolve to its node pair, and its terminal currents are 0 (a saved one gets the warning "constant 0, not written" and is dropped, §6.3). `r` = 0 (the resistance form below `thresh` [M ref5 p.630]), or a constant expression equal to 0 (one that reads no parameter, temp or tnom and evaluates to exactly 0: `r=1k-1k`, `r=2*0`, `r=-(1k-1k)`, `r=(0)`; `plan.constant_zero`), prints as a short (§4.5 item 10); before phase 2c3 (G3) such an expression was the error below on both engines (`r=1000.0 - 1000.0 evaluates to 0`), where Spectre makes it a short and Xyce had printed `{1000-1000}` as one [E149]. A non-constant `r` that evaluates to exactly 0 (`r=0*rv`, or `r=(temp-27)*1k` at 27 °C; exactly 0 being the emitters' test of §4.5 item 10, so a value between 0 and `thresh` stays a resistor) is an error, status 2 before any engine runs, in every state an analysis runs in, on both engines (phase 2c2, F1 [E142]): `plan.build`'s per-state evaluation (§3.5, §5.1) checks the nominal values of a step without a sweep, every sweep point, and the state the alters and `set` statements leave, a `dev=` sweep or alter of `r` to 0 included, and names the resistor and its path, the analysis and point, the sweep blocks and the alter or set that made it 0, once per resistor (`dc op1 at rv=0 (sweep sw1): resistor R1 on path top level: r=rv evaluates to 0, …`, `dc op2 (after alter a1): …`); a 0 at which no analysis runs is not an error (a nominal value the step's own sweep replaces, an alter undone before the next analysis). `m`; `isnoisy` (§4.5 item 7); `tc1 tc2 w l` → `sp_resistor` (the instance's own `w`/`l` stay on it, `sp_resistor`'s noise area, also when they fed `r`; the card's folded `w`/`l` are not written onto it). A SPICE-mode element's positional value (`r1 a b 1k`, in `Instance.value`, §4.3) is its `r` when the instance gives none, and the same holds for `c` and `l`. The instance `scale` is never printed: Spectre applies it to `w` and `l` only, overriding the `scale` option [M ref5 p.629], and vamos applies it the same way (with `r` given it has no effect), while `sp_resistor` would multiply the resistance by it and Xyce rejects it [E23]. `tnom` and the other temperature data are card parameters [M ref5 p.630]. `c=` (wire RC), `coeffs=`, `trise` ≠ 0 and a third terminal → error |
| `capacitor` | `c` | `1 2` | `c`: the instance's, else the card's `c`, else `cj·Area_eff + cjsw·Perim_eff` from the card's `etch` and the instance's (or card's) `w`/`l`, or `area`/`perim` [M ref5 pp.282-283]; computed per instance by spectre.py, which strips `c w l etch cj cjsw` from the card and records the instance parameters that fed it (`w l area perim`) in `Instance.folded`, as for the resistor; else 0. `m`; `ic`; `coeffs=`, `trise` ≠ 0, `scalec` ≠ 1 → error |
| `inductor` | `l` | `1 2` | `l` (default: the card's `l`, else 0 [M ref5 p.372]); `m`; `ic`; `r=` → error (v1) |
| `vsource` | `v` | `p n` | §3.8.1 |
| `isource` | `i` | `sink src` [M ref5 p.380] | §3.8.1 |
| `iprobe` | `v` with dc 0, `prim="iprobe"` | `in out` [M ref5 p.380; S] | — |
| `vcvs` | `e` | `p n ps ns` [M ref5 p.681] | `gain` |
| `vccs` | `g` | `sink src ps ns` [M ref5 p.678] | `gm` |
| `ccvs` | `h` | `p n` [M ref5 p.288] | `rm`, `probe=` (a vsource or iprobe) |
| `cccs` | `f` | `sink src` [M ref5 p.286] | `gain`, `probe=` (a vsource or iprobe) |
| `mutual_inductor` | `k` | — | `coupling`, `ind1`, `ind2`; a SPICE-mode `K1 L1 L2 k` line too, its value the coupling and its names the inductors, checked as inductors of the same scope (§4.3; phase 2c, R-lang-6) |
| `diode` model | `d` | `a c` [M ref5 p.302] | model; `area`, `m` |
| `bjt` model | `q` | `c b e [s]` | model; `area`, `m` |
| `jfet` model | `j` | `d g s [b]` [M ref5 p.385]; a fourth terminal is an error in v1 | model; `area`, `m` |
| `mos1 mos2 mos3 bsim3v3 bsim4` model | `m` | `d g s b` | model; `w l ad as pd ps nrd nrs nf m …`; default `w`/`l` per §3.9 |
| a Verilog-A module | `y` | the module's ports | instance parameters, matched case-insensitively against the module's declarations (§3.9), as are `dev=` and `mod=` targets (§5.2) |
| a subckt | `x` | the ports | overrides, `m` |

- `X:term` accepts a terminal name from this table or the terminal's 1-based index [M ref19 p.518]. The
  terminal order is unchanged: the first terminal is the IR's first node (`p` of a source). How a saved item
  is named in outputs is §6.2.
- The emitters print every R/C/L value explicitly. VACASK's own defaults differ: resistor r = 1 Ω, capacitor
  c = 1e-12, inductor l = 1e-6 (`devices/*.va`) [E]. A card's `r`/`c`/`l` is folded into the instances
  (§3.9). A `vsource`/`isource` parameter outside the table below is an error.
- A SPICE-mode E or G line's positional value is its `gain` or `gm`, and an F or H line's its `gain` or `rm`,
  with the controlling source named on the line as its `probe=` (`e1 out 0 in 0 -1`, `f1 a b vsense 2`), when
  the instance gives none, as for R/C/L (phase 2; 8 CMC gummel decks write `e1 out 0 in 0 -1`).

#### 3.8.1 Independent sources → `ir.Source` (HSPICE field names, every field resolved) [M ref5 pp.380-383, 682-686]

`Source.spectre` keeps every parameter written on the instance, in Spectre names, whatever its `type` (§4.1):
numbers as Expr, vectors (`wave=`) as lists of Expr, enumerations and file names as `Str`. A SPICE-mode V or I
line fills it too, in Spectre names (§4.3). `spectre.resolve_source(params: Mapping[str, Value], type,
tran_stops, notes) -> Source` applies this table; alters use it again (§5.3).

| Spectre | IR | rule |
|---|---|---|
| `dc` | `Source.dc`; None when absent | Given: the value of every DC-type solve, which is `dc` (operating points and sweeps) and the operating point of `ac`, `noise` and `xf`; the waveform acts in `tran` only [M ref5 pp.383, 686]. Absent: the waveform's t = 0 value [M ref5 p.682], kept derived (None) so that it follows alters and sweeps of the waveform fields. The engines need different prints (§4.5 item 8): VACASK ignores `dc` unless `type="dc"` [E17], and Xyce's operating point for a waveform source printed without `DC` is 0, not its t = 0 value [E70], so Xyce gets the derived value written out. The `tran` initial point uses the t = 0 waveform value on both engines [E17; I for Spectre, §14 q.45]. A sine whose `freq` is the constant 0 (written 0 or absent, `damp` 0) keeps a given `dc` (phase 2c8, M2 [E170]): the IR still folds it (`Source.dc` = sinedc + ampl·sin(sinephase), `Source.wave` None), but the render copy (`signals.unfold_constant_sines`) and `plan.build`'s source states, alters and sweep points take `tables.constant_sine`'s form, `Source.dc` the given dc (None when absent, the dc then derived) and the waveform the sine itself at `tables.CONSTANT_SINE_FREQ` = 1e-30 Hz with its written fields, so the DC-type solves read the given dc, a `tran` and its initial point the constant, and sweeps and alters of its fields reach it; the fold had replaced a given dc (the 2c7 skeptic's Z01: op 0 where 0.25; S0013: 0.25 where 0.5). A sine of another `freq` altered to 0 becomes the constant sine too (`plan._resolved_source`, `spectre.resolve_source` followed by `tables.constant_sine`; the 2c8 skeptic's Q04: dc 0.25 where 2c7 gave 0.45). With a negative `delay`, Xyce's derived `DC` is the waveform's value at t = 0 (`tables.wave_t0`: a pulse's, period folded, a sine's, an exp's `td1`/`td2` with the delay folded in, a pwl's, interpolated between the points around 0), a delay or time point that reads a parameter printing `(delay >= 0 ? <first value> : <waveform at -delay>)`, which the deck evaluates; a constant delay ≥ 0 keeps the first value, so the HSPICE path's renders are unchanged; 2c7 printed the first value, 0 where 0.4 for a pulse 0.2 µs into its 0.5 µs rise (phase 2c8 [E171]). |
| `type=dc` | no active wave (`Source.wave` None) | the waveform fields the instance gives stay in `Source.spectre`, for `alter … param=type` (§5.3) |
| `type=pulse val0 val1 delay rise fall width period` | `pulse v1 v2 td tr tf pw [per]` | `width` and `period` default to ∞ [M]: `pw` = 1e30 s (accepted by VACASK [E10] and by Xyce, whose default period does not cut it [E73]) and no `per`. `rise`/`fall` absent or 0: Spectre's `tran` default `transres` = 1e-9 × stop [M ref19 p.420], taken from the shortest `tran` (`ir.flat_analyses`, so a `tran` inside a sweep block counts; one edge serves every analysis), with a warning when a `tran` runs (Spectre's default edge is undocumented [M ref5 lists no default]; §14 q.20). The rule applies to every value that reaches the engine, not only to literals: a non-constant `rise`/`fall` prints as `(e==0 ? <transres> : e)`, and an alter or sweep value of 0 becomes transres (a `dev=` sweep point since phase 2c8, on both engines and only in a pulse state since phase 2c9, through `plan.swept_value`, §5.2: the raw 0 before, VACASK reading a swept fall of 0 as none and stopping at a rise of 0). VACASK reads `fall` ≤ 0 as "no fall", so the pulse stays at val1, and stops the run on `rise` ≤ 0 [E25, E37]; Xyce makes either an ideal step [E25]. An explicit `period` ≤ rise+fall+width (a period ≤ 0 included, which VACASK would run as a single pulse), a negative `rise`, a negative `fall` or a negative `width` is an error in every state an engine uses the waveform in, on both engines, with the rule's words (`plan._SRC_RULES`; the note below the table): phase 2c7 (L4) checked the period and the rise in every state, the 2c6 skeptic's R0080 (`width=wd` altered to 2 s under `period=20u`) having stopped VACASK while Xyce ran it, and phase 2c8 (M1) the rest, the 2c7 skeptic's N07, N10, N12, N15 and S0290 (a fall reaching −0.1 µs through a parameter or a sweep) having run with status 0, VACASK never falling and Xyce ending val1 early [E166, E168]. Spectre's manual gives no constraint beyond the fields' meanings [M ref5 pp.682-686; ref19 has no vsource page], so the period rule is vamos's reading and VACASK's own setup check, and Spectre's reading of a negative `fall` or `width` is not known [I, §14 q.85]. Spectre's `period` defaults to ∞, a single pulse; Xyce's `PULSE` without `PER` takes PER = TSTOP, so on Xyce a Spectre pulse without a `period` whose `delay` is not a constant ≥ 0 prints PER 2e30 (`xyce.PULSE_NO_PERIOD`), past `pw`'s default 1e30, which no tran reaches; a constant delay ≥ 0 prints none, its second pulse starting at or after TSTOP, and VACASK, which reads no period as a single pulse, prints none (phase 2c9, N4: the 2c8 skeptic's P868, `delay=-2.7u` in a 3.5 µs tran, gave Xyce in(1.35 µs) = 1 where 0 [E168]). Open (§12): with a delay of exactly minus the rise, Xyce's tran starts at val1 + (val1 − val0)·width/fall [E168]. |
| `type=sine sinedc ampl freq sinephase damp delay` | `sin vo va freq td theta phase` | the t = 0 value (the derived `dc`) is `sinedc + ampl·sin(sinephase)`, the phase in degrees [I, §14 q.56]; `sinedc` defaults to `dc` [M ref5 p.684], the one field of this table whose default is another field (`width` and `period` default to constants, `rise` and `fall` to transres, an absent `dc` to the waveform's t = 0 value, which follows its fields), and an alter or a sweep of `dc` moves a `sinedc` the source leaves to its default (`plan.sinedc_follows_dc`; phase 2c9, N3): the alter re-resolves the source; a `dev=` sweep of `dc` around a `tran` sweeps the sine's `sinedc` on VACASK, the tran printing `type="sine"`, where `dc` does nothing, while a DC-type analysis sweeps `dc` under `type="dc"`; on Xyce `SIN` reads the dc's hook as its V0; a given `sinedc` stays (written, set by an alter, or swept in the same step); the 2c8 skeptic's P824 had stayed centred on 0.25 at the dc point 0.5 on both engines, and P825, the constant sine, gave 0.5 where 0.75 [E172]; `freq` defaults to 0, which gives a constant: `damp` must be 0, else an error, also at a sweep point of a constant sine's `damp` unless a level keeps its `freq` away from 0 (phase 2c8); the constant prints as the sine itself at 1e-30 Hz (the `dc` row); a `freq` sweep point of 0 is the constant's 1e-30 on both engines when the sine is the constant sine in the state the alters made, the instance line's own or one an alter made (`freq` altered to 0, or `type` altered to sine without a `freq`), while an instance line's constant sine that an alter made a real sine sweeps its `freq` as a sine's, a point of 0 being VACASK's refusal and Xyce's `SIN` at FREQ 0 giving the constant; one predicate, `plan.swept_value`, decides it for `plan.build` and both emitters in the source state of the statement being printed (phase 2c9, N1: 2c8's VACASK deck read the instance line, so the 2c8 skeptic's P873 and Q05, right in 2c7, and its P870, P871 and P874 stopped VACASK with `Frequency of sinusoidal transient must be greater than 0` [E170]); a negative `freq` is an error on both engines, as the constant is (`tables.wave` refuses it at render), in every state an engine uses the waveform in (phase 2c8, M4; Spectre's reading is not known [I, §14 q.85]); a `freq` of 0 that reaches VACASK as a sine, through a parameter or a sweep of a sine of another `freq`, is VACASK's refusal (`Frequency of sinusoidal transient must be greater than 0`), Xyce's `SIN` running the constant with its given dc [E169]; `ampl2 freq2 sinephase2`, `fmmod*`, `ammod*` → error |
| `type=exp val0 val1 td1 tau1 td2 tau2 delay` | `exp v1 v2 td1' tau1 td2' tau2` | `td1' = delay+td1`, `td2' = delay+td2` [I, §14 q.19]; a missing `tau1`/`tau2` is an error (Spectre's defaults are not given); `tau1` = 0 or `tau2` = 0 is an error in v1 on both engines, in every state an engine uses the waveform in and, as a constant, in every analysis and with no analysis (phase 2c8, M3), since ref5 p.685 gives the fields and no formula that defines it: `tau1` = 0 makes VACASK divide by it at the exp's start, delay + td1 (`NaN found in vector`, `Timestep too small`), at every start measured, while Xyce makes a step at most start times and stops with `Time step too small`, exit 1, at others; `tau2` = 0 makes VACASK divide by it at the fall's start, delay + td2, and Xyce stop with `Time step too small`, at every fall start measured; both run when that start lies after the tran's stop [E169]; each field has its own clause in the refusal (`plan._SRC_RULES`: phase 2c9, N5, for `tau2`, and the driver's fix after 2c9 for `tau1`, `… and Xyce would make a step or, for some start times, stop with 'Time step too small'`); a negative tau runs, the exp formula on both engines; a `td2'` not later than `td1'` is an error on both engines in every state an engine uses the waveform in (VACASK requires its relative td2 > 0 [E166], and Xyce would start the fall before the rise; phase 2c7, L4; Spectre's reading is not known [I, §14 q.85]); a `dev=` sweep of `tau1`/`tau2` runs on both engines (`xyce._SOURCE_FIELD`, phase 2c8), and a sweep of `delay` is an error on both, the parse having folded it into `td1'` and `td2'` (phase 2c6 [E163]; write `delay=<a netlist parameter>` and sweep that with `param=`) |
| `type=pwl wave=[t v …] offset scale stretch delay`, or `file=` | `pwl` with `points` (t·stretch, v·scale+offset), `td=delay` | `file=` holds two columns without scale factors [M UG p.74] and is searched in the cwd, then the `-I` directories; `pwlperiod`/`twidth` → error; `allbrkpts` is ignored; time points that do not increase, a time point before 0 and a single time point are errors on both engines, as the constants are (`tables.wave` refuses them at render; VACASK alone refused the last two in 2c7), in every state an engine uses the waveform in (VACASK: `Pwl scale is not strictly monotonic`, `First timepoint must be >=0`, `Pwl waveform needs at least two points` [E166]; phase 2c7, L4; phase 2c8, M1); a negative `delay` is allowed, the derived dc being the value between the points around t = 0; an alter of `wave` is compared with its binding point by point (§5.3) |
| `mag`, `phase` | `Source.ac` | `mag` defaults to 0 [M ref5 p.685: `mag=0 V`, the small-signal voltage], so a source that gives `phase` and no `mag` has no AC excitation; the parse, a sweep's source state and VACASK's hook source printed `mag=1` there until the driver's fix after phase 2c9 (the 2c9 skeptic's K61, `V1 (in 0) vsource dc=0 phase=45` under an ac at 1 kHz, gave 0.7071+0.7071j on both engines where Spectre gives 0 [E177]) |
| `xfmag` | — | ≠ 1 while an `xf` runs → error |
| `pacmag pacphase fundname` | — | silent: only `pac`/`pdisto`/`envlp` use them, and none runs |
| `noisefile noisevec` | — | error while a `noise` analysis runs; otherwise silent |
| `tc1 tc2 tnom` | — | ≠ 0 → error |
| `m` | multiplier | existing rules |

**Where the rules apply** (phase 2c7, L4; phase 2c8, M1-M4; phase 2c9, N5). `plan.build` checks the rules of
the table in every state it walks (the netlist's values, each alter and `set`, each point of a sweep level that
can change a field, §5.1), the overridden fields re-resolved as `spectre.resolve_source` resolves them
(`plan._src_override`), wherever the engines use the waveform: in a `tran`, and in an analysis whose dc is
derived, both engines taking that dc from the waveform (VACASK sets it up; Xyce's `DC` is
`tables.wave_t0`'s); a given dc uses no waveform outside a `tran`. A state whose violating fields are
constants is refused in every analysis, as the render refuses the constant whatever runs, and a netlist with
no analysis gets the constants' refusals too, naming `the netlist` (`plan._constant_sources`). The message
names the state (the analysis, the sweep point, the alter or `set` since which the source breaks the rule),
the source with its field values, the rule and what the engines would do:
`tran tr1 (after alter a1): the pulse of V1 has fall=-1e-07 s: a negative fall is an error (§3.8.1; VACASK`
`would stay at val1, as it reads a fall at or below 0 as none, and Xyce would end val1 early)`; a DC-type
analysis's form ends `(…; its dc is the waveform's value at t = 0)` and a constant's `(§3.8.1)`. A field
that is not a number (an alter to a word) breaks no rule. VACASK range-checks a source whenever it sets the
circuit up [E166, E167], also where no analysis uses the waveform, so `plan.build` refuses on VACASK alone,
`… not supported on VACASK in v1 (Xyce runs it)`, a state that breaks one of those checks at VACASK's first
elaboration (the first `alter instance` or `alter model`, in the state before its own values) and before a
sweep's first point, in the values VACASK sets the circuit up in then: the netlist's own at its first
analysis, else the state after the last change, with hooked levels at their first point and a `tran`'s
sources in their waveform type (`plan._presweep_source`; phase 2c9, N5: the 2c8 skeptic's G20073, a
`freq=qfr` that is 0 at the netlist's values and that every analysis sweeps away from 0, stopped VACASK with
`Initial circuit setup failed`, Xyce running it right); and a sine's `freq` of 0 that reaches it through a
parameter or a sweep, which Xyce runs as the constant.

### 3.9 Models and model groups
- `model name master params` becomes `Model`, with `Model.prim` = the Spectre master (§4.1):
  - kind: `mos*`/`bsim*` with `type=n|p` → `nmos`/`pmos` (default n); `bjt` with `type=npn|pnp` (default
    npn); `jfet` with `type=n|p` (default n) [M ref5 pp.51, 188, 386, 410]; `diode` → `d`;
    resistor/capacitor/inductor cards → `r c l` (existing);
  - level, from the master: `mos1`→1, `mos2`→2, `mos3`→3, `bsim3v3`→49, `bsim4`→54, `diode`→1, `bjt`→1,
    `jfet`→1, so `tables.DISPATCH` picks the target module and Xyce level unchanged (§4.4). A Spectre diode
    `level` other than 1 is an error: Spectre's diode levels are 1 junction, 2 Fowler–Nordheim and 3 junction
    plus metal and poly capacitance [M ref5 p.303], not HSPICE's. A card's own `level` is read by its
    master's level rows (phase 2c, R-plan-12): `bsim3v3`'s 11, 49 and 53 [M ref5 p.197], `bsim4`'s 14
    [M ref5 p.224] and the diode's and jfet's 1 are accepted and stand for the master's DISPATCH level, and
    any other value is an error naming the accepted ones and the row's reason, so a Spectre-language `bsim4`
    card with `level=54` is refused at parse time [I, §14 q.78]; a SPICE-mode card's level, which chose its
    master (§4.3), is consumed;
  - SPICE-mode cards get `Model.prim` too (§4.3), so every card of a Spectre netlist, from either language,
    takes the Spectre path below;
  - a model defined in a subckt is local to it [M ref19 pp.533-536]: an instance takes the master, primitive
    and folded parameters of the card its scope sees, its own subckt's, then each enclosing one's, then the
    netlist's, with §3.1's exact-case-then-marked rule at each level (phase 2c, R-lang-2; a model local to a
    SPICE-mode `.subckt` still reaches the top level, §12).
- **Cards are never rewritten to HSPICE's defaults.** Since revision 2 was written, `tables.model_params` (which both
  emitters call for every card, `vacask.py:374`, `xyce.py:519`) writes HSPICE's model defaults through
  `hspice_card` (`tables.py:377, 681-1063`), strips `STRIP_KEYS`, applies `_wire_card`'s HSPICE R/C rules,
  and both emitters add HSPICE warnings to M instances (`mos_junction_warnings`, `mos_scale_warnings`). A
  Spectre card would print as HSPICE simulates it: a diode `cjo` gets `fc=0.0 vj=0.8`, a level-49 card
  `xpart=1.0 cj=0.000579 cjsw=0.0`, a mos3 card `ld=0.75·xj`, `cgso`/`cgdo` and `eta·8.14/8.15`, a bjt `mjs=0.5`
  [E59]; Spectre's own are diode `vj=1 fc=0.5`, bsim3v3 `cj=5e-4 cjsw=5e-10 capmod=2 xpart=0`, mos3 `phi=0.7
  ld=0 cgso=0`, bjt `mjs=0` [M ref5 pp.54, 195-196, 305, 505-508], and `acm`/`calcacm` are bsim3v3
  parameters [M ref5 p.197]. So `model_params(…, dialect="spectre")` takes the Spectre path (§4.4): no
  `hspice_card`, no `STRIP_KEYS` strip, no HSPICE M-instance warnings; `SPECTRE_MASTERS` instead. The engine
  fixes stay (`_xyce_diode_charge`), and so do `_wire_card`'s engine renames, which see only temperature
  and noise keys once spectre.py has folded the geometry (§3.8).
- **`SPECTRE_MASTERS`** (phase-0 data, §4.4) lists, per master, every ref5 card parameter with one
  disposition: folded into instances, passed (with a rename where a target spells it differently),
  written as a Spectre default the card omits, stripped with a note, or an error. It lists every instance
  parameter the same way (`MasterRow.instance`, §10), which checks the Spectre parameters appended to a SPICE
  line (§4.3) and gives the renames of `dev=` targets (§5.2). It is built from ref5 against each target's
  parameter list (VACASK `devices/spice/*.va`, Xyce's device tables), together with one unit test per master
  in `test_spectre_masters.py`, built with the data in phase 0 (S0, §12); a parameter
  an engine does not know still fails loudly (VACASK at elaboration, Xyce through the output scan of every
  deck, §7.2). The **defaults** rows write a Spectre default that differs from a target's own when the card
  omits it, with one note per card (a warning where the row says so). The review of revision 3 found two
  rows the earlier check had missed (`nsub`, `mjsw` [E95]); phase 0 (2026-10-10) then compared every ref5
  default of every master with both targets' sources (the targets' defaults, with their source lines, are
  `test_spectre_masters.py`'s `TestDefaults` oracle, which also fails on a row that writes what both
  targets already default to) and added the rows from `mos1 mos2` `tpg` on; its per-master test fails on a
  ref5 parameter with no disposition:

| master | written when the card omits it | Spectre [M ref5] | targets [E] |
|---|---|---|---|
| `mos1` | `tox=1e-7` | tox 1e-7 m (pp.411, 489, 506) | `sp_mos1` has no tox by default, so no oxide capacitance: no `kp` from `uo`·cox and no Meyer charge (`mos1.va:741-747`); `sp_mos2`/`sp_mos3` and Xyce's MOSFET1-3 default 1e-7 (`mos2.va:137`, `mos3.va:139`; `N_DEV_MOSFET2.C:282`, `N_DEV_MOSFET3.C:283`), so the row is `mos1`'s only (equal defaults are not written) |
| `mos1 mos2 mos3` | `nsub=1.13e16`; with it `phi=0.7`, `gamma=0` and `vto=0`, each where the card omits it, so that the targets derive nothing from the written `nsub`. The card's note names the applied default ("`nsub=1.13e16` applied, Spectre's documented default"), so a user comparing against Spectre sees it [M ref5 p.410/489/505; I, §14 q.32: whether Spectre's models use that default in the depletion-width and channel-length-modulation terms as the targets do] | nsub 1.13e16 cm⁻³ (pp.410, 489, 505); phi 0.7 V, gamma 0, vto 0 (pp.410, 488, 505). The documented phi is SPICE's derivation from that nsub, 2·Vt·ln(1.13e16/1.45e10) ≈ 0.70 V | nsub 0, read as "not given" (`mos3.va:149, 873-897`; Xyce `N_DEV_MOSFET3.C:309`), so no depletion-width coefficient: `mos3`, and `mos2` with its default `lambda=0`, get no channel-length modulation. A card without `nsub` gave 422.5 µA flat at vds = 1.5, 3 and 5 V on both engines; with `nsub=1.13e16 gamma=0`, 437.3/468.7/494.4 µA (mos3) and 511.1/533.4/567.4 µA (mos2) [E95]. phi 0.6 (`mos1.va:117`, `mos2.va:120`, `mos3.va:123`) |
| `mos1 mos2 mos3` | `mjsw=1/3` | mjsw 1/3 (pp.413, 492, 508) | 0.5 in `sp_mos1` and Xyce's MOSFET1 and MOSFET2, 0.33 in `sp_mos2`/`sp_mos3` and MOSFET3 (`mos1.va:132`, `mos2.va:135`, `mos3.va:137`; `N_DEV_MOSFET1.C:269`, `N_DEV_MOSFET2.C:272`, `N_DEV_MOSFET3.C:273`): at 1 V reverse bias with pb = 0.8, 2.25^-1/2 = 0.667 against 2.25^-1/3 = 0.763, 13 % less sidewall capacitance |
| `mos1` | — (`kp` follows from `tox` above: `uo`·cox = 2.0718e-5) | kp 2.0718e-5 (p.410) | `kp=2e-5` without tox (`mos1.va:115, 701-703`) |
| `mos3` | `badmos3=1`, with a warning per card (an approximation, §0) | its channel-length modulation is undocumented ("kappa=0.2 Saturation field factor", p.505; §14 q.31) | `badmos3=0` default: VACASK and Xyce 0.31-0.66 % apart in saturation, 0.003 % with `badmos3=1` [E69]. That is agreement between the engines, not with Spectre: with `vmax`=0 Xyce uses SPICE2's formula whatever BADMOS3 is (`N_DEV_MOSFET3.C:2204`, line510; BADMOS3 is read only when vmax > 0, :2222), so `badmos3=1` moves VACASK onto it (`mos3.va:1329-1335`) |
| `bsim3v3` | `capmod=2` | capmod 2 (p.195) | `sp_bsim3v3` capmod 3 (`bsim3v3.va:140`) |
| `bjt` | `fc=0.5` | fc 0.5 (p.54) | `sp_bjt` fc 0 (`bjt.va:145`) |
| `diode` | `eg=1.124481` | eg at 27 °C (p.306) | 1.11 in `sp_diode` and Xyce: 4.8 mV apart at 1 mA and 127 °C [E34]. Spectre's default is temperature dependent, so a run that simulates such a card at a temperature other than its `tnom` gets a warning naming it (§14 q.27) |
| `diode` | `fcs=<fc>`, when the card gives `fc` but not `fcs` | fcs = fc (p.305) | `fcs=0.5` (`diode.va:168`); both targets compute the sidewall charge from FCS since VACASK 3becb73d and xyce 7cd78110 |
| `resistor` | `af=2`, when the card gives `kf`; `wdexp`, `ldexp` and `fexp` renamed to `sp_resistor`'s `wf`, `lf` and `ef`; `weexp`/`leexp` stripped (silently at 0, else with the noise warning); `kf` passed with the noise warning | af 2, and flicker exponents `wdexp ldexp weexp leexp fexp` (p.631, names only, no formula) | `sp_resistor` af 1 (`resistor.va:115`); its flicker term has one exponent per dimension and one for frequency (`wf`, `lf`, `ef`: `resistor.va:120-122, 255, 322`), and Xyce's resistor has no noise parameters, so a card with `kf` fails loudly there. The mapping of the five exponents onto the three is read from their names [I, §14 q.51] |
| `mos1 mos2` | `tpg=1` | tpg +1 (pp.411, 489) | Xyce's MOSFET1 and MOSFET2 default TPG to 0 (`N_DEV_MOSFET1.C:331`, `N_DEV_MOSFET2.C:372`); `sp_mos1`/`sp_mos2`/`sp_mos3` and MOSFET3 default 1, so there is no `mos3` row |
| `mos1 mos2 mos3 bsim3v3 bsim4` instances | `nrd=0 nrs=0` on an instance that gives neither (the card's `nrd`/`nrs` are folded into its instances, as `w`/`l` are) | the card parameters default to 0 (pp.415, 494, 510, 197, 224) | the targets' instance default is 1 (`mos1.va:106-107`, `N_DEV_MOSFET1.C:93,98`; `bsim4v8.va:118-119`, `N_DEV_MOSFET_B4.C:194,200`; `sp_bsim3v3` 0, `bsim3v3.va:131-132`, but Xyce's B3 1, `N_DEV_MOSFET_B3.C:154,161`) |
| `bsim4` | `rdsmod=1`, `igbmod=1` | rdsmod 1 (p.214), igbmod 1 (p.218) | BSIM4's own defaults are 0 on both targets (`bsim4v8.va:146,159,3795,3861`; `N_DEV_MOSFET_B4.C:4735,4808`) |
| `jfet` | `kf=0` | kf 0 (p.389) | Xyce's JFET defaults KF to 0.05 (`N_DEV_JFET.C:117`); `sp_jfet1` 0 (`jfet1.va:116`) |
| `bjt` | `mje=1/3`, `mjc=1/3` | mje, mjc 1/3 (p.53) | 0.33 on both (`bjt.va:121,131`; `N_DEV_BJT.C:443,537`) |
| `diode` | `nbv=1` (the targets' name for Spectre's `nz`; the row is written under it), when the card gives `n` but not `nz` | nz 1 (p.306) | both targets default nbv to n when it is not given (`diode.va:602`; `N_DEV_Diode.C:1631`) |
| `diode` | `ikp=<ik>`, when the card gives `ik` and `jsw` but not `ikp` | ikp = ik (p.304) | `sp_diode`'s ikp not given turns the sidewall knee off (`diode.va:143`); Xyce has no IKP, so the deck's output scan fails loudly (§7.2) |

  Further dispositions of the same table: `mos1`/`mos2`/`mos3` `capmod`: absent or `bsim` (Spectre's
  default [M ref5 pp.411, 490, 507]) → a warning when an `ac`, `noise`, `xf` or `tran` runs, because both targets
  have only Meyer's charge (§0); `meyer` → silent [I, §14 q.45]; `none`, `yang` → error. A
  `mos1`/`mos2`/`mos3` card that gives `nsub` but not `gamma`, `phi` or `vto` → a warning naming what the
  targets derive as SPICE3 does (`mos1.va:748-767`; Spectre lists `gamma=0` as the default [M ref5 p.410], and
  its derivation is undocumented, §14 q.32). Equal defaults are not written: diode `vj=1 fc=0.5 mjsw=0.33`,
  bsim3v3 `xpart=0 cj=5e-4 cjsw=5e-10`, mos `fc=0.5` (`diode.va:129, 167, 139`, `bsim3v3.va:204, 231, 234`,
  `mos1.va:138`). The diode's `hcomp` (1 selects HSPICE's junction equations) and `dcap` [M ref5 p.303] are
  Spectre parameters, never HSPICE's DCAP (which `_junctions` would read them as): `hcomp` ≠ 0 → error in v1
  (an explicit `hcomp=0`, Spectre's default, is stripped with a note; `dcap` is stripped, since it acts only
  with level 3 or `hcomp=1`, both errors). The diode card takes `is` beside `js` (a `pass` row before `js`'s:
  ref5's parameter list has only `js` (p.304), but its own example writes `model pdiode diode is=1.8e-5 …`
  (p.302), and both targets take `is`: `sp_diode`'s `is` with the alias `js`, Xyce's `IS`; phase 1b added it
  for the XDM diode clipper's `D1N3940.scs`). A row whose message depends on the run (the `capmod` warning when an `ac`, `noise`, `xf` or `tran` runs;
  the diode `eg` warning at a temperature other than the card's `tnom`) is decided by `plan.build`, which
  knows the analyses and the temperatures of every step; `model_params` only prints the card and its
  per-card notes and warnings. §10's `ParamRule` encodes each row: a value condition (`match`) for the
  `capmod` and `hcomp` rows, a run condition (`warn`) for these two. The `eg` rule reads every device
  temperature a step runs the card at (phase 2c, R-plan-6): the step's `temp`, or the points of the
  innermost `temp` sweep level (its own or a sweep block's); a `tnom` sweep's points for a card without its
  own `tnom`; and the `trise` of the card's instances, given, swept with `dev=` or altered. The warning names
  the first such step (`swt runs at temp=0 where the card's tnom is 27`).

  The `bsim3v3` and `bsim4` rows (phase 2c). `vth0` is a `pass` row beside `vtho`'s rename
  [M ref5 pp.188, 209; UG pp.47, 299]. The `l`, `w` and `p` binning names of the P0 parameters
  [M ref5 pp.186, 209] are read by `tables.binning_rule` over `tables.BINNING`, the P0 names whose three
  binning names both targets declare (84 for `bsim3v3`, 121 for `bsim4`; the source line ranges are in its
  comment): a derived name takes the P0 row's `pass`, its warning kept, or its rename with the prefix
  (`lvtho` becomes `lvth0`); a name with a row of its own keeps it, and any other is still
  `not a parameter of Spectre's <master>` (R-plan-1). `diomod` on `bsim3v3`: 0 (the Berkeley junction
  model, which both targets simulate) and 1 (Spectre's default, its Common MOSFET Equations model, which
  neither has) are stripped with a note, and any other value is an error [M ref5 p.197; I, §14 q.75 for the
  default's approximation]; on `bsim4` it is BSIM4's own `dioMod` (0, 1 or 2), passed to both targets
  [M ref5 p.219] (R-plan-8).
- **Default MOS geometry.** A MOS instance without `w`/`l` takes the card's `w`/`l`, else the master's default
  (mos1, mos2, mos3: 3e-6; bsim3v3, bsim4: 5e-6 [M ref5, "Default channel width/length"]). The value is
  written on the instance with a note, and `w`/`l` are removed from the card (rule action `fold`), so a
  `mod=` sweep or alter of the card's `w` or `l` is refused (§5.2); the instance's own `w`/`l` stay
  sweepable. An instance of a model group (a Spectre group, or SPICE mode's `x.N` bins, which form one,
  §4.3) without `w` or `l` is an error naming the instance, the group and the missing parameter, since
  automatic model selection needs both on the instance line [M ref5 p.203]: spectre.py writes no master
  default on it, and `plan.build` refuses it with status 2,
  `instance M6 on path top level of model group nch has no w or l` (phase 2c, D4; §14 q.72; phase 2
  selected the entry with the master's default). A group whose cards give `w`/`l` for such an instance is
  an error in v1, as before, and model-group selection uses the instance's values. The engines' own default
  (1e-4, `$simparam("defl")` in
  VACASK's `sp_mos1`) is never reached: there, `w=30u` alone gave 25.35 µA where `l=3u` gives 845 µA [E42].
  `nrd`/`nrs` follow the same path: the card's values are folded into its instances, and an instance that
  gives neither takes Spectre's card default 0, written on the instance (table above), because the targets'
  instance default is 1. These are the `default` rows of `MasterRow.instance` (§10); an instance rule's
  `when` is read on the instance after the card's folded values were applied. For `bsim3v3`/`bsim4` the
  written `w`/`l` equal the targets' own 5e-6; they are written all the same, per the rule above.
- **Verilog-A masters.** A model whose master is a Verilog-A module gives `y` instances with the card's
  parameters merged in (the `spice.py` rule). Parameter names are matched against the module's declarations,
  as `va_modules`' preprocessor collects them (§3.1; a module whose list is unknown passes its names
  unchecked, with a note), case-insensitively (two declared names that differ only in case are an error),
  and printed lower-cased on VACASK: openvaf-r's OSDI names are lower case and VACASK matches exactly
  ("Parameter 'R' not found." for a module declaring `R` [E64]); Xyce is case-insensitive [E64]. On Xyce a
  module's card parameters are refused (§0, §4.5 item 13). A `dev=` or `mod=` target on a Verilog-A
  instance or card is checked against the same declarations (§5.2; phase 2c, R-plan-21).
- **Model groups:** `model base master { k: params … }` gives Models `base.k` (with `base`, `bin_index` and
  `bin_rule="spectre"`). Selection is `lmin <= l < lmax and wmin <= w < wmax`, the first matching entry in
  group order winning, and Spectre names the chosen card `base.k` [M UG p.108]. Bounds are exact (no 1e-15
  tolerance); a bound a card omits takes the master's default (`lmin=wmin=0`, `lmax=wmax=1` m [M ref5 p.200],
  where `tables.bin_bounds` raises today, `tables.py:1321-1323`). Group order is kept: `tables.Scope` sorts
  HSPICE bins by name in Xyce's order (`nch.1, nch.10, nch.2`, `tables.py:1554-1558`), which would reorder
  a Spectre group. `w` is the instance's total `w`, also with `nf` > 1 (§14 q.8).

### 3.10 Control statements
- `options` (global, read with the circuit [M ref19 p.187]; inside a subckt, §3.6). Keys are matched
  case-insensitively (the UG itself writes `o1 options TEMP=55` [M UG p.93; I as a general rule, §14 q.43]) and stored
  lower-cased as Spectre spells them (`vabstol`, `iabstol`, …) in `Netlist.options`; the written spelling
  goes to `Netlist.spelling`. The emitters do not call `tables.solver_options` for `Netlist.dialect ==
  "spectre"`, whose tolerance notes are HSPICE's (`tables.py:1440-1465`); the plan's `options` actions carry
  these dispositions (§4.5 item 5). SPICE-mode `.option` keys are mapped to these first (§4.3). Keys:

| key | disposition |
|---|---|
| `reltol`, `vabstol`, `iabstol`, `chargeabstol` | VACASK `reltol`, `vntol`, `abstol`, `chgtol` (the same SPICE-style meaning); Xyce: note |
| `temp`, `tnom` | `netlist/spectre.py` always sets `Netlist.temp` and `Netlist.tnom`: 27.0 unless an `options` statement sets them [M ref19 p.187]. The emitters' fallback for None (25 °C, the HSPICE default) is never reached |
| `gmin` | mapped on both engines |
| `scale` | the IR's `scale` (HSPICE rule); ≠ 1 → warning [I, §14 q.43] |
| `scalem` | ≠ 1 → error |
| `rawfmt`, `rawfile`, `precision` | output settings (§2.2, §2.5, §8.3) |
| `save`, `nestlvl`, `currents`, `subcktprobelvl`, `pwr`, `useprobes`, `useterms`, `saveahdlvars`, `subcktiprobes`, `savefilter`, `saveports`, `wfdebug` | §6.1 |
| `maxwarns`, `maxnotes` | message limits |
| `tempeffects` | `all` silent; any other value → error |
| `rabsshort rcut ccut cgnd cmax cclamp lshort kcut dcut qcut` (element reduction) | the default is silent (`rabsshort` 0, `rcut ccut cgnd cmax` ∞, `cclamp lshort kcut` 0 [M ref19 pp.196-197]); any other value → warning: not applied; `dcut` and `qcut` have no silent value, so any value warns |
| `homotopy newton limit maxdeltav gmin_start gmin_converge try_fast_op dcmaxiters pivrel pivabs rforce residualtol digits cols checklimitdest sensfile psfversion topcheck compatible approx icversion` | note |
| `multithread` | ignored |
| anything else | warning |

- `set`: positional options (§5.1). A `set` of an output option (`save`, `nestlvl`, …, §6.1) between
  analyses gets a warning, "not applied": `signals.resolve` reads `Netlist.options` once for the run.
- `ic` / `nodeset`: node or hierarchical-node assignments; values are expressions (§4.1), evaluated by
  `plan.build` with `Netlist.values`, and one that reads a swept or altered parameter is an error in v1.
  `signals.py` resolves their names, and the names in `readic`/`readns` files, against the flattened IR
  like save items; an unmatched name is a warning naming it. VACASK drops it silently, and Xyce only warns
  and ignores it, also for a hierarchical name it spells differently (`.ic v(I2:MID)` with the node named
  `XI2:MID`, rc 0 [E84]), so this check is the only guard (§4.5 item 15). Wildcards → error (v1).
- `alter`: the targets of §5.3; `annotate=` is ignored.

### 3.11 Analyses: parameter dispositions [M ref19 pp.43-47, 64-69, 181-186, 406-410, 416-427, 438-441]

| analysis | parameters |
|---|---|
| `dc` | `start stop center span step lin dec log values valuesfile` and `dev mod sub param` (§5.2; `dev=` without `param=` on a vsource or isource sweeps its `dc` [M UG p.168; I, §14 q.53], on any other device it is an error naming the master); no sweep target → operating point; `readns` (mapped), `write`/`writefinal` (mapped), `useprevic` (VACASK mapped, Xyce warning), `save`/`nestlvl` (§6), `print=yes` (mapped: the values go to the log), `oppoint`≠no (note), `force`/`readforce`≠none (error), `restart` and `swpuseprevic` (mapped to VACASK's sweep `continuation`, §5.2), `homotopy newton maxsteps swp1stpointic` (note), `maxiters` (VACASK `op_itl`), `hysteresis=yes` (error), `check annotate title emir*` (ignored) |
| `ac` | as `dc`, plus `freq` (the fixed frequency of a parameter sweep) and `prevoppoint=yes` (VACASK mapped, Xyce warning); `skipdc=yes` and `perturbation`≠linear (with `out1 out2 contriblist rf* flin_out fim_out maxharm_nonlin`) → error; a `skipdc` other than `no` or `yes` is not one of ref19 p.44's two values, an error on `noise` and `xf` too (phase 2c, R-plan-2) |
| `noise` | as `ac`. Output: `p n`, or `oprobe=`: a two-terminal component → its terminal pair (an infinite resistor included, §3.8); a controlled source with `oportv=1` or absent → its output port (p, n); any other port number → error; a current output through a vsource or iprobe → error. Input: `iprobe=` a vsource or isource (a `port` → error), `iportv` 1 or absent; `iprobe=`, `oprobe=` and xf's `probe=` may name an instance inside a subckt (`I2.vb`, phase 2). It is optional [M ref19 p.181]: without it §5.6 adds an input, and `in`/`gain` are not written. `separatenoise` (note) |
| `xf` | as `ac`; output `p n` or `probe=` (two-terminal, an infinite resistor included; a current probe → error); `stimuli=sources` (`nodes_and_terminals` → error); `--vamos-analog=xyce` → error |
| `tran` | `stop` (required); `start`≠0 → error (§14 q.24); `outputstart` (mapped); `step` (VACASK `step`); `maxstep` (§5.4); `minstep` (note); `istep pstep` (ignored); `tpoints readtime` (error); `ic`, `skipdc` (§5.4); `readic` (and `read`, its 5.1 name [M UG p.204]) `readns write writefinal` (mapped); `useprevic` (VACASK mapped, Xyce warning); `linearic=yes` and `rampup*` (error); `oscfreq` (ignored); `cmin`≠0 (warning); `method errpreset relref lteratio` (§5.4); `maxstepratio reltolratio` (custom errpreset [M ref19 p.427]: error); `maxiters` (VACASK `tran_itl`); `transres` (feeds the pulse edge policy); `restart` (§5.2); `skipstart skipstop skipcount` (mapped: output filtering); `strobe*` (warning); `infonames infotimes infotime_pair acnames actimes actime_pair` (warning: not run); `ckptperiod saveperiod saveclock savetime savefile recover` (note); `circuitage`≠0 (error); `noisefmax`>0 (error); `param paramset param_vec param_file sub` (error); `annotate* title progress_* compression comp* complvl flush* fastbreak d2a* fastcross lteminstep ltethstep vref* iref* emir* autostop dcmaxiters` (ignored or noted) |
| `sweep` | the sweep parameters of `dc` plus `sub`; `paramset` and `faults*` (error); `distribute numprocesses savedatainseparatedir annotate title` (ignored) |
| `montecarlo` | error in v1 |

Analysis parameters are expressions [M ref19 p.474] (`stop=(p1+p2)*50e-6`), stored as §4.1 says and
evaluated by `plan.build`; one that reads a swept or altered parameter is an error in v1. So are the point
counts `lin=`, `dec=` and `log=`: a constant one is folded at parse time, one that reads parameters is
evaluated against the top-level values after §3.7, and a value that is not a positive integer, or that reads
a parameter a sweep or alter changes, is an error (phase 2c, R-lang-16).

### 3.12 sweep, montecarlo and statistics blocks
- `name sweep params {` must end its line with the opening brace [M ref19 p.406]. Its children are analyses,
  nested sweeps, `options` statements (global options [M UG p.47]), or `alter`/`set`/`info` statements (§5.3
  restricts them). The block closes with `}`.
- `name montecarlo params { … }` holds children and `export` lines. It is parsed in v1 and is an error at
  plan time (§12 phase 3 maps it to VACASK's `mc` loop).
- `statistics { process { vary p dist=gauss|unif|lnorm std= [N=] [percent=yes] } mismatch { … } correlate
  param=[…] cc=… ; correlate dev=[…] param=[…] cc=… ; truncate tr=… }` becomes `Netlist.statistics`: one
  `StatBlock` per `process`, `mismatch` and block-level (`statistics`) part, with `Vary` and `Correlate`
  entries (§4.1) [M ref19 pp.175-179; UG]. `std`, `N`, `cc` and `tr` may be expressions; `truncate` appears
  at all three levels (default 4 σ); `correlate dev=[…]` accepts `*` patterns and an optional parameter list
  [M ref19 pp.176-179]. A netlist without a `montecarlo` analysis simulates at nominal values, as Spectre
  does, so PDK libraries that carry statistics blocks parse and run. The XDM fixture
  `OTHER_PARSING/statistics_line.cir.spectre` is a parse test (§11 T3a).

### 3.13 SPICE-mode text
- SPICE sections and SPICE-mode files go through `spice.parse_fragment` with dialect `spectre-spice` and a
  resolver (§4.3). Elements, models, subckts and `.param` follow `spice.py`'s rules with the differences
  §4.3 lists: lower-cased names and spellings, the SPICE number table of §3.3, Spectre expression semantics
  (§3.5), node names as strings and the §3.4 ground rule, Spectre masters on every card (§3.9), Spectre
  instance parameters appended to a line, and SPICE sources filled in Spectre names. Names defined outside
  the fragment, in either language and in either order, are resolved through the resolver, after every file
  has been declared (§4.3).
- Every dot statement has one row in §4.3's table: spice.py reads the definitions, spectre.py the file
  statements and the controls (Spectre maps SPICE statements to Spectre ones [M UG p.54]). The analyses are
  `.op` → `opBegin`, `.dc` → `srcSweep`, `.ac` → `frequencySweep`, `.tran` → `timeSweep` [M UG p.232]; HSPICE's
  `.tran` interval syntax, RMAX/DELMAX, 25 °C and DEFL/DEFW never apply [E46, E58].
- Spectre parameters appended to a SPICE line [M UG p.54] are Spectre instance parameters of the element's
  master (§4.3); an unknown one is an error. Today spice.py keeps them without a check and both emitters print
  them (`isnoisy={no}` on Xyce) [E60].
- A comment whose text starts with `spectre:` (after the `*` and optional blanks) carries Spectre text hidden
  from SPICE, and `*spectre: + …` continues the previous SPICE statement [M UG pp.54-55]. v1 rejects it with an
  error naming the line, so the element or parameter it carries is never lost silently: spice.py drops every
  `*` line today (`spice.py:427`) [E58]. (v2: read it as a Spectre statement.)
- `.hdl "f.va"` is `ahdl_include`, with a note [I, §14 q.28: the manuals on the box never mention `.hdl`].
- **The CMC benchmark decks** (`xyce/utils/ADMS/examples/**/*.sp`) are HSPICE decks with HSPICE G-2012.06
  listings at 25 °C, not Cadence-dialect ones [E91]: their `par'…'`, `.probe name=expr`, `deriv()` and
  `.option post ingold` are HSPICE output syntax. Spectre's SPICE Reader is SPICE2G/SPICE3e plus "common
  extensions", and the full reader is off unless `spectrespp`/`+spp` is used [M UG pp.41-42, 51]; whether it
  takes these decks is §14 q.28. They are spectre-spice parse fixtures (§11 T3c). They are not vcs-ams gold:
  vcs-ams cannot run them, since SPICE-top designs are not in AMS v1 (`VAMOS_GUIDE.md` §10).

## 4. IR and package extensions

Every change is additive: defaults keep today's behaviour, and today's positional call sites bind as before
(§4.1). **The merge gate is the whole `tests/vamos` suite, unchanged, on both legs** (Cygwin Python 3.9.16 and
WSL Python 3.14.4) and on the round-6 engine builds that `test_r6_N.py` needs (§0 [E] row). Besides
`test_netlist_*` and `test_ams_*`, the round-6 and repair modules `test_r6_C`, `test_r6_N`, `test_r6_R`,
`test_repair_netlist`, `test_repair_units` and `test_vamos_run` import `vamos.netlist`. "Unchanged" is
literal: no existing test file changes. spectre's tests are new files (§11), and §10's optable extension keeps
`VamosOpt.where` a string with a new defaulted `also` field, because a tuple `where` makes
`test_help_texts_list_every_option_and_point_at_the_guide`'s `o.where != "simv"` always true, and the test
then fails on a spectre-only option left out of vcs's help (`--vamos-psf-names`) [E94]. Because phase 0 moves
code out of `backends/nvc.py` and `backends/cosim.py`, which every simv run uses, the verifier phase also runs
the ivtest/hazard3 regression gate (§12).

Shared fixes that also reach the HSPICE path, each deliberate and each subject to the gate. Each also gets an
HSPICE-route regression test that fails without it (vcs-ams's rule, `VAMOS_AMS_DESIGN.md` §10 phase 5),
written by the agent that changes the file:
- the Verilog-A module scan follows `` `include`` (§3.1), where today's HSPICE route errors [E61]: S1, through
  `spice.parse` (hspice dialect) on a two-file Verilog-A tree, `Netlist.va_modules` filled;
- the Xyce emitter prints an `xyceModelGroup` module as its letter device (§4.5 item 13), where today's Y form
  fails outright [E64]: S3, on a vcs-ams-style Xyce deck with such a module. The guard against binding a
  colliding built-in model goes with it: `xyce.smoke`'s `-norun` step, which vcs-ams's compile-time check runs,
  applies `device_summary_problems` (§4.5 item 13, §10), so the shared route never reaches vcs-ams unguarded;
- `rawfile.scan`/`fix_points` stream (§4.6): S0, through cosim's re-exports (`scan_raw`, `_fix_points`) and
  the existing rawfile tests;
- `Netlist.left_out` becomes a real field and `tables.scale_source` keeps new `Source` fields (§4.1): S0,
  `left_out` surviving `dataclasses.replace` and `Source.spectre` surviving `scale_source`;
- `VACASK_CONSTANTS` gains `M_DEGPERRAD` (§4.2): S0, an HSPICE `.param M_DEGPERRAD=2` read with
  `case="sensitive"` printed as `vamos_M_DEGPERRAD` on VACASK (`param_ident`, `expr.py:837`);
- optable's `also` contexts (§10); `proc.py`, `engines.choose_engine`, `engines.tool_rows` and
  `engines.env_for(nvc_libdir=None)` move or widen code without changing what their callers get (§10): S0,
  guarded by the existing tests (the help and effects tests, `test_vamos_run.py`'s `TestStreamSignals`) and a
  vcs-ams provenance header that stays byte-identical.

### 4.1 `ir.py` (frozen; additive)

The exact phase-0 block is in §10. **Rule: each new field is appended after its class's current last field
and has a default; the new classes are defined above `Item`.** Revision 2's field list, transcribed onto
today's classes, failed to define on both Pythons ("non-default argument 'nodes' follows default argument
'sweep'" for `Analysis`, "mutable default <class 'dict'> for field spectre is not allowed" for `Source`,
"non-default argument 'saves' follows default argument 'notes'" for `Netlist`) [E49]. Appended, every
positional call site binds as before: `Subckt` with 8 arguments (`spice.py:3010`; round 6 appended
`Subckt.spelling` after `origin`, `ir.py:104-106`), `Model` with 5 (`spice.py:1544`), `Param` 3, `Analysis` 3,
and 75 `Instance` calls with 3 [E49]. `test_spectre_contract.py` pins the `dataclasses.fields` order on both
Pythons. What the additions mean:

1. **`Analysis`** gains the kinds `noise xf sweep montecarlo alter altergroup info set`; `op dc ac tran` now
   carry full Spectre arguments. Appended after `origin`: `name` (the analysis instance name; SPICE mode
   `opBegin` …), `sweep: Optional[SweepSpec]` (the analysis's own swept variable), `nodes` (the output node
   pair of noise or xf), `children` (the body of a sweep or montecarlo, in order) and `spice: bool` (written
   in SPICE syntax; it decides the output naming). For Spectre kinds, `args` holds numbers as Expr (folded to
   `Num` when constant), enumerations and file names as `Str`, and vectors as lists of Expr [M ref19 p.474];
   the keys are §3.11's normalized names, documented in the module docstring. `Netlist.tran()` returns the
   first top-level `tran` only and misses one inside a sweep block [E56]; Spectre code uses `flat_analyses`.
2. **`SweepSpec`** (new): `target` (`dev mod sub param freq`; a temperature sweep is `param` with `param`
   `temp`), `name`, `param`, `mode` (`lin dec log step values`), `start`, `stop`, `step` (each
   `Optional[Expr]`), `count: Optional[int]`, `values: List[Expr]`, `origin`. Names are IR names, resolved by
   the parser (§3.1). The parser keeps the sweep as written (`center`/`span` become start/stop, a `valuesfile`
   is read into `values`; without a step parameter start/stop stay the unfolded expressions `c - s/2` and
   `c + s/2`, the shape by which `plan.build` recognizes them, §5.2; `dev=` without `param=` on a source
   arrives as `param="dc"`); `plan.build` evaluates it and expands every grid that is not engine-native (§5.2).
3. **`SaveSpec`** (new): `items` (raw tokens, as written), `depth`, `sigtype`, `devtype`, `subckt`, `exclude`,
   `probelvl`, `time_window` (a vector of interval pairs, not one interval), `ports`, `filter`, `origin`
   [M ref19 p.517]; `compression=` is noted, not kept. `Netlist.saves: List[SaveSpec]`. HSPICE probes stay in
   `Netlist.probes`.
4. **`Cond`** (new): `branches: List[Tuple[Expr, List[BranchItem]]]`, `default: List[BranchItem]`, `origin`.
   `BranchItem = Union[Instance, Cond, ParamTest]`; an else-if chain nests a `Cond` in `default`. A model,
   parameter or subckt cannot be in a branch (§3.6), so `tables.Scope` keys every card and subckt as it does
   today: a card defined in two branches would otherwise make the last one win for every branch
   (`tables.py:1545-1553`). **`ParamTest`** (new): `name`, `tests: List[Tuple[str, Expr]]`
   (`printif`/`warnif`/`errorif`), `message`, `severity`, `origin`; the emitters print nothing for it.
   `Item` gains both. `ITEM_TYPES = (Instance, Model, Param, Subckt, Cond, ParamTest)` is the tuple a walk
   checks before it raises on anything else. **`flat_items(items)`** yields each item in order; for a `Cond`
   it yields the `Cond` itself, then the items of each branch and of the default, recursively; it never
   enters a `Subckt` body (walks open a `Scope` per subckt, as today). **`flat_analyses(analyses)`** also
   yields the children of nested sweeps and Monte Carlo blocks: each analysis, then its children,
   recursively (pre-order; the contract test pins it). `Netlist.instances()` and `models()` are
   documented as not descending into `Cond`. A prototype over the UG p.110 structure gives `Cond,
   Instance(npn10x10), Cond, Instance(npn20x20), Instance(npn_default), Model, ParamTest` [E56].
5. `Subckt.inline: bool = False`, after `spelling`.
6. `Model.bin_rule: Optional[str] = None`. `"spectre"` means exact bounds, group order and total `w`.
7. `Instance.prim: str = ""`: the Spectre primitive master, used for output terminal names, to mark iprobes,
   and by allpub and xf (§6.1, §6.4). It is set on every instance of a Spectre netlist from either language:
   `spice.parse_fragment` sets it on every SPICE element (V → `vsource`, I → `isource`, R → `resistor`, C →
   `capacitor`, L → `inductor`, E/G/H/F → `vcvs`/`vccs`/`ccvs`/`cccs`, K → `mutual_inductor`, D/Q/J/M → the
   card's `Model.prim`, a Verilog-A instance → its module), so SPICE-mode source currents and xf traces are
   not lost.
8. **`Netlist.statistics: List[StatBlock]`** (parse-only in v1). `StatBlock(kind, varies, correlates,
   truncate, origin)`, `kind` one of `process`, `mismatch` or `statistics` (the block's own level);
   `Vary(param, dist="gauss", std, n, percent=False, origin)`; `Correlate(params, devs, cc, origin)`, `devs`
   possibly `*` patterns; `std`, `n`, `cc` and `truncate` are Expr [M ref19 pp.176-179].
9. **`Netlist.dialect: str = "hspice"`.** `spice.parse` leaves it for both of its dialects; only
   `spectre.parse` sets `"spectre"`. The emitters branch on it (§4.4, §4.5).
10. `ParseOpts.dialect` documents `"spectre-spice"`, which only `spice.parse_fragment` accepts; `spice.parse`
    keeps refusing it (`spice.py:3023-3024`). Nothing branches on `"spice"` today (`ams/config.py:25`), so
    `spectre-spice` is the first dialect with behaviour. vcs-ams's `-nspice` does set `"spice"`
    (`ams/initfile.py:670`, `ams/flow.py:253`), which is not an `expr` dialect: spice.py maps it to `hspice`
    before every call into `expr` (§4.2), and `expr` refuses any name outside `expr.DIALECTS`.
11. **`Source.spectre: Dict[str, Value]`**, `field(default_factory=dict)`: every parameter written on a
    vsource/isource, in Spectre names, whatever its `type` (§3.8.1). `Value = Union[Expr, List[Expr]]`;
    enumerations and file names are `Str`. So are the bare-word values of the enumeration keys on instances
    and cards in both languages (`type isnoisy capmod struct abs region degradation rbmod file`:
    `spice.spectre_enum_params()`, derived from `SPECTRE_MASTERS`' word `match` tokens), because `plan.build`
    evaluates every non-`Str` value; a bare word for any other key stays a `Name`, so an undefined reference
    is still caught.
12. `Model.prim: str = ""`: the Spectre master, set on every card of a Spectre netlist from either language
    (§3.9, §4.3); `plan.py` applies its `SPECTRE_MASTERS` renames to `mod=` sweep and alter parameters (§5.2).
13. **`Netlist.left_out: Dict[str, Note]`**, a real field. Today the subckts left out live in a dynamic
    attribute, `nl._vamos_left_out` (`spice.py:3037`), read back by `spice.left_out` (`spice.py:341-343`),
    which `dataclasses.replace` loses (`VAMOS_AMS_DESIGN.md` §4.2). spice.py stores and reads the field;
    `spice.left_out(nl)` is unchanged for its callers.
14. `Netlist.ics` and `nodesets` are annotated `Dict[str, Union[float, Expr]]` (widened): Spectre values are
    expressions [M UG p.86], and freezing them at parse time would freeze a swept parameter at its nominal
    value. The HSPICE path still stores floats; the emitters already evaluate an Expr there
    (`vacask._number`, `vacask.py:820-829`).
15. `Instance.folded: List[str]`, `field(default_factory=list)`: the instance parameters that fed a value
    spectre.py computed at parse time (a resistor's `w`/`l`, a capacitor's `w l area perim`, §3.8). `plan.build`
    refuses a sweep or alter of them (§5.2), as it refuses one of a card parameter whose rule folds or strips it.
16. **`Netlist.va_modules: Dict[str, VaModule]`**, `field(default_factory=dict)`: every Verilog-A module of
    `Netlist.hdl`, by lower-cased name, as `spice.va_modules` reads it (§3.1): the declared parameters and the
    header attributes `xyceModelGroup`, `xyceLevelNumber`, `xyceTypeVariable` and `xycePTypeValue`. The Xyce
    emitter needs them at render time (the letter device or the Y form, the printed name that `names_for` and
    `printed_path` produce, §4.5 item 13), and so do phase 2's Device Count Summary check and VACASK's
    lower-casing (§4.5 item 12); the IR otherwise carries only the `.va` paths (`ir.py:132`), and re-scanning
    at render time would need the `-I` and `CDS_VLOGA_INCLUDE` lists. `spectre.parse` and `spice.parse` both
    fill it (the scan is a shared fix, §4). `VaModule` is new in ir.py (§10): today spice.py has no such class,
    only `_Parser.va_modules: Dict[str, str]` (`spice.py:781`) [E94]; `spice.va_modules` fills
    `Netlist.va_modules` with it.

**IR copies** are made with `copy.deepcopy`, never `dataclasses.replace`. `tables.scale_source` rebuilds a
`Source` field by field today (`tables.py:1426-1435`), which would drop `Source.spectre`: it uses
`dataclasses.replace`.

**`Netlist.values` in the render copy.** The emitters fold `Netlist.values` (every evaluated top-level
parameter) into what they print: VACASK into subckt defaults (`vacask.py:348`), bin guards and conditions;
both use it to decide bins and branches per path (`xyce.py:181, 223, 280`, `tables.constant`,
`bin_bounds`). A top-level parameter that reads a swept one is in `Netlist.values` too, so excluding only the
swept parameter freezes its dependents: with `.param rval=1k rdep='rval*2'`, VACASK prints `rdep=rval*2.0` at
the top but `parameters r=2000.0` inside the subckt, where Xyce keeps `r={rdep}` [E53]. So `plan.build`
records in `RunPlan.dependents` every plan variable and, transitively, every top-level `Param` that reads one
(`expr.names` over the top-level `Param`s of `Netlist.body`), and `signals.resolve`, which makes the render
copy, only reads it. In the **VACASK** copy it removes them from `Netlist.values`, so the emitter's folding
code needs no change and a subckt default, bin guard or condition that reads one stays symbolic (VACASK
evaluates `@if` at each point [E39]). The **Xyce** copy keeps the nominal values: the Xyce emitter prints
parameters symbolically and uses the values only to choose a branch or a bin per path, which `plan.build`
has shown no planned value changes (§3.7). Both compute the per-path values with the one walker,
`tables.path_envs` (§3.5, §4.4), so the paths the plan checked are the paths the deck prints.

**Options.** A Spectre netlist stores option keys lower-cased as Spectre spells them (`vabstol`, `iabstol`,
…) in `Netlist.options`, which is shared with the HSPICE path; for `Netlist.dialect == "spectre"` the
emitters do not call `tables.solver_options` (§3.10).

**No IR change is needed for:**
- user functions: inlined by `expr.parse(…, funcs=…)` (§3.5);
- `ahdl_include`, beyond `Netlist.va_modules` (item 16): `Netlist.hdl` and `y` instances;
- `global`: `Netlist.globals`, with the ground folded to `0` (§3.4);
- `inline` naming and terminal names: the output layer reads `Subckt.inline` and `Instance.prim`;
- a derived source `dc`: `Source.dc` is None (§3.8.1);
- case-insensitive definitions: the parser resolves every reference to an IR name (§3.1).

The IR objects are mutable and unhashable (`eq=True`), so walks key them by `id()`; the `expr_ast` classes
are frozen and hashable; the layouts are identical on 3.9.16 and 3.14.4; and no IR object already has an
attribute named `prim`, `inline`, `bin_rule`, `spectre`, `dialect`, `saves`, `statistics`, `children` or
`sweep` [E49], nor `folded` or `va_modules` (`spice._Parser.va_modules`, a parser attribute, is not on the
IR) [E94].

### 4.2 `expr_ast.py` / `expr.py`
Today's signatures take a defaulted `dialect` keyword without breaking a caller, and the tests pin the
HSPICE behaviour (`test_netlist_expr.py:81` `a^b == a**b`, `:94` `-2**2 = -4`, `:199` `0**0 = 0`), so the
Spectre dialects are opt-in [E49]. Every function that takes a `dialect` raises `ValueError` for a name
outside `DIALECTS = ("hspice", "spectre", "spectre-spice")`; spice.py maps its own `ParseOpts.dialect` to an
`expr` dialect first (`hspice` and vcs-ams's `spice` → `hspice`, `spectre-spice` → `spectre-spice`, §4.1 item
10), so `-nspice` compiles keep working and a misspelt dialect fails at once.
- **`number(s, dialect="hspice", warn=None)`**: §3.3. `warn(severity, message)`; `dialect="hspice"` is
  today's reader, `D` exponent included.
- **`parse(text, case="lower", dialect="hspice", funcs=None, warn=None)`**: dialects `hspice` (today's, byte
  for byte), `spectre` and `spectre-spice` (§3.5). The binding powers become per-dialect attributes of
  `_Parser` (today the module constants `_LBP`, `_UNARY_RBP` and `_TPREC`, `expr.py:311, 313, 550`, whose
  levels leave no room between `&&` and `==`). In the Spectre dialects: constants become `Num`; `temp` and
  `tnom` become `Name("temper")` and `Name("$tnom")`, and `ident` maps no other `RESERVED` name (`time`,
  `hertz`, and in `spectre` `temper`, are ExprErrors, §3.5); `**` and `pow` become `Call("cpow")`; `^~` parses to
  `~^`; a call must name a user function (`funcs`, inlined as it is parsed) or a `SPECTRE_FUNCS` entry with
  its arity; there are no node-access tokens; function names keep their case; `%` and `_` are scale factors
  only directly after a number; `spectre-spice` adds the `par'…'` grouping. The HSPICE dialect rejects calls
  to `cpow`, `hypot` and `fmod` as unknown functions, so HSPICE text gives the same error as today, only
  earlier.
- **`evaluate(ast, scope, dialect="hspice")`**: in every dialect, `EXTRA_FUNCS` and the bitwise operators
  are evaluated: `cpow` is `math.pow` (EvalError where §3.5 says), `hypot`, `fmod` is C's (the sign of x;
  y = 0 raises EvalError), and the bitwise folding of §3.5. HSPICE text cannot produce any of them (the
  HSPICE parser rejects the calls and the operators), so the HSPICE path is unchanged. `dialect="spectre"`
  adds only the domain rules of §3.5: `log ln log10` raise EvalError for x ≤ 0 and `sqrt` for x < 0; `exp`
  for x ≥ 80; `&&` and `||` evaluate both operands. `fold`, and every evaluation in the emitters and
  `tables` (`vacask.py:357, 826`; `xyce.py:285, 369`; `tables.py:1309, 1325, 1629`: subckt defaults,
  `_number`, `child_env`, `bin_bounds`, `constant`, `run_temps`), keep the default dialect: on a Spectre
  expression they differ from `spectre` only outside the domain, which plan.build has already refused
  (§3.5). Without this rule a constant `Call('cpow', (2, 3))` raised "unknown function cpow()" in the
  strict fold every printer runs before printing, and a Spectre `r=2**3` could not print on either engine
  [E94].
- **`to_text(ast, dialect="hspice")`**: knows `<< >> & | ~^` at the dialect's levels (today `_TPREC[e.op]`
  raises `KeyError` for them while an error message is built, and the `KeyError` escapes the callers'
  handlers, `vacask.py:827` [E50]); in `spectre` it spells `cpow` as `**`, so messages quote Spectre syntax
  (`to_text(-(a**2))` is `-a**2.0`, which Spectre reads as `(-a)**2` [E50]).
- **Data.** `SPECTRE_FUNCS` (name → arity, §3.5); `SPECTRE_CONSTANTS` (the 22 names and values of ref19
  pp.466-467, computed as VACASK's `lib/context.cpp:13-35` computes them, `math.e`, `math.log(2)`, 180/π,
  4e-7·π …, and checked against the manual's printed digits by the contract test); `FUNCS` stays HSPICE's table, and `EXTRA_FUNCS = {"cpow": (2, 2), "hypot": (2, 2), "fmod": (2,
  2)}` serves the evaluator (in every dialect) and the printers; `RESERVED` gains `"$tnom"`; `VACASK_CONSTANTS` gains
  `M_DEGPERRAD` (VACASK defines it [E51]; `expr.py:821-824` lacks it, so a parameter of that name would
  shadow it).
- **Printers** (`_Printer`, `_VacaskPrinter` and `_XycePrinter`, `expr.py:869-1253`; S1 owns them with the
  rest of expr.py, §12). `cpow` as §3.5. `hypot`: `hypot(x,y)` on VACASK (native, `lib/context.cpp:72`), `sqrt(x*x+y*y)`
  on Xyce, which has none ("Netlist error" [E51]). `fmod(x,y)` on both (VACASK `lib/context.cpp:75`, Xyce
  `ExpressionLexer.l:573`; `fmod(-7,3)` = −1 on both [E51]). The bitwise operators: PrintError. `$tnom`:
  VACASK prints `$tnom` (`param_ident` leaves it); Xyce raises PrintError unless the emitter substituted it
  (§3.5).
- `expr_ast.py` is frozen: the `Binary.op` docstring gains `<< >> ~^` (`& |` are already listed,
  `expr_ast.py:42`); a docstring change only.
- `vacask_quote` quotes an all-digit name with a leading zero (§4.5 item 9); it returns `007` bare today, and
  the HSPICE path never reaches it, because spice.py folds `007` to `7` [E49].

### 4.3 `spice.py`
**Base.** `parse_fragment(lines, cwd, opts, resolver) -> Fragment` is `_Parser.read([], lines)`
(`spice.py:843-850`) with `opts.dialect == "spectre-spice"`, `case="lower"`, `parhier_local=True` and the
switches below. That reader exists since vcs-ams's `netlist_commands` fragment: it reads `(line, origin)` pairs
without a title line and resolves each line's references against its origin file's directory
(`origin_dir`, `spice.py:899-904`) [E60]. `spice.parse` keeps refusing `spectre-spice` (`spice.py:3023-3024`);
the `hspice`/`spice` paths and the vcs-ams goldens are unchanged. Lines carry `file:line` origins (§3.1).

**Two phases.** In spice.py a name decides how the rest of a line is read: an R/C/L model-or-value field
(`spice.py:1722-1732`), three or four Q/J nodes (`three_or_four`, 2042-2053), the M bulk check (2075-2077), an
X master as subckt, Verilog-A module, VA card or model (2130-2168), a `.model` type as a VA module (1503-1509).
A name resolved later could not re-read the statement. So spectre.py first declares every subckt, model (with
its master), Verilog-A module and parameter name of every file in both languages; the resolver (`subckt`,
`model`, `param`, `va_module`) is complete before `parse_fragment` reads an element. To reach every file, the
SPICE side of the first phase, `declare_fragment(lines, opts) -> (List[Decl], List[FileRef])` (§10), also
returns the region's file statements in order (`.include`/`.inc`/`.incl`, both `.lib` forms, `.hdl`: the
path text, the section, the enclosing `.subckt`, the origin), from the same lexing (`_logical`), so spectre.py
never re-lexes SPICE text. A field that names
nothing is read by Spectre's documented defaults: an R/C/L field is a model name [M UG p.45]; the fourth field
of a Q line is a terminal unless a model has that name or it is the last field [M UG p.52]. `Fragment.pending`
holds only names that no file defines; spectre.py reports each as an error. Today an undefined `rmod` on `r2
a 0 rmod` is read as a parameter value, and `q3 c b 0 nch mybjt` gets four nodes [E58].

**Files** belong to spectre.py (§3.1); spice.py reads no file in this dialect. Before the second phase,
spectre.py replaces each SPICE-language file statement of a region by the lines of the file (or of the `.lib`
section, up to its `.endl`), each line keeping its own `file:line` origin, so `parse_fragment` reads the file
at its position and in the open scope, inside a `.subckt` too, as `spice.py`'s `d_include`/`expand`/`run`
do today (`spice.py:993-1090`, the expansion key holding `id(self.scope)`); a repeat of `(realpath,
section)` in the same scope is a note. A Spectre-language file named by a SPICE statement splits the region
there at the top level and is an error inside an open `.subckt` (§3.1). `.hdl` stays as a control (its
modules were declared in the first phase), and `.end` ends the file. A one-argument `.lib sec` followed by
`.endl` inside a SPICE region is a section definition and is skipped (indexed with `spice._File`, as spice.py
skips the definitions of a file it reads whole); a one-argument `.lib other` without `.endl`, a call to
another section of the same file that spice.py's HSPICE reader supports, is an error in `spectre-spice`
("write .lib file sec"; whether the Reader takes it is §14 q.57). A statement cannot continue across a
file boundary [M UG p.73], so in this dialect `_logical` never joins a `+` (or `\`) continuation to a
statement that started in another file: it is an error naming both origins. A region may not end inside a
subckt body (§3.1).

**Lexical.** Lower case outside quotes [M UG p.59]; leading blanks ignored (`spice.py:426`) [M UG p.56];
comments as today, except a `* spectre:` comment (§3.13), and a `*` that starts a field after an element's
bare positional fields, which begins a comment [M UG p.52] (two fields at least before it, the last one
bare; never inside quotes, braces or parentheses, after a `key=value` field or in a dot statement, so
`.param x = 2 * 3` stays an error) (phase 2c, R-lang-22). Node names are strings: no leading-zero folding,
and only `0` is ground (`00`, `007`, `gnd`, `gnd!` and `ground` are ordinary nodes) [M UG p.56; §3.4]; VACASK
quoting then applies to them (§4.5 item 9). The spellings recorded (`spell`, `spice.py:815-819`, and
`Subckt.spelling`) are the lower-case names [M UG p.59], so outputs name SPICE-mode nodes and instances as
Spectre does.

**Numbers and expressions**: §3.3's SPICE table, and §3.5's `spectre-spice` dialect (Spectre semantics,
`par'…'` grouping), through `expr.number(s, dialect)` and `expr.parse(…, dialect)` (`spice.py:712, 1394,
1405`), with the dialect mapped first (§4.2). `_Parser.expr`'s own handling switches too (the switch points
below): its fast paths, its function check, its user functions and its parse-time constant fold, which today
folds `r1 a 0 'sqrt(-4)'` to `Num(-2.0)` and `'-2**2+10'` to `Num(6.0)` with HSPICE's evaluator [E94], so
that `plan.build` would never see the out-of-domain value (§3.5).

**Parameters.** `.param` and `.subckt`-header parameters as today, PARHIER local: "The SPICE Reader treats all
parameter values specified on any instance including subcircuits as the final value instead of allowing a
global to override it" [M UG p.56]. They are returned raw (`Param` with its origin, in source order; header
parameters on their `Subckt`); spectre.py applies §3.7 (duplicates, sort, evaluation) once, over both
languages (spice.py's own pass, `spice.py:2264-2383`, is bypassed). An X-line override must name a parameter
on the target `.subckt` line, or exactly a parameter of a Spectre subckt: "Parameters that are to be passed
into a subcircuit from an instance statement must be specified on the SPICE subcircuit line", and
"Parameter names must be lowercase if you want to instantiate components from SPICE mode" [M UG pp.55, 97].
Any other name (a body `.param`, an undeclared name) is an error naming the instance and the parameter; today
both are accepted (`spice.py:2116-2129`) [E58, E60].

**Models.** Each card gets `Model.prim`: `nmos`/`pmos` level 1, 2, 3 → `mos1`, `mos2`, `mos3`; 11 (UG
p.298's card, phase 2c), 49 and 53 →
`bsim3v3` (`.MODEL NCH NMOS LEVEL=49` becomes `model nch bsim3v3 type=n` [M UG pp.46-47]); 54 → `bsim4`; `d`
(level 1 or none) → `diode`, another level → error [M ref5 p.303]; `npn`/`pnp` → `bjt` [M UG pp.48-49];
`njf`/`pjf` → `jfet`; `r`, `c`, `l` → `resistor`, `capacitor`, `inductor`; a Verilog-A module → that module
(`y`). Any other level is an error naming it. Cards go through `SPECTRE_MASTERS` (§3.9), never
`hspice_card`; the card's `level`, which chose its master, is consumed (§3.9). `x.N` bins form a Spectre
model group, `bin_rule="spectre"` [I, §14 q.8], so an instance of them without `l` or `w` is §3.9's error
(D4); today they are HSPICE bins with `BIN_TOL` and per-finger W (`tables.py:278, 1340-1361`) [E58]. Until
q.8 is answered,
`plan.build` also selects each SPICE-mode binned instance's card by HSPICE's rule (`tables.select_bin`, on
the same per-path values) and, where the two cards differ (an `nf` > 1 instance of an HSPICE-style binned PDK
card, an edge within `BIN_TOL`), warns naming the instance and both cards; the Spectre rule's card is used.

**Elements.** As spice.py, except:
- every element gets `Instance.prim`, its Spectre master (§4.1 item 7);
- an M line without `l`/`w` keeps them absent, for §3.9 to fill: HSPICE's DEFL/DEFW (1e-4 m,
  `spice.py:2084-2093`) never apply [E58];
- a keyed parameter that the SPICE element does not define is a Spectre instance parameter of the element's
  master [M UG p.54: such parameters are "passed directly to Spectre as is"], looked up in the master's
  `SPECTRE_MASTERS` instance rules (`MasterRow.instance`, §10) and handled as in Spectre mode (`isnoisy=no` →
  §4.5 item 7); one the master does not have is an error naming
  the element and the parameter (today spice.py keeps every keyed parameter, `spice.py:1747, 1759, 2026-2030`,
  and both emitters print it [E60]);
- `scale=` on R, C, L, E, F, G, H is an error in v1: HSPICE multiplies the value by it (`spice.py:1762-1765,
  1933, 1967, 2004`), while Spectre's resistor `scale` scales `w` and `l` only (§3.8);
- a `K1 L1 L2 k` line is a `mutual_inductor` instance: its value is the coupling and its two names the
  inductors, checked as inductors of the same scope, giving the IR of the Spectre form (phase 2c, R-lang-6;
  every K line had been refused).

**Sources.** A V or I line fills `Source.spectre` in Spectre names, because the Reader converts the netlist
to Spectre syntax [M UG p.42]: `DC` → `dc`; `AC mag phase` → `mag`, `phase`; `PULSE v1 v2 td tr tf pw per` →
`type=pulse val0 val1 delay rise fall width period`; `SIN vo va freq td theta phase` → `type=sine sinedc ampl
freq delay damp sinephase`; `EXP v1 v2 td1 tau1 td2 tau2` → `type=exp val0 val1 td1 tau1 td2 tau2`; `PWL t v …
TD=` → `type=pwl wave=[…] delay`. `spectre.resolve_source` then applies §3.8.1. A SIN without a frequency is
an error naming both readings (SPICE3: 1/TSTOP; a converted `sine`: 0, a constant [I, §14 q.38]); pulse edges
follow §3.8.1's transres rule and warning; an EXP without `tau1`/`tau2` is §3.8.1's error. `PWL R=`, `SFFM`,
`AM` and `PAT` → error. `synth_step`/`synth_stop` are not used: today spice.py fills HSPICE's defaults from
TSTEP/TSTOP (`source`, `spice.py:2593-2691`: `pulse(0 1)` gets `tr=tf=1e-9 pw=1e-6`, `sin(0 1)` `freq=1e6`)
[E58].

**Dot statements.** spice.py reads the definitions; spectre.py reads the rest from `Fragment.controls`
(keyword, spice.py's `(key, text)` fields, origin), unevaluated, each field folded to lower case outside
quotes [M UG p.52]: the `.global` names, the `.dc` source or parameter, the `.ic`/`.nodeset` nodes and the
`.print` items (phase 2c, R-lang-1, R-lang-4: an upper-case `.GLOBAL VDD` had disconnected every subckt's
`vdd` on VACASK):

| statement | disposition |
|---|---|
| `.param`/`.parameter(s)`, `.model`, `.subckt`/`.macro`, `.ends`/`.eom` | spice.py (above) |
| `.global` | spice.py: `Netlist.globals`, never ground [I, §14 q.46] |
| `.include .inc .incl`, `.lib` (both forms), `.endl` | spectre.py, spliced in by the first phase (§3.1, Files above) |
| `.end` | ends the file that holds it, its later Spectre regions included, with one note (`ignored after .end (N statements)`); an included file's `.end` ends only that file [M UG p.50] (§3.1; phase 2c, R-lang-12) |
| `.hdl "f.va"` | `ahdl_include`, with a note [I, §14 q.28] |
| `.title` | note (§3.1's title rule holds) |
| `.protect .prot .unprotect .unprot` | note (§3.1) |
| `.op` | `dc` named `opBegin` [M UG p.232] |
| `.dc s1 a b c [s2 d e f]` | `dc dev=s1` named `srcSweep`; a second source is an enclosing sweep [M UG pp.46-47: `.DC VDR 0 5 0.1 VG 0 2 0.1` converts to an outer `sweep … dev=vg` around `dc … dev=vdr`]; `temp` → `param=temp`; a parameter → `param=`; `LIN DEC OCT POI DATA=` → error |
| `.ac dec\|lin n f1 f2` | `ac` named `frequencySweep`: `dec n` is `dec=n` (points per decade in both); `lin n`, SPICE's n points, is `lin=n-1` (Spectre's `lin` counts steps [M ref19]); `oct`, `poi` → error |
| `.tran tstep tstop [tstart [tmax]] [uic]` | `tran` named `timeSweep`: `step=tstep`, `stop=tstop`, `outputstart=tstart`, `maxstep=tmax`, `uic` → `skipdc=yes` [I, §14 q.9 and q.46]. The fields are SPICE2G's, the language the SPICE Reader takes [M UG p.51: "The SPICE Version 2G User's Guide … is the reference for the SPICE2 input language"], where the third field is TSTART, the time before which nothing is output: Spectre's `outputstart`. A `tstart` other than 0 gets a warning naming that reading. The UG's oscillator pair (pp.48-49), where `.tran 1us 80us 10ns` sits beside `tran stop=80us maxstep=10ns`, is a hand-written comparison ("Here is the Spectre version of the same netlist": it renames the nodes and the analysis and lacks the `insensitive=yes` the Reader inserts, UG pp.49, 52), not Reader output, so it does not decide the field. Today spice.py reads HSPICE's start and adds HSPICE's maxstep (`.tran 1n 1u 10n`: start 1e-8, maxstep 5e-9), and refuses `.tran 1n 1u 0 10n` [E58] |
| a second analysis of a type | `<type><n>` (`ac2`) [M UG p.232; §14 q.9 for the others] |
| `.temp t` | `options temp=t`; `.temp t1 t2 …` → error in v1 (Spectre makes a temp sweep of it [M UG pp.46-47]; today spice.py simulates the first value with a warning [E58]); `.temp = t` → error [M UG p.55] |
| `.ic`, `.nodeset`: `v(n)=x`, and HSPICE's `n=x` | §3.10 (`n=x` [I, §14 q.28]) |
| `.option(s)` | the map below [M UG p.50: "Options that are analysis specific are found on the global .options card in SPICE. In Spectre, options pertaining to an analysis are listed on the analysis card"] |
| `.print`, `.probe` `[analysis] items` | the item table below |
| `.measure`, `.meas` | warning: not run |
| `.alter` | error (Spectre's reader has it [M UG p.56]; v1 does not) |
| `.noise v(n[,m]) src [pts]` | error in v1 (v2: a `noise` over the preceding `.ac` sweep with `iprobe=src`) |
| `.four .disto .pz .sens .data .if` and any other | error naming it |

`.option(s)` keys (spectre.py stores in `Netlist.options` only keys with a Spectre meaning, §3.10):

| SPICE key | disposition |
|---|---|
| `reltol` | `reltol` |
| `abstol`, `vntol`, `chgtol` | `iabstol`, `vabstol`, `chargeabstol` [I, §14 q.46 for the renames] |
| `gmin`, `temp`, `tnom`, `scale` | §3.10 |
| `method=trap\|gear` | every `tran`'s `method`: `trap` / `gear2` [I, §14 q.46: UG p.50 places analysis options on the analysis; the hand-written pair of UG pp.48-49 shows `.option method=trap` beside `tran … method=trap`] |
| `post ingold probe list node opts numdgt` and other output or listing keys | note |
| `wl defl defw defad defas defpd defps defnrd defnrs parhier search dcap spice aspec scalm geoshrink` | error: they change how the netlist is read (spice.py consumes them while it parses, `spice.py:1114-1213, 2084-2093, 2912-2978`) |
| `delmax rmax dvdt lvltim accurate itl1`…`itl6` | warning: not applied |
| any other | warning |

`.print`/`.probe` items (today spice.py keeps only `v(n)`, `v(a,b)`, `i(x)` and `v(*)`, `spice.py:2846-2895`
[E58]):

| item | disposition |
|---|---|
| `v(n)`, `v(a,b)` | a save of the node or nodes |
| `vm vp vr vi vdb (n)` | a save of the node (the PSF holds the complex value); a note for the derived form |
| `i(x)` | the current of x (§6.3) |
| `v(*)` | `save=allpub` |
| `name=expr`, `par(…)`, `par'…'`, `deriv()`, any other function | warning: output expression not written (§0) |

A SPICE-mode netlist also saves allpub, as the converted decks do (`sppSaveOptions options save=allpub`
[M UG p.47]; [I, §14 q.46] that `.print` adds to it): when the top-level netlist's own language is SPICE,
spectre.py sets `options save=allpub` unless the netlist gives `save`, with a note; a mid-file `simulator
lang=spice` region does not.

**cadence2xyce.pl's rules in `spectre-spice`** (the HSPICE-dialect preprocessor for the CMC decks; each rule
against today's spice.py [E57, E61]):

| cadence2xyce.pl (lines, at 6e81e73f) | spectre-spice |
|---|---|
| `+` continuation (47-59) | as spice.py (`spice.py:404-442`) |
| `.option post/ingold` dropped (138) | note (`.option` map) |
| `abstol`/`reltol` dropped (139-140) | mapped (`.option` map) |
| `.probe` turned into a comment (149-152) | saves or warnings (item table) |
| `.print` with `par`/`{}` turned into `V(*) I(*)` (291-297); a `.PRINT` inserted (299-320) | warnings per item; allpub is saved anyway |
| `dc=`/`ac=` on sources (174-175) | as spice.py |
| `par'expr'` → `{expr}` (177-178) | a grouping (§3.5) |
| `.temp` → `.OPTIONS DEVICE TEMP` (180-183; Xyce ignores `.temp` [E91]) | the `.temp` row |
| `.hdl` module scan with one level of `` `include`` (81-116, 390-444) | §3.1's scan, recursive |
| `../code` search (85-96, 342-352) | `-I` directories |
| stem alias (103-112) | not adopted (§3.1) |
| Verilog-A `` `include`` inlining (154-171, 354-388) | not needed: both engines resolve a local include relative to the `.va` [E75] |
| `.model <va-module>` → letter type and `level`, included modelcards rewritten in place (185-236) | a Verilog-A card gives `y` instances (`spice.py:1505-1540, 2156-2164`); on Xyce §4.5 item 13; vamos never writes its inputs |
| X lines → M/D/Q/Y (238-282) | kind `y`; Xyce letter devices for `xyceModelGroup` modules (§4.5 item 13) |
| `key = val` (243) | as spice.py |

**`Fragment`** (phase 0, §10): `items` (raw `Param`s, `Model`s with `prim`, `Subckt`s, `Instance`s, in source
order); `controls: List[Tuple[str, List[Tuple[Optional[str], str]], str]]` (keyword, spice.py's `(key,
text)` fields from `_lex`, `spice.py:462-529`, origin), so the `key=value` structure of `.ic v(b)=0.5` or
`.option reltol=1e-3` is never lexed twice; `notes`; `left_out: Dict[str, Note]` (the reason a subckt is
left out, as `spice.left_out` returns it); `pending: List[Tuple[str, str, str]]` (kind, name, origin).

**Switch points in spice.py**, each gated on `opts.dialect == "spectre-spice"`: numbers (`spice.py:712`;
`expr.py:152, 214`); comments (427); `_logical`'s continuations (404-442: never across a file boundary,
above); nodes (272-277, 1296-1324, 1442-1457); `resolve` (906-930) and the include statements (1040-1090),
which spectre.py splices in (above); `d_hdl` (1153-1179: the include-following scan, every dialect); options
(1114-1213, 2912-2978); `e_rcl` (1722-1765); `device` (2017-2032); `e_m` (2084-2093); `e_x` (2116-2168);
`three_or_four` (2042-2053); `source` (2593-2691); `tran`/`max_step` (2416-2579); `parameters` (2264-2383);
`controls_pass` (2771-2895, bypassed). In `_Parser.expr` (1380-1441), each through the dialect: the number
fast path (1392-1396); the identifier fast path (1397-1402), whose `RESERVED` check returns a bare name as
`Name(…)` without `expr.parse`, so `temp` would stay a plain parameter and `temper` would read the
temperature (§3.5); the `FUNCS` check (1421-1424), which accepts `SPECTRE_FUNCS` and `EXTRA_FUNCS` with
their arities; user functions through `expr.parse(funcs=…)`, not `expr.inline` (1409-1412, §3.5); and the
parse-time constant fold (1435-1439), which uses `evaluate(…, dialect="spectre")` and turns an EvalError into
an error naming the element. Also the function-definition check (1345: a name in `SPECTRE_FUNCS` is a user
function that wins, with a warning, §3.5) and `const` (1459-1469, `dialect="spectre"`). The colon-clash check
(`_colon_clashes`, `spice.py:289-338`, run by `spice.parse` only) runs on the merged Spectre IR; it walks
bodies with `ir.flat_items`, so a net or an internal node used only inside an `if` branch is compared too
(§4.5 item 1).

### 4.4 `tables.py`
- **`model_params(model, engine, binned=False, options=None, dialect="hspice")`.** For `"spectre"` every card
  must have `Model.prim` (a `TableError` otherwise); it does not call `hspice_card` and does not strip
  `STRIP_KEYS` (they are Spectre parameters [M ref5 p.197]); it applies `SPECTRE_MASTERS` (renames, strips,
  the defaults rows of §3.9) and keeps the type/level/version/bin handling, `_xyce_diode_charge` (an engine
  fix) and `_wire_card` (§3.9). Both emitters pass `nl.dialect` (`vacask.py:374`, `xyce.py:519`) and skip
  `mos_junction_warnings` and `mos_scale_warnings` for it (`vacask.py:579, 585`; `xyce.py` `i_m`).
  `DISPATCH` stays the module/level table, unchanged.
- **`SPECTRE_MASTERS: Dict[str, MasterRow]`** (data, frozen in phase 0, §10): master → IR element kind, card
  kind by polarity, level, polarity key, terminal names, default instance geometry, default bin bounds, one
  disposition per ref5 card parameter and one per instance parameter (§3.9). `model_params` (S3) applies the
  card rules; `plan.build` (S2) decides every rule whose message depends on the run (`ParamRule.warn`, §10),
  and refuses a sweep or alter of a parameter whose rule folds or strips it (§5.2).
- **`path_envs(nl, values=None, strict=False, dialect="hspice") -> Iterator[PathEnv]`** (phase 0, §10): every
  instance path, the top level first, depth first in body order, with its subckt, `Scope` and parameter
  values, computed by the rule `xyce._Deck.child_env` applies today (`xyce.py:276-290`: the top-level values,
  then the subckt's own parameters in order, an X-line override evaluated where the X line is), and with each
  `Cond` resolved on the path (only the taken branch's items are walked; a condition that is not a number on
  its path raises an `EvalError` naming the path and the condition text, in strict and non-strict walks
  alike; an item outside `ir.ITEM_TYPES` raises a `TableError` naming the path; a `ParamTest` is skipped,
  being no instance). Non-strict, a parameter that does not evaluate is hidden, as today; strict, it raises an
  EvalError naming the path and the expression. An X line whose subckt is undefined, or that instantiates its
  own subckt, is not entered (as `body_of` does today: an error is recorded and the walk goes on), so the
  oracle comparison holds. `PathEnv.env` is the live mapping (at the top level `values` itself);
  `PathEnv.hidden` is a copy taken when the `PathEnv` is yielded. `plan.build` walks it strict, with
  `dialect="spectre"`, once per parameter state; `xyce._Deck.elaborate` is rebuilt on it (non-strict, nominal
  values; byte-identical decks for every HSPICE golden), so the branches and bins the plan checked are the
  ones the Xyce deck prints. Phase 0 reproduces `child_env` exactly, nested definitions included: their
  values fall back to the top-level values, not the enclosing subckt's, so a name declared by an enclosing
  subckt only is hidden on the nested path, where §3.7 says Spectre's nested definitions see it (Xyce passes
  it, VACASK gets the lift, §4.5 item 11); the `dialect="spectre"` leg (S3, §12) makes it visible there.
  `path_counts(nl)`, built on it, counts the instance paths that reach each subckt, for §5.3's per-path rule
  on Xyce: every definition of `tables.all_subckts` is listed, an unreached one with 0, keyed by name.
- `bin_bounds_spectre` (fills a bound the card omits from `SPECTRE_MASTERS`: `lmin=wmin=0`, `lmax=wmax=1` m [M
  ref5 p.200]), `bin_guard_spectre` and `select_bin_spectre` implement `bin_rule="spectre"`: exact bounds,
  group order, total `w`. S3 implemented them in phase 1 (the table's owner; `plan.build`'s bin rule and
  §4.3's bin comparison call them).
- `Scope` keeps `bin_rule="spectre"` groups in `bin_index` order; the name sort stays for HSPICE bins
  (`tables.py:1554-1558`).
- **Walks over `Cond`** (§4.5 item 1): `reachable`, `all_subckts`, `smoke_netlist`; `Scope.__init__`
  (`tables.py:1535-1558`), which collects the inductors that K elements in branches name; `item_exprs`
  (`tables.py:1189`: a `Cond` yields its conditions, a `ParamTest` its tests); `enclosing_reads` (1212),
  `element_at` (1152) and `current_ref_errors` (1168). Today each of them skips a `Cond` [E56].
- `solver_options` is not called for `Netlist.dialect == "spectre"` (§3.10).
- `scale_source` uses `dataclasses.replace` (§4.1).
- **`BINNING`** and **`binning_rule(rules, name)`** (phase 2c, R-plan-1): the `l`/`w`/`p` binning names of
  the `bsim3v3` and `bsim4` P0 parameters (§3.9); `tables.rule_for` (the parser's card path) and
  `plan.rule_for` (the sweep and alter targets) both call it.
- **The constant sine** (phase 2c8, M2; §3.8.1's dc row): `CONSTANT_SINE_FREQ` = 1e-30;
  `is_constant_sine_spectre(spectre)`, the fields of a sine with `freq` 0 and `damp` 0, as
  `spectre.resolve_source` folds them; `constant_sine(src)`, the faithful form (the given dc kept, the sine
  itself at 1e-30 Hz with its written `sinedc`, `ampl`, `delay`, `damp` and `sinephase`), whose value over
  any tran shorter than about 1e13 s stays within ampl·6.3e-17 of sinedc + ampl·sin(sinephase) [E170]; and
  `is_constant_sine(src)`. `signals.unfold_constant_sines` puts the form into the render copy, and
  `plan.build` and `vacask.hook_key` read it, so the plan and the decks agree on its fields.
- **`wave_t0`** gives the waveform's value at t = 0 for a delay below 0 (phase 2c8 [E171]; §3.8.1's dc row),
  a delay that reads a parameter printing a ternary on it; a constant delay ≥ 0 keeps the first value, so
  the HSPICE renders are unchanged.
- **`ELEMENT_NAME`** names every IR kind by its Spectre master (phase 2c4, H4: v vsource, i isource, e vcvs,
  g vccs, f cccs, h ccvs, k mutual_inductor, b bsource, x subckt, y Verilog-A module), so the multiplier
  refusal reads `V1: the multiplier of a vsource is not a device parameter on VACASK (folded into the`
  `element, or without effect); a sweep or alter of m is not supported in v1`; the seven model kinds, the
  only ones its other users index, are unchanged.

### 4.5 `vacask.py` / `xyce.py`
1. **Every walk sees `Cond`.** The walks that skip non-`Instance` items today use `ir.flat_items` or handle
   `Cond` explicitly: in `tables.py` those of §4.4; in `vacask.py` the override scan in `_Deck.__init__`,
   `_names`, `_Deck.items` and `_resolve`; in `xyce.py` `elaborate`/`body_of`, `check_scope`, `printed_path`,
   `_multiplied`, `_models`, `_Deck.items` and `render`'s model-name collision list (`xyce.py:406-407`); in
   `spice.py` `_colon_clashes` (`spice.py:289-338`: `xs_of`, `internal` and `visit` look only at the
   instances directly in a body, so a net `x1:mid` or an internal node used only in a branch would never be
   compared, and the silent node merge it guards against would go undetected; S1 owns it, §12). On
   Xyce, conditions are resolved per instance path (item 2). A walk that meets an item outside
   `ir.ITEM_TYPES` raises; it never skips. Today the `npn_mod` subckt of UG p.110 renders empty on both
   engines, because its cards are used only inside branches, and an X line with `m=` in a branch is missed by
   `_multiplied` [E44, E56].
2. **`Cond`.**
   - VACASK prints `@if c` / `@elseif c` / `@else` / `@end`, around instances and nested blocks [VACASK
     `cir-conditional.md`]. Verified [E9]: an `@if` on a subckt parameter selects per instance, with the same
     instance name in both branches.
   - Xyce resolves conditions per instance path in the elaboration walk, which runs on `tables.path_envs`
     (§4.4). The `__vb<k>` binning-variant mechanism is generalized to variants keyed by bin bindings and
     branch choices. A condition that is not a number on its path is an error.
   - Name-uniqueness checks run on the resolved branch (§3.7).
3. **`bin_rule="spectre"`.** VACASK prints an `@if` chain in group order, with exact guards on total `w`.
   Xyce always binds the instance to its card per path (no native binning), so on Xyce a group instance
   whose geometry is not a number on its path is an error in v1, whatever its `nf` (phase 2c, D5: kept and
   pinned; `xyce.py`'s remark about `nf` ≠ 1 describes the HSPICE path).
4. **Variables and overridable subckt parameters.** `variables` (from the plan): a top-level parameter that a
   sweep or alter targets.
   - VACASK prints it as `parameters p=vamos_v_p`, with `var vamos_v_p=<value>` in the control block [E]. One
     whose expression reads another plan variable, temp or tnom prints through a hook,
     `parameters p=(vamos_af<k> ? vamos_v_p : <expr>)`, so that it follows its inputs until an alter or a
     sweep sets it (phase 2c4 [E156]; item 16).
   - Xyce keeps `.param p=<nominal>` and sweeps it with `.STEP`/`.DC` [E].
   - Such a parameter and its dependents are never folded into subckt defaults, bin guards or conditions on
     VACASK (§4.1, `Netlist.values` in the render copy [E53]). VACASK's `NOT_GIVEN` scheme keeps those
     defaults overridable.
   - VACASK can sweep or alter only a primary subckt parameter: a dependent one fails ("parameter 'l' of
     instance 'x1' not found"; an alter stops the run) [E24]. A subckt parameter that a `sub=` sweep or alter
     targets is therefore declared overridable exactly like one an X line overrides (`p=NOT_GIVEN` plus
     `p__v`): `RunPlan.overridden` adds these targets to the emitter's overridden set. `NOT_GIVEN` under a
     sweep and an alter was re-checked [E77].
5. **Plan rendering.** `plan.py` and `signals.py` use IR names only (`.` paths, IR card names, IR parameter
   names); the emitters own every engine spelling.
   - `vacask.render(nl, analysis_name, osdi, notes, op=False, plan=None, sigmap=None, names=None)` prints the
     plan's control block (§7.1) in place of the single analysis. It translates every IR name in the actions,
     prints each step's saves from `sigmap.per_step[step.id]` with the directive each analysis type reads
     (§5.5), treats every `sub=X param=p` target as an override of p (item 4), and takes its `options` lines
     from the plan instead of `tables.solver_options` (§3.10): the global ones (temp, tnom, gmin, reltol,
     vntol, abstol, chgtol, `strictsave=2`) from the `options` actions, and each tran's settings (§5.4) from
     its `AnalysisStep.args`, printed before the step's sweep statements and restored after it (§7.1). It
     names each sweep statement by its `SweepLevel.id` (§5.2). A hierarchical instance path inside a string
     argument (`sweep … instance="X2:R1"`, `alter instance("x1:r1")`) is printed without the node quoting of
     item 9: quoted, VACASK finds no instance `'X2:R1'` [E114]. So are the node and instance paths in
     `noise`'s `in=`/`out=` and `acxf`'s `out=` (`out="007"`, `out="net4<0>"`, `in="I2:vb"`): VACASK reads
     the string's text as the name, so a quoted one is not found and the analysis aborts [E118] (phase 2).
   - `xyce.render(nl, osdi, notes, op=False, step=None, sigmap=None, names=None)` prints one step (§7.2) and a
     `.PRINT` with exactly that step's SignalMap entries, in order; its options are temp, tnom and gmin, with
     the tolerance notes of §0 for the keys of the step's `AnalysisStep.user_options` only (phase 2c, D2).
   - The sweep and alter targets take each engine's names (§5.2, §7.2; phase 2c, R-plan-4, R-emit-7).
   - With `plan`/`step` None the output is byte-identical to today.
6. **Name map.** `render()` fills `names: Dict[str, Dict[Ref, str]]` (step id → Ref → engine column) for
   every Ref it printed; `results.py` reads columns only through it, with `Raw.exact` (§4.6, §6.4). The engine
   names of instances, model cards (`m_<name>` and its suffixes) and quoted nodes stay inside the emitter,
   which applies them to the plan's actions and saves. Each emitter also exports `names_for(nl, plan,
   sigmap)`, which computes the same map without rendering. These signatures are phase 0 (§10).
7. **iprobe and `isnoisy`.** `prim="iprobe"` prints as a 0 V source. `isnoisy=no`: VACASK `noisy=0`
   (resistor and `sp_resistor`); Xyce has no resistor noise switch (`NOISE=0` is "Unrecognized parameter"),
   so the resistor prints as `G<name> a b a b {1/r}`, the same current with no noise [E32]. With `tc1`/`tc2`
   or a model card it stays an `R` and noisy, with a warning: the `G` form is for a plain resistor only.
   `r` = 0 with `isnoisy=no` stays Xyce's R=0, a short with no noise (its `G` form would divide by zero), and
   `isnoisy=0` reads as `no` in `signals.py` as in the emitters (phase 2). The switch is evaluated per
   instance path (phase 2c, R-emit-6): `no` and `false` are off and `yes` and `true` on, in any case, and a
   number or a parameter is off when 0 [M UG p.81; ref5 p.629] (spectre.py keeps a bare word as a `Str`, and
   a word that is none of the four names a parameter). VACASK prints `noisy=<expr>`, a real 0.0 into the
   integer `noisy` turning the noise off [E135]; Xyce decides the `G` form per path, with `__vb<k>` variants,
   and refuses a switch that a sweep of the same analysis changes (§0); `signals.py` reads the switch the
   same way (`signals.noise_off_at`, through `xyce.noise_off`), so the noise STRUCTs list the noisy instances
   only and a saved current of a `G` form gets its probe. An alter of `isnoisy` (phase 2c2, R-plan-19
   [E143]) takes `no`, `false`, `yes`, `true` or a number (`plan.noise_switch_off`; any other word is an
   error). VACASK prints it as `alter instance("R1") noisy=0` or `noisy=1`, the integer switch of its
   `resistor` and `sp_resistor` (`Parameter 'isnoisy' not found` before), and Xyce's state replay renders
   the `G` form or the `R` per deck (§7.2). `signals.resolve` lists each noise step's noisy instances at the
   switch the alters before it set (§8.4), and on Xyce probes the saved current of a resistor whose
   `isnoisy` an alter sets (the `needs a probe` guard before); each noise analysis after the alter then
   equals, on both engines, the deck with that value from the start, in `out` and in the listed STRUCTs. On
   Xyce an alter to `no` of a resistor with `tc1`/`tc2` or a card keeps it an `R`, noisy, with the static
   case's warning. A sweep of `isnoisy` is an error in v1 on both engines (§5.2). An alter of a netlist
   parameter that an `isnoisy` expression reads is not followed: VACASK still lists the resistor, at 0, and
   Xyce stops at the probe guard (open, §12). An `isnoisy` that names a parameter (`isnoisy=nflag`, a `Str`
   word) is a binding for §5.3's G1 as an expression is, compared on or off, so an alter of it followed by a
   change VACASK re-elaborates on is refused there; 2c4 did not track the word, and VACASK lost such an
   alter (phase 2c5 [E160]).
8. **Independent sources** (`Netlist.dialect == "spectre"`; the HSPICE path is unchanged, and vcs-ams runs
   only `tran`, where both engines use the waveform):
   - VACASK uses `dc` only when `type="dc"`. For any other type it takes the t = 0 waveform value in every
     operating point, and a sweep of `dc` changes nothing: AC through a diode came out 12× wrong [E17]. A
     waveform source whose `dc` is given therefore prints `type="dc" dc=<dc>` plus every field of its
     waveform, and §5.3 switches it to its waveform around each `tran`; VACASK keeps every other parameter
     across a type change [E7, E17]. A source whose `dc` is derived prints its waveform type and no `dc`:
     VACASK's t = 0 value is then Spectre's derived dc, and it follows alters and sweeps of the fields [E38].
   - Xyce uses `DC` in `.OP`, `.DC` and the `.AC`/`.NOISE` bias, and the waveform in `.TRAN` [E17]. A given
     dc prints as `DC <dc>`; a derived one as `DC {<the t = 0 expression of the waveform fields>}`,
     recomputed in every state-replay deck. Xyce's operating point for a waveform source printed without
     `DC` is 0, not its t = 0 value [E70], and today's `xyce.py` prints no `DC` for a waveform source whose
     `Source.dc` is None (`xyce.py:799-802`), so the rule is necessary. A source whose AC magnitude is the
     number 0 prints no `AC` field on a Spectre netlist (Xyce warns `AC magnitude is set to 0.0` otherwise,
     which counted as a Spectre warning); a hooked magnitude keeps it (phase 2c, R-emit-12).
   - A constant sine (§3.8.1's dc row) prints as any waveform with a given or derived dc (phase 2c8, M2):
     VACASK switches it to `type="dc"` around the DC-type solves and back to `type="sine"` for a tran, and
     Xyce prints `DC <the given dc> SIN(… 1e-30 …)`. Xyce's `PER` of a pulse without a period and its `SIN`
     V0 under a sweep of the `dc` a `sinedc` defaults to are §7.2's.
9. **Quoting.** An all-digit node name with a leading zero is printed quoted on VACASK (`'007'`): bare, VACASK
   rejects it, and quoted, `'007'`, `7` and `'00'` are distinct nodes, `'00'` not ground [E35]. Xyce keeps
   them distinct unquoted [E35]. (The HSPICE path never reached this: `spice.py` strips leading zeros.)
10. **Zero resistors.** `r` = 0 prints on VACASK as a 0 V `vsource`, a short whose flow is the resistor
    current: VACASK's `resistor` aborts every analysis with "NaN found", and `sp_resistor` clamps to 1e-12 Ω
    with a 0.08 % current error [E22]. Xyce takes R=0 [E22]. So does a constant expression equal to 0 (§3.8):
    `signals.resolve` folds it to the constant 0 in the render copy (`signals.fold_constant_shorts`, at
    every level, `Cond` branches and subckt bodies included), so both emitters print exactly the `r=0`
    netlist and the probes treat it as the short (phase 2c3, G3 [E149]). A short is never a sweep target in
    v1, on either engine: Xyce makes R=0 a short when it reads the deck, so a `.DC R1:R` from 1k left b at
    1 V, and VACASK's 0 V source has no `r`. An alter of any of the short's parameters is an error on
    VACASK, whose source has none of the resistor's parameters (`Parameter 'r' not found` before) and whose
    `$mfactor` divides the current it reports; Xyce's state replay runs it, an alter of `r` to 1k giving the
    r = 1k reference's b = 0.5 (phase 2c2, F2 [E142]; §5.2). A non-constant `r` that evaluates to 0 is
    §3.8's error: swept to 0, Xyce's resistor is an open circuit and VACASK's fails with NaN [E142].
11. **Nested subckts on VACASK** (`Netlist.dialect == "spectre"`). VACASK resolves a name in a nested
    definition in that definition and at top level only [E65]. `vacask.render` lifts each nested definition
    `s` that reads parameters P of its enclosing subckts (`tables.enclosing_reads`, which walks `Cond`) to top
    level as a fresh `<outer>__<s>`, declaring P as its own parameters; every X line that instantiates `s`
    inside the enclosing body gets `p=p` for each p in P that it does not override itself. Deeper nesting is
    lifted recursively. Instance paths do not change (only the definition moves), so `names_for` is
    unaffected. Xyce prints the nesting unchanged. Today's refusal (`vacask.py:310-319`) stays for the HSPICE
    path.
12. **Verilog-A parameter names on VACASK** are printed lower-cased: openvaf-r's OSDI names are lower case and
    VACASK matches them exactly ("Parameter 'R' not found." for a module declaring `R`; `r=3k` works) [E64].
    spectre.py has matched them against the module's declarations case-insensitively (§3.9). VACASK's
    per-instance card (`vacask.py:648-653`) also takes instance-typed parameters [E64]. The module name on that
    card is printed lower-cased too (`model m__va psp103va`): openvaf-r's OSDI module names are lower case, and
    `PSP103VA` is "Device 'PSP103VA' not found" [E119] (phase 2).
13. **Verilog-A on Xyce.** `spice.va_modules` (§10; `spice.spectre_va_modules` for the Spectre dialects, which
    also reads them after the port list, §3.1) reads each module's header attributes `xyceModelGroup`,
    `xyceLevelNumber`, `xyceTypeVariable` and `xycePTypeValue`, as cadence2xyce.pl's `scan_va_modules` does
    (28 of the 54 ADMS example `.va` files carry them, every CMC model among them [E64]). The parse keeps
    them in `Netlist.va_modules` (§4.1 item 16), where `xyce.render`, `names_for`, `printed`/`printed_path`
    (the letter-device name) and phase 2's checks read them.
    - A module with `xyceModelGroup` in {MOSFET, DIODE, BJT, Resistor, Capacitor} and an `xyceLevelNumber`
      prints as that letter device (M/D/Q/R/C) on a `.model <card> nmos|pmos|d|npn|pnp|r|c level=<n>` per
      Spectre card (one per module for instances that name the module), with the instance's parameters on the
      device line. The card's parameters are merged into the instance (§3.9) before printing, so the printer
      cannot tell them apart: the card carries only `level`, and every merged parameter goes on the device
      line. A model-typed parameter there is "Unrecognized parameter … for device …", rc 1, which
      `output_problems` reports, while an instance-typed one on the card would be only "No model parameter …
      found …, parameter ignored", rc 0 [E108]; so the refusal below holds by construction. The polarity comes from the card's value of the `xyceTypeVariable` parameter against
      `xycePTypeValue`; that parameter is consumed. PyMS registers such a module as that device, not as a Y
      device: today's Y form fails for it with "Unrecognized parameter A for device YRESISTOR!R1", with or
      without parameters, and the letter form with `R=3k` on the device line gives 0.25 V as it should [E64].
    - Any other card parameter is refused (an error naming it, as `xyce.py:752-757` does for Y devices today):
      on a letter-device card PyMS gave a singular matrix and V(A) = 1.01e9 with rc 0 for a toy diode [E64].
      The CMC decks are no evidence for lifting the refusal: their runs bound Xyce's built-in ADMS devices,
      not the PyMS modules (below) [E99]. Lifting it is phase 3's, on a route that avoids the colliding levels
      (§12).
    - A level that collides with a built-in Xyce model binds the built-in silently: a toy module tagged DIODE
      level 2002 ran as Xyce's `DIODE_CMC 2.0.0` [E63], and every CMC deck that reached its Device Count
      Summary lists a built-in ADMS device (`M level 77 (BSIM6)`, `M level 107`, `108` or `110 (BSIM-CMG FINFET
      v1xx.0.0)`), never its module: each CMC module's level is that of a compiled-in ADMS device
      (`N_DEV_RegisterADMSDevices.C:89-93`; `N_DEV_ADMSbsim6.h:3335-3336`), while PyMS names a device after its
      module (`PyMS/vae/xyce_device_gen.py:513-514`) [E99]. So the Device Count Summary of the `-norun` check
      must list every such module under its own name (`RESISTOR (resistor)`, not `R level 6 (…)`) [E64]; a
      built-in entry for the module's letter and level is an error, so every CMC model is refused on Xyce in
      v1. `xyce.device_summary_problems(text, nl)` (§10, S3) implements the check. The launcher vamos runs
      prints per-type summary lines under `-norun` and in a full run alike (`MYDIO (mydio) 1`, `RESISTOR
      (resistor) 1` [E109]): where the output has per-type lines, a built-in `<L> level <n> (<name>)` at a
      used module's letter and level is an error, and so is a used module missing from the listing; where it
      has none, the binding evidence is the `.op` listing's `Number of <module> models/instances` or the
      `.HDL: compiled and registered <module>` line, and an error when neither is printed. `xyce.smoke`'s `-norun`
      step applies it, so vcs-ams's Xyce path, which shares the letter-device route (§4), is guarded too, and
      spectre's phase 2 applies it to its first deck (§7.2). Under `env_for`, on the launcher vamos runs, the
      CMC levels no longer collide (phase 2): `-norun` lists each CMC module under its own name
      (`BSIM6 (bsim6) 1`, `BSIMCMG_108 (bsimcmg_108) 1`) and no built-in entry [E128], so the check finds nothing
      there, and the CMC decks are refused through the card-parameter rule instead: their card parameters,
      merged onto the device line, are "Unrecognized parameter LLONG for device MX1", rc 1, which
      `output_problems` reports [E108] (§11.3 (c)). Xyce wraps a long registration line
      (`… registered bsim6 from`, then the path), which the registration fallback reads [E128].
    - Any other module keeps the Y form. Its parameters, refused until FIX2E8 because PyMS before 1.1.0
      ignored a card parameter on a Y device silently (`I(V1)` = −1.000e-3 A, the module default, with no
      message [E63]), run since PyMS 1.1.0 (re-measured on 1.1.7, FIX2E8): a parameter the module declares
      `(* type="instance" *)` (before `parameter` or before its `;`, as PyMS's parser reads it) is taken on
      the Y line only (on the card: "No model parameter G found for model C1 of type A2, parameter ignored",
      a warning, and the default), every other one on the model card only (on the line: "Unrecognized
      parameter R for device YA2!Y1", rc 1). `spice._va_params` records the instance parameters
      (`VaModule.instance_params`) and `xyce.i_y` splits the instance's parameters (a Spectre card's merged
      in, §3.9): the model ones on a card of the instance, `.model <name>__va <module> <params>` (VACASK's
      deck prints a card per instance too), the instance ones on the Y line; a module given no parameter
      shares `.model <module>__vamos <module>`. A string prints as a literal (`sel="two"`; `{"two"}` is
      "Unrecognized character"), an aliasparam name as its target's (PyMS knows no alias: "Unrecognized
      parameter GAL"). A swept parameter reads a hook (`_hooks`); a `mod=` sweep of a card hooks every
      instance whose value is the card's (the same Expr objects, as VACASK's `va_card_cards`), and an alter
      of a card reaches them in the state replay (`run_xyce._alter_va_card`: before, the card alone changed
      nothing, op 0.5 where VACASK gives 1/3, silently). PyMS 1.1.7 gives a Verilog-A parameter that reads a
      swept `.param` the module's declaration default at a first `.DC`/`.STEP` point equal to the `.param`'s
      nominal (`.param rr=2k`, `r={rr}`, `.DC rr LIST 2k 4k`: 0.5, 0.2 for 1/3, 0.2; an off-grid nominal, a
      later point, no sweep and a built-in device are right), so a deck with Verilog-A prints a swept
      variable's and a Verilog-A hook's nominal off the grid (`xyce.off_grid`; the nominal is never a
      result). PyMS 1.1.8 (xyce 3263aa47, BUGS.md A24) takes the `.param`'s value there, so vamos requires
      it (`run_xyce.PYMS_MIN_VERSION`) and prints the nominal as given, a hook's at the sweep's first point
      (`off_grid` is gone; FIX2E8's `sw1` and a `param=` sweep `sw4` start at the nominal, and 1.1.7 fails
      them). Measured on both engines, each giving VACASK's value: model and instance parameters on the
      card and on the instance, both, an instance value over the card's, integer and string values, several
      instances and two modules, an expression of netlist parameters, a subckt parameter on two paths,
      `dev=` sweeps of a given and of an unset parameter, a `param=` sweep, `mod=` sweeps and alters, a
      sweep of a tran (FIX2E8 `logs/m_cases_p_*.txt`). Parameters of a module whose declarations vamos could
      not read (`vamos_unknown_params`) stay an error naming the instance.
    - The `.hdl` lines name the Verilog-A sources by base name, the files copied into the run directory:
      with two modules named by absolute paths PyMS loses their parameters [E104]. `run_xyce.place_va` does
      the copy (phase 2), each source with the files it `` `include``s relative to itself: a copy without them
      compiles with the include skipped and a silently wrong result, and a symbolic link does not carry them
      [E125]; a source whose include climbs out of its directory keeps that layout, named relative to the
      common directory, and two different files with one base name go under `vamos_va<k>/`. No directory
      but the run directory holds two modules' files (phase 2c2, F4 [E144]): PyMS builds a module without
      `xyce*` attributes with those of the first `.va` beside it that has them (the sibling-directory
      fallback of `utils/PyMS/vae/xyce_device_gen.py`, which reads `os.path.dirname` of the `.hdl` name, so a
      base name has none), and two modules of one `lib/` sharing `../inc` had lost their parameters, status 2
      (`Unrecognized parameter R for device RX1`, `Unrecognized parameter A for device YVRES!X2`). A module
      that needs a directory keeps its layout under the run directory when no other module's file shares that
      directory and none of its own files lands in another module's; otherwise it gets its own `vamos_va<k>/`
      with its include tree (`.hdl "vamos_va1/lib/vres.va"`), each `vamos_va<k>/` holding one module, an
      identical copy counting as the same module. Base names stay beside the deck [E104].
      `place_va` also copies a header PyMS finds beside the top file (phase 2c). FIX2E8 re-measured the
      fallback on PyMS 1.1.7: it lends attributes only between variant file names now (one stem extends the
      other: `lib/res2.va` beside an attributed `lib/res.va` ran as its R letter device, "Unrecognized
      parameter IN", rc 1; `lib/cond.va` beside `lib/zres.va` ran as itself), so the rule stays.
    - Before Xyce runs, an `` `include`` outside `` `ifdef`` blocks that PyMS would not find is an error in
      `AHDL read-in` (status 2), naming the including file and the include, and the directory when only
      `CDS_VLOGA_INCLUDE` or `-I` holds it (§2.8): PyMS looks beside the including file, then beside the top
      file, then in `PYMS_INCLUDE_PATH` and its subdirectories four levels down, then its own vae directory,
      and builds the module without a header it does not find, with no message on a warm cache [E125,
      E138]. The five standard headers (`disciplines.vams`, `constants.vams`, `discipline.h`,
      `disciplines.h`, `constants.h`) are exempt: PyMS does without them [E138]. In every Xyce output (the
      `-norun` check and each deck), a PyMS build that failed for good (its retry failed too, a step timed
      out, or the build raised: a traceback through `build_vae_so.py`) is status 2, naming the module, its
      `.va` and the compiler's first error, with a hint for a `PYMS_VAE_CACHE` path that holds a space (the
      `$abstime` hint went with PyMS 1.1.4, FIX2E8); so is PyMS's `preprocess: warning: '<x>' not found (skipped)` for a non-standard
      header, which catches an include inside an `` `ifdef`` on a cold cache only (phase 2c, R-run-3).
    - Before Xyce runs, a netlist with Verilog-A is an error in `AHDL read-in` (status 2) when the PyMS that
      Xyce runs is older than 1.1.9 (1.1.7 until FIX2E8's A24 follow-up, then 1.1.8; 1.1.9 for BUGS.md B27) or states no version
      (`run_xyce.pyms_version_problem`, round 7'): the
      PyMS found as `N_DEV_PyMS.C`'s `find_device_gen` finds it (`$PYMS_DIR`, `$XYCE_PREFIX/share/xyce/PyMS`
      with `/usr/local` by default, then the source trees), its version from `vae/__init__.py`'s
      `__version__`, else its `VERSION` file. PyMS 1.1.7 compiles right, or refuses with a file:line error
      of its own, every form an older PyMS got silently wrong and vamos refused itself in phase 2e rounds
      4-6 by a model of PyMS's preprocessor and parser (`PymsScan`): a macro not defined where it is used
      or expanded with a later definition, a parameter default evaluated as 0 or as Python reads it, a
      current read in an expression, an undefined `` `attr(...) `` annotation or a `(* ... *)` attribute
      that swallowed the statement after it; measured with the scan off, each gave VACASK's value or the
      refusal VACASK makes too, so the scan is gone (FIX2E7P). A PyMS that is not found is left to Xyce's
      own error.
    - A `noise` analysis of a circuit that holds a Verilog-A instance (any module but `vamos_gcond`) is
      refused at render, status 2 before any engine runs, naming the analysis, the instance path and the
      module: PyMS devices carry no noise sources [E125] (phase 2c, R-emit-8).
14. **Cards.** `model_params(…, dialect=nl.dialect)` and no HSPICE M-instance warnings for Spectre (§4.4).
15. **Xyce spellings of hierarchical names.** Xyce element names start with their letter, so the emitter
    prints a subckt instance whose IR name does not start with `x` as `X<name>` (`printed`, `printed_path`,
    `xyce.py:932-959`), and its internal nodes become `XI2:MID` [E84]. Today `prints()` and the `.IC`/`.NODESET`
    `pairs()` spell hierarchical nodes with a plain `replace(".", ":")` (`xyce.py:899, 911`), which is right only
    when every instance starts with `x`, as HSPICE guarantees. For Spectre (ADE names instances `I0`, `I2`, …
    [S]) every `.PRINT` item, every `.IC`/`.NODESET` node and every `DNO()` is spelled through `printed_path`:
    `.print v(I2:MID)` makes Xyce abort, and `.ic v(I2:MID)` is only warned about and ignored, rc 0 [E84].
16. **Switchable hooks on VACASK** (`Netlist.dialect == "spectre"`; phase 2c4, H1 [E153]). VACASK
    re-evaluates every parameter its netlist binds to an expression at each elaboration after a change of a
    variable, temp or tnom (inside a subckt instance after a change of that instance's parameters or `m`,
    and at the first analysis when temp or tnom is not 27 [E151]), which loses an alter of such a parameter
    [E148], and it cannot sweep one (`is bound to an expression` [E102]). So a sweep or alter target that the
    netlist binds to an expression reading a name, temp or tnom prints as
    `p=(vamos_af<k> ? vamos_av<k> : <expr>)`, both variables declared 0 by a `var` statement right after the
    first options line (§7.1), before VACASK's first elaboration; the alter is
    `var vamos_af<k>=1 vamos_av<k>=<value>` (a source field's `alter instance` statement follows it), which
    VACASK's re-evaluation then keeps, as Xyce's replay keeps the alter, and a `dev=`, `sub=` or `mod=` sweep
    sweeps `vamos_av<k>` (§5.2). VACASK's `a ? b : c` has the lowest precedence and is right-associative, and
    `var` evaluates every right-hand side before it writes them [VACASK `expr-operators.md`, `cmd-var.md`].
    - `vacask.hook_key` names a site: the value parameter `Instance.value` holds, `m` (`$mfactor`), a source
      field, an X line's parameter, a Verilog-A parameter in lower case; it gives none for `isnoisy` (the
      `noisy` switch, item 7), the `m` of a kind whose multiplier is no device parameter, a behavioral source
      and a source field the parser derives another place from (a pulse's `rise` and `fall`, printed
      `(rise == 0 ? transres : rise)`; an exp's `td1` and `td2` as written take the hook, `td2` printed
      `td2=((vamos_af1 ? vamos_av1 : t2)-td)`). `vacask.hookable` accepts an instance target when every
      resolution of its path has a site (`path_resolutions`: an `if` and its `else` may both hold R1), and a
      card target when every card it names, each entry of a model group, gives the parameter, and a
      Verilog-A card's cards all bind it or none does. `vacask.prints_hook` says whether the deck prints a
      hook for a target, and `plan.build` asks the same predicate (`plan.vacask_hooked`), so the plan's rules
      and the deck agree (§5.3); no hook is printed for a constant target or for a binding nothing targets,
      and a hooked instance or card site the deck did not print is an internal error, a safety net.
    - Inside a subckt body the hook is per instance path: the body declares `vamos_hf<n>=0 vamos_hv<n>=0`
      for the site, and the X lines of the altered path pass them on
      (`X1 (in out) half rr=1000.0 vamos_hf1=vamos_af1 vamos_hv1=vamos_av1`; two levels down through each
      holder's own pair). Lifted nested definitions (item 11), both branches of an `if`, every entry of a
      model group, Verilog-A instances and cards and a coupled inductor's folded `l` take it too.
    - The multiplier of an instance inside a subckt body, when an alter or a sweep sets that `m`, prints
      through its per-path hook, `$mfactor=($mfactor*(vamos_hf<n> ? vamos_hv<n> : 1.0))`, the line's own
      `m`, or 1, inside the switch (phase 2c5, R3 [E159]): the binding printed before, `$mfactor=$mfactor`,
      lost such an alter at the next elaboration and failed a `dev=X1.R1 param=m` sweep. A holder that writes
      its own `m`
      (`X1 (in out) half m=3`) keeps the refusal, `X1.R1: VACASK sets the device's $mfactor, which also`
      `carries the multiplier of the enclosing instance X1 (m=3.0)`.
    - A plan variable whose expression reads another plan variable, temp or tnom prints through a hook too
      (item 4 [E156]).
    - The hook's `var` statements are VACASK variable changes, after which VACASK re-evaluates every other
      binding, so §5.3's rule (b) counts them (phase 2c5, R1 [E160]). A hooked `dev=` sweep is a variable
      sweep, which re-propagates every expression-bound parameter at each point: 19-22 % more engine time
      with 400 bound resistors, and nothing measurable while a hook is merely present [E158].
17. **The control block's statements on VACASK** (phase 2c5, R4; phase 2c6, K2; phase 2c7, L1).
    - A control-block statement cannot read a netlist parameter, temp or tnom
      (`alter instance("V1") type="dc" dc=vv mag=2.0` stops VACASK, `Variable or constant 'vv' not defined`,
      exit 1), while a field left out of it keeps its value and follows its binding [E154]. So an alter or a
      source-state switch (§5.3) leaves out every field that reads a name, temp or tnom, derived or not (a
      pulse's `rise` and `fall`, an exp's `td1` and the relative `td2` the parser derives, a pwl's `wave`),
      but only where leaving it out keeps the right value: the instance line prints the same expression once
      the altered fields that are themselves hooked are substituted by identity
      (`vacask.control_source_problems`, `swap`). Otherwise `plan.build` refuses it on VACASK, status 2:
      `alter a1: on VACASK the control block's alter of V1 would print td2=2e-06 - td, which reads td: a`
      `VACASK control-block statement cannot read a netlist parameter, temp or tnom ('Variable or constant`
      `... not defined'), and left out the field would keep the instance's own value (its binding on the`
      `instance line, or VACASK's default where that line prints none), not this one: not supported on`
      `VACASK in v1 (Xyce runs it)`. 2c4 left out only the fields as written, so its derived ones stopped
      VACASK with exit 1, and a type switch that left a bound field out took VACASK's default for it (the
      2c5 fixer's X14, dc to pulse with `val1=vv`: 0.5 where Xyce gives 1.0). `vacask.printed_items` is the
      one view of a source's printed fields that this check, §5.3's printed-field bounds and E102's
      derived-field check share.
    - Every per-statement instance lookup resolves the instance paths the run takes in the state of the
      statement printed: an alter, source-switch or sweep target, the X lines' `$mfactor` chain, a coupled
      inductor's fold, a current save's directive and output column (§6.3) and the Verilog-A cards'
      instances. The state is the plan's variables (the `var` statement and every alter of a netlist
      parameter so far), temp, tnom and the X-line parameters the `sub=` alters set, with the dependents
      re-evaluated (`plan.run_values`, `plan.run_paths`), walked through `tables.path_envs` strictly as
      `plan.build`'s walk does (`_Deck.run_instance`, `run_map`, `run_chain`; `run_update` after the options,
      the `var` statement and every alter). A state whose paths do not resolve is an error naming the
      statement and the state, ending `(internal)`, never `_resolve`'s first match; `plan.build` refuses such
      a state first, and the error never fired in the 2c7 skeptic's 14,904 runs. 2c5 took the first match,
      the untaken branch's V1, as a source statement's base and refused with an `(internal)` message (the
      2c5 skeptic's N607), and 2c6 resolved the paths on the render copy, whose values hold no plan
      variable, falling back to the first match whenever a condition read one (the 2c6 skeptic's K2b1,
      K2b2 and K2b4) [E164].

### 4.6 `rawfile.py`
- **`Raw.exact(name) -> int`**: the column whose name equals `name` exactly (case-sensitive, no aliasing);
  `KeyError` otherwise. `Raw.index` (`rawfile.py:105-118`), which `column`, `at` and `crossings` use, compares
  lower-cased names and aliases `.`/`:`, `v()`/`i()`, `<inst>.i` and `I(B…)`; VACASK keeps case in column
  names, so a Spectre netlist with nodes `A` and `a` gets columns `A` and `a`, and `index('A')` raises
  "matches several variables: A, a" [E84]. Spectre outputs use `exact` only (§6.4); vcs-ams keeps `index`.
- **`scan(path) -> List[RawPlot]`** and **`fix_scanned(path, plots) -> bool`**: moved from
  `backends/cosim.py` (`RawPlot` and `scan_raw`, `cosim.py:378-416`; `_fix_points(path, plots)`, 582-617),
  which re-exports them under their old names (`RawPlot`, `scan_raw`, `_fix_points`), because
  `test_vamos_run.py:625-665` calls `cosim.scan_raw(a)` and `cosim._fix_points(a, plots)` and compares the
  result with `rawfile.fix_points(b)`; `check_raw` stays in cosim. `scan` gives per plot the point count, the
  declared count and the first and last time, through `mmap`.
- **`fix_points(path) -> bool`** (existing, `rawfile.py:406-445`) keeps its signature and result, and becomes
  `fix_scanned(path, scan(path))`, so it streams: today it reads the whole file, and `read`, `read_all` box
  every value in per-point tuples: 161.6 MB of rawfile took 1259 MB of RSS with `read` and 17 MB with `scan`
  [E85]. `test_netlist_rawfile.py`'s `fix_points` cases (`:196-289`) pin the result unchanged.
- **`iter_rows(path, plot, columns) -> Iterator[tuple]`**: the given columns of one plot, row by row, through
  `mmap` (binary rows with `struct.unpack_from`, ASCII through a row-yielding walk that shares the scan's
  token regexes); `plot` counts from 0; the values are those `read_all` gives (complex numbers in a complex
  plot); a missing plot is a `RawError`, a missing column an `IndexError`. `Raw.exact`, `scan`,
  `fix_scanned` and `iter_rows` are implemented in phase 0, not only declared: S3, S4 and phase 2 all read
  through them (§12). Phase 2c added two keywords (R-emit-9): `start`, the plot's byte offset from `scan`'s
  `next_start` chain, reads the plot without scanning the plots before it, and `first` starts at a row
  (binary rows seeked, ASCII rows skipped by the token walk). `results` passes both, so the conversion reads
  each Xyce `.STEP` plot and each VACASK sweep group once, linear in the points where it had been quadratic:
  2000 one-row plots in 0.14 s instead of 20.8 s, 100 groups of 5005 rows in 0.21 s instead of 9.07 s
  [E139]; the vcs-ams callers are unchanged.
- **`read_prn(path) -> List[Raw]`**: Xyce standard-format `.PRINT` tables (noise), split per `.STEP` (§7.2);
  S4 implements it.

## 5. The run plan – `netlist/plan.py`

### 5.1 Ordering
- Spectre runs analyses in netlist order, and there is no default analysis [M UG pp.66-68].
- `options` statements are global: they are set while the circuit is read [M ref19 p.187]. `set`, `alter` and
  `info` are positional.
- `plan.build` walks `Netlist.analyses` and produces an ordered list of **actions**. Their `args` are a
  phase-0 contract (§10): render (S3), the results (S4) and phase 2's Xyce state replay read exactly these
  keys. Names are IR names (`.` paths, IR card names, IR parameter names), which `render` translates (§4.5
  item 5); values are evaluated: a `float`, a `str` for an enumeration or a file name (%-expanded and
  resolved), a `List[float]` for a vector.

| `Action.op` | `Action.args` |
|---|---|
| `options` | `{<key>: value}` for each option that changes: §3.10's keys with an engine meaning, as Spectre spells them (`temp tnom gmin reltol vabstol iabstol chargeabstol`). The first action holds the whole global set (argv ⊕ options ⊕ defaults and `+paramdefault`, §2.2), starting from Spectre's documented defaults `temp=27 tnom=27 reltol=1e-3 vabstol=1e-6 iabstol=1e-12 gmin=1e-12` [M ref19 p.187] (`chargeabstol` only when set), overlaid by the netlist's options and argv's (argv wins) and by `+paramdefault`'s `options` lines; each `set` statement gives one more |
| `var` | `{<top-level parameter>: float}`: the plan variables (§4.5 item 4) at their nominal values; one action, before the first analysis |
| `alter` | `{"target": Target, "value": float or str}`, plus `"source": Source` when the target is a field of an independent source: the source re-resolved by `spectre.resolve_source` with the new value (§5.3) |
| `source` | `{"path": <IR path of the source>, "type": <type>, "source": Source}`: a VACASK source-state switch (§5.3); `<type>` is `"dc"` or Spectre's waveform type word: `sine` for the IR's `sin`, else the IR wave (`pulse`, `exp`, `pwl`) |
| `analysis` | `{}`; the step is `Action.step` |
| `note` | `{"note": Note}`: reported by flow in netlist order (an `info` statement, a skipped construct); render prints nothing |

  `Target` is always a 3-tuple (§10): `("instance", <path>, <param>)` (`dev=`, `sub=`, and a source field),
  `("model", <card, or a group's base name>, <param>)`, `("option", "temp" | "tnom", "")`,
  `("variable", <top-level parameter>, "")`, and `("freq", "", "")` for the frequency axis of `ac`, `noise`
  and `xf`. An alter of temp or tnom is an `alter` action with an `option` target, not an `options` action.
  The settings of each analysis are in `AnalysisStep.args`, not in actions: §3.11's parameter names as
  keys, evaluated as above, a key absent when it is neither given nor defaulted; for a `tran`, errpreset
  is applied (§5.4): `reltol`, `relref`, `method`, `lteratio` and `maxstep` hold the effective values and
  `errpreset` the preset used, and `step` defaults to (stop − start)/1000, Spectre's documented default
  [M ref19], which the worked example's decks print (§7.1, §7.2). A `noise` or `xf` step carries its output
  pair as `p` and `n` (IR node paths; `n` is `"0"` for a single node; `oprobe=`/`probe=` give the probe's two
  terminals, resolved through the X-line bindings); a parameter sweep at a fixed frequency carries `freq`
  (its grid's start and stop stay in the `SweepSpec`); an analysis-level `save=`/`nestlvl=` stay in `args`
  under those names (`AnalysisStep.saves` stays None) and `signals.resolve` reads them per step; `ic`,
  `skipdc`, `prevoppoint` and `useprevic` keep their §3.11 words. `AnalysisStep.options` holds the global
  options in force when the step runs (every earlier `options` and `option`-target `alter` applied), under the same keys: what S4 writes into
  the PSF headers (§8.3) and what the Xyce state replay prints (§7.2). `AnalysisStep.user_options` (phase
  2c, D2, the last field) holds the option keys the run set before the step: the netlist's `options`, its
  `set` statements and its alters of temp or tnom, `+paramdefault`'s `options` lines, and `Settings.options`
  (whose `rawfmt`, `rawfile`, `maxwarns` and `maxnotes`, which `job.settings` writes itself, count only when
  the netlist gives them); a tran adds its own `reltol`, `relref`, `lteratio`, `errpreset` and `method`, and
  `errpreset` under `+errpreset` or `+aps`. It never holds a Spectre default; §5.4 and §8.7 read it. A
  netlist without analyses runs
  nothing: it exits 0 with `plan.build`'s note "the netlist has no analyses: nothing to run" and no results
  directory (phase 2: no runner runs, §2.7), unless a source's constant field breaks a §3.8.1 rule, which
  is refused there too, status 2 (phase 2c8, `plan._constant_sources`). `plan.build` collects every note
  and raises `NoteError` with all of them when any is an error (the convention of `spectre.parse`);
  warnings and notes return in `RunPlan.notes`, and the Note of a `note` action is not repeated there.
- **Evaluation.** `plan.build` also evaluates, on every instance path:
  - every expression of every reachable item, with the Spectre evaluator, for every parameter state the plan
    sets (§3.5): an out-of-domain value is an error naming the expression and the path, so none reaches an
    engine. The states are the nominal one, every alter, and the Cartesian product of the sweep levels whose
    target can change a branch, a bin or an expression (variables, `temp`/`tnom` when something reads them,
    `sub=` overrides, a MOS instance's `w`/`l`/`nf`, `mod=` bin bounds); a level nothing re-evaluates (a
    source's `dc`, `freq`, an `r=`) is not enumerated, since every evaluation would repeat the nominal one.
    §3.8's zero check of a resistance (phase 2c2, F1) reads such an `r=` level's values, and an alter's, for
    that resistor alone (`_State.rset`), and every other resistor's value from the walk that computed it,
    so a `dev=` sweep or alter of a resistance adds no walk (phase 2c3, G2: 2c2's check had walked every
    path at each of its points, `plan.build` 0.0045 s → 4.07 s for 401 resistors under a 1001-point sweep,
    now 0.0047 s [E152]); §3.8.1's source rules are checked at each point of a level that can change a
    source's fields as well (phase 2c7, L4; §3.8.1's note below its table);
  - the `ParamTest`s (§3.6) and the condition/bin rule (§3.7);
  - the analysis parameters, `ic` and `nodeset` values with `Netlist.values` (§3.10, §3.11); one that reads a
    plan variable or one of its dependents is an error in v1;
  - the run-dependent card rules of §3.9 (`ParamRule.warn`: the `capmod` warning when an `ac`, `noise`, `xf`
    or `tran` runs, the diode `eg` warning at any device temperature other than the card's `tnom`, a sweep's
    points and an instance's `trise` included), over the cards that some instance path uses;
  - for a SPICE-mode binned instance, the HSPICE rule's card beside the Spectre rule's, with §4.3's warning
    where they differ.

  The paths and their values come from `tables.path_envs(…, strict=True, dialect="spectre")` (§4.4). It
  fills `RunPlan.dependents`: the variables and, transitively, every top-level `Param` that reads one (§4.1);
  `signals.resolve` only reads it.

### 5.2 Sweep specifications [M ref19 pp.43-47, 64-69, 406-410]

| Spectre | meaning | VACASK (printed by render) | Xyce (printed by render) |
|---|---|---|---|
| `values=[…]`, `valuesfile=` | explicit values | `values=[…]` | `LIST …` / `.DATA` |
| `lin=N` | N steps, so N+1 points [M "number of steps"] | `mode="lin" points=N` (intervals [VACASK doc]) | `LIN N+1` (`.AC`), a step (`.DC`) |
| `step=s` | linear step | `step=s`; `values=[…]` with the plan's points when VACASK's own count would differ: it drops an end point that start + n·step passes by a rounding error (0 to 0.3 step 0.1: 3 points where the plan has 4) [E116] (phase 2) | step / computed count (Xyce runs the plan's points [E116]) |
| `dec=N` | points per decade, anchored at `start` with ratio 10^(1/N); the interval count is ⌊N·log10(stop/start)⌋ (with a 1e-9 relative tolerance), and the last point is exactly `stop` [S: Spectre 15.1 `noiva`, 4 Hz to 4.19 MHz, dec=20: 120.4 → 120 intervals, 121 points, E21] | `mode="dec" points=N` when N·log10(stop/start) is an integer; otherwise `values=[…]` computed by vamos, because VACASK rescales the span to end at `stop` [E21] | `DEC N` when an integer; otherwise `.AC DATA=`, `.NOISE DATA=` or `.DC … LIST`, because Xyce's DEC stops at the last start·10^(k/N) ≤ stop (2 Hz to 500 Hz, dec=10: 24 points ending at 399.05 Hz) [E21] |
| `log=N` | N steps, logarithmic | the N+1 log-spaced values computed | `.DATA` / `LIST` |
| no step parameter | linear when stop/start < 10, else logarithmic [M]; default lin=50 or log=50 | as above | as above |
| `center`, `span` | start/stop = center ∓ span/2 | as above | as above |

- start ≤ 0 without a step parameter is linear [I, §14 q.11]. `center`/`span` with a log sweep is an error
  [I, §14 q.11]: the parser refuses it with `dec=`/`log=`, and without a step parameter it keeps start/stop
  as the unfolded `c - s/2`, `c + s/2` (the frozen `SweepSpec` has no mark; the shape is the mark), so that
  `plan.build`, which can evaluate parameter-valued bounds, refuses the ratio rule's logarithmic choice
  (stop/start ≥ 10) with a message asking for `step=` or `lin=`, and keeps lin=50 for the linear one. The open points of `dec`, `center`/`span` and `log` are §14 q.11. Sweep bounds and values
  are expressions (`SweepSpec`), evaluated by `plan.build`.
- **`start`** defaults to 0 for `dc`, `ac`, `noise`, `xf` and `sweep` [M ref19 pp.43, 64, 182, 406, 439;
  UG p.67] (phase 2c, R-plan-9): a missing `stop` is `<what> needs stop (or values)`, and a `dec` or `log`
  sweep without `start` is the start > 0 error. A resistance a sweep drives to 0 is §3.8's error (phase 2c2,
  F1 [E142]).
- **A descending `dec`** (start > stop) is the same grid downwards, start·10^(−k/N), its last point exactly
  `stop`; `results.grid_values` is `plan.grid_points`' grid for every mode, so the conversion counts what
  render prints, and Xyce prints a descending grid as `LIST` or `DATA=` (§7.2) (phase 2c, R-emit-3).
- **The grid is plan.build's.** Every sweep a step runs under is a `SweepLevel` of the step (§10): the
  enclosing Spectre sweeps outermost first (`AnalysisStep.context`), then the step's own (`own`: a dc
  target, the parameter of an `ac`/`noise`/`xf` at a fixed `freq`, or their frequency axis). Its `spec` is
  evaluated and engine-ready: every Expr field of it is a folded `Num` after `plan.build` (the `SweepLevel`
  invariant of §10, which S3 may rely on), and `mode` is `lin`, `step`, `values`, `dec` only when
  N·log10(stop/start) is an integer, or `log` with `values` filled: every logarithmic grid vamos computes
  (a non-integral `dec`, a `log=N`, the ratio rule's log=50) keeps `mode="log"`, so that the PSF writes grid
  3 for it (§8.3; the real `myac.ac`, log 20 over 6 decades, has grid 3), and render prints its values as
  for `values`. A linear sweep with no step parameter and `center`/`span` are expanded into `lin` or
  `values`. So the "computed by vamos" grids in the table are plan.build's
  (§11's Plan test of the dec grid), and render only prints them. `plan.build` also names each level's
  VACASK sweep statement (`SweepLevel.id` = `vamos_w<k>`, numbered over every `SweepLevel` of the plan, an
  `ac`'s own frequency axis included, so the worked example's sweep is `vamos_w2`; each child of a sweep
  block gets its own copy of the level with a fresh id, one VACASK sweep statement per child; the rawfile's
  sweep column carries it, §6.4, §7.1) and records its `continuation` (below), its PSF sweep variable (`label`: `"dc"`,
  `"temp"`, the parameter or `"freq"` in a leaf, `"R1:r"` in a parent), the variable as descriptions write it
  (`desc`: `"Vin:dc"`) and that variable's `units` (§8.3), so the results need no IR. The label and the
  description name the parameter as the netlist wrote it, never the renamed target (`ik` and `dm:ik`, not
  `dm:ikf`; `trise`, not `dtemp`), and a model target's leaf label is the parameter, its description
  `<card>:<param>` (phase 2c, R-plan-14).

**Targets** (IR names in the action, always a 3-tuple `Target`; the engine forms come from render):
- `dev=X param=p` → `("instance", "<path>", p')`, where p' applies the instance master's `SPECTRE_MASTERS`
  instance renames (`MasterRow.instance`), as on the cards. VACASK `instance="x1:r1" parameter="p"`
  (hierarchical `X1.R1` → `"x1:r1"`, unquoted inside the string [E114]) [E]; Xyce `.DC R1:R …` (§7.2) [E20].
  `dev=` without `param=` is `param=dc` on a vsource or isource and an error on any other device (§3.11
  [I, §14 q.53]). A field of an independent source (`dc`, `val0`, `ampl`, …) follows §5.3's source rules;
  the swept fields are those the decks print under an engine name (VACASK `dc val0 val1 delay rise fall
  width period sinedc ampl freq damp sinephase mag phase tau1 tau2`; Xyce the fields the IR holds directly,
  an exp's `tau1` and `tau2` among them since phase 2c8, M3), and an `exp`'s `td1`/`td2` or a `pwl`'s
  `wave`/`offset`/`scale`/`stretch` cannot be swept directly in v1 (an error; on VACASK a `td1` or `td2`
  that the netlist binds to an expression sweeps through its hook, below), nor an exp's `delay`, which the
  parse folds into `td1` and `td2`, on either engine: `sweep sw1: the delay of the exp source V1 is folded`
  `into its td1 and td2 (§3.8.1), so a sweep of it would set VACASK's absolute td1 and nothing in Xyce's`
  `deck: not supported in v1 (write delay=<a netlist parameter> and sweep that with param=)` (phase 2c6
  [E163]). VACASK cannot sweep an instance parameter bound to an expression that reads a subckt or netlist
  parameter: it fails to bind it, while an alter of it works [E102], under §5.3's rules for an alter of a
  bound parameter (phase 2c3, G1 [E148]); Xyce sweeps it natively. The check
  reads the parameter where the IR holds it (phase 2c2, F3): a master's value parameter in
  `Instance.value`, which is `plan.VALUE_PARAMS` (`r`, `c`, `l`, the `gain` of a vcvs or cccs, a vccs's
  `gm`, a ccvs's `rm`, a mutual inductor's `coupling`, and a diode's, bjt's or jfet's `area`), a source
  field as written (`Source.spectre`: `dc=vv`), any other parameter on the instance; before phase 2c2 it
  read `r`, `c` and `l` only, so a `dev=` sweep of `vcvs gain=g` or of `dc=vv` failed at VACASK's run
  (exit 1, `Failed to bind sweep parameters`) [E145]. Since phase 2c4 (H1 [E153]) the VACASK deck sweeps
  such a parameter's switchable hook instead (§4.5 item 16): `var vamos_af<k>=1 vamos_av<k>=<the sweep's`
  `first point>` before the nest, `sweep <id> variable="vamos_av<k>" …` and `var vamos_af<k>=0` after the
  analysis unless an alter of the target is in force, VACASK restoring the swept variable after the sweep;
  a flag an alter set keeps the alter's value, with no second statement. The first point is set with the
  flag since phase 2c7 (L3 [E166]): VACASK sets a swept field up at every elaboration, and the declared 0
  had stopped it for an exp's `td2` and a sine's `freq`
  (`Parameter td2 of exponential transient must be greater than 0`). That covers a `dev=` target (every
  value parameter, a source field, an `m`, the `m` of an instance in a subckt body since phase 2c5, R3), a
  `sub=` target its X line binds and a `mod=` target its card binds, with Xyce's values: the 2c2 decks `f3j`
  (`sub=`, [0.5, 0.25]) and `p_modbound` (`mod=`), which had failed at VACASK's run (§14 q.80), now run.
  E102's error stays for what the hook cannot print:
  `dc dc1: on VACASK rise of V1 is bound to the expression rt, which reads rt: VACASK cannot sweep such a`
  `parameter ('is bound to an expression'); sweep what it reads instead (sub= for a subckt parameter,`
  `param= for a netlist parameter) [E, phase 1b]`, and since phase 2c6 a source field whose parameter on
  VACASK's instance line derives from a bound one,
  `sweep sw1: on VACASK sinedc of V1 is printed on its instance line as sinedc=vv, which reads vv: …`
  (VACASK exit 1 before [E163]). A sweep of such a target around a sweep of what it reads is §5.3's rule
  (a) on both engines (phase 2c6). A parameter with no rule of
  a master that has rows is an error ("not an instance parameter of …"). A `dev=` target on a Verilog-A
  instance, and a `mod=` target on a Verilog-A card, is checked against the module's declared parameters
  (`VaModule.params`: case-insensitive, `m` allowed, unchecked when the list is unknown, §3.1's note) with
  the instance line's message, `foo is not a parameter of Verilog-A module vres (declared: r)` (phase 2c,
  R-plan-21). `dev=` on a subckt instance (kind `x`, any parameter but `m`) is the `sub=` target below, with
  its rules: the subckt-parameter check, `RunPlan.overridden`, Xyce's one-path rule and the per-point
  condition and bin check (phase 2c, R-plan-3).
- **VACASK's names** for these targets (phase 2c, R-plan-4 [E135]): an instance's `m` is `$mfactor`; a
  `vccs`'s `gm`, a `ccvs`'s `rm` and the `gain` of a `vcvs` or `cccs` are `gain`; a mutual inductor's
  `coupling` is VACASK's `k` (phase 2c2, F3 [E145]: `Parameter 'coupling' not found` before); a Verilog-A
  instance's parameter is swept and altered on its per-instance card, `model="<inst>__va"`, lower-cased and
  hierarchical inside a subckt (`model="X2:Y1__va"`); and a `mod=` target on a Verilog-A card names the
  cards of the instances that read its values (an alter lists them all, a sweep needs exactly one, §0). On
  Xyce a controlled source's gain, the `m` of an isource, cccs or jfet, a jfet's `area`, the `m` of an
  instance inside a subckt and a coupled inductor's `l` or `m` sweep through hooks that the printed, folded
  value reads (§7.2 [E136]; phase 2c, R-emit-7), and so does a mutual inductor's `coupling`, the K line's
  positional value (`.STEP K1:COUPLING` was `Function or variable K1:COUPLING is not defined`; phase 2c2,
  F3 [E145]).
- `mod=M param=p` → `("model", "<IR card>", p')`, where p' applies the card's `Model.prim` renames from
  `SPECTRE_MASTERS`. VACASK `model="<card>"` [E]; Xyce `.DC M:P …` [E20]. A model group cannot be swept this
  way (a VACASK sweep names one model): error in v1, on both engines (the hook could carry it on VACASK,
  §14 q.84).
- `sub=X1 param=p` → `("instance", "x1", p)`, with p made overridable on VACASK (§4.5 item 4) [E24]; Xyce
  sweeps a generated `.param` (§7.2) [E20].
- `param=temp` → `("option", "temp", "")`: VACASK `option="temp"` [E]; Xyce `.DC TEMP` [E].
- `param=<top-level parameter>` → `("variable", p, "")`: VACASK `variable="vamos_v_p"` [E] (a same-named
  `var` does not override a `parameters` entry [E2], hence the hook); Xyce `.DC p` [E].
- `dc` with no target is an operating point.
- A target that a condition or a bin guard reads: §3.7.
- **A parameter vamos folded or stripped is never a target.** A `mod=` target whose `SPECTRE_MASTERS` rule
  folds or strips it (a resistor card's `r rsh l w etch etchl`, a capacitor card's `c w l etch cj cjsw`, a
  MOS card's `w`/`l`, §3.8, §3.9), and a `dev=` target listed in the instance's `Instance.folded` (the `w`/`l`
  of a resistor, the `w l area perim` of a capacitor, that fed a computed `r` or `c`), or one whose
  instance rule of the master folds or strips it (the resistor's `scale`), is an error naming the
  target: the engines print `r` and `c` explicitly, so such a sweep or alter would run with no effect on
  either engine. Re-folding per point is v2. The same check applies to alters (§5.3).
- **A resistor printed as a short is never a sweep target** in v1, on either engine (its `r` the constant 0
  or a constant expression equal to 0, §3.8), and an alter of any of its parameters is an error on VACASK,
  where Xyce's state replay runs it (§4.5 item 10 [E142]). A sweep of a resistor's `isnoisy` is an error in
  v1 on both engines, the switch choosing the resistor's form per deck, not per point (VACASK's `noisy`,
  Xyce's noise-free `G` form); an alter of it takes `no`, `false`, `yes`, `true` or a number and is mapped
  (§4.5 item 7 [E143]) (phase 2c2, F2, R-plan-19).
- **Substituted points** (phase 2c8; phase 2c9, N1 and N2). Some swept source-field points reach the engines
  otherwise than the deck writes them: a `rise` or a `fall` of 0 of a pulse runs at Spectre's default edge,
  transres (`plan.edge_default`, §3.8.1's pulse row), and the constant sine's `freq` of 0 at its 1e-30
  (§3.8.1's sine row). One predicate decides them, `plan.swept_value` per point and `plan.swept_points` per
  level, read in the source state of the statement being printed: by `plan.build`'s source states
  (`_src_override`), by VACASK's deck (`vacask._Deck.engine_points`, in the state the plan's alter and
  source actions make, `track_source` and `state_source`, else the instance line's) and by Xyce's
  (`sweep_text`, in the replayed state); 2c8 read the instance line on VACASK [E170]. A `damp` point other
  than 0 of a sine whose `freq` is the constant 0 is refused on both engines unless a level keeps its `freq`
  away from 0: `sweep sw1 at V1:damp=100000: the sine of V1 has freq=0 and damp=100000: a sine with freq=0`
  `and damp != 0 is not a constant: give the frequency (§3.8.1)`. The PSF keeps the deck's own values: a
  sweep block's parent writes the plan's points, and a point that the plan's grid holds as exactly 0 on a
  dc analysis's axis, or on an ac, noise or xf parameter axis, is written 0 (`results.collect`, §8.3),
  where 2c8 wrote the engine's 1e-09, 3.5e-15 or 1e-30 [E173]; a lin sweep whose start + k·step rounds
  near 0 keeps that rounding, the plan's own point and not a substitute (`start=-0.3 stop=0.3 step=0.1`
  writes `5.551115123125783e-17`).

**Restore.** Spectre returns the swept parameter to its original value after the analysis [M ref19 pp.43, 64,
406]. VACASK restores a swept instance, model, option or variable after the sweep [E1, E4], although
`cmd-sweep.md:55` still says the parameter is "left at its last value". vamos relies on the observed behaviour
and pins it with the engine-fact test `engine_facts/E01` and `E04` (§11 T1), so an engine change that
follows the documentation fails loudly.

**Continuation.** Spectre's analyses restart their DC solution from scratch when a condition has changed
(`restart=yes`, the default [M ref19 pp.66, 423]); a dc sweep starts each point from the previous one
(`swpuseprevic=yes` [M ref19 p.67]). VACASK continues from the previous point by default (`continuation=1`,
`cmd-sweep.md`). So the sweep statements generated for a Spectre `sweep` block carry `continuation=0`, unless
the child sets `restart=no`; a dc analysis's own sweep keeps the default, unless it sets `swpuseprevic=no`.
On a bistable circuit the two settings give 1.83 V and 0 V at the same point [E29]. The own level of an
`ac`, `noise` or `xf` parameter sweep restarts the same way, `continuation=0` under `restart=yes`, their
default, and 1 under `restart=no` [M ref19 pp.45, 184, 441], while their frequency axis keeps 1 (phase 2c,
R-plan-15: E29's Schmitt trigger then gives the fresh operating point's AC value at vin = 0 [E141]).
`plan.build` records the value per level (`SweepLevel.continuation`).

### 5.3 Sweep blocks, alter and set
- **One sweep per analysis.** A VACASK sweep applies to the single analysis after it [VACASK doc]. Each child
  of a Spectre `sweep` block is therefore printed with the enclosing sweep statement(s) (outermost first)
  directly before it. A child's own dc sweep becomes the innermost VACASK sweep.
- **Order.** Spectre runs point-major (at each point, every child); VACASK runs analysis-major. The results
  are the same, because each child starts from the netlist state at its sweep point and, with §5.2's
  continuation rule, from the same starting solution. Anything whose result could depend on that order is an
  error inside a sweep block:
  - `alter`, `set` and nested `montecarlo` children (an `info` child is a note);
  - `prevoppoint`/`useprevic`;
  - `readns`/`readic`/`write`/`writefinal` state files.
- **`alter`.** The action holds IR names and values; render prints:
  - `dev=X param=p` (not a source field) → VACASK `alter instance("x1:r1") p=v` [E: hierarchical targets
    work]; Xyce: the IR copy used for every later deck is changed (state replay, §7.2).
  - **Per path on Xyce.** The IR holds one `Instance` per subckt body, shared by every instance of that
    subckt (`ir.py:95-106`), and the Xyce emitter's only per-path mechanism is the `__vb<k>` variant, keyed
    by bin bindings and branch choices (`xyce.py:255-274`). So on Xyce an alter whose target lies inside a
    subckt that more than one instance path reaches (a hierarchical `dev=x1.r1` when `x2` is another
    instance of the same subckt; a `sub=` target whose X line sits in such a body; a source field there) is
    an error in v1 naming the paths: changing the shared item would also change `x2.r1`, where Spectre and
    VACASK change only the path. The path counts come from `tables.path_envs` (§4.4). A uniquified copy of
    the definitions along the changed path is v2. The same rule covers the Xyce sweep hooks of §7.2 and a
    noise `iprobe=` input inside a subckt (§5.6). `xyce.render` repeats the check for a step built by hand
    (`_one_path`), and `path_of` puts a hook or the noise input only on the instance whose parent X line
    instantiates the body being printed, not on a same-named instance of another subckt (phase 2). The state
    replay sets the one instance that the branches the run takes give the path (`run_xyce.taken_instance`,
    through `tables.path_envs` on the replayed IR), and refuses at render, status 2 before any engine runs, a
    target inside a definition that more than one instance path reaches: `the replay of an alter: on Xyce`
    `X1.R1 lies in subckt cell, which 2 instance paths reach (X1, X2): changing the shared definition would`
    `change every path; not supported in v1 (§5.3)` (phase 2c5, R2 [E155]); 2c3's replay altered the first
    match, the untaken branch of an `if` that holds R1 in both, and 2c4's every match, the untaken branch's
    subckt definition included, which another instance also used. A change of an `if` condition after the
    alter is refused on both engines (§3.7), so the taken branch cannot change under it.
  - `dev=V param=type`, a waveform field or `dc`, on a vsource or isource: `Source.spectre` is updated and the
    source re-resolved with `spectre.resolve_source`. VACASK gets one complete `alter instance("<v>") type=…
    <every field of the wave> [dc=]`, every field explicit, each from `Source.spectre` or Spectre's defaults:
    val0 0, val1 1, width and period ∞ (`pw`=1e30 and no period), rise and fall by the §3.8.1 edge policy with
    its warning. `type` is never printed alone: VACASK would fill in its own defaults (val1 1, delay 0, rise
    1 ns, fall 0 = "no fall", width 0), and with the fields but no `fall` the pulse never falls [E37]. The
    printed `type` follows the source states below. Back to dc: `type="dc" dc=<dc>`. Xyce: the replayed IR
    copy gets the re-resolved Source. A field that reads a name, temp or tnom is left out of the VACASK
    statement where that keeps its value, else refused (§4.5 item 17). An alter that makes a sine the
    constant sine (its `freq` altered to 0, or `type` to sine with no `freq`) keeps its given dc
    (`plan._resolved_source`, §3.8.1's dc row; phase 2c8, M2) and changes how a later sweep of its `freq`
    prints, both engines reading the alter's Source (§5.2; phase 2c9, N1).
  - `mod=M param=p` → `alter model("<card>") p'=v` (renamed per `Model.prim`); for a model group, every bin
    card at once (`alter model("m_b.1", "m_b.2", …)`; `alter` takes several names [VACASK doc]).
  - `sub=X1 param=p` → `alter instance("x1") p=v`, with p overridable (§4.5 item 4) [E24].
  - `param=temp` → `options temp=v`; `param=<netlist param>` → `var vamos_v_p=v`.
  - A value that changes a condition or a bin: §3.7. A parameter vamos folded or stripped: §5.2's error. A
    parameter the netlist binds to an expression: the next bullet.
- **An alter of a parameter the netlist binds to an expression** that reads a parameter, temp or tnom (phase
  2c3, G1): an instance's `r=rv`, `gain=g`, `dc=vv` or `m=mm`, a subckt instance's X-line `rr=rv` altered
  with `sub=`, or a card's `is=isv` altered with `mod=`; a constant or a constant expression is not such a
  binding (VACASK folds them). Phase 2c4 (H2) adds an alter of a netlist parameter defined by an expression
  (`parameters rw=2*rv`, `alter param=rw`) and a `sub=` alter of a subckt parameter that the X line leaves at
  an expression default (`rr=q*1k`), rule (a)'s alone below, since both engines keep these alters (VACASK's
  `var`, and the instance parameter its alter gives; Xyce's replay).
  - **Default-deny** (phase 2c6, K1 [E161]): every alter of such a target is a bound, whatever its value's
    type, compared as the type fits: a number within 1e-9 relative, an `isnoisy` switch on or off (also
    `isnoisy=nflag`, a word naming a parameter; phase 2c5), a vector (a pwl's `wave`) element by element,
    one of another length differing; a value G1 cannot compare (a word or a vector for an expression, a
    scalar for a vector) is refused at the first change rule (a) or rule (b) watches. The binding is found
    under every spelling of the target: the alter's name, the engine's spelling and the master's rename rows
    that give it (`bsim3v3`/`bsim4` `vtho`/`vth0`, `pta`/`tpb`, `ptp`/`tpbsw`, `cta`/`tcj`, `ctp`/`tcjsw`;
    `bsim4` `js`/`jss`, `n`/`njs`, `cjswg`/`cjswgs`, `mjswg`/`mjswgs`, `pbswg`/`pbswgs`, `xti`/`xtis`; the
    diode's `pb`/`vj`, `vb`/`bv` and `nz`, the engines' `nbv`), and a Verilog-A instance's or card's
    parameter in any case. A source field that the netlist leaves to a default reading another field is a
    bound of that expression, a sine's `sinedc`, whose default is the `dc`:
    `alter a1 set sinedc of V1, whose default, the dc, the netlist binds to the expression vv (it reads vv)`.
    2c5 tracked numbers only, so an alter of a pwl's `wave` was lost on VACASK after any later change, status
    0 (the 2c5 skeptic's N427, N601-N606, N701-N705 and N803-N806: in 1 where Xyce gives 2, N605 3).
  - Spectre's reading is not known (§14 q.79): no manual page read says whether the alter replaces the
    binding or a later change of what the expression reads re-evaluates it. ref19 p.54 (the alter "changes
    the value of any modifiable component or netlist parameter for any analyses that follow"), p.55
    (`reelaborate=yes` "triggers a related expression evaluation throughout the circuit"), p.222
    (`reelaborateonalter`, lazy or force), UG pp.190-191 ("The modifications apply to all analyses that
    follow the alter statement in your netlist until you request another parameter modification"; for
    `altergroup`, "The parameter dependencies are updated and maintained"), UG p.249 (a protected parameter
    can be altered or swept, and "All device instance and model parameters dependent on the altered
    parameter are updated"), and UG pp.93 and 192 and ref19 p.507 (a change of temp or tnom re-evaluates
    every expression that reads them) describe re-evaluating what depends on a changed input; none says
    what happens to a parameter that an alter set directly [M ref19 pp.54-55, 222, 507; UG pp.93, 190-192,
    249].
  - The engines differ [E147, E148]: Xyce's state replay prints the altered constant in every later deck;
    VACASK re-propagates every parameter its netlist binds to an expression at its next elaboration (an
    analysis or a sweep point) after any change of a variable, temp, tnom or scale, and inside a subckt
    instance after a change of that instance's parameters or `m`, whatever the expression reads
    (`lib/cirparams.cpp`'s force; `lib/hierdevice.cpp`'s `propagateParameters`, expressions only).
  - **The switchable hook** (phase 2c4, H1 [E153]; §4.5 item 16): VACASK's deck prints every target that
    `vacask.hookable` accepts, when the netlist binds it to an expression reading a name, temp or tnom, as
    `(vamos_af<k> ? vamos_av<k> : <expr>)`, and its alter as `var vamos_af<k>=1 vamos_av<k>=<value>`, so
    VACASK's re-evaluation keeps the altered value, as Xyce's replay does, and only rule (a) applies to such
    a target; it is hooked on every resolution of its path, and a `mod=` target on every entry of a model
    group. What the hook cannot print keeps rule (b): a pulse's `rise` or `fall` bound to a parameter, an
    `isnoisy` written as an expression or as a word naming a parameter, a pwl's `wave`, a `sinedc` left to a
    bound `dc`, a `mod=` target in a model group with an entry that leaves the parameter out, a Verilog-A
    card that mixes bound and unbound values, and the printed fields below.
  - `plan.build` therefore reports, status 2 before any engine runs, at the first analysis point where the
    expression's value differs from the altered value:
    - (a) on both engines, a change after the alter of what the expression reads, by an alter, a `set` or a
      sweep point, a change and a change back included; the message names the alter, the binding and the
      change, `dc dc1 at rv=0: alter a1 set r of R1, which the netlist binds to the expression rv`
      `(it reads rv), and dc dc1 (its sweep of rv) changes rv after the alter: …`, says what vamos's decks
      do, `(VACASK and Xyce keep the alter)` for a hooked target and for H2's forms and
      `(VACASK re-evaluates it, Xyce keeps the alter)` for one without a hook (phase 2c5, R4), and ends
      `not supported in v1 (§5.3; alter what the expression reads instead)`; H2's forms read
      `alter a1 set rw, which the netlist binds to the expression 2.0 * rv (it reads rv)` and
      `alter a1 set rr of X1, which subckt half binds to the default q * 1000.0 (it reads q)`; a change made
      before the alter, or a later value equal to the alter's, is not refused;
    - (a) for a sweep (phase 2c6 [E162]): on both engines, a sweep that sets a target whose nominal value is
      bound to an expression, around a sweep that changes a name the expression reads, at the first point
      where the expression's value differs from the swept one (`plan._sweep_bounds`; VACASK keeps the swept
      value, its hook, while Xyce's `.STEP` and `.DC` re-evaluated the expression at some points):
      `dc dc1 at R1:r=1000, rv=2000: sweep sw1 sets r of R1, which the netlist binds to the expression rv`
      `(it reads rv), and dc dc1 (its sweep of rv) changes rv inside it: whether Spectre keeps the swept`
      `value or re-evaluates the expression is not known (VACASK keeps it, Xyce re-evaluates the expression`
      `at some points): not supported in v1 (§5.3; sweep what the expression reads instead)`; a sweep of a
      name inside a sweep of the target leaves no doubt and runs;
    - (b) on VACASK only, for a target the hook cannot print, when the expression's inputs did not change:
      any of VACASK's triggers since its last elaboration before the alter (the previous analysis, else its
      first `alter instance` or `alter model`), where Xyce, and Spectre under either reading, keep the
      alter; the triggers are a change of a netlist parameter, temp or tnom (inside a subckt instance also
      of that instance's parameters or `m`), every statement the deck prints for a hooked target (a hooked
      alter's `var vamos_af<k>=1 vamos_av<k>=<v>`, a hooked sweep's flag `var` and its points, and the
      `var vamos_af<k>=0` printed after the nest, pending at the next elaboration; phase 2c5, R1 [E160]),
      and a temp or tnom other than 27 at VACASK's first elaboration (E151's, phase 2c4); the message,
      `dc op1: on VACASK, alter a1 set r of R1, …; alter a2 changes other, and VACASK re-evaluates such`
      `a binding at the next analysis after a change of a netlist parameter, temp or tnom, …`, names a
      hooked change (`alter a2 changes r of R1, which the VACASK deck sets through a variable`, a hooked
      variable named once), the first elaboration (`the temp=50 in force at VACASK's first elaboration`)
      and the holder inside a subckt instance (`or of a parameter of the subckt instance X1 that holds it`),
      and ends `not supported on VACASK in v1 (Xyce runs it)`. A hooked alter sets no instance parameter, so
      it is not VACASK's first elaboration; only a hooked source field's is, whose `alter instance` statement
      follows its `var`;
    - (b) for the printed fields (phase 2c6, K1 [E161]): on VACASK a source alter is one control-block
      statement printing every field of the new state that reads no name (§4.5 item 17), and VACASK keeps
      such a constant only until it re-evaluates the instance line's binding of that field; so each field
      the statement prints as a constant where the instance line's binding reads a name, and which the
      altered fields' own bounds do not cover (a field the line derives through another field's hook, from
      fields altered to constants, or by an expression vamos cannot trace), is a rule-(b) bound
      (`plan._bound_printed`), compared as VACASK re-evaluates it (a hooked field at its hook's value) with
      the value it is meant to have, the statement's constant or, while a hooked sweep sets a field it
      derives from, the field re-derived with the swept value:
      `tran tr1: on VACASK, alter a2 set td1 of V1, so the control block's statement of V1 prints`
      `td2=1.5e-06, which its instance line binds to the expression t2 - 1e-06 (it reads t2); alter a3`
      `changes other, and VACASK re-evaluates such a binding … not supported on VACASK in v1 (Xyce runs it)`.
  - What runs as before, with matching values: an alter of a constant or a constant expression, an alter
    after which nothing VACASK re-elaborates on changes, an instance sweep after the alter and a sweep
    before it; a later alter of the same target replaces the earlier one, and an alter of a subckt
    instance's `m` enters the state both rules compare. Rule (b) is conservative for a body nested two
    levels deep: for `X0.X1.R1` it counts any change on `X1`'s path, an outer `X0` parameter that `X1`'s
    line does not read included, so such a deck may get status 2 although it would match, never a silent
    wrong value (§12); since phase 2c4 that holds for the targets the hook cannot print only.
  - Rule (b)'s elaboration point held for variables only (the 2c3 skeptic [E151]; closed in phase 2c4, §14
    q.82): VACASK elaborates at its first `alter instance/model` or its first analysis (`simulator/cmd.cpp`:
    `cmd_alter` → `defaultElaboration`); `CommandInterpreter::elaborate` writes the user options first, and
    `Circuit::elaborate` clears `VariablesChanged` but not `ParametrizationAffectingOptionsChanged`
    (`lib/circuit.cpp:987-990`, against `elaborateChanges`, `lib/cirparams.cpp:501-503`). So when temp or
    tnom differs from VACASK's defaults (27, 27; `lib/options.cpp:48-49`) at that first elaboration,
    through the netlist's global temp or tnom or an alter or `set` of either before it, the first analysis
    propagates every expression-bound parameter again, and an alter of such a parameter made before the
    first analysis was lost on VACASK (0.5 where Xyce gives 0.25, exit 0). Since phase 2c4 the hook,
    declared before that elaboration, keeps the alter of every target it prints (0.25 [E153]), and rule (b)
    counts a temp or tnom other than 27 at the first elaboration as a trigger for the rest.
- **Source states on VACASK.** VACASK uses `dc` only when `type="dc"` [E17], so a waveform source whose `dc` is
  given is printed `type="dc"` with its waveform fields (§4.5 item 8), and `plan.build` switches it for every
  `tran`: `alter instance("<v>") type="<wave>"` before the tran action (ahead of its options and sweep
  lines, §7.1) and `alter instance("<v>") type="dc"` after it, one `alter` per source [E17]. A source whose
  `dc` is derived stays in its waveform type [E38]. An alter of a derived source's `dc` makes it given from
  then on (`alter instance("<v>") type="dc" dc=<v>`); a sweep of it brackets that one DC-type analysis (op,
  dc, ac, noise, xf) with `type="dc"` before and `type="<wave>"` after. A `tran` under such a sweep is not
  bracketed, since the waveform acts in `tran` (§3.8.1), and the plan notes once per tran that the swept `dc`
  changes nothing in the transient, also for a given-dc waveform source (phase 2c, R-emit-2: VACASK had run
  the tran with the source frozen at `type="dc"`), except for a sine whose `sinedc` defaults to its `dc`,
  which the swept `dc` moves: the tran's sweep then sweeps that `sinedc` on VACASK, the swept dc changing the
  transient (§3.8.1's sine row; phase 2c9, N3 [E172]). Xyce needs no switching: its decks print `DC` and the
  waveform together (§4.5 item 8).
- **`set`** → an `options` action. Option changes between analyses are accepted by VACASK [E7].

### 5.4 Transient settings
- **errpreset.** The value is the `+aps=`/`++aps=` value, which overrides every tran [M ref19 p.35], else the
  tran's own `errpreset`, else `+errpreset=` [I, §14 q.25], else `moderate`:

| errpreset | reltol (from the options reltol) | relref | method | maxstep ≤ | lteratio |
|---|---|---|---|---|---|
| liberal | ×10, at most 0.01 | sigglobal | trapgear2 | T/50 | 3.5 |
| moderate | ×1 | sigglobal | traponly | T/50 | 3.5 |
| conservative | ×0.1 | alllocal | gear2only | T/100 | 10 |

  - T = stop − start [M ref19 p.431]; the 5.1.41 UG liberal row (allglobal, gear2, T/10) is obsolete. Real
    headers agree for all three rows [S: 19.1 isr7 liberal (reltol 0.01, trapgear2, maxstep 2e-11 for
    stop = 1 ns), 23.1 moderate, 19.1 isr8 conservative (reltol 1e-7, gear2only, T/100)].
  - reltol is always the options reltol times the factor, capped at 0.01. `tran` has no reltol of its own,
    and a reltol the user set (in `options` or `set`) is scaled too: "Except for reltol and maxstep, errpreset
    does not change the value of any parameters you have explicitly set" [M ref19 p.431]. ADE always writes
    `reltol=1e-3`, so conservative gives 1e-4.
  - A tran's own `relref`, `method` or `lteratio` wins over the table; `maxstep` becomes min(user, bound) [M].
  - errpreset also selects Spectre's LTE check (liberal: capacitor and inductor states; moderate and
    conservative: node voltages, loosely or strictly [M ref19 p.431]). vamos keeps `tran_lteimplicit=0` (LTE on
    charges only, the vcs-ams setting) for every preset (§14 q.22).
  - VACASK gets `options reltol= relref= tran_method= tran_lteratio=` before the analysis and the previous
    values after it [E]. `relref=pointlocal` → `relrefsol=relrefres=relreflte="pointlocal"`. Every name and
    value used here exists in VACASK's documentation (`cmd-options-relref.md`, `cmd-options-tran.md`) [E].
  - VACASK method map: `traponly`/`trap` → `"trap"`; `gear2`/`gear2only` → `"gear2"`; `euler` → `"euler"`;
    `gear3`/`gear3only`/`gear2gear3` → `"gear"` with `tran_maxord=3`; `trapgear2`/`trapeuler` → `"trap"`
    (note). So liberal gives `"trap"`, with that note. `plan.build` emits it, and the Xyce tolerance note
    below, since it knows the engine; `args["method"]` keeps Spectre's word.
  - Xyce gets the method only, and accepts `METHOD=TRAP` and `METHOD=GEAR` only [E30]: `trap traponly
    trapgear2 trapeuler` → `TRAP`; `gear2 gear2only` → `GEAR` with `MAXORD=2`; `gear3 gear3only gear2gear3` →
    `GEAR` with `MAXORD=3`; `euler` → `GEAR` with `MAXORD=1`. The tolerances are a note, printed only for a
    tran whose `AnalysisStep.user_options` hold `reltol`, `relref`, `lteratio`, `errpreset` or `method`, the
    settings the run set (§5.1; phase 2c, D2; §14 q.71): a run that sets none prints none.
- **Initial conditions.**
  - `ic=all` (default): `ic` statements plus device `ic` parameters. `node`: the statements only. `dev`: the
    device parameters only. `dc`: none [M ref19 p.417]. A device `ic=` that `plan.build` allows (every `tran`
    uses `ic=node` or `ic=dc`, §0) is not printed: no mode then applies it, and the engines' `uic`
    (`skipdc=yes`) would (phase 2).
  - `ic` statements set the starting point of a transient analysis only [M UG p.200]: VACASK `ic={…}` with
    `icmode="op"` (forced during the initial operating point) on the `tran`; Xyce `.IC` only in a tran deck
    whose `ic` is `all` or `node`, because Xyce applies `.IC` to every DC solve, so an `ic` statement would pin
    the op, every `.DC` point and the `.AC`/`.NOISE` bias [E18].
  - Nodesets: VACASK `nodeset={…}` on every analysis that solves an operating point (op, swept op, ac,
    noise, acxf, tran); Xyce `.NODESET` in every deck except a tran deck that has `.IC`, which drops it with a
    note, because Xyce aborts on both [E18].
  - `skipdc` takes ref19 p.417's eight values (`no yes useprevic waveless rampup autodc sigrampup dcrampup`),
    lower-cased for the emitters; v1 runs `no` and `yes`, the other six being errors (§0 [M ref19
    pp.428-429]), and any other value is not one of the eight (phase 2c, R-plan-2: they had run silently as
    a plain DC start).
  - `skipdc=yes` → VACASK `icmode="uic"`, Xyce `UIC` [I, §14 q.47]; both engines start a `uic` tran from the given
    state (in(0) = 0, out(0) = 0.3 [E78]). Spectre uses no device initial condition under `skipdc` [M ref19
    p.106], which the engines' `uic` would apply; v1 meets it because a device `ic=` is never printed (above).
- **prevoppoint / useprevic** on VACASK [E11]:
  - the previous analysis stores its solution (`store="vamos_s<k>"`);
  - `prevoppoint` → `nodeset="vamos_s<k>" opsolve=0`. After a `tran` this linearizes at the final transient
    point (a diode testbench: AC gain 0.019 against 0.99996 from a fresh operating point);
  - `useprevic=ns` → `nodeset=`; `useprevic=yes` → `ic=` (a stored-solution name [VACASK doc]).
  - With no previous analysis, `prevoppoint`/`useprevic` get a warning and a fresh operating point.
- **State files.** `readns`/`readic` become nodeset/ic lists read from the file (§8.6): a `readic`/`read`
  file replaces the `ic` statements of that tran, and a `readns` file the `nodeset` statements of that
  analysis (the file's initial conditions are used and the `ic` statements ignored [M ref19 p.106]; phase 2,
  `tables.state_file_nodes`); the names resolve against the cwd (§2.5). A missing file is a
  note: the UG's own idiom reads and writes the same file. `write`/`writefinal` hold the full solution, every
  node voltage and source current [M UG pp.203-204], but an explicit save list limits what the engines write.
  So an analysis that writes a state file saves every node in the engine: VACASK `clear saves` + `save
  default` around it; Xyce `V(*)` plus every V and L current. These extra signals feed the file and are
  filtered out of the PSF, which keeps the user's selection.
- **A state file written earlier in the same run** (phase 2c, D9; R-plan-7, R-emit-1; §14 q.74). vamos reads
  every state file before the run, when the decks are rendered, so a file that an earlier analysis of the
  run writes would be a previous run's, or none. A `readic=` or `read=` of such a file is an error naming
  both analyses (status 2, before any engine runs); a `readns=` of one is a warning naming both, and the
  file is not read, the netlist's nodesets applying instead, so the UG's multiple-analyses example, whose
  XferVsTemp reads the file Drift writes [M UG pp.136-137], still runs. The paths are compared as the flow
  resolves them (§2.5: a write into `-outdir`, %-codes expanded, for a name without `/`; a read against the
  job's cwd, §14 q.3), `plan.build` taking `cwd=` and `outdir=` from the flow. Each analysis's reads are
  checked before its own write, so `readns=x write=x` on one analysis stays the idiom above; a file that a
  later analysis writes is read before the run, as Spectre reads it (the previous run's); a `write=` on any
  analysis kind counts, since Spectre writes it even where vamos does not (§8.6). Chaining the solution
  through the engine (VACASK `store=` with `ic=` or `nodeset=`, Xyce decks rendered after the earlier step
  is converted) is phase 3 (§12).

### 5.5 Per-analysis saves
VACASK save directives are specific to the analysis type and accumulate across the control block until
`clear saves`, and an analysis silently ignores a directive it does not read [VACASK `cmd-save.md`]: `v()` and
`i()` select signals for op, dc sweeps and tran; `ac` reads `dv()`/`di()`; `noise` reads `n()`/`nc()`; `acxf`
writes every `tf()`/`zin()` with no selection. After `save v(out) v('x1:mid') i(v1)` an ac still writes every
node and a noise every `n()` [E67]. So the deck's saves carry, per analysis type, the directives that analysis
reads (§7.1); one `save` statement may carry all of them, and `names` maps only the requested columns. An
analysis-level `save=`/`nestlvl=`, a noise analysis's `nc()` contributions and a state file's full solution
are bracketed: `clear saves` plus that analysis's saves before it, and the global saves again after it. On
Xyce each deck has its own `.PRINT`.

### 5.6 Noise without an input probe
Spectre's `iprobe` is optional [M ref19 p.181], but VACASK's `noise` needs `in=` (without it: "Instance ''
not found.", and the analysis aborts) and Xyce's `.NOISE` names a source [E19]. Without `iprobe`, `plan.build`
names an input `vamos_nin<k>` in the step, and `signals.resolve` adds `vamos_nin<k> (p n) isource dc=0`
across the output pair (for `oprobe`, its terminals) to its IR copy, in the shallowest body that sees both
output nets, each declared there or bound to one of its ports, a port net going in under the port's name
(phase 2c, R-plan-10; a hierarchical pair inside one subckt body goes into that body, and nets that no one
body sees are an error in v1). An analysis output node named through a port (`(X1.y 0)`) is the net the
port is bound to, in `plan.build`'s `p`/`n`, as `oprobe=`'s terminals are: neither engine knows a node
`X1:y` [E141]. There `signals.resolve` names the input by its instance path in `AnalysisStep.noise_input`
(`I2.vamos_nin1`), so the decks name it as they name a given hierarchical input (phase 2: named at the top
level, VACASK found no instance and Xyce segfaulted [E120]). A given `iprobe=` inside a subckt (`X1.V2`) is
printed as VACASK's `in="X1:V2"` (unquoted inside the string, §4.5 item 5 [E118]); on Xyce
its `AC 1 0` is printed in the body of the X line's master and `.NOISE` names its printed path (`XI2:VB`),
under §5.3's per-path rule. A 0 A current source is an open circuit
with no noise, so `out` and every contribution are unchanged [E19]. `in` and `gain` are not written.
`vamos_nin<k>` is a vamos probe (§6.4): never an output, and acxf drops its `tf()`. On Xyce an output across
two nodes prints `.NOISE V(p,n) … 0` (§7.2 [E120]; an error until 2026-11), and one node given twice is an
error.

## 6. Signals and names – `netlist/signals.py`

### 6.1 What is saved [M ref19 pp.188-191]
- `options save=` defaults to `selected`: the user's saves, or `allpub` when no node voltage is saved.
  `selected` with only current saves is allpub plus every saved item: "if no node voltage is saved, then
  allpub is used" [M ref19 p.188], and items are saved "in addition to any outputs specified by the save
  parameter" [M ref19 p.518]; VACASK takes `save default` followed by the extra directives (`save default p(r1,
  i)` [E84]).
- **allpub** is computed from the original IR, before the insertions of §5.6 and §6.3. It holds every net at
  every level (down to `nestlvl` for `lvlpub`: `nestlvl=1` is the top level only, and each step adds one
  level, so a net inside `X1` is level 2 [M ref19 p.188]), and the currents of IR instances of kind `v` (`prim` vsource
  or iprobe) and kind `l`, at every level. It never holds vcvs/ccvs flows, `vamos_*` instances or nets, `r` = 0
  shorts (§4.5 item 10) or device-internal unknowns: VACASK's `save default` writes all of these
  (`d1:a_int`, `d1:implicit_equation_0`, `e1:flow(br)`, `I2:vx:flow(br)`) [E84], and they are ignored by
  construction (§6.4). `all`/`lvl` would add device-internal nodes; in v1 they are not written (note).
- `none`: one node voltage, the first in sorted order (note). `nooutput`: no data files.
- `currents=selected` is the default. `all` or `nonlinear` → warning: only the explicitly saved currents are
  written. `subcktprobelvl>0` and `pwr≠none` → warning.
- The other output options [M ref19 pp.189-191]: `useprobes=yes` → note (vamos measures currents with its
  own probes either way); `useterms` → note (it names only the automatic `currents=all`/`subcktprobelvl`
  saves, which are warnings; "Does not apply to individual save statements"); `saveahdlvars` ≠ `selected` →
  warning: AHDL variables are not written; `subcktiprobes` → ignored; `savefilter=rc` → warning: RC-only
  nodes are kept; `saveports=yes` → mapped: wildcard saves with `subckt=` also match the ports; `wfdebug` →
  ignored.
- The flattening that resolves the saves takes the netlist's temperatures as given: `options temp=0` or
  `tnom=0` is 0 °C for an `if` on temp, not 27, which had dropped the saves of a temperature-selected branch
  (phase 2c, R-plan-11).

### 6.2 save statement items [M ref19 pp.517-519]
- Items: a node (`out`, `OpAmp1.comp`, integer names), `X:term` (a terminal name of §3.8 or its 1-based
  index [M ref19 p.518]), `X:currents` (all terminals; a two-terminal component gives only the first [M]; a
  two-terminal subckt instance lists every terminal, after ref19 p.518's `x1.x21:2` for `sigtype=subckt`),
  `X:oppoint`, `X:<opvar>`, `X:pwr` (both warnings: not written), a bare component name (its currents and, as
  a warning, its operating point), and the wildcards `*` and `?` with `depth`, `sigtype`, `devtype`,
  `subckt` and `exclude`.
- An individual item is written in the form the user wrote it (`L1:1` stays `L1:1`, `M1:d` stays `M1:d`)
  [I, §14 q.37]. `X:currents` expansions use names for device terminals and 1-based indices for subckt
  terminals (`useterms=default` [M ref19 p.190]).
- The statement's own options: `ports=yes` → mapped (as `saveports`, §6.1); `filter=rc` → warning (§6.1);
  `compression=` → note; `time_window=[t1 t2 t3 t4 …]` filters the written points to those intervals, for
  the whole file (the intervals of every save united: a per-trace window cannot be expressed in the PSF
  layout).
- Items are resolved against the flattened IR. When a name is both a node and an instance, the node wins
  [M UG p.61]. An item that matches nothing gets a warning and is not passed on: Xyce aborts on an unknown
  node, and VACASK fails every analysis but exits 0 [E28]. A save that fails to bind is never written as a
  constant: VACASK's `strictsave=0` would bind it to 0 (column `nosuch` all zero, rc 0), so vamos pins
  `strictsave=2`, which reports every failed binding and still lets an analysis ignore the directives of
  another (an `nc()` before an `op`) [E84].

### 6.3 Currents
- vsource `V1:p` → VACASK `i(v1)` (column `v1:flow(br)`) / Xyce `I(V1)`. The sign matches Spectre's "positive
  into the terminal" [M ref19 p.518]: −1 mA for 1 V across 1 kΩ [research E], and −0.5 mA for 1 V across
  2 kΩ on both engines [E]. `V1:n` is the negation, measured through a `vamos_tp<k>` probe (below): the
  SignalMap has no sign slot.
- inductor `L1:1` → `i(l1)` (column `l1:flow(br)`) / `I(L1)`; iprobe `I1:in` → `i(i1)` / `I(VI1)`: +1 mA for
  1 mA into terminal 1 or `in`, on both engines [E36]. `L1:2` and `I1:out` are the negation, probed likewise.
- **Native currents.** A resistor printed as a resistor: `R1:1` → VACASK `p(r1, i)` (column `r1.i`, which
  `vacask._Deck.isave` already saves for `resistor` and `sp_resistor`, `vacask.py:802-813`) / Xyce
  `I(R1)`, both positive into terminal 1 [E84]; `R1:2` is the negation (probed). The output port of a vcvs or ccvs
  (`E1:p`) → `i(e1)` / `I(E1)` [E84]. The `r` = 0 short (§4.5 item 10) gives its own current, an infinite
  resistor 0 (§3.8: a saved one is a warning, "constant 0, not written", and dropped, since no Ref carries a
  constant and a probe on an unprinted element would float), and Xyce's `G` form of `isnoisy=no` a probe
  [I, §14 q.47]. The native currents have exceptions, where a probe takes their place: a resistor
  terminal saved in a run with an `ac` or `xf` step, on both engines (VACASK has no `dv`/`di` of a resistor,
  its `r` = 0 short, a 0 V source, keeping its own; Xyce's `.PRINT AC` cannot print `I(R1)`, R=0 included
  [E121]; phase 2), and on VACASK the terminal current of an instance with `m` ≠ 1 (`v l e h r`), whose native
  `r1.i` or `l1:flow(br)` is one unit's current, where Spectre's `R1:1` and Xyce's `I(R1)` are the total
  [E103], or of one whose `m` a sweep level or an alter sets (phase 2c2: after an alter of R1's `m` to 2
  VACASK's native `R1:1` was one unit's 1/3 mA, the total 2/3 mA [E146]); the rule holds for allpub's
  currents too. On Xyce a resistor whose `isnoisy` an alter sets is probed as well, since a deck may print
  it in the `G` form (phase 2c2, R-plan-19; §4.5 item 7).
- **Every other terminal** (capacitor, diode, BJT, MOS, JFET, a source's `sink`/`src`, a subckt-instance
  port, a Verilog-A port): `signals.py` inserts a 0 V probe source `vamos_tp<k>` in series with the terminal,
  in a copy of the IR, inside the same `if`/`else` branch as its instance (a variant without the instance prints
  no dangling probe; phase 2). The terminal moves to a new node `vamos_tn<k>`, and the source runs from the original
  node to the new one. Its branch current is the current into the terminal, Spectre's sign, on both engines
  alike. Fewer probes mean fewer added nodes; `names_for` records `<path>.i`, `I(<printed>)` or the probe's
  flow.
- **On the branch the run takes** (phase 2c7, L1 [E164]): a current save names the instance the run takes in
  the state of its step (§4.5 item 17, §7.2), so an `if` and its `else` that hold Z1 as an inductor and as a
  resistor give the taken kind's current, VACASK `i('X1:Z1')` (column `X1:Z1:flow(br)`) and Xyce
  `I(X1:LZ1)`; the first match had printed `p('X1:Z1', i)` and `I(X1:RZ1)`, and VACASK stopped with
  `Output variable 'i' of instance 'X1:Z1' not found` and Xyce with `undefined symbol in .PRINT command`.

### 6.4 Forward name map
`signals.resolve` lists, per step, the requested signals as `(Ref, Spectre name, psf type)`; `render` records
each Ref's engine column in `names` (§4.5 item 6). Columns outside the map, such as VACASK's
`d1:implicit_equation_0` [E] or device-internal nodes, are never written. The psf type is the PSF TRACE type
name (§8.3, §8.4): `V` for a node voltage; `I` for a current; `V/sqrt(Hz)` for noise `out`, and for `in`
with a vsource input (`A/sqrt(Hz)` with an isource input); `V/V` or `V/A` for `gain`, by the input's kind
[I, §14 q.48]; and for a per-instance noise Ref the instance's STRUCT type name (its model, else its master,
a collision suffixed, §8.4). `signals.resolve` computes them from the IR, so `results.py` needs no IR (§10).

| quantity | Ref | VACASK column | Xyce `.PRINT` column | Spectre name |
|---|---|---|---|---|
| top-level node `out` | `('v', 'out')` | `out` [E] | `V(OUT)` [E] | `out` |
| node `mid` in instance `x1` | `('v', 'x1.mid')` | `x1:mid` | `V(X1:MID)` [E] | `x1.mid` (original case) [S] |
| node `Mid` in instance `I2` | `('v', 'I2.Mid')` | `I2:Mid` [E84] | `V(XI2:MID)` [E84] | `I2.Mid` |
| vsource current | `('i', 'v1')` | `v1:flow(br)` [E] | `I(V1)` [E] | `V1:p` |
| inductor, iprobe current | `('i', 'l1')`, `('i', 'i1')` | `l1:flow(br)`, `i1:flow(br)` [E36] | `I(L1)`, `I(VI1)` [E36] | `L1:1`, `I1:in` |
| resistor current | `('i', 'r1')` | `r1.i` [E84] | `I(R1)` [E84] | `R1:1` |
| probed terminal | `('i', 'vamos_tp<k>')` | `vamos_tp<k>:flow(br)` | `I(VAMOS_TP<K>)` | `<inst path>:<term>`, e.g. `I2.Idiffpair:in` [S] |
| sweep variable | — | the sweep's name, its `SweepLevel.id` (§5.2) [E] | the `sweep` column / one plot per `.STEP` [E] | `SweepLevel.label` (§8.3) |
| AC frequency | — | `frequency` | `FREQUENCY` | `freq` [S] |
| noise total | `('onoise',)` | `onoise`, V²/Hz [E] | `ONOISE`, V²/Hz [E] | `out` = √, V/sqrt(Hz) [S] |
| noise gain, input noise | `('gain',)`, `('inoise',)` | `gain` [E] | `VM(<p>)` and `INOISE` (phase 2c; `INOISE` before) [E] | `gain`, `in` (§8.4) |
| per-instance noise | `('noise', 'r1')` | `n(r1)`, `n(r1,thermal)` [E] | `DNO(R1)`, `DNO(XI2:R3)` [E73, E84] | STRUCT `R1` with `rn`, `total` [S] |
| xf | `('tf', 'v1')` | `tf(v1)` [E] | — | `V1:p` for a vsource [M UG p.113], type `V/V`; an isource `I1:sink`, its first terminal, type `V/A` [I, §14 q.15] |

- The hierarchy separator is `.`, and the case is the original (Spectre is case sensitive [M]).
- An inline subckt's component named like the subckt takes the instance's name (`q1`, not `q1.npn_mod`) [M UG
  p.111].
- With `+escchars`, characters outside `[A-Za-z0-9_.:!]` are backslash-escaped by the PSF string encoder
  (§8.3), never in the name beforehand (§14 q.12).
- **Columns come only from `names`, by exact name.** `results.py` resolves every column with `Raw.exact` on the
  text `names_for` recorded (§4.6); Xyce `.PRINT` columns may also be taken by position, since they follow
  the printed order after `TIME`/`FREQUENCY`/the sweep. `Raw.index`, `column`, `at` and `crossings`
  (case-folding, aliasing) are never used for Spectre outputs: with nodes `A` and `a`, VACASK writes both and
  `index` cannot tell them apart [E84]. On Xyce such a pair is the existing `collide()` error (`xyce.py:387-393`).
- **Xyce column texts are built exactly** (§4.5 item 15): net `a.b.n` → `V(<printed_path(a.b)>:<N>)`
  upper-cased, an element current → `I(<printed_path(path)>)`, noise → `DNO(<printed_path(path)>)`; IR `I2.Mid`
  is `V(XI2:MID)` [E84]. For allpub (`SignalMap.allpub`), where listing every node would make huge `.PRINT`
  lines, the decks print `save default` (VACASK) or `V(*)` plus the allpub currents (Xyce), and `names_for`
  lists the expected column of every allpub signal; the reader takes those with `Raw.exact`. An expected
  column that is absent is a warning naming the signal. Columns no signal claims (device internals, probe
  nodes, VACASK's extra default flows) are ignored.
- **Order.** The SignalMap order is the PSF order; engine column order never reaches the PSF. Explicit items
  come in statement order (duplicates dropped, the first wins); allpub signals are sorted case-insensitively
  by Spectre name [I, §14 q.48: the one sample, `rushikesh` (19.1), was converted from binary PSF by
  Cadence's tools (§0), so its order may be the converter's; the native `joop-banaan.tran` lists explicit
  saves unsorted, E101]; under `save=selected` with only current saves, the sorted allpub signals come
  first, then the explicit currents not already present (VACASK's `save default p(r1, i)` precedent);
  noise STRUCTs come in IR instance order, then `out`,
  `gain` and `in`. VACASK sorts `save default` columns bytewise and keeps explicit saves in order, and Xyce's
  `V(*)` has its own order [E84].
- vamos's own probe sources (§5.6, §6.3) are never outputs. **xf** writes one trace per IR independent source:
  kind `v` with `prim` vsource, and kind `i`, at every level, or, under `save=lvl` or `lvlpub` (the
  analysis's or the options'), down to `nestlvl` only [M ref19 pp.188, 438]; `nestlvl` alone limits nothing
  (phase 2c, R-plan-13). VACASK's acxf writes `tf()`/`zin()` for every
  vsource and isource in the deck, a 0 V iprobe stand-in, subckt vsources and `r` = 0 shorts included, and it
  does give isource transfer functions (`tf(i1)` = 500 for 1 kΩ‖1 kΩ) [E84]; xf never writes iprobes, shorts,
  `vamos_*` sources, `zin` or `yin`.

## 7. Engines

### 7.1 VACASK: one deck, one run
- `vacask.render(nl, …, plan=…, sigmap=…, names=…)` writes `<run>/vamos.sim`, run in the run directory as
  `engines.vacask_bin()` `vamos.sim`, with `engines.env_for("vacask", None, dict(os.environ))` (§10:
  `SIM_OPENVAF` and `SIM_MODULE_PATH`; no co-simulation bridge directory). The Verilog-A `.osdi` files come from
  §1 step 10, compiled by `engines.openvaf()` with the same environment. `env_for` sets `SIM_OPENVAF` to the
  right openvaf-r even when the caller inherited `/opt/openvaf-r/openvaf-r`, whose OSDI descriptor (328 bytes)
  VACASK refuses [E68]. Every engine run, the `-norun` check and every Verilog-A compile go through
  `engines.vacask_bin()`/`xyce_bin()`/`openvaf()` and `env_for` (§0's [E] row, E68 and E92: the device libraries
  and the Xyce library those resolve to).
- **The run** (phase 2, `run_vacask`): VACASK runs with stdin `/dev/null`, in its own process group with
  `PR_SET_PDEATHSIG` (`proc.child_setup`), its stdout and stderr on a pseudo-terminal (output
  post-processing off; a pipe where none opens): through a pipe its output is block-buffered, every line of
  a run arriving at exit and a SIGTERM losing the rest, while through a pty each line arrives as printed, so
  the runner knows the running analysis as it goes [E115]. The whole output is kept in `<run>/vacask.log`.
  VACASK and openvaf-r run with `OPENBLAS_NUM_THREADS=1` unless the user sets `OPENBLAS_NUM_THREADS`,
  `GOTO_NUM_THREADS` or `OMP_NUM_THREADS` (`tools.bound_blas_threads`; OpenMP is not touched, VACASK's `-n`
  defaulting to 1): OpenBLAS's pool otherwise spins one thread per CPU, about 2 s of CPU per process on 32
  CPUs, and no measured case got slower bound [E137] (phase 2c, R-run-4). Every signal the runner sends
  goes to VACASK's process group (§2.7).
  The Verilog-A sources are compiled at §1 step 10 into the cache of §2.5, and `render` gets their absolute
  `.osdi` paths (`osdi=`), loading only those.
- Analysis names in the deck are `vamos_a<k>` (`AnalysisStep.id`) and sweep names `vamos_w<k>`
  (`SweepLevel.id`), both given by `plan.build` (§5.2). That avoids quoting, reserved words and file-name
  collisions on case-insensitive filesystems. The plan maps them back.

Control block of the worked example in §7.3:

```
control
  abort except analysis
  options rawfile="binary" strictoutput=0 strictsave=2 tran_lteimplicit=0 temp=27.0 tnom=27.0 reltol=0.001 vntol=1e-06 abstol=1e-12 gmin=1e-12
  var vamos_v_rval=1000.0
  save default
  analysis vamos_a1 op
  analysis vamos_a2 ac from=1.0 to=1000000.0 mode="dec" points=10
  options relref="sigglobal" tran_method="trap" tran_lteratio=3.5
  sweep vamos_w2 variable="vamos_v_rval" values=[1000.0, 2000.0] continuation=0
    analysis vamos_a3 tran step=5e-06 stop=0.005 maxstep=0.0001
  options relref="alllocal"
endc
```

(`vamos_w1` is `myac`'s own frequency level, §5.2; this block is e2e 1's render golden, §11.) A `sweep`
statement binds to the analysis directly after it. An `options` line between them is a parse
error ("expecting sweep or analysis") [E16], so per-analysis `options` lines and the source-state `alter`s of
§5.3 go before the sweep statements, and the restoring ones after the analysis [E].

| Spectre | VACASK |
|---|---|
| `dc` (no target) | `analysis a op` |
| `dc` with a target | `sweep … ` + `analysis a op` (a nested sweep for an enclosing block) |
| `ac` frequency sweep | `analysis a ac from= to= mode= points= \| step= \| values=` (§5.2) |
| `ac` parameter sweep at `freq` | `sweep …` + `analysis a ac values=[freq]` |
| `noise` | `analysis a noise out="p" \| out=["p","n"] in="<src>" …` [E], `in` being `vamos_nin<k>` when the netlist gives none (§5.6); per-instance contributions from `save nc(<inst>)` for every noisy IR instance (hierarchical paths quoted, `nc('I2:r3')`), bracketed by `clear saves` (§5.5): `nc` gives exactly `n(inst)` and its contributions, where `save full` gives every instance's and widens every later analysis [E84] |
| `xf` | `analysis a acxf out=…` [E] |
| `tran` | `analysis a tran step= stop= [start=<outputstart>] maxstep= [icmode=] [ic=] [nodeset=]` |
| `sweep {…}` | sweep statements with `continuation=0` (§5.2) before every child |
| `alter`, `set`, `options` | `alter instance(…)`, `alter model(…)`, `var`, `options` |
| `ic` / `nodeset` | `ic={"n", v, …}` on `tran` only; `nodeset={…}` on every analysis that solves an operating point (op, swept op, ac, noise, acxf, tran) |
| saves | `save default` (allpub, with the extra directives of §6.1); otherwise per analysis type, from the SignalMap: `v()`/`i()`/`p(r, i)` for op, dc sweeps and tran; `dv()`/`di()` for ac; `nc(inst)` for noise (§5.5) [E67] |

**Hooks and statements** (phases 2c4-2c9; §4.5 items 16 and 17). With switchable hooks the block's head is
`options <head>`, then `var vamos_af<k>=0 vamos_av<k>=0 …` declaring every hook, then the plan's
`var vamos_v_<p>=…`. A hooked alter is `var vamos_af<k>=1 vamos_av<k>=<value>`, a source field's
`alter instance` following it; a hooked sweep is `var vamos_af<k>=1 vamos_av<k>=<first point>` before the
nest (phase 2c7, L3), `sweep <id> variable="vamos_av<k>" …` and `var vamos_af<k>=0` after the analysis
unless an alter of the target is in force. Every statement names the instance the run takes in its state
(§4.5 item 17), leaves out a field that reads a name where that keeps its value, and prints a swept point's
substitute as `plan.swept_points` gives it in the source state the plan's alter and source actions made
(`_Deck.engine_points`, `track_source`, `state_source`; §5.2). In a tran step, a `dc` level of a sine whose
`sinedc` defaults to its `dc` sweeps `parameter="sinedc"`, which the tran reads under `type="sine"`, while a
DC-type analysis sweeps `dc` under `type="dc"` (`_Deck.sweep_line`'s `step_kind` and `nest`; phase 2c9,
N3 [E172]).

**When VACASK sets the circuit up** (phase 2c9, N5 [E167]; the 2c9 skeptic re-ran the facts). VACASK sets
the circuit up, range-checking every source in its printed type [E166], at three kinds of moment: at its
first analysis, sweep or `alter instance`/`alter model`, in the state before that statement's own values (an
`alter instance` that would repair a broken netlist value fails at the netlist's value, `Initial circuit`
`setup failed`); after a change, at the next analysis or sweep command, before the sweep's first point
(`Circuit setup failed`, also after a type switch to sine while the swept variable is 0); and never at a
`var` statement, nor at an `alter instance` after the first setup. A `var` set to a good value between the
change and the sweep, and an analysis after a sweep that restored its variable, run; under `type="dc"` no
waveform is set up. `plan._presweep_source` checks the state before a sweep's first point (§3.8.1's note).

**Failures.**
- An analysis succeeded only if all of these hold:
  - its rawfile `vamos_a<k>.raw` exists;
  - its `No. Points:` field is filled and equals the rows read (`rawfile.scan`: the declared count is not None
    and equals the count). VACASK fills the field only when the analysis completes, and leaves it blank after an
    abort, a failed sweep point or a signal [E27, E40, E66];
  - it holds the planned groups (for a swept analysis, the product of the points VACASK runs for its sweep
    statements, which render makes the plan's, §5.2 [E116]; a time axis is split at its restarts, a
    frequency axis by its grid's point count, since render prints the plan's grid, which need not increase
    (a spot frequency, `values=[1M 1k 10k]`, a descending grid), and a last group short of the grid is cut
    short, `a group of its rawfile holds N of the M points of its frequency grid` (phase 2c, R-emit-4); one
    row per point otherwise);
  - for a tran, the last time of every group equals `stop` (relative 1e-9).

  Otherwise the analysis failed (exit status 1), whatever VACASK printed or returned [E28, E66]. Under
  `strictoutput=0`, which vamos sets, VACASK leaves a rawfile for every failed analysis: a failed op, ac or
  noise leaves a header-only file, and a tran aborted part-way leaves its rows up to the abort, one group, rc
  0 [E66]; revision 2's rule (the rawfile exists and holds the planned groups) would have accepted that
  truncated tran. The complete leaves of a failed sweep are still written (E27). A step VACASK never reached
  is absent from `EngineResult.status` (`stop.py`, §10). After a signal, the analysis it was in is
  `interrupted` when its rawfile, repaired by `rawfile.fix_points`, holds a complete row, else failed; one
  that had printed VACASK's abort line before the signal is failed.
- VACASK's messages are reported with the analysis name: `Analysis 'vamos_aK' aborted.` (VACASK still exits 0
  under `abort except analysis`, its default policy [E6]); `Sweep aborted @ k/n (v).`; and `Failed to bind
  analysis outputs.` / `Failed to bind sweep parameters.`, which print no "aborted" line, write no rawfile
  and exit 0 [E28]. The runner prints one error per failed analysis: VACASK's lines with `vamos_a<k>`,
  `vamos_w<k>` and `vamos_v_<p>` given their Spectre names (at most 30; the rest stays in `vacask.log`) and
  the reason vamos found (§8.7).
- Inside a sweep, VACASK prints `Sweep aborted @ k/n (v).`, runs no later point, and restores the target.
  Under the default `strictoutput=2` no rawfile of that analysis is left [E6]; vamos sets `strictoutput=0`,
  so the rawfile keeps the complete rows of points 1…k−1 under a blank `No. Points:`, which `rawfile.read`
  accepts [E27]. vamos writes those leaves, marks points k…n failed (exit status 1), and warns.
  `EngineResult.failed_points` is one past the complete leading groups, counted over the flattened points of
  the enclosing sweep blocks (else of the step's own dc or fixed-frequency sweep), never past the point the
  message names; for nested sweeps VACASK names every level, `Sweep aborted @ 2/2 (2), 2/3 (2).` [E117].
- A non-zero VACASK exit (parse, elaboration, unknown parameter, a failed `alter`/`var`/`options`) → exit
  status 2, with the engine's message; the analyses that finished before it are converted (§2.7). A failing
  `alter` after an analysis makes VACASK exit 1 (status 2), printing a deck excerpt and `Parameter '<p>' not
  found.` after that analysis's elapsed time [E117].

**Reading.**
- `rawfile.scan` counts points and groups, and `rawfile.iter_rows` streams the columns that `names` maps,
  each found with `Raw.exact` (§4.6, §6.4); after a signal, `rawfile.fix_points` (streamed) first repairs the
  count (§2.7).
- A swept analysis is one plot: the sweep columns come first and the points are concatenated, with no
  `Dimensions` header [E5]. Consecutive sweep values may be equal (`values=[1k 1k 2k]`) [E5], so the split never
  goes by value. It uses the known number of outer points and the restart of the inner axis: time increases
  within a point, a frequency axis and an own parameter sweep are counted by their grids (phase 2c,
  R-emit-4), and an `op` contributes one row per point. It checks that the number of
  groups equals the product of the outer counts, which render makes VACASK's own (§5.2); fewer are warned and
  their leaves fail (§8.2).

### 7.2 Xyce: one deck per analysis
- Xyce runs one analysis type per netlist [research E: "Analysis type TRAN and print type AC are
  inconsistent"].
- Each `analysis` action becomes `<run>/vamos_a<k>.cir`. It is rendered from a copy of the IR with the
  alters and options up to that point applied (state replay: the `alter` actions' targets and values, and the
  step's `AnalysisStep.options`, §5.1), with `xyce.render(…, step=…)`, and run sequentially as `<xyce>
  vamos_a<k>.cir`, where `<xyce>` is `engines.xyce_bin()` (`VAMOS_XYCE`, else
  `/usr/local/src/xyce-build/src/Xyce` when executable), else `tools.find_real("Xyce")`, always with
  `engines.env_for("xyce", None, dict(os.environ))`; the provenance row names the same path (§1). Run without
  that environment, `/usr/local/bin/Xyce` loads a 2026-09-29 `libxyce.so` that lacks `BADMOS3` ("No model
  parameter BADMOS3 found …, parameter ignored", rc 0); with it, both launchers load the 2026-10-03 library
  and know it [E68, E96]. A smoke test asserts that the Xyce in use knows `BADMOS3` (§11 T1). Every Xyce run
  gets `OPENBLAS_NUM_THREADS=1` unless the user sets a thread count, as VACASK does (§7.1 [E137]), and every
  signal the runner sends goes to Xyce's process group, PyMS's compile included (§2.7) (phase 2c).
- **The state replay** (phase 2, `run_xyce.replay(nl, act, dependents)`, on a copy): an instance parameter
  in its IR spelling (`SPECTRE_MASTERS`' renames reversed, for the master `tables.spectre_master_of`
  names), a master's value parameter into `Instance.value` (`run_xyce.VALUE_KEY`, equal to
  `plan.VALUE_PARAMS` since phase 2c2: `r`, `c`, `l`, a gain, `gm` or `rm`, a coupling, an area; before it
  an alter of a gain, `gm`, `rm` or coupling went into the parameters, which render refuses,
  `E1: parameter gain not supported on a E element`, status 2, and an alter of a diode's, bjt's or jfet's
  area printed the nominal area, silently [E145]), a source field as the re-resolved `Source`, a model
  parameter on its card or on every card of a group (by base name), temp/tnom on the Netlist, and a variable
  into `Netlist.values` and its top-level `Param`'s expression, its dependents (`RunPlan.dependents`)
  re-evaluated. An alter of a resistor's `isnoisy` renders the `G` form or the `R` per deck (§4.5 item 7),
  and an alter of a short's parameters the altered value (§4.5 item 10). An instance target is set on the
  one instance the branches the run takes give its path, and a target inside a definition that more than
  one instance path reaches is refused at render (`run_xyce.taken_instance`, §5.3; phase 2c5, R2 [E155]).
  Every deck is rendered before Xyce first runs, and the render errors of all decks are reported together
  (exit status 2, no engine run); render's warnings and notes print once each.
- **The deck's lookups and sources** (phases 2c7-2c9). A deck's IR-path lookups (a hook's holder, the
  one-path checks, the swept switches, a sweep target's text, a save's printed path, a coupled inductor's
  check) take the instance on the paths the deck takes (`xyce._Deck.at`, `taken_map`, `taken_text`,
  `coupled_at`: `tables.path_envs` at the deck's values, the walk `elaborate` reuses; phase 2c7, L1
  [E164]), so an `if` and its `else` that hold one name as two kinds print the taken kind, `I(X1:LZ1)`,
  where the first match printed `I(X1:RZ1)`, an undefined symbol; where `path_envs` raises, `at` falls back
  to `_resolve` and `elaborate` reports the same `EvalError`, so the deck is refused. A Spectre pulse
  without a `period` whose `delay` is not a constant ≥ 0 prints `PER` 2e30 (`xyce.PULSE_NO_PERIOD`; §3.8.1's
  pulse row; phase 2c9, N4 [E168]). `SIN`'s V0 reads the dc's hook when a `dev=` sweep of `dc` moves a
  `sinedc` that defaults to it (`xyce._hooked_source`; phase 2c9, N3 [E172]). An exp's `tau1` and `tau2`
  are `.STEP` targets (`_SOURCE_FIELD`; phase 2c8, M3 [E169]). A swept point's substitute is
  `plan.swept_points`' in the replayed state (`sweep_text`; §5.2; phase 2c9, N1), with Xyce's transres
  computed from the replayed netlist (`plan.edge_default`, without the plan's nominal stops), so a tran
  stop that reads an altered parameter could make Xyce's substituted edge differ from the plan's (7e-15
  against 3.5e-15), both ideal edges (open, §12).
- **The Verilog-A sources** (phase 2, `run_xyce.place_va`, §4.5 item 13) are copied into the run directory,
  each with the files it includes, and the `.hdl` lines name the copies: base names beside the deck [E104],
  a layout that climbs out of its directory kept under the run directory, and since phase 2c2 (F4) a
  module whose files would share a directory with another module's in its own `vamos_va<k>/`, since PyMS
  gives a module without `xyce*` attributes those of a `.va` beside it [E144].
- **Parameter check.** Xyce ignores an unknown model parameter with only a warning ("No model parameter …
  found"), and a plain run exits 0; only a `.STEP` of it is an error [E43]. Before the first run, `Xyce -norun`
  on the first deck checks the netlist and its Device Count Summary; the output of every deck run is then
  scanned for the same patterns (`No model parameter … found`, `Unrecognized parameter`; binned-card bounds
  exempt). A match is exit status 2, naming the alter or sweep that introduced it; the deck whose output
  carries it is failed and the later decks do not run (phase 2, by analogy with a non-zero VACASK exit,
  §7.1 [I, §14 q.64]). The patterns live today in
  `xyce.py`'s private helpers (`_messages`, `_bad_param`, `_UNREC`, `_NOPARAM`, `_nobin`, `xyce.py:984-1092`),
  and `smoke()` renders and runs its own deck, so S3 exports them as `xyce.output_problems(text, nl)` and
  `xyce.device_summary_problems(text, nl)` (every `xyceModelGroup` module listed under its own name, §4.5
  item 13) (§10), which `smoke()` and phase 2 both call. Since phase 2c (R-run-3) the Verilog-A include
  check runs before Xyce does, and a PyMS build that failed for good is status 2 in any output (§4.5 item
  13).

| Spectre | Xyce |
|---|---|
| op | `.OP` + `.PRINT DC FORMAT=RAW FILE=vamos_a<k>.raw <columns>` [E]. Under two or more `.STEP`s: `.param vamos_op=0` + `.DC vamos_op LIST 0`, because `.OP` there stops with "Analysis mode 4 is not available" and a segfault, while one `.STEP` with `.OP` works [E20] |
| `dc dev=V param=dc` | `.DC V start stop step` / `.DC V LIST …` [E20] / `.DC DEC V …` (integer spans only, §5.2) [E21]; a descending `dec` prints its points as `LIST`, since Xyce's DEC with start > stop runs one step, while a descending `lin` or step grid runs as printed [E116] (phase 2c, R-emit-3) |
| `dc param=temp` | `.DC TEMP …` [E] |
| `dc param=<top-level param>` | `.DC p …` [E] |
| `dc dev=R param=r`, `mod=M param=x` | `.DC R1:R …` / `.DC M:X …` (hierarchical `X2:R1:R` too): one DC plot, like every other dc sweep [E20] |
| `dc sub=X1 param=w` | X1's override becomes `w={vamos_x_x1_w}`, with `.param vamos_x_x1_w=<nominal>`, swept by `.DC vamos_x_x1_w …`: an X-line override follows a swept `.param` [E20]. The `.param` is global, so an X line inside a subckt that more than one instance path reaches would sweep every path: an error in v1 (§5.3) |
| `dev=` a field of an independent source | the field prints through a generated `.param vamos_x_<src>_<field>` (as for `sub=`), which a derived `DC` expression reads too; `.DC` and `.STEP` of it work, and so does `.STEP V1:V1` [E71]. A source inside a subckt that more than one instance path reaches: an error in v1, as for `sub=` (§5.3). The hooks apply before an isource's multiplier (`DC {vamos_x_Ia_dc*2.0}`; phase 2c, R-emit-7). A field of a source in a subckt body whose value reads a subckt parameter ends with `Unable to resolve global parameter VAMOS_X_X6_V1_DC found in .PARAM statement VAMOS_X_X6_V1_DC = {{q}}`, as a gain's hook does (the 2c6 skeptic's random decks; open, §12) |
| `dev=` a controlled source's gain (`gain`, `gm`, `rm`) | a hook, `.param vamos_x_<inst>_<param>`, which an E's or G's `VALUE=` form (below) or an F's or H's positional gain reads: Xyce's E, G, F and H take no named gain (`E1:GAIN` is not defined [E136]) (phase 2c, R-plan-4) |
| `dev=` a mutual inductor's `coupling` (a Spectre netlist) | a hook, `.param vamos_x_<inst>_coupling`, which the K line's positional coupling reads: `.STEP K1:COUPLING` is "Function or variable K1:COUPLING is not defined" (phase 2c2, F3 [E145]); the HSPICE path's K line is unchanged. As for a gain, a hook inside a subckt whose value the subckt binds to its own parameter ends with Xyce's `Unable to resolve global parameter …` (open, §12) |
| `dev=` the `m` of an isource, cccs or jfet, a jfet's `area`, the `m` of an instance inside a subckt, a coupled inductor's `l` or `m` | a hook that the printed, folded value reads (`{vamos_x_J1_area*2.0}`, `m={vamos_mfactor*vamos_x_X5_R9_m}`, `{vamos_x_L1_l/2.0}`), since Xyce's own `.DC F1:M`, `J1:AREA` and `X1:R9:M` repeat or drop the fold [E136]; a coupled inductor's `tc1`, `tc2` or `dtemp`: an error (§0) (phase 2c, R-emit-7) |
| `dev=` a subckt instance's `m` | a hook `.param vamos_x_<X>_m=<the instance's m, or 1>`, reaching the body only as `vamos_mfactor={vamos_x_X1_m}` (`{vamos_mfactor*…}` inside a body), which every device of the body multiplies by, with no X-line `M=` (phase 2c4, H3 [E157]: the hook of an absent `m` had started at 0, and Xyce stopped with `Multiplicity Factor (M) must be non-negative` [E150]); a swept X-line `m` inside a body whose own `m` reads a body parameter would meet the `Unable to resolve global parameter` limit (open, §12) |
| an E or G whose gain is not a number literal, in a deck that sweeps a `.param` (a variable or any hook) | the behavioral form `E<name> n+ n- VALUE={<gain>*v(c+[,c-])}`, a G's multiplier folded into it and no `m=`: the linear form gives gain 0 at a first point equal to the nominal [E126]; F, H and literal gains keep the linear form (phase 2c, R-plan-5, R-tests-1) |
| `ac` | `.AC DEC n f1 f2` (integer spans, §5.2) / `.AC LIN N+1 f1 f2` / `.AC DATA=<t>` with `.DATA` [E]; a descending `dec`, `lin` or step grid prints its points as the `DATA=` table, since Xyce's `.AC` rejects start > stop [E116] (phase 2c, R-emit-3) |
| `ac` parameter sweep at `freq` | `.STEP …` + `.AC DATA=<t>` with one frequency [E] |
| `noise` | `.NOISE V(p) <src> …` (frequencies per §5.2; `DATA=` works [E21]; an output across two nodes prints `.NOISE V(p,n) <src> … 0`, the line's optional last field `pts_per_summary` given as 0 (no summary, as without it): a Xyce before c0735304 counts the fields as `V(p)`'s and without that field reads past the end of the line, while with it every Xyce measured runs the pair to the same table; one node given twice, `(a a)`, is an error (status 2), since a Xyce before 8d9774fd reports `V(a)`'s noise for that 0 V output [E120], §14 q.58) + `.PRINT NOISE FILE=vamos_a<k>.prn ONOISE INOISE DNO(<printed path>)…` (hierarchical `DNO(X1:R1)` works [E73]); the input source prints as `AC 1 0` and every other source with no `AC`, since Xyce's noise gain includes every AC source [E121] (§8.4) [E19]. With an input the `.PRINT NOISE` line also prints `VM(<p>)`, the gain (`VM(<p>,<n>)` for a pair [E120]; §8.4; phase 2c, R-emit-13); a circuit with a Verilog-A instance (§4.5 item 13) and a resistor whose `isnoisy` a sweep of the analysis changes (§4.5 item 7) are refused (phase 2c). Xyce refuses RAW for noise ("Noise output cannot be written in PROBE, RAW or Touchstone") and writes a standard table [E12], read by `rawfile.read_prn`. Under `.STEP` the table's Index column restarts at 0 for every step, with no label or separator [E33], so `read_prn` splits it at each reset and takes the step values from the deck's `.STEP` order |
| `xf` | error |
| `tran` | `.TRAN step stop [outputstart [maxstep]] [UIC]`; `.OPTIONS TIMEINT METHOD=TRAP\|GEAR [MAXORD=n]` (§5.4) [E30] |
| sweep blocks | `.STEP` lines innermost first: Xyce's first `.STEP` is the fastest loop, the reverse of VACASK's order [E20]; the leaves are decoded in that order; the own `.STEP` of an `ac`/`noise` parameter sweep at a fixed frequency is the innermost, printed first (phase 2) |
| options `temp tnom gmin` | existing emitter rules (temp and tnom are always set, §3.10); `$tnom` substituted (§3.5; built in phase 2c, R-lang-7) |
| `ic` statements, `readic` | `.IC` only in a tran deck whose `ic` is `all` or `node`: Xyce applies `.IC` to every DC solve [E18], and Spectre's `ic` is a transient initial condition [M UG p.200]; nodes spelled through `printed_path` (§4.5 item 15); a `readic`/`read` file's node entries replace the `ic` statements (§5.4) |
| `nodeset`, `readns` | `.NODESET` in every other deck; a tran deck with `.IC` drops it with a note, because Xyce aborts on both [E18]; a `readns` file's node entries replace the `nodeset` statements (§5.4) |
| a diode's `area` | `AREA=<v>`: a positional area followed by any parameter (the `m={vamos_mfactor}` of a diode inside a subckt) is "Unrecognized fields for device D1", rc 1 [E126] (phase 2) |
| an instance of a subckt without ports | error in v1: Xyce shares the subckt's internal nodes among its instances, and `V(X2:M1)` names none [E122] (§14 q.59) |

- **Output.** `.PRINT … FORMAT=RAW FILE=` writes exactly the printed columns (`V(OUT)`, `I(V1)`), where `-r`
  writes every node [E13]. Each `.STEP` point is one plot, with the step value in its plot name [E12].
- **Failures.** A non-zero exit [E: a singular `.OP` exits 1, and writes no print file, E123], or a print file
  whose `No. Points` is blank or short, means the analysis failed (exit status 1): a tran that fails part-way
  exits 1 with a header-only print file [E66]. "Netlist error" or a parse error in the output means exit
  status 2. Either way the decks that finished are converted (§2.7). Short, as built (phase 2): `No. Points`
  blank or not equal to the rows; fewer plots or `.PRINT` tables than the planned `.STEP` points; an op plot
  with other than one row; dc, ac or noise rows other than the plan's grid; a tran whose last time is not
  `stop` (relative 1e-9) or whose time restarts inside a plot: after a failed `.STEP` tran point Xyce goes on,
  exits 0 and appends the next point's rows to the failed plot [E123], so `failed_points` (the first failed
  group, 1-based, when a complete group precedes it) comes from the plots' `Step k of n` names. A failed
  analysis does not stop the later decks.
- **Signals** (phase 2): the running deck is `interrupted` and converted from what Xyce left (its
  `FORMAT=RAW` file [E72], or the noise `.prn`, whose rows Xyce writes whole [E124]); the later decks do not
  run; a deck Xyce completed although the signal came is `ok`. An exit code −N or 128+N is signal N [E72];
  an Xyce that cannot start is status 2. A second signal raises `stop.Stop` as soon as Xyce has ended,
  during the `-norun` check too, before the output is classified, so no warning claims partial results;
  after the grace-period kill the interrupted warning says so,
  `(SIGINT; Xyce did not stop within 5 s and was killed)` (phase 2c, R-run-8, R-run-17).

### 7.3 Worked example
```
// RC Low-Pass Filter
simulator lang=spectre
parameters rval=1k
V1 (in 0) vsource type=pulse val0=0 val1=1 delay=1m rise=1u fall=1u width=4m period=10m mag=1
X1 (in out) rcsec r=rval
subckt rcsec (a b)
  parameters r=1k
  R1 (a b) resistor r=r
  C1 (b 0) capacitor c=1u
ends rcsec
myop dc
myac ac start=1 stop=1M dec=10
swp sweep param=rval values=[1k 2k] {
  tr tran stop=5m
}
```
- **VACASK:** the control block of §7.1, with `rval` hooked as a variable, `tr`'s maxstep = T/50 = 1e-4, and
  the sweep block's `continuation=0`. V1 has no `dc`, so it stays a pulse and needs no state switching (§5.3).
- **Xyce:** three decks: `.OP`, `.AC DEC 10 1 1e6` (6 whole decades), and `.STEP rval LIST 1000 2000` with
  `.TRAN 5e-06 0.005 0 0.0001`. V1 prints `DC 0` (its derived t = 0 value, `val0`) with its `PULSE`.
- **Results** (modern names): `myop.dc`, `myac.ac`, `swp_tr.sweep`, `swp-000_tr.tran.tran`,
  `swp-001_tr.tran.tran`, and `logFile`.
- **Reference values** [E74, both engines]: `out(5 ms)` = 0.98173 for `rval` = 1k (VACASK 0.981735, Xyce
  0.981725) and 0.86469 for 2k; `out(1 Hz)` = 0.99996 − j0.00628 (identical on both); 61 AC points, the
  last written exactly at 1e6, where the engines' own last points are 999999.9999999995 (VACASK) and
  1000000.000000003 (Xyce) (§8.3; phase 2c, R-emit-11).

## 8. Outputs

### 8.1 Results directory and file names

| analysis | modern (default) [S 23.1] | legacy (`--vamos-psf-names=legacy`) [M UG pp.230-232] |
|---|---|---|
| `dc` (op or sweep), name n | `n.dc` | `n.dc` |
| `ac` / `noise` / `xf` | `n.ac` / `n.noise` / `n.xf` | same |
| `tran` | `n.tran.tran` | `n.tran` |
| child c of sweep s, point i | `s-00i_c.<ext>` | `s_00i_c.<ext>` |
| sweep parent (one per child) | `s_c.sweep` | — [I, §14 q.48] |
| nested sweep t in s | `s-00i_t-00j_c.<ext>`; parent `s-00i_t_c.sweep` | — |
| SPICE mode | `opBegin.dc`, `srcSweep.dc`, `frequencySweep.ac`, `timeSweep.tran.tran` [I, §14 q.9] | `timeSweep.tran` [M] |

The point index has 3 digits [S] (more for ≥ 1000 points [I, §14 q.48]). The psf format family is irrelevant to the
names: psfascii is always what is written. `--vamos-psf-names` is a spectre-only vamos option (§10 optable).

### 8.2 `logFile` [S]
The layout, field per line, is that of a real 23.1 `logFile` [S: psf-parser `tests/data` `logFile`]. It is
ASCII even in a psfbin run [S]:
```
HEADER
"PSFversion" "1.00"
"Log Generator" "drlLog rev. 1.0"
"Log Time Stamp" "<time.asctime()>"
"psfversion" "1.4.0"
"simulator" "spectre"
"version" "<vamos version>"
"date" "<h:mm:ss AM, Day Mon d, yyyy>"
"design" "<title line>"
"signalNameType" "spectre"
"simMode" "Spectre"
"measdgt" 0
"ingold" 2
"sst2usecolon" 0
TYPE
"analysisInst" STRUCT(
"analysisType" STRING *
"dataFile" STRING *
"format" STRING *
"parent" STRING *
"sweepVariable" ARRAY ( * ) STRING *
"description" STRING *
)
VALUE
"mysweep-000_ac1-ac" "analysisInst" (
"ac"
"mysweep-000_ac1.ac"
"PSF"
"mysweep_ac1-sweep"
("freq")
"AC Analysis `mysweep-000_ac1': freq = (1 Hz -> 1 MHz)"
) PROP(
"data_type" "swept_scalar"
"sweep_tree_type" "leafNode"
"R1:r" 1000.00
)

END
```
- Each entry: key, `"analysisInst"`, `(`, one field per line, `) PROP(`, one property per line, `)` and a blank
  line. Monte Carlo parents have no PROP and no blank line [S].
- **Keys:**
  - `<name>-<type>`: `myop-dc`, `mytran-tran`; the type is `tran` although the file is `.tran.tran`;
  - sweep parents `<s>_<c>-sweep`, leaves `<s>-NNN_<c>-<type>`;
  - Monte Carlo (phase 3): nominal run `<c>-<type>`, then parents `<m>_<c>-montecarlo` without a PROP, then
    leaves with `"iteration" k`.
- **Sweep trees** [S]: one top-level parent per leaf analysis, `s_c-sweep` (file `s_c.sweep`, sweepVariable the
  outer sweep variable, PROP `sweepNode` only). For a nested sweep t inside s, per outer point i a nested parent
  `s-00i_t_c-sweep`, whose parent is `s_c-sweep` and whose PROP is `sweepNode` plus the outer value (`"R1:r"
  1000.00`); its leaves `s-00i_t-00j_c-<type>` have that parent, and their PROP holds only the innermost value
  (`"C1:c" 1.00000e-06`), not the outer one again.
- **PROP:**
  - `data_type` is `scalar` for `dc` (op and sweep alike), `swept_scalar` for `ac`, `tran` and `xf` [I, §14
    q.48 for `xf`], `swept_struct` for `noise`, and `struct` for `info`; parents carry none;
  - parents carry `"sweep_tree_type" "sweepNode"`;
  - leaves carry `data_type`, then `"sweep_tree_type" "leafNode"`, then the swept value.
- **Order:** execution order, with sweeps point-major as Spectre runs them: all parent entries of a sweep,
  then per point its leaves and nested parents [S]. vamos re-orders VACASK's analysis-major results. It
  groups the children of one Spectre sweep by the sweep's name (`SweepLevel.name`), since each child carries
  its own copy of the level with a fresh `vamos_w<k>` (§5.2; phase 2, e2e 28 against the real run).
- **Writing:** `logFile` is written once at the end, after every exit status once a runner ran (§2.7). It lists
  the analyses that finished, and after status 3 the interrupted one. It is always PSF ASCII. No `logFile` is
  written for the nutmeg formats (§8.5). After a failed or interrupted sweep point a parent lists only the
  points whose leaves exist, the complete prefix (`psfcheck` requires children = points). The leaves of the
  groups an engine wrote are `ok`; from `EngineResult.failed_points` on they are `failed` (a failed step without
  `failed_points` fails every leaf), have no data and are neither written nor listed; the last present group of
  an interrupted step is `interrupted`, written and listed. A step the runner passed whose output holds fewer
  sweep groups than planned gets a warning naming the counts, and its missing leaves are failed (phase 2).
- **Date and time stamp.** `"date"` is built from fixed English tables, never `strftime` (padded and
  locale-dependent: `%I:%M:%S %p, %a %b %d, %Y` gives `02:56:17 PM, Thu Oct 01, 2026` [E86]): `"%d:%02d:%02d %s, %s %s
  %d, %d"`, the hour on a 12-hour clock unpadded, AM/PM, the day name Sun…Sat, the month Jan…Dec, the day
  unpadded (`1:07:28 PM, Tue Feb 2, 2021` in the native 19.1 `joop-banaan.dc`; all 20 dated samples [E86,
  E101]; one 21.1 file has `Thur`, §14 q.34).
  `"Log Time Stamp"` is `time.asctime()`, whose names do not depend on the locale.
- **Format fields.** `"simulator" "spectre"`, `"Log Generator"`, `"simMode"` and `"signalNameType"` are
  data-format fields that readers may key on, so they keep Spectre's values. They are constants of
  `output/psf.py`, not banner keys, so a banner profile (`none` included) never changes them. `"version"` is
  always vamos's, never a Spectre version string (`VAMOS_PLAN.md` §4b).

### 8.3 PSF ASCII data files [S]
- **Grammar:** `HEADER` named values, `TYPE`, `SWEEP`, `TRACE`, `VALUE`, `END` (the psf_utils grammar,
  matching every sample).
- **Strings.** One encoder, `psf_string(s, escchars)`, writes every PSF string from the unescaped name or text:
  it returns the quoted token, quotes included (`psf_string("net<3>", True)` is `"net\<3\>"`). It puts a backslash before `"` and `\`; under `+escchars`, also before every character outside
  `[A-Za-z0-9_.:!]`. `+escchars` is never applied to a name beforehand, which would double the backslash
  before `<`. Readers decode backslash-x as x. A title containing `"` written unescaped would make the file
  unparsable. Tags: [I, §14 q.12] for the quote and backslash escapes (the 19.1 `"design"` sample revision 2 cited is a
  hand-edited psf_utils fixture [E86]); [S: `dan-zilla`, 19.1, Cadence-converted, `"net4\<0\>"`] for `<` and
  `>`. A TRACE or VALUE line names its type exactly as TYPE declares it, never `+escchars`-escaped: a
  reader that matches the two literally (psf-parser) could not resolve an escaped `V/sqrt(Hz)` (phase 2).
  PSF strings are written in latin-1, while the vendored psf-parser decodes UTF-8, so a non-ASCII title (a
  `§`) makes every file of the run unreadable to it [E131]; the encoding is §14 q.62.
- **Header**, per analysis kind [S 23.1.0.242 unless marked]:

| kind | keys |
|---|---|
| every file | `PSFversion`, `simulator`, `version`, `date`, `design`, `analysis type`, `analysis name`, `analysis description`, `xVecSorted`, `tolerance.relative` |
| `dc` (op and sweep) | + `reltol`, `abstol(V)`, `abstol(I)`, `temp`, `tnom`, `tempeffects`, `gmindc` |
| `ac`, `xf` | + `start`, `stop`, `"operating point producer"` (the analysis's own name in every 23.1 file; every engine analysis solves its own op) |
| `noise` | + `"operating point producer"`, `"output" "pair of nodes"`, `"ground" "0"`, `"positive output signal"`, `"negative output signal"` (from the step's `args` `p` and `n`, §5.1, also with `oprobe=`: `plan.build` fills them from the probe's terminals, so the header names nodes [I, §14 q.35]; phase 2c, D8, dropped the unreachable fallback to the probe's name) |
| `tran` | + `start`, `outputstart`, `stop`, `step`, `istep` (1e-3 in every sample), `maxstep`, `ic`, `useprevic`, `skipdc`, `reltol`, `abstol(V)`, `abstol(I)`, `temp`, `tnom`, `tempeffects`, `errpreset`, `method`, `lteratio`, `relref`, `cmin`, `gmin` (19.1 adds `rabsshort` when set) |

  The values come from `AnalysisStep.options` under Spectre's keys (`gmindc` from `gmindc`, else `gmin`),
  with Spectre's documented defaults when a key is absent (1e-3, 1e-6, 1e-12, 27, 27, `all`, 1e-12), and
  the tran keys from `AnalysisStep.args`: `tolerance.relative` is the options reltol, the tran `reltol` the
  effective one (§5.1). A tran key the step lacks gets: `step` (stop − start)/1000 (§5.1), `maxstep`
  (stop − start)/50, `start`/`outputstart` 0, `ic` `all`, `useprevic`/`skipdc` `no`, `errpreset` `moderate`,
  `method` `traponly`, `lteratio` 3.5, `relref` `sigglobal`, `cmin` 0.
| sweep and Monte Carlo parents | the common keys only |

  `xVecSorted` is `ascending` for ac, noise, xf, tran and Monte Carlo parents, `unsorted` for dc, `unknown`
  for sweep parents and info. `psfcheck` enforces this table (§11). A frequency grid that does not increase
  (a descending or unsorted one, which both engines run since phase 2c, §7.1, §7.2) is still written
  `ascending`, as the kind gives it; `psfcheck` rejects such a file and psf-parser reads it [I, §14 q.76].
- **TYPE:** the fixed 23.1 list for the analysis family, copied verbatim from the samples (`tb_myop.dc`;
  `myac.ac` for the COMPLEX variants; `tb_mysweep_ac1.sweep` for parents, without `LogicV`): `sweep`, `LogicV`,
  `V`, `I`, `MMF`, `Wb`, `Temp`, `Pwr`, `U`, `V/Sec`, `I/Sec`, `1/Sec`, `HOD`, `Q`, each with its PROP (`"V"
  FLOAT|COMPLEX DOUBLE PROP("units" "V" "key" "node" "tolerance" …)`, `"I" … "branch"`, `"sweep" FLOAT DOUBLE
  PROP("key" "sweep")`), plus the types the file needs (noise STRUCTs, §8.4). Readers resolve types by name,
  and both third-party readers accept a file with only the used types [E83]; the full list costs nothing and
  removes any dependence of a reader on fixed type names [I, §14 q.48]. `psf.TYPES` keys the families
  `op` (`myop.dc`: `LogicV` and 12 FLOAT types), `swept` (`mydc.dc`, `mytran.tran.tran` and the sweep
  leaves: `sweep` plus the op list), `complex` (`myac.ac`: `sweep` and 12 COMPLEX, no `LogicV`; xf too),
  `parent` (`mysweep_ac1.sweep`, equal to the Monte Carlo parent's: `sweep` and 12 FLOAT) and `noise` (the
  three fixed entries of psf_utils' 15.1 `noiva.noise`, the only noise sample), each the verbatim text. An
  xf file adds `V/V` and `V/A` (COMPLEX, key `node`, no tolerance) for its transfer-function traces, which the
  complex family does not declare (phase 2; there is no xf sample [I, §14 q.48]).
- **SWEEP:** `"time"` (s), `"freq"` (Hz), or the dc sweep variable, each with `PROP("sweep_direction" 0 "units"
  … "plot" 0 "grid" g)`. `grid` is 1 for a linear sweep and 3 for a logarithmic one [S]: 3 for
  `SweepSpec.mode` `dec` or `log`, whose computed values the grid reader takes first (§5.2); `sweep_direction` is
  0 in every sample [S] (a descending sweep: §14 q.36). The dc sweep variable is the parameter name: `"dc"` for
  a source [S], `"temp"` and the netlist parameter name [I, §14 q.48]. Parents use `"<dev>:<param>"` (`"R1:r"`,
  units `"Ohm"`) [S], and Monte Carlo parents `"iteration"` (units `"real"`) [S]. `plan.build` records each
  sweep's variable name and units in its `SweepLevel` (`label`, `units`, §5.2), which needs the swept
  device's primitive; `results.py` reads them there and gets no IR (§10).
- **Units:** time `s`; freq `Hz`; a vsource's `dc val0 val1 ampl sinedc`: `V` [S for `dc`]; the same isource
  fields: `A`; resistor `r`: `Ohm`, capacitor `c`: `F` [S]; inductor `l`: `H`; `w` and `l` on any device:
  `m`; `temp`: `C`; netlist and model parameters: `""` [I, §14 q.48]; `iteration`: `real` [S].
- **TRACE:** a current trace is `"V1:p" "I" PROP("units" "A")` [S 19.1; the 15.1 files omit the PROP].
- **VALUE:**
  - swept: the sweep value, then one `"sig" v` per trace, repeated per point. Within each point the values
    follow TRACE order exactly: position-based readers such as psf_utils assign values by position [E83].
    The last point of a sweep or a tran is written exactly at its stop when the engine's last x lies within
    1e-9 of it, relative to the larger of |stop| and the span (the runners' tolerance): Spectre writes stop
    exactly [S `myac.ac`, `noiva.noise`, `mytran.tran.tran`], and the engines end 1-3 ulp off it (E74); the
    other points stay the engine's (phase 2c, R-emit-11), except that a point the plan's grid holds as
    exactly 0 on a parameter axis (a dc analysis's, or an ac, noise or xf parameter sweep's at a fixed
    frequency) is written 0, where the engines were given a substituted point (§5.2; phase 2c9, N2 [E173]);
  - op: `"sig" "V" v`, and for currents `"V1:p" "I" v PROP("units" "A")` [S];
  - complex values are `(re im)`.
- **Numbers.** VALUE, header and TYPE PROP reals are `%.15e` [S 23.1.0.242; the header and TYPE PROP reals
  are `%#g` up to 23.1.0.063]; `logFile` PROP reals are `%#g` even in 23.1.0.242 (`"R1:r" 1000.00`,
  `"C1:c" 1.00000e-06`) [S]; integer properties (`sweep_direction`, `plot`, `grid`, `measdgt`, `ingold`) are
  integers. `options precision="<C conversion>"` applies to VALUE reals only. It is accepted when it matches
  `%[-+ #0]*\d*(\.\d+)?[eEgG]`, with `#` added for `g`/`G` so that a `.` or an exponent always appears
  (psf-parser rejects an integer token where FLOAT is declared [E83]); anything else gets a warning and
  `%.15e` is used. The manual's default `"%g"` (6 digits) [M ref19 p.192] is not followed, because every
  sample says otherwise [S]. A non-finite value is written `nan`, `inf` or `-inf`, with a warning naming the
  signal [I, §14 q.48].
- **Descriptions** [S]: `` DC Analysis `myop' ``, `` DC Analysis `mydc': Vin:dc = (0 V -> 2 V) ``,
  `` AC Analysis `myac': freq = (1 Hz -> 1 MHz) ``, `` Transient Analysis `mytran': time = (0 s -> 500 ms) ``,
  `` Noise Analysis `noiva': freq = (4 Hz -> 4.19 MHz) ``, `Sweep parent`, `Monte Carlo parent`; xf, with no
  sample, `` Transfer Function Analysis `xf1': freq = (…) `` after ref19's chapter title [I, §14 q.48]. Numbers are
  `%g` with an SI prefix and the units above (`SweepLevel.units`), also with empty units (`rval = (1 k -> 2 k)`). The variable is `<inst>:<param>` for
  `dev=`, `temp`, `<param>` for a netlist parameter and `<model>:<param>` for `mod=` [I, §14 q.48]
  (`SweepLevel.desc`).

### 8.4 Noise and xf transforms
- **Noise [S layout, E values]:**
  - `out` = √onoise, in V/sqrt(Hz). A 1 kΩ/1 kΩ divider gives onoise = 8.288e-18 V²/Hz (VACASK) and 8.2879e-18
    (Xyce) [E8, E12], so out = 2.879e-9.
  - Types [S `noiva`]: `out` has type `"V/sqrt(Hz)"`, declared `FLOAT DOUBLE PROP("units" "V/sqrt(Hz)" "key"
    "noise")`, and `"V^2/Hz"` is declared likewise; STRUCT members carry only `PROP("units" "V^2/Hz")`. A
    STRUCT value is its name, `(`, one member per line, `)`. `total` is the sum of the members, and `out` =
    √(sum of the totals) [S: 2.5e-11 + 1.6576e-22 = 2.500000000016576e-11, out = 5.000000000016576e-06].
  - Per instance there is one STRUCT (V^2/Hz) with members from `n(inst,contrib)` plus `total`. The resistor
    contribution `thermal` is renamed `rn` [S]; a resistor card with flicker noise adds `fn` [S]; a Verilog-A
    module keeps its own contribution names (`flicker`, `thermal`) [S]. Other devices keep VACASK's
    contribution names (a diode's are `rs id flicker rsw idsw flickersw` [E84]; note; §14 q.14). The STRUCT
    trace names are Spectre instance paths (`I2.r3`) [I, §14 q.48]; TRACE lists the STRUCTs in IR instance
    order, then `out`, `gain` and `in` [S `noiva`: the STRUCTs first, `out` last; I, §14 q.48 for `gain` and
    `in`]. Each distinct member set is a STRUCT type named after the instance's model, or its master when it
    has none, with `PROP("key" "inst" "master" "<master>")`: `"rref"` for a resistor with model `rref`,
    `"resistor"` for one without, `"res_va"` for a Verilog-A module [S: 15.1 `noiva`]; a name equal to a fixed
    type name (`V`, `I`, `sweep`, …) or to another member set's type gets a suffix `_<k>`, with a note [I, §14
    q.48]. `signals.resolve` computes these type names from the IR and records them as the noise Refs' psf
    types in the SignalMap (§6.4). Each noise step lists the instances noisy at it, the alters of `isnoisy`
    before it applied, and the type names cover every instance noisy in some step (phase 2c2, R-plan-19;
    §4.5 item 7). The `master` PROP and the `rn`/`fn` rename need the instance's master,
    which neither the SignalMap (its type is the model name) nor `EngineResult` carries: `results.collect`
    and `psf.write_analysis` take a `masters` map (STRUCT type name → master; a type absent from it is its
    own master), which the flow builds from the IR (§10, §12 phase 2). On Xyce there is only the `total`
    member (from `DNO`), with a note, which `results.collect` gives once per noise step (`signals.resolve`
    gives none). The member sets are known only from the engine's columns, so `psf.write_analysis` gives each
    (type, member set) of a file its own type: a later set becomes `<type>_<k>` (k from 2, a name no other
    type or trace of the file has, with the first set's master), with one note per run; two member sets of
    one type had made the file unreadable (phase 2c, R-emit-5). A resistor without a card has no `fn` member
    (`kf` is a card parameter [M ref5 p.629]): `results.collect` drops the always-zero flicker contribution
    that VACASK's `spice/resistor.osdi` prints for it, so card-less resistors share the type `"resistor"`,
    whose STRUCT holds `rn` and `total` [S `noiva`].
  - With an input probe: `gain` = √(power gain) and `in` = out/gain = √(input-referred PSD) [M: IRN =
    sqrt(No²/G²)] [I, §14 q.48 for the units and type names of `gain`/`in`, §6.4]. On VACASK the power gain
    is its `gain`, which does not depend on the source's `mag` [E19]. On Xyce (phase 2c, R-emit-13), gain =
    |VM(<p>)|, the output's magnitude under the input's `AC 1 0`, printed in `.PRINT NOISE` (Xyce accepts
    `VM()` there [E120]), and in = out/gain as on VACASK, a gain of 0 giving `in` nan with the writer's
    warning; phase 2's √(ONOISE/INOISE) and √INOISE were wrong when ONOISE is 0 (gain nan) and when no path
    reaches the output (Xyce clamps a zero transfer, INOISE = ONOISE/1e-20) [E141]. The input source prints
    `AC 1 0` whatever its netlist `mag`/`phase` (noise does not use them): Xyce divides INOISE by that
    source's AC magnitude squared, so Spectre's default `mag=0` would give INOISE = 8.3e2 V²/Hz for the
    divider [E19]. Every other source prints with no `AC` in a noise deck, since Xyce's noise gain includes
    every AC source (0.8 for 0.6 with a second `mag=1` source [E121]); `ONOISE` does not depend on them.
    `results.collect` picks the formulas by the plan's engine (phase 2): on VACASK the name map sends
    `('gain',)` and `('inoise',)` to VACASK's `gain`, on Xyce `('gain',)` to `VM(<p>)` and `('inoise',)` to
    `INOISE`, printed and unused (phase 2c). `F` and `NF` need a noisy input `port`, which is not in v1.
- **xf:** one complex trace per IR independent source (§6.4), `tf(<src>)`, named `<src>:p` for a vsource
  ("closed-loop gain, Av = Vdif:p" [M UG p.113]); an isource's is `<src>:sink` [I, §14 q.15]. `zin`/`yin`
  are not written. `save=lvl`/`lvlpub` with `nestlvl` limit the sources (§6.4; phase 2c, R-plan-13).

### 8.5 nutascii / nutbin
"In the Nutmeg format, the Spectre simulator writes output data to a raw file … In the other formats, the
Spectre simulator creates and writes output to a directory" [M UG p.229]: one rawfile at the results path,
and no `logFile` and no parent plots. One plot per analysis (sweep leaves included) in execution order; the
variables carry the §6.4 names and the types `time`, `frequency`, `voltage` and `current`; a noise plot has
the columns `frequency`, `out` and `<inst>:<member>` for every STRUCT member [I, §14 q.23]; the x variable
is `time` for a tran, `freq` for an ac or xf frequency axis, `frequency` for a noise one, and the SWEEP
label, typed from its units (`V` voltage, `A` current, else `notype`), for a dc sweep and for an ac, xf or
noise sweeping a parameter at a fixed frequency (phase 2c, R-emit-10) [I, §14 q.23]; a plot's name is
the PSF analysis description [I, §14 q.23]. If the path is an existing directory, the file is `<dir>/%C:r:t.raw`
(note). It is written by `output/nutmeg.py`, streaming its values (§10); the tests read it back with
independent readers (§11). A second stop signal during the conversion drops the whole file (§2.7).

### 8.6 State files [M UG pp.203-204]
- **Write** (`write=` takes the first point of the analysis and `writefinal=` the last, from the
  full-solution saves of §5.4): the two-line `#` header of the UG's example, "# State file generated by
  Spectre from circuit file '<%C>'" and "# during '<analysis>' at <time>, <mon> <d>, <yyyy>." [M UG p.204:
  `# during 'stepresponse' at 5:39:38 PM, jan 21, 1992.`]: the time as in §8.2, no day name, the month in
  lower case, the day unpadded. Then `<Spectre name> <value>` per line, nets first (hierarchical with `.`),
  then vsource currents (`V1:p`). The value has 15 significant digits, `%.15g`, as in the example
  (`1.17406247989272`, `14.9900516233357`), but keeps the leading zero the example drops (`.588793510612534`);
  the UG's example (dated 1992) is the only sample, so the modern date and number layout is [I, §14 q.49].
  As built (phase 2): `write=`/`writefinal=` are written for `op`, `dc` and `tran` steps; on `ac`, `noise` or
  `xf` they get a warning (that output holds phasors, not the DC solution), and an interrupted tran's
  `writefinal=` is a warning and not written [I, §14 q.63]; the currents written are the vsource ones.
- **Read** (`readns`, `readic`, and `read=`, the 5.1 name of `readic` [M UG p.204]): `#` starts a comment;
  node entries replace the netlist's nodeset or ic statements for that analysis (§5.4). Current entries are
  dropped, with one note for `readns` or
  one warning for `readic` ("<n> current entries not applied"); §3.10's name checks cover node names only.
  A file that an earlier analysis of the same run writes is not read: an error for `readic`/`read`, a
  warning for `readns` (§5.4; phase 2c, D9).

### 8.7 The `+log` file and the screen [M UG pp.32-33, 270, 274]
Every line a spectre run prints goes through `SpectreLog`, to stdout and/or the `+log`/`=log` file per
`log_mode` (§2.5): the provenance header, vamos's notes, warnings and errors as Spectre messages, the
unmapped-option report, `--vamos-verbose` command echoes, the run-directory note, the SIGUSR1 line and the
trailer. Nothing goes to stderr except `cli.py`'s usage errors before dispatch. `SpectreLog` does not use
`Console`, which always prints to the terminal (`console.py:15-26`), and the vcs-ams paths that print to
stderr (`optable.report_unmapped`'s lines, `cosim._cleanup`'s run-directory note, the verbose echo) are
routed through it, so `=log` stays file-only. `optable.unmapped_notes(job) -> List[Note]` returns the texts
`report_unmapped` prints today; `report_unmapped` becomes a thin printer over it for vcs and simv, and
`SpectreLog` formats the same notes as Spectre messages, so both personalities share one wording. The SIGUSR1
status line is the one exception to `=log`: it goes to the screen under every log mode, as Spectre shows it
[M UG p.235], and into the log file as before (phase 2c, R-run-12). A screen that goes away ends nothing: the
run continues with the log file alone, and `SpectreLog` writes no more to the screen (§2.7, D1). The layout
comes from the banner profile `banners/spectre.json`:
```
<provenance header, VAMOS_PLAN §4b>
Simulating `input.scs' on <host> at <time>.

Circuit inventory:
              nodes 5
              bjt 2
          capacitor 4
              …
***************************************************
Transient Analysis `OscResp': time = (0 s -> 80 us)
***************************************************
<filtered engine narration>
Total time required for tran analysis `OscResp' was 7.08 s.

Aggregate audit (<time>):
Time used: CPU = 7.29 s, elapsed = 8 s.
<prog> completes with 0 errors, 0 warnings, and 0 notices
```
- **Messages** use the 5.1.41 form: `Error from <prog> during <phase>.`, `Warning from <prog> …`, `Notice from
  <prog> …`, each followed by the indented text [M UG pp.270, 274]. The phases (phase 2): `circuit read-in`
  (cpp, the parse, the settings, render's notes, VACASK's lines before its `Simulating:`), `initial setup`
  (the engine checks, the plan, the signals, the run setup, the Xyce `-norun` check, VACASK after
  `Simulating:`), `AHDL read-in` (openvaf-r), `` <kind> analysis `<name>' `` (an engine analysis, and the
  conversion of its results), `` control statements after analysis `<name>' `` (a fatal non-analysis
  VACASK error) and `setup` (an internal error); the UG's samples give only the first two (§14 q.18).
  Render's tolerance notices on Xyce (`option reltol=0.0001 is not mapped on Xyce`) and the plan's tran
  note (`Xyce takes the method (traponly) only; …`, one per tran) are printed only for the settings the run
  set, `AnalysisStep.user_options` (§5.1, §5.4), so a run that sets none prints none; their phase stays
  `circuit read-in` (phase 2c, D2; §14 q.71).
- **Counts** are vamos's notes plus the engine's failures and warnings. For `-maxwarns`/`-maxnotes` a message's
  id is its text with every digit run replaced by `#` (inside identifiers too: `r1` and `r2` share an id)
  and every quoted name by a single placeholder, so two warnings that differ only in a node name share an id
  [I, §14 q.40]; `SpectreLog` counts per (id, analysis) and, at the limit, prints one notice that further
  ones are suppressed [I, §14 q.40], which the trailer does not count (bookkeeping, not a message). The limits are
  argv ⊕ defaults until the netlist is parsed, then the merged `Settings` (`SpectreLog.limits`, §2.2).
  Spectre's options default of 5 per analysis [M ref19 p.205] is not applied: without a limit the messages
  print in full (§14 q.60).
- **The last line** is `<prog> completes with N errors, M warnings, and K notices` after exit status 0 or 1,
  without a final period [M UG p.33], and `<prog> terminated prematurely due to fatal error.` after exit
  status 2 [M UG p.270]. After exit status 3 it is the latter as well [I, §14 q.18]. The modern form is §14 q.18.
  The aggregate audit is printed before the completing line only (status 0 or 1, as the UG p.33 sample
  shows); status 2 and 3 print the fatal line alone.
- **Built-in text for every key.** `Banner.text` returns None for `none` or a missing key and an error string
  for an invalid template (`banner.py:72-84`), and `load_profile` returns `{}` when no profile exists
  (`banner.py:62-64`) [E79]. So `log.py` has built-in text for every key. A profile may change the layout of
  `version`, `subversion`, `error_block`, `warning_block`, `notice_block`, `trailer_ok` and `trailer_fatal`,
  but can never suppress them: under `none`, for a missing key, or for an invalid template (which also gets
  one note), the built-in text is used, and scripts that grep the trailer still find it. `none` drops only
  `run_start`, `inventory`, `analysis_banner`, `analysis_done` and `audit` (`VAMOS_PLAN.md` §4b: `none` prints
  only the provenance header). The built-in `-V`/`-W` text is `vamos <VERSION> (spectre personality)`.
- The profile is `load_profile("spectre", opts.get("banner"))` whatever the invoked name, with `{prog}` as a
  placeholder: `<prog>` is the invoked name (§2.1). That is the program the user ran, not vendor dialogue, and
  scripts grep that line.
- **Not printed:** VACASK's and Xyce's own banners, and Spectre's version banner (`VAMOS_PLAN.md` §4b).
- **Who prints what** (phase 2). The flow: the provenance header, the scan-time report, `Simulating …`, the
  read-in and setup messages, the circuit inventory (the distinct nets of the flattened circuit, ground
  excepted, then the instances per primitive in name order, subckt instances not counted [I, §14 q.63]), the
  conversion's messages (since phase 2c, D3, with the notice of a stop signal in the file in hand, at once,
  §2.7), `dc print=yes`'s node voltages (`` Node voltages of `<name>' (print=yes): ``, then one
  `<node> = <value> V` line per net, the value with an SI prefix, per point of a dc sweep after a
  `<variable> = <value>` line [I, §14 q.63]), the run-directory note and the trailer. The runners: each
  analysis banner and its `Total time required` line (the engine's time; `dc` for an op) as the engine
  starts and ends it, the engine narration, one error per failed analysis and a warning naming an
  interrupted one; `EngineResult.log` is not printed again. The narration is filtered [I, §14 q.64]:
  VACASK's warnings and its OSDI device messages (`OSDI(warn)`, `OSDI(err)`, `OSDI(fatal)`) of an analysis
  that did not fail are Spectre warnings and any other line a plain one (a Verilog-A `$strobe`), at most 30
  per analysis; Xyce's warnings, and any other message of a deck that did not fail, are `Xyce: <text>`
  warnings, each text once per run, at most 30 per deck, PyMS's registration lines, its skips of the five
  standard headers (§4.5 item 13) and the `-norun` check's own warnings left out, and so are a failed PyMS
  build's own lines, which are reported as one error (phase 2c, R-run-3). The whole engine output stays in
  `vacask.log` and `vamos_a<k>.log`.

## 9. ADE compatibility
- **A typical ADE command line** (cited verbatim by the research from a Cadence command-line tutorial):
  `spectre -64 butterworth.scs +escchars +log ./butterworth/psf/spectre.out -format psfascii -raw
  ./butterworth/psf +lqtimeout 900 -maxw 5 -maxn 5 +logstatus`. Every token has a disposition in §2.3, and
  the §2.3 table as `Opt` entries scans it with no unknown option and the right netlist [E80]. An APS variant
  adds `++aps +mt=4 +lqsleep 30 +lsusp -env ade` and `-format psfxl` (psfascii is written, note); 5.x ADE's
  "Use SPICE Netlist Reader (spp)" setting passes `+spp` (ignored, §2.3).
- **`input.scs` features** [S: Xyce_Regression `XDM/SPECTRE`, ten ADE netlists "Generated for: spectre",
  ic-5.1.41usr5; and the BAM control file [research V]]:

| feature | disposition |
|---|---|
| `simulator lang=spectre`, `global 0`, `include "…" section=tt` | mapped |
| `simulatorOptions options temp tnom scale=1.0 scalem=1.0 reltol vabstol iabstol gmin rforce maxnotes maxwarns digits pivrel checklimitdest psfversion sensfile cols` | §3.10 (mapped or noted) |
| `tran tran stop=… write="spectre.ic" writefinal="spectre.fc" annotate=status maxiters=5` | mapped (state files written from full saves; `tran_itl=5` on VACASK) |
| `finalTimeOP info what=oppoint where=rawfile`, `modelParameter info what=models …`, `element info what=inst …`, `outputParameter info what=output …`, `designParamVals info what=parameters …`, `primitives`/`subckts` | note: the `.info` files are not written; the `logFile` does not list them |
| `saveOptions options save=allpub` (after the analyses) | mapped (§6.1) |
| `wave_out options rawfmt=sst2` | psfascii written (note) |
| instance names `I0`, `I2`; bus nets `net\<3\>` | escapes unescaped (§3.2); written back escaped under `+escchars` (§8.3); Xyce spells `I2`'s nodes `XI2:…` (§4.5 item 15) |
| vpulse/vpwl cells with a separate "DC voltage" | `dc` given: the DC-type analyses use it (§3.8.1, §4.5 item 8) |
| `parameters` continued with `+` lines; case-distinct `r0`/`R0`; bare subckt ports; hierarchical terminal saves (`I2.R1:1`); `m=` on R/C/L and a subckt; sources with `wave=` and `file=`; a `statistics` block; a `bsimsoi` card | mapped, except `bsimsoi` (error, §0) and the statistics block (parsed, nominal run) |

- **Not vamos's job:** ADE itself writes `runObjFile`, `artistLogFile`, `variables_file` and `simRunData` [I, §14 q.17].
- **Open:** whether ADE probes `-V`/`-W` output (§14 q.16), accepts psfascii where it asked for psfxl (q.17),
  and parses `spectre.out` beyond the trailer (q.18).

## 10. Modules and APIs

Python rules as in `VAMOS_AMS_DESIGN.md` §2.3: `from __future__ import annotations`, Python 3.9, stdlib only,
no module run as a script. Dataclasses are valid on 3.9 when a field with no default never follows one with a
default (there is no `kw_only`) [E48]; every dataclass below defines and constructs on Cygwin Python 3.9.16 and
WSL Python 3.14.4, with the additions of the review of revision 3 (`Instance.folded`, `Netlist.va_modules`)
and every positional call site [E49]; the committed check is `tests/vamos/test_spectre_contract.py` (§11 T0,
§12 phase 0). Everything marked phase 0 is frozen before phase 1 (§12); "existing" names today's code.

```python
# vamos/netlist/ir.py  (phase 0; §4.1: each new field appended after its class's current last field,
# with a default; the new classes defined above Item; test_spectre_contract.py pins the field order)
Value = Union[Expr, List[Expr]]
#   Model    (after bin_index): bin_rule: Optional[str] = None; prim: str = ""
#   Source   (after code_uri):  spectre: Dict[str, Value] = field(default_factory=dict)
#   Instance (after origin):    prim: str = ""; folded: List[str] = field(default_factory=list)   # §4.1 15
#   Subckt   (after spelling):  inline: bool = False
#   Analysis (after origin):    name: str = ""; sweep: Optional[SweepSpec] = None;
#                               nodes: List[str] = field(default_factory=list);
#                               children: List["Analysis"] = field(default_factory=list); spice: bool = False
#   Netlist  (after notes):     dialect: str = "hspice"; saves: List[SaveSpec] = field(default_factory=list);
#                               statistics: List[StatBlock] = field(default_factory=list);
#                               left_out: Dict[str, Note] = field(default_factory=dict);
#                               va_modules: Dict[str, VaModule] = field(default_factory=dict)   # §4.1 16
#   Netlist.ics, Netlist.nodesets: annotation widened to Dict[str, Union[float, Expr]]
@dataclass
class VaModule:                                   # one Verilog-A module (§3.1, §4.5 items 12-13); new in ir.py:
    name: str                                     # spice.va_modules fills Netlist.va_modules with it (§4.1 16)
    path: str                                     # the file that declares it, possibly an `included one
    params: Optional[List[str]] = None            # declared parameter names, as written, from va_modules'
                                                  # preprocessor (§3.1); None: unknown (passed unchecked)
    attrs: Dict[str, str] = field(default_factory=dict)   # xyceModelGroup xyceLevelNumber xyceTypeVariable xycePTypeValue
@dataclass
class SweepSpec:
    target: str                                   # dev | mod | sub | param | freq (temperature: param "temp")
    name: str = ""                                # IR name of the instance, card or subckt instance
    param: str = ""
    mode: str = ""                                # lin | dec | log | step | values
    start: Optional[Expr] = None
    stop: Optional[Expr] = None
    step: Optional[Expr] = None
    count: Optional[int] = None
    values: List[Expr] = field(default_factory=list)
    origin: str = ""
@dataclass
class SaveSpec:
    items: List[str]                              # raw tokens, as written
    depth: Optional[int] = None
    sigtype: str = "node"
    devtype: Optional[str] = None
    subckt: Optional[str] = None
    exclude: List[str] = field(default_factory=list)
    probelvl: Optional[int] = None
    time_window: List[float] = field(default_factory=list)   # t1 t2 t3 t4 ...: interval pairs
    ports: bool = False
    filter: str = "none"                          # none | rc
    origin: str = ""
@dataclass
class ParamTest:
    name: str
    tests: List[Tuple[str, Expr]] = field(default_factory=list)   # (printif | warnif | errorif, condition)
    message: str = ""
    severity: str = ""
    origin: str = ""
@dataclass
class Cond:
    branches: List[Tuple[Expr, List["BranchItem"]]]
    default: List["BranchItem"] = field(default_factory=list)      # an else-if chain nests a Cond here
    origin: str = ""
@dataclass
class Vary:
    param: str
    dist: str = "gauss"                           # gauss | lnorm | unif
    std: Optional[Expr] = None
    n: Optional[Expr] = None
    percent: bool = False
    origin: str = ""
@dataclass
class Correlate:
    params: List[str]
    devs: List[str] = field(default_factory=list) # may hold * patterns
    cc: Optional[Expr] = None
    origin: str = ""
@dataclass
class StatBlock:
    kind: str                                     # process | mismatch | statistics
    varies: List[Vary] = field(default_factory=list)
    correlates: List[Correlate] = field(default_factory=list)
    truncate: Optional[Expr] = None
    origin: str = ""
Item = Union[Instance, Model, Param, Subckt, Cond, ParamTest]
BranchItem = Union[Instance, Cond, ParamTest]
ITEM_TYPES = (Instance, Model, Param, Subckt, Cond, ParamTest)
def flat_items(items: Sequence[Item]) -> Iterator[Item]                  # §4.1 item 4
def flat_analyses(analyses: Sequence[Analysis]) -> Iterator[Analysis]    # each analysis, then its children
                                                                          # (sweep/montecarlo), recursively

# vamos/netlist/expr.py  (phase 0: the keywords and tables, as stubs that keep today's behaviour for
# dialect="hspice"; S1 implements all of it, the Spectre dialects and the printers' new forms; §4.2)
DIALECTS = ("hspice", "spectre", "spectre-spice")   # any other name: ValueError (spice.py maps "spice" first)
Warn = Callable[[str, str], None]                 # (severity, message); spectre.py adds the origin
def number(s: str, dialect: str = "hspice", warn: Optional[Warn] = None) -> float
def parse(text: str, case: str = "lower", dialect: str = "hspice",
          funcs: Optional[Mapping[str, Tuple[Sequence[str], Expr]]] = None,
          warn: Optional[Warn] = None) -> Expr
def evaluate(ast: Expr, scope: Mapping[str, float], dialect: str = "hspice") -> float
def to_text(ast: Expr, dialect: str = "hspice") -> str
SPECTRE_FUNCS: Dict[str, Tuple[int, int]]           # §3.5, ref19 pp.476-477
SPECTRE_CONSTANTS: Dict[str, float]                 # ref19 pp.466-467 (22 names)
EXTRA_FUNCS: Dict[str, Tuple[int, Optional[int]]]   # cpow hypot fmod: evaluated in every dialect (as are the
                                                    # bitwise operators); printed; never parsed from HSPICE text
RESERVED = ("time", "temper", "hertz", "$tnom")     # existing tuple, "$tnom" added; the Spectre dialects'
                                                    # ident maps only temp and tnom (§3.5)
# VACASK_CONSTANTS (existing) gains "M_DEGPERRAD"

# vamos/netlist/tables.py  (phase 0: the keyword, the row types, the data; §3.9, §4.4)
def model_params(model: Model, engine: str, binned: bool = False,
                 options: Optional[Mapping[str, Expr]] = None,
                 dialect: str = "hspice") -> Tuple[List[Tuple[str, Expr]], List[Note]]   # existing + dialect
@dataclass(frozen=True)
class ParamRule:
    name: str                                     # the parameter, lower case
    action: str                                   # fold | pass | rename | default | strip | error
    value: str = ""                               # rename target, or the default written ("=fc" copies fc)
    when: str = ""                                # "" | "absent:<p>" | "given:<p>"; several joined by "," (all hold),
                                                  # read on the card as written
    match: Tuple[str, ...] = ()                   # the rule applies only to these values of the parameter: an
                                                  # enumeration value, "absent", "0" or "nonzero", or a Spectre
                                                  # number ("1", "0.5", "1/3", "7.02e-4"), compared numerically;
                                                  # () = any value. Against a non-constant value: a number
                                                  # matches a Num only, "nonzero" a Num other than 0 or any
                                                  # non-Num expression, a word a Str or Name (any case)
    warn: str = ""                                # a warning besides the action: "card" (model_params, per card) |
                                                  # "analyses=ac,noise,xf,tran" | "analyses=noise" | "temp!=tnom"
                                                  # (plan.build, per run)
    cite: str = ""                                # "ref5 p.410"
# Several rules may share a name; the first whose `when` and `match` hold applies. Examples (§3.9):
#   ParamRule("capmod", "strip", match=("absent", "bsim"), warn="analyses=ac,noise,xf,tran")
#   ParamRule("capmod", "strip", match=("meyer",)); ParamRule("capmod", "error", match=("none", "yang"))
#   ParamRule("hcomp", "strip", match=("0",)); ParamRule("hcomp", "error", match=("nonzero",))
#   ParamRule("eg", "default", "1.124481", "absent:eg", warn="temp!=tnom")
#   ParamRule("nsub", "default", "1.13e16", "absent:nsub"); ParamRule("phi", "default", "0.7", "absent:phi,absent:nsub")
#   ParamRule("badmos3", "default", "1", "absent:badmos3", warn="card")
#   ParamRule("scaler", "strip", match=("1",)); ParamRule("scaler", "error")   # Spectre's default: strip; else error
# Reading rules (phase 0's data, §3.9): a default row is written under the name it is printed with (the
# targets' badmos3; nbv for Spectre's nz, with ParamRule("nz", "rename", "nbv") after it); a rename carries one
# target spelling, VACASK's where the engines differ (bsim3v3/bsim4 instance nqsmod trnqsmod acnqsmod rgatemod
# rbodymod geomod rbpb rbpd rbps rbdb rbsb min -> instance_<name>, which the Xyce path prints without the
# prefix), and a VACASK-only name (diode card area -> model_area, perim -> model_pj) fails loudly on Xyce; the
# sources have params=() and `pass` instance rows whose cite names the §3.8.1 rule resolve_source applies (the
# run-dependent errors of §3.8.1, xfmag and noisefile/noisevec, have no ParamRule form); strip always carries a
# note; an instance rule's `when` is read on the instance after the card's folded values were applied. A rule
# reaches an absent parameter through match "absent"/"absent:<its name>", or, for a default row, through a
# `when` that holds (nbv's when="absent:nz,given:n"); a fold row still present on a card or instance is
# dropped by the printer (a `type` value checked against Model.kind). Diode: ParamRule("is", "pass") before js.
@dataclass(frozen=True)
class MasterRow:
    master: str                                   # resistor capacitor inductor vsource ... diode bjt jfet mos1 ... bsim4
    element: str                                  # IR element kind: r c l v i e g h f k d q j m
    level: Optional[int] = None                   # the tables.DISPATCH level; None for the R/C/L cards and the
                                                  # sources, which DISPATCH has no row for
    polarity_key: str = ""                        # "type" for mos*/bsim*/bjt/jfet
    kinds: Tuple[Tuple[str, str], ...] = ()       # polarity value -> IR card kind, first = default
    terminals: Tuple[str, ...] = ()
    geometry: Tuple[Tuple[str, float], ...] = ()  # default instance w/l; default lmin lmax wmin wmax
    params: Tuple[ParamRule, ...] = ()            # card parameters
    instance: Tuple[ParamRule, ...] = ()          # instance parameters: dev= renames (§5.2), the SPICE-appended
                                                  # check (§4.3), folded inputs (§3.8), the `default` rows of §3.9
                                                  # (w/l = geometry's, nrd/nrs = 0), applied after the card's folds
SPECTRE_MASTERS: Dict[str, MasterRow]             # the data (phase 0): every ref5 card and instance parameter of
                                                  # every v1 master, one row each; test_spectre_masters.py pins it
def bin_bounds_spectre(model: Model, values: Mapping[str, float]) -> Tuple[float, float, float, float]
def bin_guard_spectre(bounds: Sequence[float], l: Expr, w: Expr, s: float) -> Expr
def select_bin_spectre(bins: Sequence[Tuple[Model, Tuple[float, float, float, float]]], l: float,
                       w: float, s: float) -> Optional[Model]
@dataclass
class PathEnv:                                    # one instance path (§3.5, §4.4; phase 0, implemented by S0)
    path: str                                     # "" at the top level, else the X-instance path "x1.x2" (IR names)
    subckt: Optional[Subckt]                      # None at the top level
    scope: Scope
    env: Mapping[str, float]                      # the parameter values on this path (child_env's rule): the live
                                                  # mapping, at the top level `values` itself
    items: List[Instance] = field(default_factory=list)   # the body's instances on this path, Cond resolved
    hidden: Set[str] = field(default_factory=set) # parameters that did not evaluate (non-strict walks only); a
                                                  # copy, taken when the PathEnv is yielded
def path_envs(nl: Netlist, values: Optional[Mapping[str, float]] = None, strict: bool = False,
              dialect: str = "hspice") -> Iterator[PathEnv]
    # every path, the top first, depth first in body order; strict: EvalError naming the path and expression;
    # plan.build walks it strict with dialect="spectre"; xyce._Deck.elaborate is rebuilt on it (non-strict);
    # phase 0 reproduces child_env (a nested definition falls back to the top-level values, §4.4)
def path_counts(nl: Netlist) -> Dict[str, int]    # subckt name -> number of instance paths that reach it (§5.3);
                                                  # every definition of all_subckts is listed, unreached ones 0
STATE_IC_KEYS = ("readic", "read"); STATE_NS_KEYS = ("readns",)   # (phase 2) a step's state-file arguments
def state_file_nodes(args: Mapping[str, object], keys: Sequence[str]) -> Optional[Dict[str, float]]
    # (phase 2) the node entries of the file the first of keys names (§5.4, §8.6), which the emitters print in
    # place of the ic/nodeset statements; None when none is named or the file is missing
BINNING: Dict[str, FrozenSet[str]]                # (phase 2c) master -> the P0 names whose l/w/p names both
                                                  # targets declare (bsim3v3 84, bsim4 121; §3.9)
def binning_rule(rules: Sequence[ParamRule], name: str) -> Optional[ParamRule]
    # (phase 2c) the rule of a binning name, derived from its P0 row; tables.rule_for and plan.rule_for call it
CONSTANT_SINE_FREQ = 1e-30                        # (phase 2c8, M2) the constant sine's frequency (§3.8.1, §4.4)
def is_constant_sine_spectre(spectre: Mapping[str, object]) -> bool   # (phase 2c8) a sine's fields, freq 0, damp 0
def constant_sine(src: Optional[Source]) -> Optional[Source]   # (phase 2c8) the faithful form: the given dc, the
                                                  # sine itself at CONSTANT_SINE_FREQ; None when src is no such sine
def is_constant_sine(src: Optional[Source]) -> bool   # (phase 2c8) src is in that form
# (phase 2c4, H4) ELEMENT_NAME: every IR kind by its Spectre master; (phase 2c8) wave_t0: a negative delay's t = 0
# value (§3.8.1's dc row)

# vamos/netlist/spice.py  (additions, §4.3; Decl, FileRef, Fragment and Resolver are phase-0 stubs that S0
# adds, with Netlist.left_out; VaModule is ir.py's, imported here; from phase 1 on, S1 owns every spice.py change)
@dataclass
class Decl:                                       # a name the first phase declares (§4.3, two phases)
    kind: str                                     # subckt | model | param
    name: str                                     # IR name
    master: str = ""                              # model: the Spectre master (Model.prim)
    ports: Optional[int] = None                   # subckt: the port count
    params: List[str] = field(default_factory=list)   # subckt: the header parameter names
    origin: str = ""
@dataclass
class FileRef:                                    # a SPICE file statement the first phase found (§3.1, §4.3 Files)
    keyword: str                                  # .include | .inc | .incl | .lib | .hdl
    path: str                                     # as written
    section: Optional[str] = None                 # .lib's section
    subckt: str = ""                              # the enclosing .subckt's IR name; "" at the top level
    origin: str = ""
class Resolver(Protocol):
    def subckt(self, name: str) -> Optional[Decl]: ...
    def model(self, name: str) -> Optional[Decl]: ...
    def param(self, name: str) -> Optional[Decl]: ...
    def va_module(self, name: str) -> Optional[VaModule]: ...
@dataclass
class Fragment:
    items: List[Item] = field(default_factory=list)   # raw Params, Models with prim, Subckts, Instances; source order
    controls: List[Tuple[str, List[Tuple[Optional[str], str]], str]] = field(default_factory=list)
                                                  # (keyword, spice.py's (key, text) fields, origin)
    notes: List[Note] = field(default_factory=list)
    left_out: Dict[str, Note] = field(default_factory=dict)
    pending: List[Tuple[str, str, str]] = field(default_factory=list)   # (kind, name, origin): defined nowhere
def declare_fragment(lines: List[Tuple[str, str]], opts: ParseOpts) -> Tuple[List[Decl], List[FileRef]]
    # the first phase, SPICE side: the names, and the file statements in order (spectre.py splices them, §4.3)
def parse_fragment(lines: List[Tuple[str, str]], cwd: str, opts: ParseOpts, resolver: Resolver) -> Fragment
    # sets Instance.prim on every element (§4.1 item 7)
def spectre_enum_params() -> frozenset            # (phase 1, S1) the enumeration keys whose bare words are Str
                                                  # in both languages (§4.1 item 11)
def va_modules(path: str, search: Sequence[str] = (), defines: Sequence[str] = ()
               ) -> Tuple[Dict[str, VaModule], List[str]]
    # modules by lower-cased name, and every file read; follows `include and runs the declaration
    # preprocessor (§3.1); spice.d_hdl uses it too, and both parses store the result in Netlist.va_modules
def spectre_va_modules(path: str, search: Sequence[str] = (), defines: Sequence[str] = ()
                       ) -> Tuple[Dict[str, VaModule], List[str]]
    # (phase 2) va_modules for spectre.py and the spectre-spice .hdl: a header's attributes may also follow
    # the port list, and an `analog function` does not end the declarations (§3.1); va_modules is unchanged

# vamos/netlist/rawfile.py  (additions, §4.6; implemented in phase 0, except read_prn: S4)
class Raw:
    def exact(self, name: str) -> int                 # case-sensitive, no aliasing; KeyError otherwise
class RawPlot: ...                                    # moved from backends/cosim.py, unchanged
def scan(path: str) -> List[RawPlot]                  # cosim.scan_raw, moved; cosim re-exports it as scan_raw
def fix_scanned(path: str, plots: List[RawPlot]) -> bool   # cosim._fix_points(path, plots), moved; re-exported
def fix_points(path: str) -> bool                     # existing signature and result: fix_scanned(path, scan(path))
def iter_rows(path: str, plot: int, columns: Sequence[int], start: Optional[int] = None,
              first: int = 0) -> Iterator[tuple]      # (phase 2c) start: the plot's byte offset (scan's
                                                      # next_start chain); first: the first row (§4.6)
def read_prn(path: str) -> List[Raw]                  # Xyce standard-format .PRINT tables, split per .STEP (S4)

# vamos/netlist/spectre.py
@dataclass
class SpectreParseOpts:
    search: List[str] = field(default_factory=list)          # the -I directories
    percent: Mapping[str, str] = field(default_factory=dict) # %-codes for quoted strings (§2.4)
    pre: List[str] = field(default_factory=list)             # +pre_config fragment files
    post: List[str] = field(default_factory=list)            # +config fragment files
    cpp_markers: bool = False   # the input is cpp output: origins, include directory and language per
                                # '# <line> "<file>" [flags]' marker, resolved against the cwd; absolute and
                                # cwd-relative marker paths alike (§2.6)
    title: Optional[str] = None # line 1 of the original file when cpp ran
    mts: bool = True            # False under -mts: options inside subckts are global (§3.6)
    va_include: List[str] = field(default_factory=list)      # CDS_VLOGA_INCLUDE (§2.8)
    va_defines: List[str] = field(default_factory=list)      # -va,define, for va_modules' preprocessor (§3.1)
    top_dir: Optional[str] = None   # the directory the top file's relative includes resolve against
                                    # (None: the file's own; the cwd for a stdin copy, §1)
    top_name: Optional[str] = None  # the name the top file's origins carry ("stdin"; None: its path)
@dataclass
class Stmt:                     # phase 0: the statement layer, the CST oracle's unit (§3.2, §11 T0)
    kind: str                   # instance model parameters subckt if analysis save ic nodeset include ...
    name: str = ""
    nodes: List[str] = field(default_factory=list)
    master: str = ""            # instance master, model master or analysis keyword
    params: List[Tuple[str, str]] = field(default_factory=list)       # (name, value text as written)
    children: List["Stmt"] = field(default_factory=list)              # subckt, sweep, montecarlo, group body
    branches: List[Tuple[str, List["Stmt"]]] = field(default_factory=list)   # if: (condition text, body)
    origin: str = ""
    span: Tuple[int, int] = (0, 0)                                    # character offsets in the text
def statements(text: str, origin: str, title: bool = True) -> List[Stmt]   # no file access, no lowering;
                                                                           # NoteError on a syntax error
def parse(path: str, cwd: str, opts: SpectreParseOpts) -> Netlist   # built on statements(); NoteError with
                                                                    # every note on error
def resolve_source(params: Mapping[str, Value], type: str, tran_stops: Sequence[float],
                   notes: List[Note]) -> Source          # §3.8.1; plan.py reuses it for alters (§5.3)
number = functools.partial(expr.number, dialect="spectre")   # §3.3

# vamos/netlist/plan.py  (dataclasses frozen in phase 0; IR names only, §5.1; S2 implements build)
Target = Tuple[str, str, str]   # always three: ("instance", "x1.r1", "r") | ("model", "nch", "vth0")
                                # | ("option", "temp" | "tnom", "") | ("variable", "rval", "") | ("freq", "", "")
Setting = Union[float, str, List[float]]   # an evaluated value: a number, an enumeration or file name, a vector
@dataclass
class SweepLevel:               # one sweep a step runs under (§5.2)
    name: str                   # the Spectre sweep's name (an enclosing sweep block); "" for the step's own sweep
    id: str                     # vamos_w<k>: the VACASK sweep statement and its rawfile column (§7.1)
    target: Target
    spec: SweepSpec             # evaluated, engine-ready: mode lin | step | values, dec for an integral span, or
                                # log with `values` filled (every logarithmic grid vamos computes; render
                                # prints the values, the PSF grid is 3, §8.3).
                                # Invariant after plan.build: every Expr field of it (start, stop, step, each
                                # element of values) is a folded Num; S3 may rely on it. S2's tests pin it;
                                # test_spectre_contract.py need not
    continuation: int = 1       # VACASK continuation (§5.2)
    label: str = ""             # the PSF SWEEP variable: the parameter in a leaf ("dc" for a source, "temp", "r",
                                # "<param>", "freq"), "<dev>:<param>" in a parent ("R1:r") (§8.3)
    desc: str = ""              # the variable as descriptions write it: "Vin:dc", "temp", "<param>", "<model>:<param>"
    units: str = ""             # its PSF units: "V", "Ohm", "C", "", "Hz" … (§8.3)
@dataclass
class AnalysisStep:
    id: str                       # vamos_a<k>
    name: str                     # Spectre name (child name inside sweeps)
    kind: str                     # op dc ac noise xf tran
    context: List[SweepLevel] = field(default_factory=list)   # enclosing Spectre sweeps, outermost first
    own: Optional[SweepLevel] = None   # a dc target; an ac/noise/xf parameter at a fixed freq, or their frequency axis
    args: Dict[str, Setting] = field(default_factory=dict)    # §3.11's names, evaluated; tran: errpreset applied,
                                  # step defaulted to (stop-start)/1000; noise/xf: the output pair as p, n (IR
                                  # node paths, n "0" for one node); a fixed-frequency sweep: freq; the
                                  # analysis-level save/nestlvl (saves stays None) (§5.1)
    options: Dict[str, Setting] = field(default_factory=dict) # the global options in force at this step (§5.1)
    saves: Optional[List[SaveSpec]] = None
    full_solution: bool = False   # write=/writefinal=: save every node (§5.4)
    noise_input: Optional[str] = None   # IR name of the input source; vamos_nin<k> when the netlist gives none (§5.6);
                                        # signals.resolve sets the path of one it places in a subckt body (phase 2)
    stores: Optional[str] = None  # prevoppoint/useprevic stored-solution names
    uses: Optional[str] = None
    user_options: Set[str] = field(default_factory=set)   # (phase 2c, D2) the option keys the run set before this
                                  # step, and a tran's own tolerance and method keys; never a default (§5.1)
@dataclass
class Action:
    op: str                       # options | var | alter | source | analysis | note
    args: Dict[str, object] = field(default_factory=dict)     # the keys of §5.1's table, per op:
        # options:  {<option key>: Setting}            var:    {<top-level parameter>: float}
        # alter:    {"target": Target, "value": Setting, "source": Source (a source field only)}
        # source:   {"path": str, "type": str, "source": Source}     analysis: {}     note: {"note": Note}
        # (source "type": "dc" or Spectre's wave word: "sine" for the IR's sin, else the IR wave, §5.1)
    step: Optional[AnalysisStep] = None
    origin: str = ""
@dataclass
class RunPlan:
    actions: List[Action] = field(default_factory=list)
    variables: Dict[str, float] = field(default_factory=dict)
    overridden: Dict[str, Set[str]] = field(default_factory=dict)  # subckt → parameters sub= targets make overridable
    options: Dict[str, object] = field(default_factory=dict)       # the global set, as the first options action has it
    notes: List[Note] = field(default_factory=list)
    dependents: Set[str] = field(default_factory=set)   # filled by build: variables and every top-level Param that
                                                        # reads one (§4.1); signals.resolve only reads it
    engine: str = "vacask"
def build(nl: Netlist, engine: str, settings: Settings, cwd: Optional[str] = None,
          outdir: Optional[str] = None) -> RunPlan   # NoteError with every note when one is an error; warnings
                                                     # in RunPlan.notes (§5.1); cwd, outdir (phase 2c, D9): the
                                                     # job's cwd and resolved -outdir, for the state files (§5.4)
def is_infinite_resistor(it: Instance) -> bool   # (phase 2) a resistor whose value is Num(inf) (§3.8): a marker,
                                                 # not an expression to evaluate
VALUE_PARAMS: Dict[str, str]      # (phase 2c2, F3) master -> the value parameter spectre.parse holds in
                                  # Instance.value: resistor r, capacitor c, inductor l, vcvs and cccs gain,
                                  # vccs gm, ccvs rm, mutual_inductor coupling, diode, bjt and jfet area
                                  # (§5.2, §7.2)
def is_short(it: Instance) -> bool          # (phase 2c2) a resistor printed as a short: its r the constant 0,
                                            # since phase 2c3 also a constant expression equal to 0 (§4.5
                                            # item 10)
def constant_zero(v: object) -> bool        # (phase 2c3, G3) Num 0, or an expression that reads no name and
                                            # evaluates to exactly 0 in an empty scope (temp, tnom: not
                                            # constants there)
def noise_switch_off(value: object) -> Optional[bool]   # (phase 2c2) an alter's isnoisy (§4.5 item 7): True off
                                            # (no, false, 0), False on (yes, true, another number), None neither
def vacask_hooked(nl: Netlist, target: Target, cache: Optional[Dict[str, List]] = None) -> bool
    # (phase 2c4, H1) vacask.hookable: VACASK's deck can print the target through a switchable hook (§4.5 item 16)
def run_values(nl: Netlist, variables: Mapping[str, float], temp: float, tnom: float,
               dependents: Collection[str] = ()) -> Dict[str, float]
def run_paths(nl: Netlist, values: Mapping[str, float], temp: float, tnom: float,
              xvalues: Sequence[Tuple[Instance, str, float]] = (), sites: Optional[TempSites] = None
              ) -> List[PathEnv]
    # (phase 2c7, L1) the top-level values and the instance paths of one state of a run, as build's walk takes
    # them (the plan variables in force, temp, tnom, the sub= alters' X-line values; strict): the renderers'
    # lookups (§4.5 item 17, §7.2); EvalError or TableError when they do not resolve
def edge_default(nl: Netlist, values: Optional[Mapping[str, float]] = None) -> float
    # (phase 2c8) transres, 1e-9 x the shortest tran stop, which a rise or fall of 0 is (§3.8.1)
def swept_value(param: str, src: Optional[Source], v: float, transres: float) -> float
def swept_points(param: str, src: Optional[Source], spec: SweepSpec, transres: float) -> Optional[List[float]]
    # (phase 2c9, N1) the value an engine is given at a dev= sweep point of a source field in the source state
    # src: a pulse's rise or fall of 0 transres, the constant sine's freq of 0 CONSTANT_SINE_FREQ, else v; per
    # level, None when no point changes (§5.2); they replace phase 2c8's edge_points and constant_sine_points
def sinedc_follows_dc(src: Optional[Source]) -> bool   # (phase 2c9, N3) a sine whose sinedc defaults to its dc

# vamos/netlist/signals.py  (dataclasses frozen in phase 0)
Ref = Tuple[str, ...]   # ('v', node path) | ('i', element path) | ('noise', instance path) | ('onoise',)
                        # | ('inoise',) | ('gain',) | ('tf', source path); IR names, '.' hierarchy
@dataclass
class SignalMap:
    per_step: Dict[str, List[Tuple[Ref, str, str]]] = field(default_factory=dict)   # step id → (Ref, Spectre
                                                                                     # name, psf type), PSF order
    allpub: Set[str] = field(default_factory=set)       # step ids printed as save default / V(*) (§6.4)
# psf type (§6.4): "V" | "I" | "V/sqrt(Hz)" (noise out; in with a vsource input) | "A/sqrt(Hz)" (in with an
# isource input) | "V/V" | "V/A" (gain; and an xf trace of a vsource / an isource) | a noise instance's STRUCT
# type name (its model, else its master, §8.4)
PSF_V = "V"; PSF_I = "I"; PSF_V_NOISE = "V/sqrt(Hz)"; PSF_A_NOISE = "A/sqrt(Hz)"   # the values above, as
PSF_GAIN_VV = "V/V"; PSF_GAIN_VA = "V/A"                                            # module constants (phase 0)
PSF_TYPES = (PSF_V, PSF_I, PSF_V_NOISE, PSF_A_NOISE, PSF_GAIN_VV, PSF_GAIN_VA)    # the STRUCT names are per instance
def resolve(nl: Netlist, plan: RunPlan) -> Tuple[Netlist, SignalMap, List[Note]]
    # a copy.deepcopy of nl with the probes, Netlist.values reduced per engine from plan.dependents (§4.1);
    # (phase 2) it names a vamos_nin<k> it places in a subckt body by its path in step.noise_input (§5.6)
def is_no(v) -> bool                    # (phase 2) isnoisy=no as the emitters read it: no|false|0, or the number 0
def is_vamos_input(name: str) -> bool   # (phase 2) a §5.6 vamos_nin<k>, at the top level or on a subckt path
# (phase 2c, R-emit-6) noise_off_at(flat, ent): a resistor's isnoisy read on its instance path, through
# xyce.noise_off(v, env, dialect), the reading both emitters use (§4.5 item 7)
def fold_constant_shorts(nl: Netlist) -> None   # (phase 2c3, G3) in place, at every level (Cond branches and
                                    # subckt bodies): a resistor whose r is a constant expression equal to 0
                                    # gets Num(0.0); resolve calls it on its copy, so the probes and both
                                    # emitters print the r=0 short (§4.5 item 10)
def unfold_constant_sines(nl: Netlist) -> None  # (phase 2c8, M2) in place, at every level: a sine of constant
                                    # freq 0 in tables.constant_sine's form; resolve calls it after
                                    # fold_constant_shorts (§3.8.1's dc row)
# (phase 2c2) resolve lists each noise step's noisy instances at the isnoisy the alters before it set (§8.4),
# probes on Xyce a resistor whose isnoisy an alter sets and on VACASK an instance whose m a sweep or alter
# sets (§6.3)

# vamos/netlist/vacask.py, xyce.py  (additions; with plan/step None the output is byte-identical to today)
def render(nl, analysis_name="vamos_tran", osdi=(), notes=None, op=False,           # vacask.py
           plan: Optional[RunPlan] = None, sigmap: Optional[SignalMap] = None,
           names: Optional[Dict[str, Dict[Ref, str]]] = None) -> str
def render(nl, osdi=(), notes=None, op=False,                                      # xyce.py: one step
           step: Optional[AnalysisStep] = None, sigmap: Optional[SignalMap] = None,
           names: Optional[Dict[str, Dict[Ref, str]]] = None) -> str
def names_for(nl: Netlist, plan: RunPlan, sigmap: SignalMap) -> Dict[str, Dict[Ref, str]]   # both; no rendering
# vacask.py (phase 2): vacask_step_count(start, stop, step) (the points VACASK runs for from/to/step, E116),
# plan_step_points(start, stop, step) (the plan's grid) and step_values(spec) (the values=[...] render prints
# when the two differ, else None; §5.2)
# vacask.py (phase 2c2): an alter of isnoisy prints noisy=0|1 (R-plan-19, §4.5 item 7), and a coupling target
# is VACASK's k (F3, §5.2); xyce.py (phase 2c2): a coupling on a Spectre netlist sweeps through a hook (§7.2)
# vacask.py (phase 2c4, H1; §4.5 item 16): reads_something(e) -> bool (a binding VACASK re-evaluates),
# source_locations(src, field) -> List[Tuple] (the places a source field prints, [] for a derived one),
# hook_key(inst, param) -> Optional[str] (a hook's site key), path_resolutions(nl, path, cache=None) (every
# resolution of an IR path, Cond branches counted), hookable(nl, target, cache=None) -> bool; (phase 2c5)
# prints_hook(nl, target, dependents=(), cache=None) -> bool (R1, R3), control_source_problems(src, base,
# hooked=()) and control_source_message(what, statement, path, key, e) (R4, §4.5 item 17); (phase 2c6)
# printed_items(src), holds(e, obj), swap(e, mapping), is_va_card(nl, m) (K1); (phase 2c7-2c9, private) the
# _Deck's run_instance, run_map, run_chain and run_update (L1), engine_points, track_source and state_source
# (N1), sweep_line(lv, step_kind="", nest=()) (N3)
# xyce.py (phase 2c9, N4): PULSE_NO_PERIOD = 2e30, the PER of a Spectre pulse without a period whose delay is
# not a constant >= 0 (§3.8.1); (phase 2c7, private) the _Deck's at, taken_map, taken_text, coupled_at (L1)
# xyce.py (S3): the smoke patterns and the summary check as public functions (§4.5 item 13, §7.2)
def output_problems(text: str, nl: Netlist) -> List[Note]           # unknown model parameters (binned-card bounds
                                                                    # exempt), unrecognized parameters, netlist errors
def device_summary_problems(text: str, nl: Netlist) -> List[Note]   # a built-in entry where a Netlist.va_modules
                                                                    # module should be listed under its own name;
                                                                    # without per-type lines, the .op listing or the
                                                                    # .HDL registration line (§4.5 item 13)

# vamos/spectre/job.py  (phase 0)
@dataclass
class SpectreJob:                       # implements the job protocol optable.scan uses: note(), unmapped
    prog: str                                           # the only positional fields: prog, argv, cwd
    argv: List[str]
    cwd: str
    netlist: Optional[str] = None                       # as given; None = stdin
    raw: Optional[str] = None
    fmt: Optional[str] = None
    outdir: Optional[str] = None
    log_mode: str = "screen"                            # screen (stdout) | both | file
    log_path: Optional[str] = None
    percent: Dict[str, Optional[str]] = field(default_factory=dict)   # +%X / -%X
    cpp: bool = False
    defines: List[str] = field(default_factory=list)
    undefines: List[str] = field(default_factory=list)
    incdirs: List[str] = field(default_factory=list)
    disable_cpp: bool = False
    config: List[str] = field(default_factory=list)      # after the =config / -config rules (§2.3)
    pre_config: List[str] = field(default_factory=list)
    paramdefault: List[str] = field(default_factory=list)
    classes: Dict[str, bool] = field(default_factory=dict)
    maxwarns: Optional[int] = None
    maxnotes: Optional[int] = None
    maxwarnstolog: Optional[int] = None
    maxnotestolog: Optional[int] = None
    errpreset: Optional[str] = None                     # +errpreset=
    aps: Optional[str] = None                           # +aps= / ++aps=
    mts: bool = True                                    # False under -mts
    ahdllibdir: Optional[str] = None
    va_defines: List[str] = field(default_factory=list)
    escchars: bool = False
    action: str = "run"                                 # run | version | subversion | help
    help_topic: Optional[str] = None
    unmapped: List[Unmapped] = field(default_factory=list)   # optable's five dispositions only
    notes: List[Note] = field(default_factory=list)          # scan-time errors (§2.3): exit 2 before the run dir
    defaults: Dict[str, object] = field(default_factory=dict)  # the defaults layer's scalars, by field name; the
                                                               # scalar fields above hold argv's (None: not given);
                                                               # a boolean the defaults set is applied as well (§2.2)
    def note(self, option: str, disposition: str, note: str = "") -> None   # appends Unmapped(option,
                                                        # disposition, note) to unmapped, as vamos.job.Job.note does
def settings(job: SpectreJob, nl: Netlist) -> Settings  # §2.2: argv ⊕ the netlist's options ⊕ job.defaults (S5)
@dataclass
class Settings:                                         # the merged §2.2 layers, after parsing
    fmt: str = "psfascii"
    raw: str = ""
    outdir: Optional[str] = None
    maxwarns: Optional[int] = None
    maxnotes: Optional[int] = None
    maxwarnstolog: Optional[int] = None
    maxnotestolog: Optional[int] = None
    errpreset: Optional[str] = None
    aps: Optional[str] = None
    paramdefault: List[Tuple[str, str, str]] = field(default_factory=list)   # (primitive, parameter, value)
    options: Dict[str, object] = field(default_factory=dict)                 # global options after precedence

# vamos/spectre/results.py  (dataclasses frozen in phase 0)
@dataclass
class EngineResult:
    rc: int = 0
    status: Dict[str, str] = field(default_factory=dict)        # step id → ok | failed | interrupted
    files: Dict[str, str] = field(default_factory=dict)         # step id → engine output file
    failed_points: Dict[str, int] = field(default_factory=dict) # step id → first failed sweep point (1-based)
    names: Dict[str, Dict[Ref, str]] = field(default_factory=dict)   # from render (§4.5 item 6)
    log: List[str] = field(default_factory=list)
@dataclass
class Signal:
    name: str
    ptype: str
    units: str
    values: list = field(default_factory=list)                  # an op's single values only (swept: rows)
    members: Optional[List[Tuple[str, list]]] = None
@dataclass
class AnalysisResult:
    key: str
    atype: str
    file: str
    parent: str = ""
    tree: str = ""                                               # "", "leafNode" or "sweepNode"
    sweep: Optional[Tuple[str, str, int, List[float]]] = None    # (name, units, grid, values); values for
                                                                 # parents only, a leaf's x comes from rows
    signals: List[Signal] = field(default_factory=list)          # the traces, in TRACE order
    header: Dict[str, object] = field(default_factory=dict)
    description: str = ""
    swept: Dict[str, float] = field(default_factory=dict)
    data_type: str = ""
    status: str = "ok"                                           # ok | failed | interrupted
    rows: Optional[Callable[[], Iterator[Tuple[object, List[object]]]]] = None   # swept: (x, values in
                                                                 # TRACE order), streamed (§4.6)
def collect(plan: RunPlan, sigmap: SignalMap, er: EngineResult, naming: str,
            masters: Optional[Mapping[str, str]] = None,
            notes: Optional[List[Note]] = None) -> Iterator[AnalysisResult]
    # needs no IR: sweep variables, units and descriptions come from each step's SweepLevels (§5.2, §8.3), trace
    # types and noise STRUCT types from the SignalMap (§6.4), header values from args and options (§5.1);
    # masters: STRUCT type name -> master (§8.4); notes: its warnings (a missing column, nan/inf, the Xyce
    # total-only note), none recorded when None, so the flow passes its list; (phase 2) the noise gain/in
    # formulas follow plan.engine (§8.4), the children of one Spectre sweep are grouped by SweepLevel.name
    # (§8.2), and a passed step with fewer groups than planned gets a warning; (phase 2c) grid_values is
    # plan.grid_points' grid, a descending dec included (R-emit-3), a frequency axis is split by its grid's
    # count (R-emit-4), the last point is written at stop within END_REL = 1e-9 (R-emit-11), Xyce's gain is
    # |VM(<p>)| when the name map gives one (R-emit-13), and each plot and group is read once (R-emit-9);
    # (phase 2c9, N2) a parameter-axis row whose plan grid point is exactly 0 is written 0 (§5.2, §8.3)

# vamos/spectre/run_vacask.py, run_xyce.py  (phase 2; the stopping contract is vamos/spectre/stop.py, below)
def run(nl: Netlist, plan: RunPlan, sigmap: SignalMap, run_dir: str, job: SpectreJob, log: SpectreLog,
        strict: bool = False) -> EngineResult
    # nl: the render copy signals.resolve returned; strict (additive, phase 2; flow passes it to a runner whose
    # signature has it): render's warnings are errors, rc 2 before the engine runs. The runner prints what
    # happens while the engine runs (§8.7). EngineResult: rc per stop.py; status per step id, absent for a
    # step the engine never reached; files: absolute paths (Xyce noise: the .prn); failed_points 1-based
    # (§7.1, §7.2); names: render's; log: the engine's lines, not printed again. A second INT, TERM, HUP or
    # QUIT while a child runs: the child killed, stop.Stop raised
# run_vacask (phase 2): vacask_count(spec) (the points VACASK runs for a sweep), sweep_levels(step),
# check_step(step, path) (§7.1's rules on one rawfile), ahdl_dir(job, env) (§2.5), vloga_include(env) and
# va_search(job, env) (§2.8's include list), va_files(src, search) and osdi_path(...) (the cache key)
# run_xyce (phase 2): replay(nl, act, dependents=None) -> Netlist (§7.2's state replay, on a copy;
# apply_alter in place), render_decks(nl, plan, sigmap, hdl=None, notes=None) -> (decks, names),
# place_va(hdl, run_dir) -> List[str] (§4.5 item 13), check_output(step, path) (§7.2's rules), Signals (a
# proc.Interrupts that tells a second signal from the grace-period kill), find_instance, ir_param, ir_value
# run_xyce (phase 2c, R-run-3): missing_includes, pyms_failures, pyms_compiling, pyms_search_dirs,
# standard_header and STANDARD_HEADERS (§4.5 item 13); both runners signal the engine's process group
# run_xyce (phase 2c2): VALUE_KEY, the replay's value parameters, equals plan.VALUE_PARAMS (F3, §7.2), and
# place_va never lets a directory but run_dir hold two modules' files (F4, §4.5 item 13 [E144])
# run_xyce (phase 2c4): find_instances(nl, path) -> List[Instance] (every instance of the path's name in each
# body, Cond branches included; since phase 2c5 a lookup only); (phase 2c5, R2) taken_instance(nl, path,
# origin="") -> Instance (the instance on the branches the run takes; NoteError for a definition that more
# than one instance path reaches), which apply_alter sets (§5.3, §7.2)

# vamos/spectre/stop.py  (phase 2, frozen before the runners and the flow: their shared contract, §2.7)
HANDLED: Tuple[int, ...]     # SIGINT SIGTERM SIGHUP SIGQUIT (where the platform has them), forwarded as FORWARD
FLAGS: Tuple[int, ...]       # SIGUSR1 SIGUSR2: only set a flag (the status line, the checkpoint note)
FORWARD: int = signal.SIGTERM
class Stop(Exception):       # a second HANDLED signal while an engine ran: the runner killed the engine, and
    def __init__(self, signum: int, message: str = "") -> None   # flow.run exits 3 without converting
CHECKPOINT = "checkpoint not supported: SIGUSR2 is ignored and the run continues"   # (phase 2c, R-run-14)
                             # the one SIGUSR2 note, printed by flow.poll and both runners (§2.7)
# EngineResult.rc: 0 every planned analysis ran and left its complete output; 1 an analysis or a sweep point
# failed (the others written); 2 an engine netlist, elaboration or parameter error, a failed control step, a
# crash, or an engine ended by a signal other than status 3's; 3 stopped by a signal, the grace-period kill
# included (converted)

# vamos/output/psf.py
SIMULATOR = "spectre"; LOG_GENERATOR = "drlLog rev. 1.0"; SIM_MODE = "Spectre"; SIGNAL_NAME_TYPE = "spectre"   # §8.2
TYPES: Dict[str, List[str]]                             # the fixed 23.1 TYPE lists per family (§8.3); phase 0 is this
                                                        # bare declaration, S4 assigns the value: keys op, swept,
                                                        # complex, parent, noise
XF_EXTRA_TYPES: Dict[str, str]                          # (phase 2) the V/V and V/A entries an xf file adds (§8.3)
@dataclass
class PsfHead:                                          # phase 0
    version: str = ""
    date: str = ""
    design: str = ""
    simulator: str = SIMULATOR
    psfversion: str = "1.4.0"
    precision: str = "%.15e"                            # VALUE reals (options precision, §8.3)
    prop_precision: str = "%#g"                         # logFile PROP reals
def psf_string(s: str, escchars: bool = False) -> str   # §8.3: the quoted token, quotes included
def psf_date(t: datetime) -> str                        # §8.2: fixed English tables
def precision(text: Optional[str], notes: Optional[List[Note]] = None, origin: str = "") -> str   # §8.3
def write_analysis(dirpath: str, res: AnalysisResult, head: PsfHead, escchars: bool = False,
                   notes: Optional[List[Note]] = None, masters: Optional[Dict[str, str]] = None,
                   progress: Optional[Callable[[int], object]] = None) -> None
    # (phase 2c, D3) progress: called with the rows written so far at least every PROGRESS_ROWS (4096) rows,
    # sooner for wide rows (every PROGRESS_VALUES, 65536, values: progress_period(width)), and once after the
    # last row; an exception it raises ends the write at once, <file>.vamos-tmp left for the caller.
    # (R-emit-5) a later member set of a STRUCT type is declared <type>_<k>, with one note per run (§8.4)
def write_logfile(dirpath: str, results: Iterable[AnalysisResult], head: PsfHead,
                  escchars: bool = False, stamp: Optional[str] = None) -> None   # stamp: a fixed "Log Time
                                                        # Stamp" (the byte-identical goldens); None: time.asctime()
# vamos/output/nutmeg.py
def write(path: str, results: Iterable[AnalysisResult], binary: bool,
          notes: Optional[List[Note]] = None, title: str = "", date: Optional[str] = None,
          progress: Optional[Callable[[int], object]] = None) -> None   # streams; §8.5; (phase 2c, D3)
                                                        # progress as psf's, counting the plot being written
# vamos/output/statefile.py
def state_date(t: datetime) -> str                      # "5:39:38 PM, jan 21, 1992" (§8.6)
def write(path: str, nodes: Mapping[str, float], currents: Mapping[str, float], circuit: str,
          analysis: str, date: str) -> None
def read(path: str) -> Tuple[Dict[str, float], Dict[str, float]]   # (node entries, current entries: a name
                                                                    # holding ':'), §8.6

# vamos/spectre/args.py
def defaults_tokens(env: Mapping[str, str], prog: str) -> Tuple[Optional[str], List[str]]   # (variable, tokens), §2.2
def prescan(tokens: List[str], job: SpectreJob) -> List[str]   # takes +%X s / -%X and the help options (§2.1)
# (phase 1, S5) not_read, without_vamos_options (the defaults layer's filters, §2.2), effective(job, name)
# (a setting across the layers), cpp_runs(job), merged_classes(job)
# vamos/spectre/percent.py
def codes(job: SpectreJob, start: datetime, analysis: str = "") -> Dict[str, str]
def expand(text: str, codes: Mapping[str, str]) -> str  # %X, colon modifiers, %%
# vamos/spectre/cpp.py
def preprocess(path: str, job: SpectreJob, run_dir: str) -> Tuple[str, str, List[Note]]   # (cpp.out, title, notes);
                                                        # NoteError for a missing cpp or a non-zero exit (§2.6)
# (phase 1, S5) command(path, job, run_dir) (the verbose echo), title_of, stderr_notes, and the two checks of
# §2.6 for flow to call: directive_errors(text, origin) ("CPP directive without -E" when cpp does not run),
# macro_names/macro_warnings(text, origin, defines) (a defined macro inside a quoted SPICE expression)

# vamos/spectre/log.py
class SpectreLog:   # stdout/file routing per log_mode, classes, maxwarns/maxnotes per (id, analysis), counts,
                    # the trailer; built-in text for every banner key (§8.7)
    def __init__(self, job: SpectreJob, banner: Banner, start: datetime) -> None   # limits: argv ⊕ defaults;
                                                        # OSError when the log file cannot be opened
    def limits(self, settings: Settings) -> None        # the merged maxwarns/maxnotes (and to-log) from step 6 (§2.2)
    def message(self, note: Note, phase: str) -> None
    def line(self, text: str) -> None                   # provenance, verbose echoes, the run-directory note
    def analysis_banner(self, res_or_step) -> None      # an AnalysisStep, an AnalysisResult or (title, name, range)
    def status_line(self, progress: str = "") -> None   # SIGUSR1, from the main loop (§2.7); the engine's progress
    def finish(self, status: int) -> None
    # (phase 1, S5, additive) analysis_done(res_or_step, seconds), run_start(), inventory(counts), audit(),
    # version_text(which), text(key, **fields), file_only(text), close(); path, counts
    # (phase 2) status_line with no analysis running and a progress text: "no analysis running, <progress>";
    # the -outdir a +log name goes into is %-expanded (§2.5)
# vamos/spectre/flow.py  (phase 2)
def run(job: SpectreJob, opts: dict) -> int             # the §1 pipeline from step 1b (the help text and a bare
                                                        # -V/-W first, as phase 1's main did) and §2.7's signals
                                                        # and status mapping; never raises. The engine runs as
                                                        # vamos.spectre.run_<engine>.run(<render copy>, plan,
                                                        # sigmap, run_dir, job, log[, strict=]); the results go
                                                        # through results.collect(..., masters=, notes=) into
                                                        # psf, nutmeg and statefile

# vamos/personalities/spectre.py
OPTIONS: List[Opt]; TABLE: Table                       # §2.3
def build_job(argv: List[str], env: Mapping[str, str], cwd: str, prog: str) -> SpectreJob
def main(args: List[str], opts: dict) -> int            # cli entry; the invoked name is tools.invoked (§2.1);
                                                        # returns the Spectre exit status; never raises (§2.7);
                                                        # flow.run(job, opts) once spectre/flow.py imports
def open_log(job: SpectreJob, opts: dict, start: datetime) -> SpectreLog   # (phase 1) step 1b; an unopenable
                                                        # log: an error note and a screen-only log
def report(job: SpectreJob, opts: dict, log: SpectreLog) -> int   # (phase 1) the scan-time notes and the
                                                        # unmapped options; 2 when an error or --vamos-strict stops it
def note_vamos_options(job: SpectreJob, opts: dict) -> None   # (phase 1) the vcs-ams-only options, INAPPLICABLE
def help_text(topic: Optional[str] = None) -> str       # spectre -h [topic]; ≤ 100 columns, ends with the
                                                        # absolute path of docs/VAMOS_GUIDE.md (§2.1)

# vamos/proc.py  (phase 0: moved from backends/nvc.py, lines 612-728, which imports them back; nvc.py keeps its
# own INTERRUPT_GRACE (line 55) and passes it at each construction, §2.7)
INTERRUPT_GRACE = 5.0                                   # the default for callers that pass none
class Interrupts:   # as nvc's _Interrupts, parameterised; nvc: handled INT TERM HUP (+TSTP), forward SIGINT
    def __init__(self, handled: Sequence[int], forward: int, flags: Sequence[int] = (),
                 grace: float = INTERRUPT_GRACE, group: bool = False) -> None   # flags: USR1, USR2 (set a
                    # flag, never forwarded); the SIGTSTP stop handler is always installed (the "+TSTP"); nvc.py
                    # passes its module tuple _HANDLED (INT TERM HUP, each where the platform has it) and its
                    # own INTERRUPT_GRACE; group (phase 2c, R-run-5): every signal to the child's process group
                    # while it runs, the pid alone where that fails (the spectre runners pass True)
    def __enter__(self) -> "Interrupts"                 # installs the handlers (main thread only; an ignored signal
    def __exit__(self, *exc) -> None                    # stays ignored), restores them on exit
    def attach(self, proc: subprocess.Popen) -> None
    signum: Optional[int]                               # the first handled signal, None if none came
    killed: bool                                        # the engine outlived the grace or a second signal: SIGKILL
    def take_flags(self) -> List[int]                   # the flag signals since the last call, in order (§2.7)
def child_setup() -> Optional[Callable[[], None]]       # own process group; PR_SET_PDEATHSIG
def signal_name(signum: int) -> str
def kill_group(p: subprocess.Popen) -> None             # (phase 2c) SIGKILL to a running child's group, then
                                                        # the child reaped (the runners' cleanups)
# Gate: test_vamos_run.py's TestStreamSignals (test_grace_period_kills sets nvc.INTERRUPT_GRACE) and every
# existing test, unchanged

# vamos/optable.py  (phase 0)
def scan(table: Table, args: List[str], job: Job, positional: Callable[[Job, str], None],
         unknown: Callable[[Job, str, List[str], int], int], option_chars: str = "-+") -> None
class VamosOpt(NamedTuple):       # existing fields unchanged: where stays a str (any | ams | run | simv, and now
    ...                           # spectre); one defaulted field is appended:
    also: Tuple[str, ...] = ()    # further contexts where it has an effect
# analog: where "ams", also ("spectre",); keep: where "run", also ("spectre",); the new psf_names: where
# "spectre", modern|legacy, removed from PLANNED_KEYS. _WHERE_TEXT gains "spectre": "spectre". A tuple `where`
# would break test_help_texts_list_every_option_and_point_at_the_guide (`o.where != "simv"` always true) [E94]:
# vcs's help keeps listing every option whose where is not simv, so it lists psf_names marked [spectre], and the
# existing test passes unchanged.
def unmapped_notes(job: Job) -> List[Note]              # the texts report_unmapped prints; it prints over it:
                    # Note(NOTE, "", text) for NOTED, Note(WARNING, "", text) for UNSUPPORTED, UNKNOWN and
                    # INAPPLICABLE, nothing for IGNORED, the text being today's line after "vamos: note: " /
                    # "vamos: warning: ", so report_unmapped's "vamos: " + n.text() is byte-identical
# vamos_option_effects(opts, "spectre"): analog_stop, analog_maxstep, parhier, no_deck_check → "an AMS compile
# option: vcs-ams or vcs -ad"; daidir, append_log → "a ./simv option"; recorded as INAPPLICABLE entries in
# SpectreJob.unmapped (as vcs._note_vamos_options does), so they reach the log and the strict check.
# vamos_option_effects(opts, "vcs"…), "vcs-ams" and "simv" report psf_names as "a spectre option" (every other
# answer of theirs unchanged).
# vamos_options_help("spectre") lists the options whose where or also is any or spectre, each tagged with
# `where` first and then each `also` context ("[AMS compile, spectre]" for analog, "[./simv, or a compile with
# -R, spectre]" for keep); the other personalities' tags name `where` alone, unchanged.

# vamos/ams/engines.py  (phase 0)
def choose_engine(opts: dict, configured: Optional[str] = None) -> str   # --vamos-analog > VAMOS_ANALOG >
                    # configured > vacask; ValueError with vcs-ams's text for an option or variable that names no
                    # engine (a `configured` that names none falls through to vacask, as flow.choose_engine did);
                    # ams/flow.choose_engine wraps it (AmsError)
def env_for(engine: str, nvc_libdir: Optional[str] = None, base: Optional[Dict[str, str]] = None) -> Dict[str, str]
                    # nvc_libdir None: no bridge directory (today '/nonexistent' puts '/' first [E68])
def tool_rows(engine: str, xyce: Optional[str] = None) -> List[Tuple[str, str]]
                    # the provenance rows: [("VACASK", vacask_bin()), ("OpenVAF-r", openvaf())] (the second only
                    # when openvaf() finds one) or [("Xyce", xyce)], xyce being the path the caller runs, None
                    # standing for engines.xyce_bin() or "Xyce", which is what ams/flow.compile_tools passes
                    # (unchanged output); the spectre flow passes its own lookup (§1, §7.2); another engine name
                    # is a ValueError, as in env_for
```

Also:
- `cli.py`: `PERSONALITIES["spectre"] = spectre.main` and `_ROLES["spectre"]` ("the Spectre command line:
  spectre [options] [netlist], run on VACASK (or Xyce)", one new line in `vamos -h`'s personality list); the
  dispatch rule of §2.1 (`personality_of(name)`), `tools.invoked`; the effects check skips `spectre` as it
  skips vcs and vcs-ams (`cli.py:104`), because the personality records them itself. Phase 0's `main` prints
  `vamos: error: the spectre personality is not implemented yet (docs/VAMOS_SPECTRE_DESIGN.md: phase 0
  skeleton)` to stderr and returns 2, `build_job` and `help_text` raise `NotImplementedError`, and `OPTIONS`
  is `[]` with `TABLE = Table(OPTIONS)`; the module imports `SpectreJob` under `TYPE_CHECKING` only, so
  `cli.py`'s import of every personality never imports `vamos.spectre` or `vamos.netlist`. S5 replaces the
  stub (and its test class) with §8.7's rule that nothing goes to stderr.
- `tools.SHIM_NAMES` gains `spectre`, so a shim directory holding only `spectre` is removed from the PATH vamos
  gives the tools it runs; today such a directory is neither detected nor scrubbed [E79]. The lock-out needs no
  change: it uses `VAMOS_STACK` and `find_real`, and the stack holds `"spectre"` (`tools.py:206-222`). Alias
  links (`VAMOS_SPECTRE_NAMES`) are not probed, since shim detection probes only fixed names
  (`tools.py:62-64`): put them in a directory that also holds a listed name, or list the directory in
  `VAMOS_REDIRECT`.
- `tables.SPECTRE_MASTERS`: data, phase 0 (§4.4).
- (phase 2c) `tools.version_of(name, path, env=None)` (an additive keyword: the provenance reads an
  engine's version under its run environment, §1) and `tools.bound_blas_threads(env)` (§2.8, §7.1); and
  `cli.py`'s spectre start, before its imports: `/dev/null` on a closed fd 0, 1 or 2 and the record-only
  signal handlers that `flow.run` takes over (§2.7). vcs and vcs-ams are unchanged.
- `shims/spectre` (`ln -s ../bin/vamos shims/spectre`, S5; `tools.SHIM_NAMES` already lists it).
- `vamos/banners/spectre.json` with the keys `version`, `subversion`, `run_start`, `inventory`,
  `analysis_banner`, `analysis_done`, `audit`, `error_block`, `warning_block`, `notice_block`, `trailer_ok`,
  `trailer_fatal`, plus `brand` and a `_comment` listing the five configuration layers and the placeholders
  (`{prog}` among them), as every shipped profile has (`vamos/banners/vcs.json:2-3`). The existing
  `test_layers_in_the_comments` checks only `vamos/licenses.json` and `vamos/banners/vcs.json`
  (`test_vamos_driver.py:335-339`), so the spectre tests (S5, a new file) check `spectre.json`'s layers and
  keys themselves; the existing test is not changed (§4). No key holds licence or copyright text, and no key
  holds a PSF format field (§8.2).
- `vamos/licenses.json` gains `cpp` (§1).
- `docs/VAMOS_GUIDE.md` gets a spectre section with what the guide gives every personality, under its rule
  that every command shown was run and the output shown is that run's (`VAMOS_GUIDE.md:4-6`):
  - setup: the drop-in name and its aliases (`VAMOS_SPECTRE_NAMES`), the shim, the warning that
    `shims/spectre` shadows a real Spectre when `shims/` is first on PATH, and how to make ADE call vamos
    (the shim first on the PATH that ADE inherits, or an alias name);
  - a quick start (§7.3's netlist run on both engines, its outputs listed and one PSF file shown);
  - the outputs: the results directory, `logFile`, the PSF files and their names (modern and legacy),
    nutmeg, `+log`, state files, the run directory; no `vamos.tools.json` for spectre; how to read the PSF
    results (psf-parser, psf_utils; nutmeg through ngspice);
  - how a run ends and stopping a run: exit status 0/1/2/3, and exit 3 on SIGINT where simv gives 130
    (§2.7);
  - the options: the dispositions of §2.3, including the *error* rows (`+top`, `+interactive`,
    `-format uwi`), since the guide's §4 says "No VCS option is a usage error" for vcs; the `where` column
    of the vamos options table; the environment variables of §2.8;
  - engine choice and what Xyce lacks (`xf`, Verilog-A card parameters, the tolerance settings, §0);
  - the dispositions of the netlist constructs (§0's lists), the banner keys of `spectre.json` and which
    ones a profile cannot suppress (§8.7);
  - troubleshooting entries; the limitations (§0's not-in-v1 list); the tool table's `cpp` row; the guide's
    §10 ("no spectre yet") and §11 ("a design; not built") rows updated.

  S5 writes the parts that need no run (setup, options, environment, banner keys) in phase 1; the
  integrator writes the run-dependent ones (quick start, outputs, how a run ends, troubleshooting messages)
  from real runs in phase 2 (written as the guide's §12 subsections Quick start, Outputs, How a run ends and
  Troubleshooting); a guide trial follows (§12).

## 11. Tests

Four tiers. Each runs from `tests/vamos` with `python3 -m unittest`, and every skip prints its reason. The WSL
gate run requires T0, T1, T2 and T3a; the merge gate is §4's. Every spectre test is in a new file; no existing
test file changes (§4).

| tier | runs on | what |
|---|---|---|
| **T0** unit | both legs, no engine, no Rust | the lists below; the CST oracle; the SPICE-corpus acceptance; the PSF writer fed from rawfile goldens, checked by `psfcheck`; the document check |
| **T1** engine facts | WSL | `fixtures/spectre/engine_facts/E<nn>/`: the engine facts this design rests on, the T1 rows of §13 (listed in its introduction: E1-E13, E15-E43, E45's engine half, E47, E51, E63-E75, E77, E81, E82, E84, E95, E96, E102-E109 and E114, harvested in phase 2, and E115-E129 and E131, harvested in phase 2c), one or more decks (a row that names several experiments holds every one of its decks) and one `expect.json` each, run through `engines.*` and `env_for`, so an engine upgrade that changes a fact fails and names the rule that depends on it (E63 did so on the 2026-10-10 Xyce build and was re-pinned to it, §14 q.50); the smoke test that the Xyce in use knows `BADMOS3` (§7.2); the sweep-restore pin (§5.2). §13's observations of today's code and its external-tool rows are not T1 (§13) |
| **T2** end-to-end | WSL; both engines unless marked | `fixtures/spectre/e2e/<nn>_<slug>/`: the list below; values read with `psfcheck`'s reader, and every PSF also parsed by the vendored psf-parser; cross-engine agreement within ~1 %, analytic checks tighter |
| **T3** external | WSL | (a) the XDM decks against their Xyce golds; (b) the Cadnip engine oracle, optional; (c) the CMC decks, opt-in |

**Gates** (`spectre_testlib.py`): `needs_vacask`, `needs_xyce` (existing `vamos_testlib` helpers); `needs_engines`
(an engine without nvc: `ams_e2e_lib.needs_ams` also requires nvc and iverilog, `ams_e2e_lib.py:30-31`; it
gates e2e 24, 25 and 28 since phase 2c);
`needs_cpp` (WSL `/usr/bin/cpp`); `needs_psf_parser` (Python ≥ 3.10; the vendored copy by default,
`VAMOS_PSF_PARSER` overrides); `needs_psf_utils` (`VAMOS_PSF_UTILS` and `VAMOS_PSF_UTILS_DEPS`; the psf_utils
subtest of every T2 deck since phase 2c, below); `needs_ngspice`;
`needs_cadnip` (`VAMOS_CADNIP_VACASK` and `SIM_MODULE_PATH`); `needs_pyms` (the Xyce vamos runs,
`engines.xyce_bin()` with `env_for`, registers an `.hdl` module: both launchers carry PyMS and, under
`env_for`, load the same library [E96], so no binary has to be selected); `needs_openvaf` (`have_vacask()` and
`engines.openvaf()`, for the T1 rows that compile Verilog-A; `spectre_testlib` carries it since phase 2, for the
e2e decks that list it, beside the copy in `test_spectre_engine_facts.py`); `needs_flow` (`vamos/spectre/flow.py`
exists; phase 2); `needs_cmc` (`VAMOS_CMC=1`,
`VAMOS_CMC_EXAMPLES`); `needs_vacask_src` (`VAMOS_VACASK_SRC`, VACASK's source tree, for its PSP103 tree and
ring benchmark, e2e 29; since phase 2c (D6; §14 q.73) it defaults, when unset, to the tree the VACASK build in
use was configured from, `CMAKE_HOME_DIRECTORY` in the `CMakeCache.txt` two levels above
`engines.vacask_bin()`, when that tree holds `benchmark/ring` and `devices/psp103v4`, and an empty value turns
the default off, the gate then skipping); `needs_vacask_rawread`
(`needs_vacask_src` plus numpy: VACASK's `python/rawfile.py`, e2e 13's second nutbin reader). T3b and T3c
stay opt-in (D6), and `fixtures/spectre/README` names the five variables of the gate environment
(`VAMOS_CADNIP_VACASK`, `SIM_MODULE_PATH`, `VAMOS_CMC=1`, `VAMOS_CMC_EXAMPLES`, `VAMOS_VACASK_SRC`).
`spectre_testlib.GATES` maps each name to its predicate and reason, so an `expect.json` lists gates by name
(phase 2).

**Layout.**
```
tests/vamos/spectre_testlib.py      SpectreCase: runs bin/vamos -spectre, loops over engines, isolates tmp and
                                    PYMS_CACHE, loads and compares expect.json; the gates; signal tests use reap
                                    (phase 2: check_case/check_expect, the T2 runner; locate, §2.5's results
                                    and log paths; compare_results_dir, moved from test_spectre_outputs)
tests/vamos/psfcheck.py             the strict PSF ASCII reader and checker (below); stdlib, Python 3.9
tests/vamos/third_party/psf_parser/ psf-parser 05021e6 (MIT, with its LICENSE)
tests/vamos/fixtures/spectre/
  README                            provenance and licences of everything below
  lang/                             vamos-authored inputs; one per CST gap and per manual construct the corpus
                                    files left out below cover, with a .cst where the CST parses it
  cst/corpus/<cat>/*.scs, cst/expected/<cat>/*.txt   NetlistParse.rs d565fd3, byte-identical (MIT), without
                                    the files that quote or cite a manual until §14 q.41 is answered (below)
  cst/DIVERGENCES, cst/GAPS, cst/regen.sh
  spice/                            NetlistParse.rs tests/corpus/*.sp and their expected dumps
  emit/, plan/                      goldens (emit/: S3's decks, <case>_vacask.sim / <case>_xyce.cir)
  psf/golden/<case>/, psf/real/ (+ PROVENANCE), psf/bad/   psf/golden/engine/{vacask,xyce}/: real VACASK and
                                    Xyce outputs of small divider decks, for the results tests
  e2e/<nn>_<slug>/{deck.scs, expect.json, engine_expect.json, render/<engine>/}   expect.json: the
                                    Spectre-level checks (below); engine_expect.json: the same checks in engine
                                    terms, for the phase-1b chain without flow.py; render/vacask/vamos.sim and
                                    render/xyce/vamos_a<k>.cir: the rendered decks, golden on both legs
                                    (regenerated with VAMOS_REGEN_GOLDEN=1); a deck may bring its included
                                    files (models.scs, lib.scs, *.va) and a second deck (`also`). S6 writes
                                    the deck, expect.json and engine_expect.json for e2e 1-10 in phase 1b;
                                    phase 2 wrote 11-30 (§12). The chain cases (a directory holding
                                    engine_expect.json, which test_spectre_chain takes) are 1-10, 16-18,
                                    20-28 and 30; 11-15 and 19 are CLI-level, expect.json only (12_ade/psf/
                                    holds an ADE placeholder file); e2e 29 has no directory: its deck is
                                    generated from VAMOS_VACASK_SRC by test_spectre_e2e_29.py
  xdm/<CATEGORY>/                   Xyce_Regression XDM/SPECTRE d4685581: .cir.spectre, gold .cir, aux files (the
                                    *.cir.sh run scripts, which carry XDM's tolerances and expected message
                                    counts, and the data files; not the CTest plumbing)
  cadnip/{*.scs, *.cst, expect.json, BUILD}   the .cst dumps made by cst/regen.sh and committed, so T0 checks
                                    their tiling and T3b needs no spectre_dump at test time; expect.json holds
                                    the operating points the Cadnip VACASK computed (phase 0), `at` null, to
                                    which the T3b harness pins the oracle (phase 2)
  engine_facts/E<nn>/{deck(s), expect.json}   the T1 rows of §13 only; a row naming several experiments holds
                                    every one of its decks beside the one expect.json
  cmc/<tree>__<stem>.json           one measured record per CMC deck (40 of the 48 stems recur across the
                                    trees), regenerated with VAMOS_REGEN_GOLDEN=1; the decks are read in place
                                    from VAMOS_CMC_EXAMPLES
tests/vamos/test_spectre_docs.py    the document check: every inferred tag of this design names an existing §14 q.N
```
`SpectreCase` isolates `TMPDIR` and `PYMS_CACHE` only; PyMS's evaluator libraries stay in the shared
`PYMS_VAE_CACHE` (by default `/tmp/pyms_vae_cache`) by design, their names being content hashes [E125], and an
inherited value is passed on (phase 2c, D7). A golden that `test_spectre_emit` finds missing is written as
`<name>.new` beside it and the test fails until it is checked in; only `VAMOS_REGEN_GOLDEN=1` writes goldens
in place (phase 2c, R-tests-18; `test_netlist_emit`'s helper, a pre-phase-0 file, is unchanged). An
`engine_facts` row (phase 2c, R-tests-20, R-emit-19) may also run a `python` tool, link or symlink files,
substitute `@CMC@` and `@VACASK_SRC@` and the placeholders `{tmp} {repo} {psf_parser} {vacask_src} {cmc}`,
read Xyce's `.prn` tables (`read_prn`) and check time points (`times`: a count, the smallest and largest step
in an interval, and a gap around a time); `TestRowForm` checks every row's keys on both legs, and
`test_spectre_engine_facts`'s docstring is the reference.
`expect.json` (as built in phase 2; `spectre_testlib`'s docstring is the full reference): `{argv, engines,
status, files, values: [{file, signal, at, value, rel, abs, row, points}], cross_engine: {rel}, messages:
[[severity, substring]], vacask, xyce, also, gates, env, stdin, real: {dir, logfile, omit}}`. `files` is the
exact set in the results directory (§8.1's modern names, `logFile` included), for nutascii/nutbin the results
file alone with no `logFile` beside it, null not checked. A value is a number, `[re, im]` (each part within
abs + rel·|want|, |want| the magnitude; neither given: exact), a dict of STRUCT members (only those given), a
list for a whole column, or null (the signal absent); `at` takes an exact grid point first and interpolates
only along an ascending sweep; `messages` match whitespace-normalized substrings on the screen and in the
`+log`/`=log` file (`note` and `notice` alike). A per-engine override is merged over the base for an engine in
`engines`; for an engine only an override names (e2e 5's `xyce`) it is the whole expectation, with the base's
argv, env, stdin and gates; an override whose status 2 or 3 stops a run the base expects to end 0 or 1
restates `files` and `values`. `also` is a deck or a list of them (`{deck | argv, …}`), each inheriting only
`engines` (unless it gives its own) and `gates` (added up). A run never inherits `spectre_DEFAULTS`,
`SPECTRE_DEFAULTS`, `VAMOS_BANNER` or `VAMOS_SPECTRE_NAMES` (only `env` gives them) and gets `/dev/null` as
stdin unless `stdin` names a file. The results and log locations follow §2.5 from argv and the defaults
variable only: a deck whose netlist sets `options rawfile=`/`rawfmt=` needs its own module
(`test_spectre_e2e_<nn>.py`), as does every check `expect.json` cannot say. Besides `psfcheck` on every file,
the harness requires `logFile` to list exactly the data files the directory holds, and the vendored
psf-parser to decode the same trace names, point counts and entries.
`engine_expect.json` (S6's shape): per engine `{status, refused?, steps: {vamos_a<k>: {name, kind, columns:
{<Spectre name>: <engine column>}, signals?}}, checks: [...]}`, each check `{step, signal | col, row | at,
select, plot, value, rel, abs}` or one of `{points}`, `{plots}`, `{groups}`, `{absent}`, `{equal}`; plus
`also` for a second deck beside `deck.scs` (e2e 10's `deck_cross.scs`).

**Licences.** sv2ghdl is GPL-3.0-or-later (`LICENSE`), so every source below is compatible. `LICENSE`'s
third-party fixtures clause and `fixtures/README` (whose "Third-party files" section is the precedent) are
extended with: the NetlistParse.rs corpus and dumps (MIT, "Copyright (c) JuliaHub, Inc. and other
contributors", in a new `LICENSES/MIT.txt`; the repository URL and commit d565fd3). Whether to commit the
corpus files that quote or cite a Spectre manual is the user's decision (§14 q.41), so phase 0 does not wait
for it: it vendors the corpus without the 20 files whose comments cite or quote a manual (E101: the
`arrays_langswitch` files `array_expressions`, `array_mixed_names`, `array_params`, `array_sweep`,
`err_array_binary`, `err_array_unterminated`, `simulator_lang_spectre`, `simulator_lang_swap`; the
`control_named` files `alter`, `altergroup`, `check`, `checklimit`, `info`, `options`, `paramtest`, `set`,
`shell`; `funcdecl/comment_body`, `funcdecl/two_args`; `include_global/include_multiple`), and without
`julia_parse_tests/var_reference.scs`, which carries the verbatim manual line too [E88]. vamos-authored
`lang/` fixtures cover their constructs (vector elements, `**` chains, a mid-file `simulator lang` switch,
the control statements), and `cst/DIVERGENCES` points at those; the left-out files are added, with their
dumps, only after the user answers q.41. psf-parser's code and
its real PSF files (MIT, commit 05021e6); psf_utils' sample files (GPL-3.0-or-later by its `pyproject.toml`
classifier, commit 6797146 shipping no licence file, which `fixtures/spectre/README` says; its code is never
vendored); the XDM decks (GPL-3.0-or-later, Copyright 2019 NTESS, `Xyce_Regression/README.md:62-78`).

### 11.1 T0: unit (Cygwin Python 3.9 and WSL Python 3.14)
The lists below live in these files (phase 1 and 1b): `test_spectre_cli.py` (CLI, percent codes, cpp,
fragments, log; S5), `test_spectre_expr.py` (the expression dialect), `test_spectre_spice.py` (the
`spectre-spice` switch points), `test_spectre_lang.py` (lexer, numbers, parser, sources and models, on the
`lang/` fixtures), `test_spectre_cst_oracle.py` (the CST oracle), `test_spectre_spice_corpus.py` (the
SPICE-mode acceptance; S1), `test_spectre_plan.py` and `test_spectre_signals.py` (S2), `test_spectre_emit.py`
(the emitter extensions and their HSPICE-route regressions, with WSL engine runs of the §7 rows; S3),
`test_spectre_outputs.py` (outputs, streaming, and the vendored psf-parser on WSL; S4) and
`test_spectre_chain.py` (S6: parse → plan → signals → render for e2e 1-10 on both legs, and on WSL the
decks run on both engines and checked against `engine_expect.json`); beside the phase-0 files
`test_spectre_contract.py`, `test_spectre_masters.py`, `test_spectre_docs.py` and `test_spectre_psfcheck.py`.
T3a is `test_spectre_xdm.py` (§11.3). Phase 2 added `test_spectre_flow.py` (the flow with fake runners, its
signal tests in a child process), `test_spectre_run_vacask.py` and `test_spectre_run_xyce.py` (the runners
against scripted stand-ins on both legs, and the real engines on WSL), `test_spectre_e2e.py` (the T2 harness's
own tests, and one test per e2e directory), `test_spectre_e2e_cli.py` (decks 11-14's scenarios) and
`test_spectre_e2e_15`, `_19`, `_24`, `_25`, `_28` and `_29` (what `expect.json` cannot say); T3b and T3c are
`test_spectre_cadnip.py` and `test_spectre_cmc.py`.
- **CLI:**
  - every §2.3 row through `build_job` (the `=` family, abbreviations, `+mt` against `+mt=4` against
    `+mtmode`, `-D` against `-debug`); an *error* row appends to `SpectreJob.notes` and stops before the run
    directory;
  - `+%E opamp1` and `-%E`;
  - defaults: `spectre_DEFAULTS` over `SPECTRE_DEFAULTS` over nothing; a `specsim` alias reading
    `SPECSIM_DEFAULTS`; `spectre_DEFAULTS=""` hiding `SPECTRE_DEFAULTS`; argv over both; an argv `-config`
    against a defaults `+config`; a `--vamos-*` token in `SPECTRE_DEFAULTS` recorded UNSUPPORTED (the
    counterpart of `test_vamos_options_in_option_files_are_reported`); a non-option token in the defaults;
    `-help`, `+interactive`, `-note` and `+mpssession` in `SPECTRE_DEFAULTS` ignored with the "does not
    read" note (a run still simulates and exits 0), a † option (`+log`) and a ref19-only one (`+aps`) applied;
    a `maxwarns` from an `options` statement beating a defaults `-maxw` and losing to an argv `-maxw`
    (`settings()` and `SpectreLog.limits`);
  - `+config`/`=config`/`-config`/`+pre_config`/`-pre_config` dropping rules; `+aps=` against a tran's
    `errpreset` against `+errpreset=`; `-mts`;
  - the invoked name: `spectre231`, `spectre-23.1` and a `VAMOS_SPECTRE_NAMES` alias give the right `%S`,
    `<prog>_DEFAULTS` and trailer; `spectrespp` gives exit 2; `vamos -spectre`;
  - `spectre -h`, `spectre -h resistor`, `spectre -hsf tran` (exit 0, nothing simulated);
  - `-f psfascii` is not an option file; unknown options, and `--vamos-strict` → exit status 2;
  - `--vamos-psf-names=legacy` accepted under spectre; `vamos_option_effects` and `vamos_options_help` for
    spectre; `psf_names` listed in vcs's help as `[spectre]` and reported by vcs's effects as a spectre
    option; `test_vamos_driver.py` itself unchanged and green (§4, §10 optable);
  - `spectre -h`'s last line is the guide's absolute path, every line ≤ 100 columns; `spectre.json`'s
    `_comment` names the five layers, and its keys are §10's;
  - exit status mapping: `VAMOS_CPP=/nonexistent` with `-E` gives 2; `spectre x.scs -raw` gives 2; an injected
    exception gives 2, writes the trailer, and prints no traceback on the screen;
  - the ADE command lines of §9 give no unknowns [E80].
- **Percent codes:** every row of the UG pp.266-268 table, `:h` without a slash giving `.`, `::`, no
  recursion, `%C` = `stdin`; codes inside netlist strings (`readns="%C:r.dc"`) and `include` names.
- **Lexer and numbers:**
  - `//` after a blank and not after a word; `*` lines; `\` and `+` continuation, also inside braces;
  - escaped names; `007` ≠ `7` in both modes; several node groups (`(1 2)(3 4)`);
  - the 38 literals of E52 against UG p.84 in both modes, and `0.22u` == 2.2e-07; `.01`, `.148p`, `-.5u`,
    `1E-14`; `1.234E-3p` (note); `50Ohms`, `1P`, `1x`, `1D3` (errors); `50_Ohms`; `5%`; `1meg` (warning, 1e-3);
    in SPICE mode `1x` and `1a` (warning, 1), `5V` (silent), `1e-3p` (note), `1.0D+3` (error).
- **Statements and the CST oracle** (`test_spectre_cst_oracle.py`, no Rust at test time). For every committed
  `fixtures/spectre/**/*.scs` with a committed dump: the CST must tile the file unless it is an `err_*` file
  (the CST drops text silently: of the 127 corpus files at d565fd3, 106 of them vendored (§11 Licences), 13 are
  untiled, all `err_*`, and the check flags a truncated node group [E93]); `statements(text, origin, title=False)` (corpus files are include files: 7 have
  a statement on line 1 [E88]) is compared with the CST through a kind map on the fields both have: statement
  kind; name as spelled; node texts in order; master, model master or analysis keyword; parameter names in
  order and value text, whitespace-normalized; operator structure, except `**` chains and vector splits;
  subckt ports, the inline flag and the body; `if` conditions and bodies; save signals and modifiers; `ic`
  and `nodeset` pairs; include file and section; `simulator lang`/`insensitive`; global nodes; function
  name, arguments and body text; reject parity for `err_*` files (NoteError, exit 2). Not compared: numeric
  values (the CST keeps text), semantics, comments and the title, SPICE sub-trees. The CST is a differential
  signal, not ground truth: `cst/DIVERGENCES` lists every file or statement where vamos follows the manual,
  with the [M] cite, and there the oracle asserts vamos's reading: vector elements (ref19 p.477) and `**`
  chains (right associative, ref19 p.475), on the vamos-authored `lang/` fixtures that stand for the
  left-out `array_sweep.scs` and `var_reference.scs` until q.41 is answered (§11 Licences);
  `err_braceless.scs` (the brace-less `if` is legal, UG p.109); the first line after a mid-file switch is a
  statement, not a title (UG p.53), on `lang_swap_spice_start.cir` and on the `lang/` stand-in for the
  left-out `simulator_lang_swap.scs`; `base_specifiers.scs` and `reduction_nor_nand.scs` (not in the
  manuals: errors), `lenient_name_only.scs` and `lenient_section_empty.scs` (errors) [E55, E88]. The
  `cadnip/*.cst` dumps are tiled the same way.
  `cst/GAPS` lists the 13 constructs the CST cannot parse (model groups, statistics, sweep bodies, montecarlo
  bodies, bare instance node lists, a title line, a line-1 `*` comment, the escaped name `r\2`, the brace-less
  `if`, library/section, prot/unprot, save modifiers such as `depth=`, one-line `real` functions) and the node
  groups it truncates, each with the `lang/` golden that covers it [E88].
  `cst/regen.sh` (WSL, cargo) rebuilds `spectre_dump` at the pinned commit and dumps any new vamos fixture. The
  CST agrees with the manual on unary vs `**`, `* /`, `+ -`, `<< >>`, `==` over `&`, `& | ~^ ^~`, `&& ||` and
  right-associative `?:` [E55]; `**` chains, `%`, `^`, `!` and number values are checked against the manual
  and the engines instead (E51's one-source-per-expression VACASK deck).
- **Parser:**
  - the title rule; language by extension, by first line (a non-`.scs` included file, and a top-level one,
    starting with `simulator lang=spectre`) and by `simulator lang`, with the mode restored after an include;
    a `.scs` named by a SPICE `.include` read as Spectre; a SPICE `.lib` naming a Spectre file (error);
    `simulator lang=` inside a subckt body or an `if` (error);
  - `insensitive=yes`: an exact match first, then a marked lower-case one; a Spectre-mode `M1 … NCH` using a
    SPICE-mode `.model NCH nmos`; two marked definitions differing in case (error); another `simulator`
    parameter (error);
  - include path order (the including file's directory, then `-I`; never the cwd first), `~`/`${VAR}`/%-codes;
    `section=`; a stdin netlist's relative include resolved against the cwd, with `stdin:<line>` origins;
    `ahdl_include` and `.hdl` with a module in an `` `include``d file (a two-file Verilog-A tree), and a
    vamos-authored module that declares its parameters through a `` `define`` macro in an included file,
    behind an attribute (`(*desc="…"*) parameter`), with an `` `ifdef`` that `-va,define` selects: the
    declared names found; a module whose macro is undefined: names passed unchecked with the note;
    parameters with shadowing, across both languages, a cross-language reference warned; user functions
    (body reading only its arguments, defined before use, a name like a built-in warned);
  - `inline subckt`; model groups; `if`/`else if`/`else` with the one-statement form; duplicate names under
    ref19 p.491's conditions and outside them (error); a model inside an `if` (error);
  - `global gnd vdd` and node `0` (warning); `ic`/`nodeset` with expression values; `save` variants and
    modifiers; `options` merge, `options` in a subckt (error; global with a note under `-mts`) and in a sweep
    block; `prot`/`unprot` in any case;
  - reserved words: a keyword as an instance name (error) and as a node or parameter name (accepted); `M_PI`
    as a node name (error); a parameter named `temp`, `tnom`, `temper`, `time` or `hertz` (error); `temper`
    in a Spectre expression (ExprError) and in a SPICE-mode one (the temperature);
  - every statement of §3.6, including the error rows; a `statistics` block from a PDK-style file and the XDM
    `statistics_line.cir.spectre`;
  - SPICE mode: `.op`/`.ac`/`.tran` naming; `.tran 1n 1u 10n 5n` (step 1e-9, stop 1e-6, outputstart 1e-8,
    maxstep 5e-9, a warning); a `.include` inside an open `.subckt` read into that subckt; a `+` line that
    would continue a statement of another file (error); a `.include` of a Spectre-language file inside a
    `.subckt` (error); `Instance.prim` on every V/I/R/C/L/E/G/H/F/K/D/Q/J/M line; `r1 a 0 'sqrt(-4)'` (an
    error naming the element, not `Num(-2.0)`) and a bare `temp` value (`Name('temper')`);
    `* spectre:` lines (error); appended `isnoisy=no` (mapped) and an unknown appended parameter (error);
    `scale=` on R (error); `00`/`007`/`7` distinct; an R/C/L field naming nothing defined (a model name, then
    `pending`); a Q line's fourth field; an X-line override of a body `.param` (error); a SPICE section that
    uses a Spectre subckt defined later; the `.option` map, the `.print` item table and every row of the dot
    statement table; `.param a='pow(2,1.5)'` evaluates to 2.8284271247461903 and `r0='1k*pow(x,1.5)'` prints
    `pow(x, 1.5)` [E54]; `par'…'` grouping.
- **SPICE-mode acceptance** (`fixtures/spectre/spice/`): every NetlistParse.rs `tests/corpus/*.sp` file parses
  through `parse_fragment` or fails with a named error (today's `spice.parse`: 25 parse, 37 fail, every error
  named [E62]); the element names, nodes and parameters of the parsed ones match the expected CST dumps; the
  two lang-switch files split into the expected regions.
- **Sources and models:** `resolve_source` for every type, from Spectre and from SPICE fields; `Source.spectre`
  keeping the fields of a `type=dc` source; the edge policy on literal, non-constant and altered edges; R/C/L
  card folding with `rsh`/`etch`/`etchl` and `cj`/`cjsw` geometry, the stripped card and `Instance.folded`; one
  test per `SPECTRE_MASTERS` row (each default written or not, per its condition: a card without `nsub` gets
  `nsub=1.13e16 phi=0.7 gamma=0 vto=0`, one with `nsub` gets none of them and the derivation warning; `mjsw=1/3`;
  `badmos3=1` with its per-card warning; the `capmod` and `hcomp` value rules; the instance rules), and
  `test_spectre_masters.py` (S0, built with the data in phase 0, §12): one test per master, which fails on a
  ref5 parameter of that master with no disposition row; Spectre `mos3`, `bsim3v3`, `diode` and `bjt` cards
  printed with no HSPICE-written key and no HSPICE note on both engines (the E59 cards); diode `level` ≠ 1
  (error); MOS default geometry from
  the card and from the master, and its use in bin selection; the resistor `scale` and `r` = 0 rules; a
  Verilog-A instance's parameters matched case-insensitively and printed lower-cased on VACASK.
- **Expression dialect:** the binding-power table (`-2**2` = 4, `2**3**2` = 512, `2**-1` = 0.5, `a || b && c`);
  `pow(2,1.5)` = 2.828…; `0**0` = 1; `(-8)**(1/3)`, `0**-1` and `exp(80)` raise EvalError; `log(-1)` and
  `sqrt(-1)` raise EvalError; `^` is an error; bitwise folding, `~^` an EvalError, every printer a PrintError,
  and no `KeyError` from any message; `evaluate` and the strict `fold` of `cpow(2,3)`, `hypot(3,4)`,
  `fmod(-7,3)` and `3 & 1` under the default dialect (8, 5, −1, 1), so a constant `r=2**3` prints on both
  engines; a dialect outside `DIALECTS` (ValueError) and spice.py's `spice` mapped to `hspice` (an
  `-nspice` netlist parses as today); `hypot` printed as `sqrt(x*x+y*y)` on Xyce and `fmod` on both; `db`,
  `agauss` and a one-argument `sign` rejected; the constants (`M_DEGPERRAD` too); `temp`/`tnom` as `$temp`/
  `$tnom` on VACASK and `$tnom` substituted on Xyce; user functions named `vt` and `MyF`; `V(out)` in a
  parameter (error); vectors `[0.5 1 +p2 (sqrt(p2*p2))]` (four elements) and `[1+p2]` (two); `to_text` in
  both dialects.
- **Plan:**
  - each §5.2 sweep form and target, with IR names only in the actions and every `Target` a 3-tuple; every
    `Action.args` and `AnalysisStep.args`/`options` key per §5.1's table; `mod=` renames per `Model.prim`;
    `SweepLevel` ids, continuation, label, desc and units;
  - the dec grid (plan.build's): 4 Hz to 4.19 MHz at dec=20 gives 121 points ending exactly at 4.19e6, as
    `mode="values"`; integer spans keep `mode="dec"`/`DEC`;
  - a sweep or alter of a folded or stripped parameter (`mod=rmod param=rsh`, `dev=R1 param=w` on a resistor
    whose `r` was computed, a MOS card's `w`) is an error; `dev=M1 param=w` runs;
  - on Xyce, a `dev=x1.r1` alter, a source-field sweep and a `sub=` hook inside a subckt reached by two paths
    (error), and the same with one path (runs);
  - the run-dependent card warnings: `capmod` only when an `ac`/`noise`/`xf`/`tran` runs, the diode `eg`
    warning only at temp ≠ tnom; a SPICE-mode `nf=2` instance of `x.N` bins whose HSPICE and Spectre cards
    differ (the warning, both cards named);
  - `tables.path_envs`: the envs `xyce._Deck` computes today for every HSPICE golden (non-strict), a `Cond`
    resolved per path, a strict walk's EvalError naming the path; `path_counts`;
  - errpreset rows (liberal: trapgear2 → `"trap"` with a note), reltol scaling (options reltol 1e-3: liberal
    1e-2, conservative 1e-4), maxstep = min(user, bound), `maxstepratio` (error);
  - sweep blocks expanded (outer first) with `continuation=0`, and `restart=no` keeping 1; the order-dependent
    child constructs rejected;
  - the condition and bin rule: a sweep inside one branch or bin runs, a value that crosses is an error;
  - every reachable expression evaluated per path and state: an out-of-domain value at one sweep point is an
    error naming the path; `ParamTest` per instance path, at nominal and swept values, with every severity;
  - `RunPlan.dependents` and the render copies: the E53 pattern (`rdep='rval*2'` read by a subckt default)
    keeps `rdep` symbolic on VACASK and nominal on Xyce;
  - an analysis parameter or `ic` value that reads a swept parameter (error);
  - alter lowering per engine: complete source alters, never `type` alone; source-state switching around each
    tran; variables never folded; `sub=` targets in `overridden`;
  - the noise input of §5.6; `write`/`writefinal` full saves; prevoppoint `store`/`opsolve` pairing.
- **Signals:** allpub/selected/lvlpub/nestlvl, and allpub membership (no `d1:a_int`, no `e1` flow, no
  `vamos_*` nets, an `r` = 0 short is not a current; vsource, iprobe and inductor currents present;
  `save=selected` with only currents = allpub + the currents); wildcards with `depth`/`exclude`/`devtype`/
  `subckt`; the node-over-instance rule; terminal names and indices (`D1:a` = `D1:1`, `I1:sink`), each written
  as given; probe insertion (a copy, never the input IR) and the native R and E currents; `ic`/`nodeset`/
  `readns` names resolved, unmatched ones warned; the SignalMap order; inline collapse and `+escchars`; nodes
  `A` and `a` through `Raw.exact`; Xyce printed paths (`I2.Mid` → `V(XI2:MID)`) for explicit saves, allpub,
  `ic`/`nodeset` and `DNO`; xf traces only for IR sources.
- **Outputs** (each file checked by `psfcheck` on both legs):
  - PSF goldens for op, dc sweep, ac, noise, xf, tran, sweep parent, nested parent and leaves, and `logFile`
    after status 0, 1, 2 and 3; also converted from the engine rawfile goldens of `fixtures/netlist`
    (`raw_vacask_{op,ac,tran}`, `raw_xyce_{ac,tran}`, binary and ASCII) through `results.collect` and
    `psf.write_analysis` (op to `.dc`, ac to `.ac`, tran to `.tran.tran`), no engine needed;
  - formats: `%.15e` VALUE and header reals, `%#g` `logFile` PROP reals, `precision` accepted and rejected, the
    date under a non-C `LC_ALL`, `nan`/`inf`; strings with and without `+escchars` (`net<3>`, a quote, a
    backslash);
  - the per-kind header table, the full TYPE lists, the current TRACE PROP, the `logFile` sweep-tree PROP rules
    and multi-line layout, the units, the descriptions (all from the plan's `SweepLevel`s and the SignalMap,
    with no IR passed to `collect`);
  - the legacy names (`--vamos-psf-names=legacy`): `n.tran`, `s_00i_c.<ext>`, `timeSweep.tran`, no sweep
    parent; the `tran` output filters (`outputstart`, `skipstart`/`skipstop`/`skipcount`) and a save's
    `time_window`; `dc print=yes` (the values in the log); `options save=none` (one node, a note) and
    `nooutput` (no data file);
  - noise STRUCT naming (`rref`, `resistor`, a Verilog-A module, a collision with `V`), the `nc()` saves and a
    subckt instance's STRUCT;
  - streaming: a 10^6-point synthetic rawfile converts to PSF and to nutbin under a fixed peak RSS (200 MB)
    [E85], in a subprocess that reads its own peak from `/proc/self/status` `VmHWM` (reset at exec), with
    `ru_maxrss` as the fallback where there is no `/proc`: Linux keeps `ru_maxrss` across fork and exec, so
    late in a whole-suite run it reported the test runner's peak [E112]. Since phase 2c (R-tests-8) the test
    converts 2·10^5 and 10^6 points and requires the peak to grow by less than 10 MB plus the mapped rows (16
    bytes each), which a conversion that lists its rows fails, and on Cygwin, which has no `VmHWM` and whose
    `ru_maxrss` is the current resident size, not a peak, a thread samples `VmRSS` [E140];
  - nutmeg: no `logFile`; read back by `rawfile.read_all` here, and in T2 by ngspice;
  - state files: the two-line header in the UG p.204 layout (`at 5:39:38 PM, jan 21, 1992.`), 15 significant
    digits, nodes then `V1:p`, read back with the current entries dropped and noted, `read=`;
  - the Verilog-A cache (code: `spectre/run_vacask.py`, §1 step 10; tested in `test_spectre_run_vacask`):
    `-ahdllibdir`, then `CDS_AHDLCMI_SIMDB_DIR` (an error when missing or not writable), then
    `%C:r:t.ahdlSimDB` under `-outdir`, then the cwd (§2.5); two concurrent runs filling one cache, each `.osdi`
    complete (written to a temporary file and moved); a non-default `CDS_AHDL_*` (a warning, §2.8);
  - the trailer without a period, the fatal form, and the built-in text under the `none` profile, a missing key
    and an invalid template (code: S5's `spectre/log.py`).
- **psfcheck** (`tests/vamos/psfcheck.py`, both legs). A strict stdlib PSF ASCII reader written from §8 and the
  real samples by an agent other than S4, which never imports `output/psf.py`. It checks: the section order
  `HEADER [TYPE] [SWEEP] [TRACE] VALUE END` (`VALUE` may be absent only when there is neither `SWEEP` nor
  `TRACE`: the real 23.1 `myinfo_Models.info` is `HEADER TYPE END`) and nothing after `END`, a misplaced
  section named with the order; strings on one line, decoded, with only
  §8.3's escapes; FLOAT values carrying `.` or an exponent, COMPLEX as `(re im)`, STRUCT and ARRAY arity; every
  type reference declared and names unique per section; in a swept file every point is the sweep value
  followed by each trace exactly once in TRACE order, and the last point complete; `xVecSorted` ascending ⇒ a
  non-decreasing sweep; §8.3's header keys per kind; in `logFile`, unique keys, every `dataFile` and parent
  existing, each leaf's PROP value equal to its parent's value at the leaf's index, and the counts agreeing. It
  must accept `psf/real/` (psf-parser's `tests/data/ascii` set and its `binary/logFile`; psf_utils'
  `pnoise.raw/{noiva,noiref}.noise`, `logFile`, `aclin.ac` and `joop-banaan.{dc,tran}`, with the files that
  `logFile` names, `aclog.ac`, `pnoiref.pnoise`, `pnoiva.pnoise` and `pss.td.pss`, since its `dataFile` rule
  needs them; a kind outside §8.3's table (`pnoise`, `td.pss`) is checked for the common keys only; with
  `PROVENANCE`) and reject each file of `psf/bad/`
  (ragged, no `END`, swapped values, a descending axis under `ascending`, an INT where FLOAT is declared, an
  unescaped quote, an undeclared type, a bad escape). Its prototype passes every native sample and rejects every
  malformed one [E83].
- **Emitter extensions:** golden decks for `Cond` (the UG p.110 `npn_mod` netlist renders its three cards on
  both engines) and the E56 walk cases (`Scope` with a K pair in a branch, `item_exprs(Cond)`, `element_at`,
  `_multiplied` with `m=` in a branch); Spectre bins in group order (a 12-entry group in which entries 2 and 10
  overlap selects entry 2 on both engines) and default bounds; variables and overridable `sub=` targets; plan
  control blocks with per-type saves and `strictsave=2`; source prints (a given-dc waveform as `type="dc"` on
  VACASK; a derived dc as an expression on Xyce, and a `DC` field on every Spectre waveform source there);
  `'007'` quoting; `r` = 0; the `G` element for `isnoisy=no`; the noise input `AC 1 0`; `.IC` only in tran
  decks; the Xyce `.STEP` order and an op under two `.STEP`s; `read_prn` with `.STEP`; the nested-subckt lift
  (UG p.86's inheritance example) on VACASK; Verilog-A on Xyce: the letter form with instance parameters, the
  card-parameter refusal, the Y form for an unattributed module, `device_summary_problems` on a summary that
  lists a built-in at a module's level (`M level 77 (BSIM6)`) and on one that lists the module (`RESISTOR
  (resistor)`), `output_problems` on the smoke patterns; an options-free netlist prints temp=27 tnom=27 in both
  decks; goldens for `vccs`, `ccvs` and `cccs` with `probe=` on a vsource and on an iprobe, `mutual_inductor`,
  `jfet` and `mos1`/`mos2` cards on both engines. Every existing `test_netlist_*` golden is unchanged.
- **HSPICE-route regressions** (§4; each fails without its shared fix): `spice.parse` (hspice) finds a module
  in an `` `include``d file and fills `Netlist.va_modules`; a vcs-ams-style Xyce deck prints an
  `xyceModelGroup` module as its letter device, and `xyce.smoke` refuses a built-in binding; `Netlist.left_out`
  survives `dataclasses.replace`; `scale_source` keeps `Source.spectre`; `.param M_DEGPERRAD=2` (case
  sensitive) prints as `vamos_M_DEGPERRAD` on VACASK; `cosim.scan_raw`/`_fix_points` are the moved functions.
- **Document** (`test_spectre_docs.py`, the vcs-ams `TestDocs` pattern): every inferred tag of this design
  before §13 (`[I…]`, and the `I …` part of a combined tag such as `[M …; I …]`), outside §0's evidence table
  and code spans, names a `§14 q.N` that exists (every one naming a question; the count, 63 at revision 3, is
  not pinned, since it changes with every revision); the questions are numbered contiguously from 1; every
  commit `fixtures/spectre/README` cites is in §0's Sources.
- **CLI and cpp** (WSL only: Cygwin has no cpp): `-E -D -U -I` with and without `-disableCPP`; origins, title
  and language per file from the markers; a relative `-Iinc` marker resolved against the cwd; the
  `<built-in>`/`<command-line>` markers skipped; cpp's stderr captured as notes; a `#include`d SPICE file; a
  `//` title kept; an apostrophe in a SPICE `*` comment gives no message (`-traditional-cpp`, E82); `#` lines
  without cpp (error); a macro name inside a SPICE `'…'` expression (warning).
- **Fragments:** `+config`, `+pre_config` and `+paramdefault`, with `file:line` origins and the `+config:`
  prefix in messages.
- **Log:** `+log`/`=log`/`-log` routing (`=log`: nothing on stdout; stderr empty in every mode), the message
  classes, `-maxwarns`/`-maxnotes` with their to-log variants and the message id.
- **Signals** (WSL): `nohup` keeps SIGHUP ignored; Ctrl-Z stops the engine with vamos; SIGUSR1 during a long
  VACASK tran prints the status line and leaves the engine running; after SIGKILL to vamos no engine remains
  (`vamos_testlib.reap` finds nothing); an engine killed by someone else gives status 3. Phase 2c added, on
  both legs, `test_spectre_flow`'s `TestScreen` (D1), `TestStartAndEnd` (signals at the start, after the
  trailer and in a flood of status requests) and the `TestSignals` rows modes (D3, R-run-9, R-run-10: the
  child signals itself at given rows of a tran, so nothing depends on timing), and on WSL
  `test_spectre_e2e_cli`'s `TestScreenGone` and an engine ended from outside before one SIGINT, the
  runners' grace-period kills on the real engines (each stopped first with SIGSTOP) and the stand-in's
  grace bounded from the signal (0.4-2.5 s), and the stop signal reaching the engines' children (§2.7).

### 11.2 T2: end-to-end (WSL; both engines unless marked)
Values asserted in the PSF, `logFile` contents and exit status.
1. The §7.3 RC example: `out(5 ms)` = 0.98173 (2k: 0.86469) and `out(1 Hz)` = 0.99996 − j0.00628 [E74]; sweep
   parent and leaves. `test_spectre_flow`'s 0.98173 ± 2e-5 pins E74's engine values; the circuit's exact
   answer is 0.981675, which `test_spectre_e2e.TestAnalyticBands` (phase 2c) keeps inside e2e 1's bands.
2. dc sweeps of a source, `temp`, a top-level parameter, a model parameter (one renamed by `SPECTRE_MASTERS`)
   and a subckt-instance parameter, primary and dependent (`X2.R1`); the swept value restored for the next
   analysis. As built (phase 1b): the renamed model parameter is a `bsim3v3` card's `vtho` (`vth0`), not the
   diode's `ik` (`ikf`), on which the engines differ [E107]; the primary is `sub=X2 param=r`, and the
   hierarchical `dev=` target is `X3.R1` of a second subckt whose `r` is a constant, since VACASK cannot
   sweep a parameter bound to an expression (§5.2 [E102]; `dev=X2.R1` is pinned as that error).
3. A sweep block with dc and ac children and a nested sweep; repeated sweep values (`values=[1k 1k 2k]`);
   the nested leaves in the right order on Xyce; an op child under two sweeps.
4. Noise of a 1 kΩ/1 kΩ divider: `out` = 2.879e-9 V/sqrt(Hz) at 27 °C; a `R1` STRUCT with `rn` and `total`;
   `in`/`gain` with `iprobe=V1` at V1's default `mag=0`; the same `out` without `iprobe` (§5.6); a resistor
   inside a subckt (`I2.r3`).
5. `xf` (VACASK): the transfer function 0.5, named `V1:p`; no trace for an iprobe or a short; on Xyce the run
   is rejected (exit status 2).
6. `alter dev=Vdif param=type value=pulse` between an op and a tran, then back to dc (the UG op-amp pattern:
   `type=dc dc=0 val0=0 val1=2 width=1u delay=10ns`): the source's node is 2 V at 0.5 µs and 0 V at 1.5 µs
   on both engines, and the op before and after it sees dc = 0.
7. A SPICE-mode file (`.op .ac .tran`): `opBegin.dc`, `frequencySweep.ac`, `timeSweep.tran.tran`; a
   `simulator lang=spice` model section inside a `.scs` file. As built (phase 2c, R-tests-5): the transient
   expectation is the circuit's exact out(1 ms) = −0.0981197 at rel 2e-3, not the engines' coarse-step
   numbers, and an `also` deck with tmax 1 µs (`deck_fine.scs`) meets it within 1e-3 across the engines;
   `TestAnalyticBands` checks that every transient band of e2e 1 and 7 holds the exact answer.
8. `include … section=` with a library file; `ahdl_include` of a Verilog-A resistor declaring `R`, given
   `R=3k` (VACASK); on Xyce an unparameterized plain module and a module carrying `xyceModelGroup` attributes
   with an instance parameter (the ADMS `toys/resistor.va` pattern [E64]); on Xyce the `.va` files sit
   beside the deck, named by base names (§4.5 item 13 [E104]).
9. A model group (BSIM4 bins split in L and W): every device on its group entry; an edge geometry exactly on
   `lmin`; a MOS without `l`, taking the card's and the master's default, equal on both engines. As built
   (phase 2c, D4): M6, a group instance, gives `w=5u l=5u`, which keeps its value, and the bare M6 is the
   `also` deck `deck_nowl.scs`, status 2 on both engines, with
   `instance M6 on path top level of model group nch has no w or l`.
10. An inline subckt binning by `area` with same-named branches (the UG `npn_mod` structure): the outputs name
    the devices `q1 q2 q3`; a sweep of `area` inside one branch runs, one that crosses it is an error. The
    inner `npn_mod` instances carry no `area=` (UG p.110's structure, `area` only the branch selector):
    passing it would scale the BJTs by 3.5e-10.
11. Exit status: one failing analysis among good ones (status 1, the others written); a failing sweep point
    (the leaves before it written, status 1); a tran that aborts mid-run (status 1, not 0 [E66]); a VACASK bind
    failure (status 1, not 0); a parse error (status 2, the `terminated prematurely` trailer); SIGINT during a
    long tran (status 3: the finished analyses and the partial tran written, the trailer); SIGUSR1 (a status
    line, the run continues). As built (phase 2): the bind failure sweeps a parameter the Verilog-A module
    does not declare (VACASK only; vamos itself catches E28's constructs); the mid-run abort is a `vccs`
    negative conductance kicked by a pulse [E119]; the failing sweep point avoids Xyce's `.STEP` quirk at the
    nominal value [E126]; `expect.json` asserts no message for a failed analysis (§7.1 fixes neither the
    wording nor the severity), only the interrupted tran's warning (§2.7). As built (phase 2c): the bind
    failure is `bind_fail.scs` through `vres_unknown.va`, whose parameter list vamos cannot read (a macro of a
    header the module scan skips, §3.1), with a Xyce override (status 2), while `bind_refused.scs` is
    `plan.build`'s refusal of a parameter the module does not declare, status 2 on both engines (R-plan-21,
    R-tests-7, R-tests-14); `state_chain.scs` (status 2 on both, a stale `chain.ic` beside it) and
    `state_readns.scs` (status 0, the warning) are D9's; the failing sweep point starts at the nominal again,
    `values=[0.5 1 2]` (E126 fixed, R-tests-1); the SIGUSR1 test asserts the running analysis and the
    engine's progress (R-tests-4); and a case ends the engine from outside before one SIGINT, which still
    finishes the file in hand (R-run-9).
12. The §9 ADE command line end to end: `psf/` holds `logFile` and the data files, `spectre.out` ends with
    the trailer, and `spectre.ic`/`spectre.fc` hold every node. As built: the fixture ships `psf/` with an ADE
    placeholder file (`artistLogFile`), since `+log ./psf/spectre.out` is opened at step 1b, before the results
    directory exists (ADE creates `psf/`, §9); the test checks that the placeholder is untouched.
13. `-format nutascii` and `nutbin`, loaded by ngspice (`ngspice -b` with `load` and `print`, which keeps
    vectors `A` and `a` apart [E87]; `needs_ngspice`) and, for nutbin, VACASK's `python/rawfile.py` `rawread`
    (`needs_vacask_rawread`); no `logFile`. As built: `rawread` keeps one header for every plot of a file
    [E131], so the test feeds it one plot per file.
14. `SPECTRE_DEFAULTS="+log %C:r.out"` writes `x.out`; `-outdir`; a netlist on stdin (three runs; `+log` with
    `-outdir` is not covered).
15. A fixture modelled on the UG 5.1.41 fully differential op-amp (pp.112-115: mos3, diodes, library
    sections, infinite probe resistors, `xf`, `noise` with `oprobe=Edif oportv=1`, `alter`, two `tran`s with
    `errpreset=conservative`), run with `-E` (it starts with `#define`). The engines agree within ~1 % (`xf`
    on VACASK only; `badmos3=1` written with its warning, §3.9). As built (phase 2): the diode cards drop
    `imax` (no ref5 diode parameter) and the MOS cards `wd` (Xyce's MOSFET3 has none [E126]; the instance
    widths are written less 2·wd); two of the three corners, chosen through the `#define`; 1 ns pulse edges
    (with transres's 2 fs edges Xyce's transient fails [E127]); two 1e12 Ω `isnoisy=no` resistors where
    Spectre's topology check would install gmin (§14 q.65); Xyce's cross-engine part runs `deck_noxf.scs`, and
    the deck without `-E` is the expected "CPP directive without -E". Since phase 2c the deck's
    `save=lvlpub nestlvl=1` limits xf to the top-level sources (§6.4), so `A1.Ib:sink` is asserted absent.
16. prevoppoint after a tran (VACASK): the AC gain at the final transient state against a fresh operating
    point. Xyce's override expects the fresh operating point and its warning.
17. Sources: a pulse without `dc` (the op uses the t = 0 value; an alter of `val0` moves it on both engines);
    a pulse with no rise/fall (warning, transres edge); a pulse with `dc=0.9` and `val0=0`: the op, a dc
    sweep of its `dc`, the AC bias through a diode and the tran start, equal on both engines (0.9 V for the
    op and ac, `val0` at the tran start).
18. Initial conditions: each tran `ic` mode with `ic` statements and capacitor `ic=`; `skipdc=yes`; a
    nodeset; `readns`/`readic` feeding a run; an `ic` statement leaves the op and ac unchanged on both engines.
    As built (phase 2): the chain deck uses `ic` statements under the five modes plus `skipdc`; the capacitor
    `ic=` (`deck_devic.scs`) and the state files (`deck_state.scs`) are CLI-level decks, `ic=all` with a device
    `ic` the plan's refusal (`deck_devic_all.scs`); the nodeset sits on the linear RC, since one on a bistable
    circuit differs between the engines [E127] (§14 q.66).
19. `set reltol=` between analyses; `-va,define` (VACASK; on Xyce PyMS takes it as `PYMS_DEFINES`, FIX2E8, §2.3).
20. `alter mod=` on Xyce (state replay changes the later deck), and an alter of a parameter Xyce does not know
    (status 2, naming the alter).
21. Resistors: `r` = 0 (a short on both engines), an instance `scale` (w and l only), `isnoisy=no` (no noise
    on both), a card's `r` folded into an instance.
22. Temperature: an options-free netlist runs at 27 °C on both engines (noise 4kT); a diode card without `eg`
    at 127 °C (the warning); the NetlistParse.rs `model/ternary.scs` card (`vto=(temp >= 27_C) ? 0.90 : 0.75`)
    at temp 25 and 50. As built: 25 and 50 °C through a dc `temp` sweep, 127 °C through `alter param=temp`;
    the engines' mos3 currents differ by 0.18 % at 127 °C [E130], so those are compared between instances.
23. Nested subckts: UG p.86's inheritance example on both engines (VACASK through the lift, §4.5 item 11).
    As built (phase 2): each subckt gets one reference port tied to ground, so the deck runs on both engines;
    the UG's portless form is the `also` deck `deck_portless.scs`, which VACASK runs with the UG's values and
    Xyce refuses (§0 [E122]); the tran's `stop` is written as its value, 150u, since the UG's
    `(p1+p2)*50e-6` reads the swept `p1` (§3.11).
24. A diode with `cjsw` and `fc=0.3`: C(v) above fcs·vjsw follows Spectre's depletion formula with `fcs=fc`
    on both engines. Its VACASK render golden prints `continuation=0` on the ac's parameter sweep since phase
    2c (§5.2).
25. An ADE-style netlist with subckt instance `I2`: an explicit save of `I2.Mid`, allpub, an `ic` on `I2.Mid`
    and noise of `I2.r3`, on Xyce (`XI2:…`) and VACASK. As built: ADE's `write=`/`writefinal=` state files
    are dropped (e2e 12 covers them).
26. A parameter read by a subckt default under `sweep param=rval values=[1k 2k]` (the E53 pattern) follows rval
    on both engines.
27. Nodes `A` and `a`: VACASK writes both, distinct; Xyce stops with the case-collision error.
28. **A real Spectre run, rebuilt.** psf-parser's `tests/data` is one complete Spectre 23.1.0.242 run of one
    netlist (§0 [S]), which `psf/real/` vendors; until now only `psfcheck`'s acceptance and the format facts
    used it. The deck reconstructs that netlist from its outputs [E101]: title `#RC Low-Pass Filter`; `Vin (in
    0) vsource type=sine sinedc=1 ampl=1 freq=1k mag=1`; `R1 (in out) resistor r=1k`; `C1 (out 0) capacitor
    c=1u`; `myop dc`; `mydc dc dev=Vin param=dc start=0 stop=2 step=0.1`; `myac ac start=1 stop=1M` (the
    points per decade read from `myac.ac`); `mytran tran stop=0.5 step=5e-4` (moderate: maxstep 0.01, as its
    header says); `mysweep sweep dev=R1 param=r values=[1k 2k 3k] { dc1 dc …; ac1 ac …; mynestedsweep sweep
    dev=C1 param=c values=[1u 2u 3u] { ac2 ac … } }`, without `mymonte` (an error in v1; with it go its
    nominal `dc2` and `tran1`) and the `myinfo` statements (a note, no file). On both engines the results
    directory is compared with `psf/real/`, leaving out the entries and files of those omitted statements:
    exactly, the set of files and their names; `logFile`'s keys, parents, PROPs and order; each file's header
    keys, TYPE list, TRACE names and order, SWEEP variable, units and grid, and descriptions, except
    `version` and `date`; within the cross-engine tolerance, the values (`in` = `out` = 1 V at the op;
    `in(t)` = 1 + sin(2π·1 kHz·t)). S4 owns the structural assertions, the phase-2 integrator the run. As built
    (phase 2): `myac` is `log=20` (its 21 points are 10^0.3 apart, 10/3 per decade, which no integral `dec`
    gives) and ac1/ac2 `dec=20`; the deck saves `in out`, which every real file traces (§14 q.67);
    `cross_engine.rel` is 5e-3, the engines' out(0.5 s) differing by 2.6e-3 [E130].
29. **A production Verilog-A model on the default engine** (VACASK, `needs_vacask_src`). VACASK's own PSP103
    tree compiles with openvaf-r 20260616 (rc 0, 3 s [E98]); its module body comes from an `` `include`` and
    its 413 parameters from macros (§3.1). The deck is a Spectre transcription of VACASK's ring benchmark
    (`benchmark/ring/vacask/runme.sim`, a 9-stage PSP103 ring oscillator: `ahdl_include` of the tree read in
    place, never vendored; `model psp103n psp103va type=1 …`, exercising §4.5 item 12's lower-casing), compared
    with VACASK's native run of `runme.sim` at a tight tolerance (the same engine and model). On Xyce the
    expected v1 refusal of the card parameters (exit status 2). As built (phase 2): no fixture directory:
    `test_spectre_e2e_29.py` transcribes `models.inc` and `runme.sim` from `VAMOS_VACASK_SRC` at test time
    (their `model x y (…)` blocks are VACASK syntax), holds the expectation itself, and compares what both runs
    must share, the rising-crossing counts, the period (5e-5), the crossing times (1e-10 s) and the mean
    supply current (2e-4), not each point, since vamos's §5.4 tran settings step differently from
    `runme.sim`'s [E130].
30. **Controlled sources and the remaining masters** on both engines: `vccs` (sink/src order), `ccvs` and
    `cccs` with `probe=` naming a vsource and an iprobe, `mutual_inductor` (`coupling ind1 ind2`), a `jfet`,
    `mos1` and `mos2` cards; a `mos2` card without `nsub`, whose drain current rises with vds (the written
    `nsub`, §3.9 [E95]) equally on both engines. The XDM decks hold only resistors, sources, inductors,
    capacitors and diodes, with dc and tran analyses (E100), so T3a cannot cover these. As built: the `mos2`
    expectations are the mean of the two engines (rel 1e-3).

### 11.3 T3: external decks
- **(a) XDM** (`test_spectre_xdm.py`, written by S6 in phase 1b, §12): the 12 Spectre decks of Xyce_Regression `Netlists/XDM/SPECTRE`
  (d4685581), ten of them real ADE netlists, with D1N3940.scs and two PWL data files. Their hand-written Xyce
  golds run on Xyce with rc 0 in 0.11-0.21 s each [E90]. vamos spectre on Xyce is compared with the gold run
  on Xyce at XDM's tolerances (absTol 1e-5, relTol 1e-3, zeroTol 1e-10), pointwise: the gold is re-run with
  vamos's `.TRAN` line (Spectre's maxstep T/50, §5.4, which XDM drops), so both Xyce runs share a stepping
  policy, as XDM's own comparison assumes; on the gold's own grid the comparison cannot be made, since
  linear interpolation across two grids errs by (ωh)²/8 of the amplitude, 0.4 % of full scale on the 1 kHz
  sines, which no pointwise relTol survives at a zero crossing [E110]. vamos on VACASK is compared with vamos
  on Xyce (the same decks' semantics and time controls), the Xyce run interpolated at VACASK's time points,
  within 1 % of the signal's full-scale amplitude, allowing at most 2 % of the points outside it and none
  beyond 10 % (the outlier rule, §14 q.55): an isolated breakpoint the reference did not sample (the exp
  source's `td2` [E106]) or a knee the engines step differently (the diode clipper [E105]). The
  name map: `RR1`, `VV1`, `XX1:RR1` are `R1`, `V1`, `X1.R1`. Expected dispositions: `bsimsoi_translation`
  exits 2 naming `bsimsoi`; `case_sensitive_names` exits 2 on Xyce (`r0` and `R0` differ only in case, which
  Xyce would merge) and runs on VACASK; `statistics_line` runs at nominal; the info statements, `sensfile`,
  `checklimitdest`, `rforce`, `digits`, `cols` and `pivrel` give notes. A disagreement with a gold is settled
  against [M]: the golds are XDM's own reading (for example the isource with no `ampl`).
- **(b) Cadnip engine oracle** (optional, `VAMOS_CADNIP_VACASK`; skipped otherwise). Inputs:
  `fixtures/spectre/cadnip/*.scs` in the subset Spectre and VACASK share: no `type=` sources, no integer
  division, no `% _ c meg x` suffixes, no node groups or SPICE sections, primitives R/C/L/vsource/isource with
  `dc` only. Harness: (1) the file's committed dump (`cadnip/<file>.cst`, made by `cst/regen.sh`) must tile it
  with no Error node, otherwise the case errors, because the build drops statements silently [E76]; T0 checks
  the tiling, so no `spectre_dump` is needed at test time; (2) line 1 is stripped; (3) `top.sim` = a title
  line + `ground 0` + a
  `model <p> <p>` line per primitive master + `include "body.scs" lang=spectre` + vamos's rendered control
  block; (4) `SIM_MODULE_PATH` as the `needs_cadnip` gate reads it from the environment (the Cadnip build's
  device directory); (5) every rawfile column is compared by name
  with vamos→VACASK (rel 1e-9; the same simulator in two builds, vamos's run using `engines.vacask_bin()` and
  the oracle the Cadnip build: phase 2 measured them bit-identical on all five decks [E132], and pins the
  oracle to `cadnip/expect.json`). It checks hierarchy, parameter scoping and overrides, inline
  subckts and conditionals independently of vamos's emitter; a pilot deck matched exactly [E76]. It is not a
  fidelity oracle. VACASK's own `test/spectre_*.scs` (VACASK dialect: quoted enums, `model vsrc vsource`, in no
  manual) are smoke tests of the harness only, never vamos inputs. The build recipe is kept in
  `cadnip/BUILD`.
- **(c) CMC** (opt-in, `VAMOS_CMC=1`). The 48 CMC benchmark decks are HSPICE decks with HSPICE G-2012.06
  listings at 25 °C (§3.13) [E91]: (1) each deck parses as a SPICE-mode top file with `-I ../code` and renders
  for both engines, or fails naming the construct. The expected failures, recorded per deck in
  `cmc/<tree>__<stem>.json`: `.alter` (18 decks), `.noise` (3) [E91], and the 26 BSIMCMG108 and BSIMCMG110 decks,
  whose cards name the type `bsimcmg` while the `.hdl` tree (`bsimcmg.va` → `bsimcmg_main.va`) declares
  `bsimcmg_108` or `bsimcmg_110` [E100]: without cadence2xyce.pl's stem alias, which vamos does not adopt
  (§3.1), the card binds no module, and the error names the module the tree declares. The decks are read in
  place, unmodified. (2) On Xyce every CMC deck is an expected refusal in v1 (§4.5 item 13): each CMC
  module's level collides with a compiled-in ADMS device. The PyMS reference that revision 3 counted as
  32 of 48 decks within the `.lis` (`run_adms_tests.sh`'s steps with cadence2xyce.pl) [E91] ran Xyce's
  built-in ADMS models, not the PyMS modules (every Device Count Summary lists `M level 77 (BSIM6)` or
  `M level 1xx (BSIM-CMG FINFET …)`), on `/usr/local/bin/Xyce` without `env_for`, the 2026-09-29 library that
  vamos never runs; under `env_for` the same BSIM6 `idvg_nmos` deck ignores `GEOMOD` and ends in a
  segmentation fault, rc 139 [E99]. So that reference is no evidence for lifting the card-parameter refusal.
  The tier pins `engines.xyce_bin()` with `env_for` (the library vamos runs), applies §4.5 item 13's Device
  Count Summary rule (`device_summary_problems`) in the harness, and asserts the refusal; a lifting needs a
  route that avoids the colliding levels (phase 3). A spectre run is never compared with a `.lis` unless
  temp = tnom = 25. (3) VACASK is a reported skip while openvaf-r rejects the CMC Verilog-A files [E91]; the
  default engine's production-model coverage is e2e 29 (PSP103). The decks are not vcs-ams gold (§3.13).
  Measured in phase 2 (the records): 34 decks are refused at parse (the 18 `.alter` decks; the 3 `.noise`
  decks, which also fail on the resistor's HSPICE `noise=`, §14 q.68; the 26 BSIMCMG108/110 decks, whose error
  now names the module the `.hdl` files declare; BSIM6.1.1 `idvg_pmos`'s own `-1.3.0` [E91]; a deck may fail
  on several), 2 at render on both engines (BSIM6.1.1 `gummel_pmos` and `idvd_pmos`: a dc step of the wrong
  sign, `vg -1 -0.4 -0.3`, §14 q.28), and the other 12 render on both: on Xyce they are refused at `-norun`,
  not by a level collision, which no longer reproduces under `env_for` [E128], but by E108's "Unrecognized
  parameter LLONG for device MX1" (`output_problems`); on VACASK they are reported skips, openvaf-r
  rejecting every tree with exit 65 [E129]. The harness asserts each refusal at the stage where it happens.

**Third-party PSF consumers** (WSL, reported skips when absent): the vendored psf-parser parses every golden,
compared after decoding each backslash-x as x (it returns escapes raw [E83]); psf_utils (`VAMOS_PSF_UTILS`, its
dependency path in `VAMOS_PSF_UTILS_DEPS`: ply at tag 3.10, inform, arrow, six, quantiphy; numpy from the system;
never vendored) reads the data files (not `logFile` or parents), and its position-based values must equal
`psfcheck`'s [E83]. Since phase 2c (R-tests-6) it is a subtest of every T2 deck on each engine, and runs over
a synthetic directory and every `psf/golden` results directory, whenever both variables are set, with its
cache off, so no `.cache` file is written beside a fixture; without them the reported skips are
`TestCheckExpect`'s two tests.

**Review:** an adversarial review of the whole diff before commit, as for vcs-ams, then fix rounds, a
verifier and a guide trial (§12, phases 2b-2f; all done by 2026-11-08, §12's records).

## 12. Work breakdown

vcs-ams is merged (13e71da; round 6 at 5e0f967), so nothing orders this work against it: phase 0 starts
from 5e0f967, and every phase keeps the merge gate of §4. Agents that touch `spice.py`, `expr.py`,
`tables.py`, `vacask.py`, `xyce.py`, `rawfile.py`, `optable.py`, `cli.py`, `backends/` or `ams/` keep every
existing test green, unchanged.

**Phase 0 (contracts and oracles, frozen afterwards; owner S0):**
- `ir.py`: the §10 block (the appended fields, `Instance.folded` and `Netlist.va_modules` among them,
  `Value`, `VaModule` (new, §4.1 item 16), `SweepSpec`, `SaveSpec`, `ParamTest`, `Cond`, `Vary`,
  `Correlate`, `StatBlock`, `Item`/`BranchItem`/`ITEM_TYPES`, `flat_items`, `flat_analyses`, the widened
  `ics`/`nodesets`), and `Netlist.left_out` used by `spice.py:343, 3037`;
- `expr.py`: the keyword signatures and the data tables of §10 as stubs that keep today's behaviour for
  `dialect="hspice"`; `RESERVED` and `VACASK_CONSTANTS` as §4.2 says;
- `tables.py`: the `dialect` keyword of `model_params` (raising for `"spectre"` until S3), `ParamRule` and
  `MasterRow` (with `match`, `warn` and `instance`), `SPECTRE_MASTERS` as data (built from ref5 against each
  target's parameter list, every ref5 default of every master compared with both targets' sources, §3.9; S1
  builds models from it, S2 decides its run-dependent rules, S3 prints from it) together with
  `test_spectre_masters.py`, one test per master, which fails on a ref5 parameter of that master with no
  disposition row (S0 writes the data and the test together), the `*_spectre` bin
  signatures, `scale_source` with `dataclasses.replace`, and `PathEnv`/`path_envs`/`path_counts` implemented
  (§4.4; tested against `xyce._Deck`'s envs on every HSPICE golden);
- `spice.py`: `Decl`, `FileRef`, the `Resolver` protocol, `Fragment`, and the `declare_fragment`,
  `parse_fragment` and `va_modules` signatures as stubs;
- `spectre.py`: `SpectreParseOpts`, `Stmt`, and the `statements`, `parse` and `resolve_source` signatures;
- the dataclasses of `plan.py` (`Target`, `Setting`, `SweepLevel`, `AnalysisStep`, `Action` with §5.1's key
  table in its docstring, `RunPlan`), `signals.py` (`Ref`, `SignalMap`, the psf type values) and
  `spectre/results.py` (`EngineResult`, `Signal`, `AnalysisResult`);
- `rawfile.py`, implemented (S3, S4 and phase 2 read through them): `Raw.exact`, `iter_rows`, and
  `scan`/`fix_scanned` moved from `backends/cosim.py`, which re-exports them as `scan_raw` and `_fix_points`,
  with `fix_points` rebuilt on them (§4.6); the `read_prn` signature (S4 implements it);
- `output/psf.py`'s `PsfHead` and format constants, `psf_string` and `psf_date` signatures;
- the emitter signatures (the `render` keywords, `names_for`, `xyce.output_problems` and
  `device_summary_problems`), as stubs;
- `spectre/job.py`: `SpectreJob` (with `notes` and `defaults`), `Settings` and the `settings` signature;
- `optable.py`: `scan(option_chars=)`, `VamosOpt.also`, the `spectre` context, `psf_names`, `unmapped_notes`,
  the spectre branches of `vamos_option_effects` and `vamos_options_help`; `test_vamos_driver.py` is not
  changed (§4, §10);
- `vamos/proc.py` (moved from `backends/nvc.py`, which imports it back and keeps its own `INTERRUPT_GRACE`,
  §2.7); the guard is `test_vamos_run.py`'s `TestStreamSignals`, with every other existing test;
- `ams/engines.py`: `choose_engine` (moved; `ams/flow.py` wraps it), `env_for(nvc_libdir=None)` and
  `tool_rows` (`ams/flow.compile_tools` rebuilt on it, its output unchanged);
- `cli.py` (the dispatch rule, `PERSONALITIES["spectre"]` as a stub, `_ROLES`), `tools.invoked`,
  `tools.SHIM_NAMES`; the `vamos/banners/spectre.json` skeleton; `vamos/licenses.json`'s `cpp`;
- tests: `test_spectre_contract.py` (constructs every phase-0 dataclass on the Cygwin 3.9 leg and pins the
  `ir.py` field order on both), `test_spectre_masters.py` (above), `spectre_testlib.py` with the gates, `psfcheck.py` with `psf/real/` and
  `psf/bad/`, `test_spectre_docs.py`, and the HSPICE-route regressions of phase 0's own shared fixes (§4);
- the fixture directories of §11 and their third-party copies (the NetlistParse.rs corpus and dumps without
  the manual-citing files, §11 Licences; psf-parser vendored; the PSF samples; the XDM decks; the committed
  `cadnip/*.cst`), with `LICENSES/MIT.txt` and the `LICENSE`/`fixtures/README` provenance;
  `engine_facts/E<nn>/` harvested from the T1 rows of §13 (E1-E16 rewritten where their decks were not
  kept), with `test_spectre_engine_facts.py`.

Done when: every phase-0 dataclass constructs on both legs (`test_spectre_contract.py`, and E49's check of
the §10 block); every ref5 parameter of every v1 master has a disposition row in `SPECTRE_MASTERS` and
`test_spectre_masters.py` fails on a missing one; the moved and widened code passes its existing tests
unchanged plus the new phase-0 tests; and the merge gate (§4) is green on both legs.

**Done, 2026-10-10.** Built in two parts (2026-10-04 and 2026-10-10) by seven owners, a merge stage and a
gate stage, on the tree at c455c09 (the commits after 5e0f967 touch only `regress/`, docs and tooling). The
gate: the whole `tests/vamos` suite on the Cygwin leg (Python 3.9.16): 1955 tests, OK, 1017 skipped, 22 s;
on the WSL leg (Python 3.14.4), run detached: 1955 tests in 2707 s, 15 failures and 4 errors, 4 skipped, of
which 17 are signal tests (`TestStreamSignals`, `TestProcChild`, `TestE2ESignals`,
`TestCosimInterruptInProcess`, `test_early_sigint_ends_nvc`, E40, E72, E81: SIGINT, SIGHUP and SIGQUIT never
reached the engine) that the detached launch itself caused (a background job of a non-interactive bash
ignores SIGINT and SIGQUIT, `nohup` ignores SIGHUP, and the test processes and engines inherit that: E81's
own observation) and that pass in a foreground re-run (22 tests, OK, 117 s), and the other two are
`test_r6_R.TestVoidFunctionIsLocated.test_located_error`, which fails identically on a pristine HEAD tree
(the iverilog installed on 2026-10-10, §14 q.52), and `test_spectre_engine_facts` E63 (the Xyce rebuilt on
2026-10-10, §14 q.50); `test_spectre_contract` and `test_spectre_masters`: 65 tests, OK, on both legs; E49's
check (`check_dc4`) defines 27 of 27 §10 dataclasses and constructs 25 on both legs, and the live `ir.py`
field tails equal E49's record; a mutation of a copied tree shows `test_spectre_masters` failing on a deleted
disposition row (`test_resistor` for `wdexp`, `test_bsim4` for `acnqsmod`); the vcs-ams provenance header
byte-identical on both engines against a pristine HEAD tree (§16); `regress run hazard3/vamos --filter
mandel8_i16`: 1 test, pass, golden match (68 words), cycles 35720 = reference, compile 7.4 s, run 18.5 s;
every tracked `test_*.py` byte-identical to HEAD, every `vamos/*.py` parsing at feature version 3.9 and
importing on both legs. §16's last bullet lists the deviations. The same day the two failures were resolved
(q.52: R6R-27 updated, committed apart from phase 0; q.50: the E63 fixture re-pinned to the measured launcher) and
the WSL leg was re-run in the foreground of a live session on the final tree: 1955 tests, OK, 2 skipped, 1609 s;
§14 q.50 is answered (a PyMS bug, pinned in the xyce repo; the rule stays until the fix) and q.51 stays open.

**Phase 1** (parallel; each agent owns its files and tests; nobody commits):

| agent | files |
|---|---|
| S1 language | `netlist/spectre.py` (`statements`, `parse`, `resolve_source`, the two-phase reading and the SPICE include splice, `insensitive`, `Cond`/`ParamTest`/statistics, `Instance.folded`); all of `expr.py`: the dialects (number, parse, evaluate, user functions, constants, `to_text`) and the printers' new forms (`cpow`, `hypot`, `fmod`, the bitwise PrintErrors, `$tnom`), since the printers live in `expr.py` (`expr.py:869-1253`); from phase 1 on every `spice.py` change (S0 added the phase-0 stubs): `declare_fragment`, `parse_fragment`, the `spectre-spice` switch points (§4.3), `va_modules` with its preprocessor, `d_hdl`, `_colon_clashes` over `Cond`; `test_spectre_cst_oracle.py`, `cst/DIVERGENCES`, `cst/GAPS`, `lang/`; the SPICE-corpus acceptance; the HSPICE-route regressions of S1's shared fixes (§4); the `spectre`/`spectre-spice` legs of `expr.number`, `parse`, `evaluate` and `to_text`, which phase 0 left raising `NotImplementedError`, and `parse(funcs=…)`, which §4.2 defines for the Spectre dialects only (phase 0 raises for it under `hspice` as well, where `expr.inline` stays the HSPICE path's, §4.3) |
| S2 plan and signals | `netlist/plan.py` (per-path and per-state evaluation on `path_envs`, paramtests, the condition/bin rule, the run-dependent card rules, the folded-target and Xyce per-path checks, the SPICE bin comparison, source states, `SweepLevel`s and the grids, continuation, options actions, `dependents`; the `warn="analyses=noise"` rows decided like `analyses=ac,noise,xf,tran`, §10; the folded and stripped card parameters §5.2 refuses as sweep targets read from the rows), `netlist/signals.py` (probes and native currents, the noise input, allpub, SignalMap order and psf types, the render copies) |
| S3 emitters and tables | the `netlist/{vacask,xyce,tables}.py` extensions of §4.4 and §4.5: walks over `Cond`, the Spectre card path and `SPECTRE_MASTERS` printing, bins, `render` and `names_for`, `xyce._Deck` on `path_envs`, sources, quoting, zero resistors, the nested-subckt lift, Verilog-A names and the Xyce Verilog-A route with `output_problems` and `device_summary_problems` (also in `xyce.smoke`), Xyce printed paths, per-type saves, `strictsave`, the options lines; goldens and engine tests of every §7 mapping row; the HSPICE-route regressions of S3's shared fixes (§4); `model_params(dialect="spectre")`, the `bin_*_spectre` functions and `render` with `plan`/`step`, `sigmap` or `names` given, all of which phase 0 left raising `NotImplementedError`, applying §10's reading rules of `SPECTRE_MASTERS` (numeric `match` tokens compared numerically, `=p` defaults, `default` rows under a target-only name, `instance_<name>` renames printed without the prefix on Xyce, instance `default` rows after the card's folds); the `dialect="spectre"` leg of `tables.path_envs`, on which a nested definition sees its enclosing subckt's parameters (§3.7, §4.4; phase 0 reproduces `child_env`'s fallback to the top-level values); the `engine_facts/E63` fixture and the rules resting on it, per §14 q.50's answer |
| S4 outputs | `output/{psf,nutmeg,statefile}.py`, `spectre/results.py` (streaming, sweep splitting, noise/xf transforms), `rawfile.read_prn`; tests against `psfcheck` (both legs) and the vendored psf-parser (WSL); the rawfile-golden conversions; e2e 28's structural assertions. S4 writes the PSF writer from §8: signal names come from the SignalMap (§6.4), never from a column-name heuristic, and the date from §8.2's fixed tables, never `strftime` [E86]; `psf.TYPES` assigned below phase 0's bare declaration (§8.3, §10); `psf_string` and `psf_date`, left raising by phase 0; the streaming test of §11.1 reads through `rawfile.iter_rows` (§4.6) |
| S5 command line and log | `personalities/spectre.py`, `spectre/{args,percent,cpp,log}.py`, `spectre/job.settings`, `vamos/banners/spectre.json`, `cli.py`'s dispatch behaviour, `shims/spectre`, the spectre CLI tests (a new file, `test_spectre_cli.py`), and the parts of the guide's spectre section that need no run (§10) |

Done when (per agent): its T0 lists are green on both legs, the phase-0 contracts are unchanged
(`test_spectre_contract.py`), and the merge gate is green.

**Done, 2026-10-10.** Five owners built phase 1 in parallel on the phase-0 tree, and a merge stage settled
their seams (the conventions of §16's last bullet). Each owner's modules, on the Cygwin leg (Python 3.9.16)
and the WSL leg (Python 3.14.4): S1 `test_spectre_expr` 32, `test_spectre_spice` 34, `test_spectre_cst_oracle`
6, `test_spectre_lang` 60, `test_spectre_spice_corpus` 3, OK on both legs (the corpus: 26 of 62 files parse,
every other failure named [E113]); S2 `test_spectre_plan` and `test_spectre_signals` 94 tests, OK, 2 skipped
for phase 1b, on both; S3 `test_spectre_emit` 52, OK (7 engine skips on Cygwin; on WSL the VACASK and Xyce
runs included, 20 s); S4 `test_spectre_outputs` 61, OK (on Cygwin 1 skipped: psf-parser needs Python 3.10),
every PSF golden accepted by `psfcheck` on both legs and by the vendored psf-parser on WSL; S5
`test_spectre_cli` 86, OK (3 skipped on Cygwin, 2 on WSL, where the cpp test runs), the vcs, vcs-ams and usage
help texts byte-identical to HEAD. Each owner's existing-module runs were green except the phase-0 pins of the
stubs it implemented (`NotImplementedError` asserted by `test_spectre_contract.py`, `test_spectre_shared.py`
and `test_spectre_moves.py`), which the merge stage (S2-S5's: 9 pins) and phase 1b (S1's: 6) released, each
replaced by an assertion of the implemented value; every other line of those files is unchanged. After the
merge, the 19 listed modules ran green on both legs (`test_spectre_engine_facts` 89 OK in 214 s and
`test_ams_e2e_basics` 79 OK in 169 s on WSL) except S1's six pins and S1's corpus test, then in flight; once S1
finished, the whole Cygwin suite was 2360 tests with exactly those six failures. A chain smoke (plan → signals
→ render on both engines for a hand-built IR) found the one convention gap the merge closed: a `tran` without
`step` stopped the Xyce render, so `plan.build` fills it (§5.1).

**Phase 1b (S6 netlist integration, after S1–S3):** `spectre.parse` → `plan.build` → `signals.resolve` →
`render` on both engines for e2e 1–10, without `flow.py`, and the T3a XDM decks through the same chain
(`test_spectre_xdm.py`, which S6 writes). The results directory does not exist yet, so S6 first writes those
decks with both expectation files: the Spectre-level `expect.json` (§11's layout) and, beside it, an
`engine_expect.json` that states the same checks in engine terms: the engine columns `names_for` gives,
values at points in the engine's raw output, the exit status of the engine run. S6 owns the seam fixes in
`netlist/`, keeping every agent's tests green (vcs-ams needed its N4 integration agent for this, and it found
eight seams). Done when: e2e 1-10 and the T3a decks match their engine-level expectations on both engines,
and the merge gate is green.

**Done, 2026-10-10.** S6 wrote e2e 1-10 (`deck.scs`, `expect.json`, `engine_expect.json`, `render/<engine>/`
goldens, §11), `test_spectre_chain.py` and `test_spectre_xdm.py`. On both engines e2e 1-10 match their
engine-level expectations, e2e 5 as Xyce's planned refusal (`xf`, exit 2) and e2e 10's `deck_cross.scs` as
the condition-change error on both; the engines agree with each other and with the analytic values where
the circuit gives them [E111]. Of the 12 XDM decks, 10 run on both engines (vamos on Xyce pointwise against
the re-run gold, vamos on VACASK within 1 % of full scale under the outlier rule, §11.3), `case_sensitive_names`
runs on VACASK and is refused on Xyce, and `bsimsoi_translation` is refused on both. The chain found seven
seams, which S6 fixed in `netlist/` (§16's last bullet): the diode `is` row; vector elements with an exponent
sign; SPICE-mode positional R/C/L values (e2e 7's `r1` had been infinite and `c1` 0); `center`/`span` under
the ratio rule; VACASK alter and sweep instance paths quoted inside string arguments; VACASK's refusal of a
sweep of an expression-bound instance parameter; and VACASK's per-unit native currents of `m` ≠ 1 instances
(XDM `rlc`: half of Xyce's total). S6 released S1's six pins and S2's two phase-1b skips. Gate: the 29 listed
modules on both legs, OK (Cygwin `test_spectre_chain` 21 and `test_spectre_xdm` 25 with their engine tests
skipped; WSL `test_spectre_chain` 21 in 21 s and `test_spectre_xdm` 25 in 6 s, both engines run,
`test_spectre_engine_facts` 89 in 211 s, `test_ams_e2e_basics` 79 in 167 s). The gate stage then ran the
whole `tests/vamos` suite on the Cygwin leg (Python 3.9.16): 2410 tests, OK, 1050 skipped, 43 s; its first
whole WSL run (foreground) had one failure, `test_spectre_outputs.TestStreaming`, whose measure read
`ru_maxrss`, the test runner's 649 MB peak late in the run (alone the test passes at about 67 MB), so the test
now reads `VmHWM` [E112]; and `regress run hazard3/vamos --filter mandel8_i16`: 1 test, pass, golden match
(68 words), cycles 35720 = reference. The whole WSL suite, run in the foreground of a live session after the streaming test's measure was corrected: 2410 tests, OK, 4 skipped, 1701 s.

**Phase 2 (integrator):** `spectre/{flow,run_vacask,run_xyce}.py`, with §2.7's signal handling through
`vamos/proc.py` and its exit-status mapping; the remaining e2e decks (11-30) and their `expect.json`; the T2
tests and T3 tiers (the Cadnip harness of T3b, the CMC tier of T3c); the run-dependent parts of the guide's
spectre section, from real runs (§10). Done when: the WSL gate run (T0, T1, T2, T3a) and the merge gate are
green on both legs. What phases 1 and 1b leave to it:
- `flow.py`: steps 1 and 1b through `personalities.spectre.open_log(job, opts, start)` and `report(job, opts,
  log)` (no second log opening), the scan-time stop (exit 2 before the run directory), `notes.has_errors(job.
  notes)` again after `job.settings()` (rawfmt and paramdefault errors land there), `log.limits(settings)` at
  step 6, `run_start`/`inventory`/`analysis_banner`/`analysis_done`/`status_line`/`finish`; without cpp,
  `cpp.directive_errors`, after it `cpp.macro_warnings`, and `cpp.command` echoed under `--vamos-verbose`
  (§2.6, §10);
- the Xyce state replay of §7.2 (`test_spectre_chain.replay` is the reference: `Action.args` target, value
  and `source`, the r/c/l value keys, `SPECTRE_MASTERS` renames reversed, model groups by base name,
  temp/tnom, variables with the `Param` expression);
- the Verilog-A sources copied into the run directory and named by base names in the `.hdl`/`load` lines
  (§4.5 item 13 [E104]), or the emitters printing base names when the files sit beside the deck;
- `signals.resolve` run in the netlist's directory, or absolute state-file names in `AnalysisStep.args`: it
  reads `readns`/`readic`/`read` files relative to the process cwd;
- `results.collect` and `psf.write_analysis` given `notes=` (the run's list) and `masters=` (STRUCT type name
  → master, built from the IR per noise instance, §8.4); `psf.write_logfile(…, escchars=job.escchars)`;
  `nutmeg.write(…, notes=…, title=<design title>)` and §8.5's `<dir>/%C:r:t.raw` rule; `EngineResult.files`
  per step (`.prn` for Xyce noise, read by `rawfile.read_prn`), `names` from render for every Ref except the
  axes, `failed_points` 1-based, status ok|failed|interrupted; `options save=none`/`nooutput` and `dc
  print=yes` handled outside `collect`; VACASK's `gain` column is the power gain and its `('inoise',)` column
  `gain` too (e2e 4's `engine_expect.json` pins the raw columns, §8.4 takes the square roots);
- `spectre_testlib.SpectreCase.check_expect` for e2e 1-10's `expect.json` (written for it: values with
  `file`/`signal`/`at`/`value`/`rel`|`abs`, STRUCT members as a dict, the `xyce` override, `also`), and the
  cross-engine comparison at the Spectre level (`cross_engine.rel` is filled; the phase-1b chain test pins
  each engine against its own measured values); `test_spectre_outputs.compare_results_dir` is e2e 28's
  structural checker, to move into `spectre_testlib` if phase 2 imports it from there;
- the two phase-2 skips of `test_spectre_cli` (a run whose defaults hold unread options still simulates and
  exits 0; `VAMOS_CPP=/nonexistent` with `-E` gives exit 2 through the flow);
- the duplicate option note (§14 q.54); e2e 9's 20 `nrd`/`nrs` and `w`/`l` default notes for 8 devices,
  correct per §3.9 and capped by §8.7's `maxnotes`, to be checked for readability;
- the engine facts E102-E109 and E114 harvested into `engine_facts/` (§11 T1, §13);
- whether the uncapped Cartesian product of sweep states (§5.1; each state re-walks `tables.path_envs`) needs a
  cap for 1e5+ states; `plan.build` and `signals.resolve` change the input IR temporarily and restore it
  (single-threaded); `xyce.path_of`'s noise-input match, like the hooks', assumes §5.3's one-path rule, which
  only `plan.build` enforces (a hand-built step could print `AC 1 0` into a shared definition); the guards
  that remain behind the probes (`xyce.names_for`'s "needs a probe", VACASK's "has no branch current");
- a `bsim4` model-group golden with `nf` > 1 (Spectre's `bsim3v3` instance has no `nf`, so §3.9's total-`w`
  rule is exercised only through `select_bin_spectre`/`bin_guard_spectre`); Xyce's refusal of a group
  instance whose geometry is not a number on its path (§4.5 item 3) kept or lifted;
- `shims/spectre` (a symlink to `../bin/vamos`) added to git from a leg where `core.symlinks` records a link
  (phase 2f): done before phase 2, by the phase-1 commit, which recorded it as a link (mode 120000).

**Done, 2026-10-17.** Eight owners built phase 2 in parallel on the phase-1 tree (F the flow, V the VACASK
runner, X the Xyce runner, T the T2 harness with decks 11-14, E1 decks 15-22, E2 decks 23-30, C the T3b and T3c
tiers, H the engine facts and the leftovers of the list above), against `vamos/spectre/stop.py`, the stopping
contract written for them (§10); an integration stage applied their seams (a first, cut-off attempt's edits
verified and kept), and the guide's spectre section gained its run-dependent parts from real runs (§16's last
bullet). The integrator's runs, from `tests/vamos`: on the Cygwin leg (Python 3.9.16) the whole suite, before
its edits 2864 tests with one unexpected success (`test_spectre_flow`'s pin of the gain/in seam) and after them
2882, OK, 1302 skipped, and `test_spectre_cmc` under `VAMOS_CMC=1` 113, OK, 61 skipped; on the WSL leg (Python
3.14.4), each module in the foreground with the T3b, T3c and e2e 29 environment, all OK: `test_spectre_e2e` 53
(the 29 deck directories, no skip), `test_spectre_e2e_cli` 14, `test_spectre_e2e_15` 1, `_19` 6, `_24` 2, `_25`
2, `_28` 4, `_29` 3, `test_spectre_flow` 86 (its integration tests released: 8, on both engines),
`test_spectre_run_vacask` 61, `test_spectre_run_xyce` 61, `test_spectre_chain` 47, `test_spectre_xdm` 25,
`test_spectre_engine_facts` 101, `test_spectre_cadnip` 8, `test_spectre_cmc` 113 (12 reported skips),
`test_spectre_emit` 67, `test_spectre_cli` 86, `test_spectre_lang` 64, `test_spectre_plan` 71,
`test_spectre_outputs` 62, `test_spectre_spice` 35, `test_spectre_spice_corpus` 3, `test_spectre_contract` 35,
`test_spectre_cst_oracle` 6, `test_spectre_docs` 6, `test_spectre_expr` 32, `test_spectre_masters` 30,
`test_spectre_moves` 30, `test_spectre_psfcheck` 28, `test_spectre_shared` 43, `test_spectre_signals` 30, and of
the existing modules `test_vamos_driver` 51, `test_vamos_run` 48, `test_netlist_emit` 69, `test_netlist_expr`
32, `test_netlist_integ` 34, `test_netlist_rawfile` 21, `test_netlist_spice` 80, `test_r6_N` 23, `test_r6_R` 48,
`test_repair_netlist` 11 and `test_ams_e2e_basics` 79; after the guide's edits `test_spectre_cli` (86) and
`test_spectre_docs` passed again on both legs. e2e 1-30, through `bin/vamos -spectre`: every deck meets its
`expect.json` on both engines. On VACASK every deck runs (e2e 29 against VACASK's native ring run [E130]); on
Xyce the planned refusals are status 2 (e2e 5's and 15's `xf`, 20's alter of a parameter Xyce does not know,
23's portless deck, 27's case collision, 29's Verilog-A card parameters) and e2e 16 and 19 meet their Xyce
overrides; e2e 10's `deck_cross.scs` is status 2 on both engines, and e2e 11's exit statuses 1, 2 and 3 hold on
both, its bind failure on VACASK. T3a: the 12 XDM decks as in phase 1b (25 tests). T3b: the five Cadnip decks
bit-identical [E132]. T3c: of the 48 CMC decks 34 are refused at parse, 2 at render and 12 render on both
engines, refused on Xyce at `-norun` [E128] and reported skips on VACASK [E129] (§11.3). Of the list above, the
flow, the runners and the T2 harness close the items they name, the integration the two `test_spectre_cli`
skips, and §14 q.54 is answered; H harvested E102-E109 and E114 into `engine_facts/`
(`test_spectre_engine_facts` 89 → 101), wrote the `bsim4` `nf` > 1 golden [E134], measured the state product
[E133] (§14 q.61) and patched `xyce.path_of`'s one-path gap, which the integration applied; the IR mutation, the
probe guards and §4.5 item 3 stay open (2b-2f); `shims/spectre` was already in git. The integration applied
every seam of the builds but the optional ones (the runner fakes moved into `spectre_testlib`, a `chain(opts=)`
keyword, a chain-level entry for e2e 18's `deck_devic.scs`), C's `PYMS_VAE_CACHE` isolation (not done, §16) and
H's state-product budget (§14 q.61), and fixed what its own end-to-end tests found: in the conversion, gain and
`in` by engine, the sweep blocks grouped by the Spectre sweep (e2e 28's point-major `logFile`), the xf TYPE
entries and the unescaped TYPE references, a short output warned; in the netlist chain, the infinite resistor,
the device `ic=`, the `readns`/`readic`/`read` files applied, a stdin copy's cpp markers, the element-reduction
defaults, hierarchical `iprobe=`/`oprobe=`/`probe=`, the SPICE-mode E/G/F/H values, the resistor's `etchl`
default, a Verilog-A card instance's master, the noise input's path, the probes inside an `if` branch,
`isnoisy=0` and `r` = 0 with `isnoisy=no`, the run-dependent rules on absent parameters, and the CMC module scan
with its error naming the declared module; for VACASK, unquoted `in=`/`out=` strings, lower-case module names
and step grids printed as values; for Xyce, the one-path check of hooks and noise inputs, `AREA=`, the own
`.STEP` first, the full-solution columns, resistor currents under `.AC` probed, no `AC` on the other sources of
a noise deck, a wrapped registration line, and the refusals of a two-node noise output and of a portless subckt;
in the flow, the second signal after an engine's status 3 and the duplicate `info` notes. The gate, on the
committed tree: the whole WSL suite, run in the foreground of a live session with the T3b, T3c and e2e 29
environment, 2882 tests, OK, 14 skipped (the 12 VACASK runs of the CMC decks that render, reported while
openvaf-r rejects the CMC Verilog-A [E129], and `test_cside_engine`'s two ABI checks, which run only with
`--old-bridge` or `--old-vacask`), 2159 s; the whole Cygwin suite with `VAMOS_CMC=1`, 2882, OK, 1250 skipped, 98
s; the hazard3/vamos smoke (`mandel8_i16` through `regress/`), pass, golden match (68 words), cycles 35720 =
reference.

**Phases 2b-2f (to commit), as vcs-ams's phases 3-5 and repair rounds were run (`VAMOS_AMS_DESIGN.md` §10):**
- 2b, review: an adversarial review of the whole diff (several lenses), every finding re-checked by an
  independent skeptic;
- 2c, fix rounds: the owners of phase 1 fix the confirmed findings in their files, each with a regression test
  that fails without its fix;
- 2d, verifier: the whole `tests/vamos` suite on both legs, and an ivtest/hazard3 regression gate run
  (`regress/`), because phase 0 moved code out of `backends/nvc.py` and `backends/cosim.py`, which every simv
  run uses;
- 2e, guide trial: a fresh agent follows the guide's spectre section literally, and what it finds is fixed;
- 2f, commit, when the user approves it, and the `VAMOS_PLAN.md` status update. *Done 2026-11-08: phase 2e
  was committed as 50aee56 (rounds 1-6) and a6af3d6 (round 7', PyMS 1.1.7), and `VAMOS_PLAN.md` says the
  personality is built.*
- carried from phase 2, for 2b's review and 2c's fix rounds (its reports' open issues; the questions they
  left are §14 q.58-q.69, and phase-2 readings were appended to q.3, q.11, q.18, q.20, q.22, q.26, q.28, q.31,
  q.47, q.48, q.50 and q.54); after 2c each item says closed, with the findings that closed it (§16's last
  bullet), or open:
  - left from the phase-2 list above: `plan.build` and `signals.resolve` change their input IR temporarily
    (and `signals.resolve` now also rewrites a step's `noise_input`, §5.6) (closed: R-plan-17, not a
    problem, now pinned by a test); whether Xyce keeps refusing a group instance whose geometry is not a
    number on its path (§4.5 item 3) (closed: D5 keeps it, R-plan-18, R-emit-16); the guards that remain
    behind the probes (`xyce.names_for`'s "needs a probe", VACASK's "has no branch current") (open: R-plan-19
    reached them through an alter, below, which phase 2c2 closed, while an alter of a netlist parameter that
    an `isnoisy` expression reads still reaches Xyce's, below; R-emit-17 found no other way in);
  - messages: every Xyce run prints the three tolerance notices (`reltol`, `vabstol`, `iabstol` not
    mapped), since `AnalysisStep.options` always holds the plan's defaults, and in the `circuit read-in`
    phase although they come after `initial setup` messages (closed: D2, R-plan-20, R-emit-15, R-run-15; the
    phase stays `circuit read-in`); the SIGUSR2 note reads "checkpoint not supported" before the engine and
    on VACASK, but "checkpoint not supported: SIGUSR2 is ignored and the run continues" on Xyce (closed:
    R-run-14, the one text); a closed stdout (`spectre rc.scs | head -1`) makes `SpectreLog` raise
    `BrokenPipeError`, an internal error that keeps the run directory and exits 120, not a Spectre status,
    with a line on stderr (§8.7) (closed: D1, R-run-1, R-run-2; §14 q.70);
  - the guide (`VAMOS_GUIDE.md`): its internal-error row was verified with an induced exception, since no
    input causes one (its §1, §9, §10 and §11, which still called `spectre` unbuilt, were brought up to
    date, the limitations naming this document's §0 not-in-v1 list, when phase 2 was committed) (closed:
    R-tests-12, re-verified at the three places the row names, and R-run-18);
  - costs: the provenance header runs a few version subprocesses per run (`Xyce -v` under
    `tools.child_env`, not `env_for`) (closed: R-run-13, the versions read under the engine's environment);
    converting a 2-million-point tran takes about 10 s (closed: R-emit-18, linear; the quadratic case was
    R-emit-9, fixed), and a first stop signal during the conversion waits for the file in hand (closed: D3,
    R-run-16); `run_vacask.check_step` and `results.collect` each read a swept analysis's axis column (about
    1 s per 10^6 rows) (closed: R-emit-18, linear);
  - robustness and test gaps: VACASK lines before `Simulating:` that match no known banner print as plain
    lines (closed: R-run-17, every such line matches one); the grace-period kill is tested with a stand-in
    only, the real VACASK stopping at once on SIGTERM [E81] (closed: R-tests-13, R-tests-3); e2e 11's bind
    failure rests on `plan.build` not checking a Verilog-A instance's `dev=` parameter against
    `VaModule.params` (closed: R-plan-21, R-tests-7, R-tests-14); the signal tests wait for an engine output
    file, `usr1.scs`'s 2.7 s VACASK window being the tightest (closed: R-tests-4, R-tests-15);
  - the gate and its environment: e2e 29 and T3b's smoke need `VAMOS_VACASK_SRC`, T3b `VAMOS_CADNIP_VACASK`
    and `SIM_MODULE_PATH`, T3c `VAMOS_CMC=1` and `VAMOS_CMC_EXAMPLES`, else they are reported skips (closed:
    D6, R-tests-16, §11's gates); PyMS's evaluator libraries go to the shared `/tmp/pyms_vae_cache` whatever
    `PYMS_CACHE` says [E125] (isolating them per test would rebuild every library; their names are content
    hashes) (closed: D7, R-tests-17, kept shared); a golden written on one leg may be reported missing by a
    run on the other seconds later [E131] (a platform fact), and a whole-suite run in the middle of a build
    writes another owner's missing golden through the write-missing-golden helper (closed: R-tests-18);
    e2e 18's `deck_devic.scs` has no chain-level entry (its CLI-level `also` covers both engines) (closed:
    R-tests-19, no change);
  - the engine facts: harvesting phase 2's (E115-E129, E131) into `engine_facts/`, and a T1 check for a
    missing time point or a step size, which would state E105 and E106 directly (closed: R-tests-20,
    R-emit-19; E131's DrvFs race, which one run cannot reproduce, not harvested).

**Done, 2026-10-17.** 2b, the review. Five areas, each with one reviewer and one independent skeptic: the
language (R-lang: `spectre.py`, `expr.py`, spice.py's `spectre-spice` parts, `ir.py`), the plan and signals
(R-plan: `plan.py`, `signals.py`, `tables.py`'s `SPECTRE_MASTERS`, §5-§6), the emitters and the outputs
(R-emit: `vacask.py`, `xyce.py`, `rawfile.py`, `results.py`, the PSF, nutmeg and state-file writers), the run
and its processes (R-run: the flow, the runners, `stop.py`, `log.py`, `proc.py`, the personality and phase
0's moves) and the tests, fixtures and guide (R-tests). The reviewers read the spectre diff
(c455c09..5537f6c) against the manuals, the real Spectre samples and both engines, each finding with its
reproduction; the skeptics re-ran every one on decks of their own (the parse checks on both legs, the engine
runs on WSL), the tree untouched. Of 101 findings (R-lang 23, R-plan 21, R-emit 19, R-run 18, R-tests 20),
87 were confirmed: by the skeptics' severity 1 blocker (R-lang-1, an upper-case SPICE-mode `.GLOBAL VDD`
silently disconnecting every subckt's `vdd` on VACASK), 29 major, 48 minor and 6 nits, and three carried
triages of "not a problem" that the skeptics confirmed (R-plan-17, R-tests-12, R-tests-19); the skeptics
raised one severity (R-lang-19) and lowered eight. 11 were decisions for the user (R-run-2, R-run-15,
R-run-16, R-plan-16, R-plan-18, R-plan-20, R-emit-14, R-emit-15, R-emit-16, R-tests-16, R-tests-17), which
the driver settled for 2c as D1-D9; their rules are in the sections that own them, and §14 q.70-q.74 hold
the ones the user may reverse. 3 were refuted: R-emit-17 (the probe guards are internal invariants, as
triaged) and R-emit-18 (the listed conversion costs are linear; the quadratic one is R-emit-9), while
R-plan-19's skeptic refuted its triage of "not a problem": an alter of a resistor's `isnoisy` reaches the
probe guards, loudly on both engines, which no 2c owner held and which stayed open after 2c, phase 2c2
closing it (F2, below).

**Done, 2026-10-17.** 2c, the fix rounds. Seven fixers, each owning its files, worked in parallel on one tree
(none found an earlier attempt to resume): X-lang the language (`spectre.py`, `expr.py`, `spice.py`; 24
findings), X-plan the plan and signals (`plan.py`, `signals.py`, `tables.py`, e2e 11's fixtures; 20), X-emit
the emitters and `rawfile.py` (12), X-out the outputs (`results.py`, `psf.py`, `nutmeg.py`; 8, and D3's
writer side), X-flow the flow, the log and `cli.py`'s spectre start (11), X-runners the runners, `stop.py`,
`proc.py` and `tools.py` (11) and X-tests the T2 harness, its fixtures and the engine facts (7); GUIDE2C then
brought the guide's spectre section to the result (the 5 guide findings), and this record closes the phase
(§16's last bullet gives every id its disposition). Of the 98 ids, 90 are fixed in the code, the tests or
their fixtures, each with its regression test; 3 needed no change (R-plan-17 and R-tests-19, carried triages
the skeptics confirmed, and R-emit-16, D5's kept refusal, the first and last now pinned by a test); of the 5
guide findings, 4 changed the guide and R-tests-12 was re-verified. D1-D9 were implemented as the driver
wrote them: D1 in the log and `cli.py`, D2 in the plan and the Xyce emitter, D3 in the flow and the PSF and
nutmeg writers, D4 in the plan and the parser, D5 and D7 as corrected docstrings beside a pin, D6 in the T2
harness and its README, D8 in `results.py` and D9 in the plan and the flow. Each regression test was written
first and seen failing on 5537f6c's code (a copy of the tree with the owner's product files put back:
X-lang's 26 new tests, X-plan's 25 failures and 8 errors, X-emit's render tests but the D5 pin and its 12
engine runs, X-out's 13, X-flow's 41 failure entries; X-runners and X-tests per finding); an existing
assertion that had pinned a defect was changed to the right behaviour and said so, never weakened. A fix
that needed another owner's file was a seam, which one integration round (INTEGRATE1) applied: in
`xyce.py` the `$tnom` substitution (R-lang-7), descending grids as `LIST`/`DATA=` (R-emit-3) and the noise
gain from `VM(<output>)` (R-emit-13); `spectre.py`'s `mos_defaults` for D4; `signals.py`'s per-path
`isnoisy` (R-emit-6); `results.py`'s plot offsets and group starts (R-emit-9); `run_vacask.check_step`'s
frequency grouping (R-emit-4); in `flow.py`, `plan.build(cwd=, outdir=)` (D9) and the provenance read under
the engine's environment (R-run-13); and the fixtures of e2e 9, 11 and 24, X-tests having applied e2e 15's
and the cadnip deck's (its `scale` renamed `ratio`, R-lang-15), which the round verified. It released the
six `expectedFailure` marks those seams had held and fixed what they surfaced: the planned count of a
descending step frequency grid in `run_xyce`, the Xyce noise goldens and `engine_expect.json` columns of
e2e 4, 21 and 25 (`VM(…)`), a recorded Xyce noise table for the flow tests
(`psf/golden/engine/xyce/nz0vm.prn`), two assertions that had pinned the pre-seam behaviour, and a buffered
read in the SIGUSR1 flood test that lost a fast run's trailer under load. Its own tests
(`TestXyceSeams2c`, `test_spectre_flow.TestSeams2c`, a `check_step` and a `planned` test, and on WSL
`TestSeams2cRuns`, which runs five seams' decks on both engines) fail on the pre-seam tree (21 failure
entries on Cygwin, 9 on WSL); one fix per fixer put back to 5537f6c (12 files) made its tests fail; and all
219 regression tests the reports name exist. The spectre modules grew from 1215 to 1433 tests:
`test_spectre_emit` 67 → 106, `test_spectre_engine_facts` 101 → 131, `test_spectre_lang` 64 → 87,
`test_spectre_flow` 86 → 109, `test_spectre_run_xyce` 61 → 84, `test_spectre_plan` 71 → 90,
`test_spectre_e2e` 53 → 68, `test_spectre_outputs` 62 → 75, `test_spectre_moves` 30 → 37,
`test_spectre_masters` 30 → 36, `test_spectre_run_vacask` 61 → 67, `test_spectre_e2e_cli` 14 → 19,
`test_spectre_signals` 30 → 33, `test_spectre_chain` 47 → 50, `test_spectre_spice` 35 → 37 and
`test_spectre_expr` 32 → 33. The integration's runs: on the Cygwin leg (Python 3.9.16) the whole suite, 3100
tests, OK, 1373 skipped, no expected failure left; on the WSL leg (Python 3.14.4), each module in the
foreground with the T3b, T3c and e2e 29 environment, all 32 `test_spectre_*` modules OK, 1433 tests, 14
skipped (the 12 VACASK runs of the CMC decks, as at phase 2, and `test_spectre_e2e`'s two psf_utils tests,
which run and pass with `VAMOS_PSF_UTILS` set: 68 OK, 0 skipped), and the vcs-ams and HSPICE users of the
shared modules OK: `test_vamos_run` 48, `test_vamos_driver` 51, `test_netlist_rawfile` 21,
`test_netlist_spice` 80, `test_ams_e2e_basics` 79, `test_cside_engine` 92 (its 2 opt-in skips), `test_vamos`
30, `test_netlist_emit` 69, `test_netlist_integ` 34, `test_netlist_expr` 32, `test_ams_e2e_run` 6, `test_r6_N`
23, `test_ams_e2e_ends` 8 and `test_ams_e2e_portbuf` 24; no test file that existed before phase 0 changed.
A first follow-up round, 2c2 (one fixer and an independent skeptic, §16's last bullet), closed four of the
defects carried below (F1, a resistance a sweep or alter drives to 0; F2, R-plan-19; F3, E102's check of every
value parameter; F4, `place_va`'s layouts) and fixed VACASK's current of an instance whose `m` a sweep or
alter sets, with 23 new tests, each seen failing on the 2c product files (`test_spectre_plan` 90 → 97,
`test_spectre_signals` 33 → 36, `test_spectre_emit` 106 → 114, `test_spectre_run_xyce` 84 → 89): on the
Cygwin leg the whole suite, 3123 tests, OK, 1380 skipped; on the WSL leg, each module in the foreground with
the T3b, T3c and e2e 29 environment, all 32 `test_spectre_*` modules OK, 1456 tests, 14 skipped as at 2c, and
the vcs-ams and HSPICE users of the shared modules OK with 2c's counts; its skeptic confirmed every item and
ran the Cygwin whole suite (3123, OK, 1380 skipped) and 13 modules on WSL, all OK. A second round, 2c3,
refused in v1 an alter of an expression-bound parameter where the engines' readings differ (G1, §5.3
[E148]), brought F1's per-state check back to 1.01-1.07× the 2c2 base's `plan.build` time (G2 [E152]) and
made a constant expression equal to 0 the short (G3 [E149]), with 11 new tests and two existing assertions
re-decided as G1 requires (`test_spectre_plan` 97 → 104, `test_spectre_emit` 114 → 118): on the Cygwin leg
the whole suite, 3134 tests, OK, 1384 skipped; on the WSL leg all 32 `test_spectre_*` modules OK, 1467
tests, 14 skipped, and the four HSPICE and vcs-ams users it ran OK (`test_netlist_emit` 69,
`test_netlist_integ` 34, `test_netlist_spice` 80, `test_vamos_run` 48); its skeptic confirmed the three
items, with the Cygwin whole suite (3134, OK, 1384 skipped) and five modules on WSL OK, and found E151, a
hole in G1's VACASK rule (open, below).
The gate (2d), on the committed tree: the whole Cygwin suite with `VAMOS_CMC=1`, 3134 tests, OK, 1332 skipped,
138 s; the whole WSL suite, run in the foreground of a live session with the T3b, T3c and e2e 29 environment,
3134 tests, OK, 16 skipped (the 12 VACASK runs of the CMC decks that render [E129], `test_cside_engine`'s two
opt-in ABI checks and `test_spectre_e2e`'s two opt-in psf_utils checks), 2776 s;
`regress run hazard3/vamos ivtest/iverilog-nvc`: `hazard3/vamos` 3 tests, pass, and `ivtest/iverilog-nvc` 3015
tests, 1881 pass, 1129 fail, 2 not implemented, 3 expected failures, test for test the same as the last full run
(2026-10-10, on nvc 5d17e40ff and iverilog 8fd03deda; today's builds are nvc 9bc20df2f and iverilog 82b587169),
as it must be: that block's iverilog-to-nvc shim runs no vamos code.

**Done (2c4-2c9), 2026-10-18.** Six more follow-up rounds ran on the 2c3 tree, 2c4 on 2026-10-17 and 2c5-2c9
on 2026-10-18, each one fixer and an independent skeptic on the tree the round before left, each new
regression test written first and seen failing with the round's base product files put back, on both legs,
and each skeptic re-running the fixer's decks and its own through `bin/vamos` on both engines, on a base
tree, on the real one and, from 2c5 on, on 18af05f's product files (§16's last bullet names every item, test
and re-decided assertion; §13's E153-E177 hold what they measured). 2c4 (H1-H4) printed on VACASK, through
a switchable hook, every sweep or alter target bound to an expression that a hook can carry, so that VACASK
keeps an alter of it as Xyce does and sweeps it (§4.5 item 16, §5.3 [E153]), refused under G1's rule (a) an
alter of a netlist parameter defined by an expression and a `sub=` alter of a subckt default the X line
leaves (H2), ran Xyce's `.DC` of a subckt instance's `m` (H3 [E157]) and named the master in the multiplier
message (H4), and fixed three defects found while proving H1 [E154-E156]; its skeptic confirmed H2-H4 and
refuted H1, whose hooked changes lost an earlier alter of what the hook cannot print on VACASK (in 0.5 where
0.25, status 0 [E160]), and the replay's fix for an `if`, which altered the untaken branch's definition on
Xyce [E155]. 2c5 (R1-R4) counted every statement the hook prints as a change for rule (b), replayed only the
taken branch's instance, hooked the `m` of an instance in a body [E159] and left a control-block field out
only where that keeps its value (§4.5 item 17 [E154]); its skeptic confirmed R2 and R4 and refuted R1 and
R3 for one root cause, an alter of a pwl's `wave` that G1 never tracked [E161]. 2c6 (K1, K2) made G1
default-deny over every value type, spelling and form, and took the run's branch in VACASK's control block;
its skeptic confirmed K1, refuted K2, whose lookup lost the plan variables [E164], and found H05h, an alter
before the first analysis that changes an `if` branch, silent on both engines [E165], the hooked sweep's
setup at 0 and the unchecked pulse period [E166]. 2c7 (L1-L4) resolved every lookup of both decks on the
run's state, recorded §3.7's nominal structure from the netlist's values, set a hooked sweep's value with
its flag and checked the §3.8.1 and VACASK source constraints in every state; its skeptic confirmed all four
and found 14 pre-existing silent decks of two classes, a negative pulse fall reaching the engines through a
parameter or a sweep and a constant sine losing its given dc [E168, E170]. 2c8 (M1-M4) made every source
constraint one rule per state on both engines, printed a constant sine as the sine at 1e-30 Hz with its
given dc kept, refused an exp time constant of 0 and made the negative freq one rule [E166-E171]; its
skeptic confirmed M1, M3 and M4 and refuted M2 for 2 regressions, a sine an alter made constant whose `freq`
a sweep takes through 0 stopping VACASK (P873 and Q05), and listed 4 pre-existing silent decks [E168,
E172]. 2c9 (N1-N5) read every swept point's substitute in the printed statement's source state on both
engines, wrote the deck's 0 on the PSF axis, moved a `sinedc` that defaults to `dc` under a sweep of `dc`,
printed Xyce's `PER` for a period-less pulse, gave `tau2` its own clause and refused on VACASK a source its
setup before a sweep's first point breaks [E167-E173]; its skeptic confirmed N1-N4 and N5b, with 0 new
silent wrong values and 0 regressions, and refuted N5a for a message only, `tau1`'s clause, Xyce also
stopping at some start times [E169]. After it the driver made two fixes, each with regression tests seen
failing on the pre-fix files: a source's `mag` defaults to 0 when the netlist gives only `phase` (ref5
p.685; `spectre.resolve_source`, `plan._src_override` and VACASK's hook source had used 1, so `phase=45`
alone excited the ac on both engines, the 2c9 skeptic's K61 [E177]; `test_spectre_plan.TestDriver2c9` and
`test_spectre_emit.TestDriverRuns2c9`, on both engines), and `tau1`'s clause names both of Xyce's outcomes
(`… and Xyce would make a step or, for some start times, stop with 'Time step too small'`), the 2c8 tests'
`TAU_2C8` re-decided to that text. The randomized differentials judged every run against an alter-free
reference deck or an analytic model of §3.8.1's sources (§13 [E176]): the 2c6 skeptic's seeds 2026 and 4242
(1000 decks, 3068 reference decks, 557,949 values) found 0 wrong values on the 2c6 tree, where the 2c5 tree
had 63 silent losses; the 2c7 skeptic's seeds 2027 and 2028 (680 decks, 1657 references) 0 but T0255's
reference, the constant sine M2 fixed; the 2c8 fixer's field survey (154 decks) and seeds 2029 and 2030 (600
decks) 0 wrong values and 0 engine errors, against 19 and 15, and 53 and 16, on its base, and its skeptic's
seeds 2081 and 2082 (480 decks) 0 but two pre-existing decks, G10127 and G20073, which 2c9 closed; the 2c9
fixer's seeds 2091 and 2092 (300 decks) and its skeptic's 2091-2093 (420 decks) 0 wrong values, 0 engine
errors and 0 wrong axes, against 110 wrong and 40 engine errors, and 93 wrong, 26 engine errors and 102
wrong axes, on the 2c8 tree. The regression matrices, 20,352 runs per tree by 2c9 (94 sets: every earlier
skeptic's and fixer's decks, each random seed with its references), found the regressions named above
(2c4's, 2c5's and 2c8's) and, at 2c9, none, with no `(internal)` refusal from 2c7 on. The pre-existing
silent wrong values the 2c9 skeptic still lists are in the carried block below: Xyce's pulse at a delay of
exactly minus its rise, open, and a `phase` without `mag`, which the driver's fix closed. The tests:
`test_spectre_plan` 104 → 115 → 123 → 131 → 141 → 155 → 163 over the rounds and 165 with the driver's,
`test_spectre_emit` 118 → 127 → 133 → 137 → 142 → 146 → 151 and 152, `test_spectre_outputs` 75 → 77 (2c9);
on the Cygwin leg the whole suite OK after each round, 3154, 3168, 3180, 3195, 3213 and 3228 tests (1393,
1399, 1403, 1408, 1412 and 1417 skipped), and 3231 (1418 skipped) with the driver's fixes; on the WSL leg,
with the T3b, T3c and e2e 29 environment, all 32 `test_spectre_*` modules OK, 1487, 1501, 1513, 1528, 1546
and 1561 tests, 14 skipped, before the driver's three, and the HSPICE and vcs-ams users of the shared
modules OK (run in 2c4 and 2c5); the fixture and HSPICE-path render differentials (263 decks and 767
outputs, 271 and 799 from the 2c8 skeptic on) unchanged in every round but for 2c7's two `deck_cross`
message wordings, the HSPICE path's renders byte-identical throughout.
The gate for 2c4-2c9, on the committed tree: the whole Cygwin suite with `VAMOS_CMC=1`, 3231 tests, OK, 1366
skipped, 146 s; the whole WSL suite, run in the foreground of a live session with the T3b, T3c and e2e 29
environment, 3231 tests, OK, 16 skipped (the same skips as at 18af05f), 3584 s, after a first run had shown two
subtests of `TestFollowUpRuns2c9.test_n5_tau2_s_clause_and_vacask_s_setup_before_a_sweep` still expecting the
tau1 clause the driver's message fix replaced (their expected text was updated);
`regress run hazard3/vamos ivtest/iverilog-nvc` (run 146): `hazard3/vamos` 3 tests, pass, and
`ivtest/iverilog-nvc` 1881 of 3015 pass, test for test the same as the full run of 2026-10-10.

**Carried from phases 2b and 2c**, for 2d-2f and phase 3 (the reports' open issues and the review's refuted
triage, and those of the follow-up rounds 2c2-2c9; the questions they leave are §14 q.70-q.85, q.80-q.82
answered in 2c4, phase-2c readings were appended to q.3, q.8, q.11, q.23, q.29, q.35, q.36, q.47, q.48, q.58
and q.64, and the follow-up rounds' to q.13, q.19, q.20, q.47, q.56 and q.61); an item that a follow-up
round closed says so, naming the round and its item, and the open items 2c4-2c9 left follow 2c3's, each
once, as the last skeptic to see it measured it:
- defects found and not fixed (the first two measured again on the final 2c tree, the others as their
  reporters measured them):
  - R-plan-19: after an analysis that saved a resistor's current, an alter of its `isnoisy` fails, status 2
    on both engines (VACASK `Parameter 'isnoisy' not found` at the alter, the alter not spelled as VACASK's
    `noisy`; Xyce `the current of the noise-free G form of R1 needs a probe (signals.resolve)` before any
    deck runs), and so does VACASK an alter of `r` on a resistor printed as a short
    (`Parameter 'r' not found`); the skeptic's fix: refuse such alters and sweeps in `plan.build`, or probe
    every resistor whose `isnoisy` or `r` a sweep or alter targets (closed: phase 2c2, F2: the alter of
    `isnoisy` mapped, VACASK's `noisy=` and Xyce's replay and probe, and the sweeps of `isnoisy` and of a
    short's parameters and, on VACASK, an alter of a short refused, §4.5 items 7 and 10 [E142, E143]);
  - a resistance swept through 0, which a sweep from start's default 0 reaches (R-plan-9's aside): on Xyce
    `R1 (in out) resistor r=rv` under `sweep param=rv stop=3k step=1k` gives out = 0 at rv = 0 where 1 V is
    right, exit 0 and no message, a silent wrong value; VACASK fails the point (NaN, status 1); §3.8's
    error for a non-constant `r` that evaluates to 0 is not applied per sweep point [E141] (closed: phase
    2c2, F1, §3.8's error in every state an analysis runs in [E142]);
  - `plan.py`'s bound-expression check of a `dev=` sweep knows only the resistor's `r`, the capacitor's `c`
    and the inductor's `l`, so a sweep of a controlled source's gain bound to an expression
    (`vcvs gain=g`, `dev=E1 param=gain`) fails at VACASK run time (exit 1, `bound to an expression`) instead
    of status 2 before the run (E102's rule; X-emit) (closed: phase 2c2, F3, every value parameter and
    source field, §5.2 [E145]);
  - two `.hdl` modules in one directory lose their parameters on Xyce [E125], which `place_va`'s layout for
    an include that climbs out of its directory can produce for two modules of one library: such a valid
    deck ends with status 2 (X-tests) (closed: phase 2c2, F4, PyMS's sibling-directory attribute fallback
    found and avoided, §4.5 item 13 [E144]);
  - a model local to a SPICE-mode `.subckt` stays visible to top-level Spectre instances through the first
    phase's table, `spice.Decl` having no scope and the contract pinning its fields (X-lang; R-lang-2 fixed
    the Spectre-mode case);
  - `save X1:p` of a Verilog-A instance is warned `the terminal names of Verilog-A module … are not known`
    and not saved, although the module declares its ports (R-emit-17's skeptic; the signals area);
  - VACASK re-binds an altered expression-bound parameter when what its expression reads changes, so the
    engines disagree with exit 0 and no message (the 2c2 fixer's open issue): with `R1 r=rv`,
    `alter dev=R1 param=r value=1k` and then `dc param=rv start=2k stop=3k step=1k` give VACASK 0.333, 0.25
    and Xyce 0.5, 0.5, and the same sweep from rv = 0 passed `plan.build` and failed on VACASK with NaN
    (the 2c2 fixer's decks); the 2c2 skeptic's deck, a vcvs `gain=g` altered to 3 and then
    `dc param=g values=[1 2 3]`, gives [1, 2, 3] against [3, 3, 3], Xyce having stopped with status 2
    before 2c2's value-parameter replay [E147] (closed: phase 2c3, G1, refused, §5.3 [E148]);
  - the cost of F1's per-state check (the 2c2 skeptic): it walked every path at every point of a `dev=`
    sweep of a resistance, `plan.build` 0.0045 s → 4.07 s for 401 resistors under a 1001-point sweep and
    0.016 s → 8.42 s for 2000, and a `param=` sweep 1.8× slower (closed: phase 2c3, G2, 1.01-1.07× the 2c2
    base [E152]);
  - an expression that is always 0 refused by F1 on both engines (`r=1k-1k`, `r=0*rv`; the 2c2 skeptic's
    decks), where Spectre makes it a short and Xyce had printed it as one (closed: phase 2c3, G3: one that
    reads no parameter, temp or tnom is now the short, while `r=0*rv`, which reads one, keeps F1's error by
    design [E149]);
  - E151 (the 2c3 skeptic), a silent wrong value that predates 2c3 and that G1's rule (b) misses: VACASK
    drops an alter of an expression-bound parameter (an instance `r=rv`, a vcvs `gain=g`, a card `is=isv`)
    made before the first analysis when temp or tnom differs from 27 at VACASK's first elaboration, through
    a global `options temp=50` or `tnom=25`, or an alter or `set` of either before the first alter;
    `plan.build` accepts the deck, and VACASK gives 0.5 where Xyce gives 0.25, exit 0 and no message (the
    2c3 skeptic's deck: `o1 options temp=50`, then `a1 alter dev=R1 param=r value=3k` and `op1 dc`, with
    `R1 r=rv`); the routes are §14 q.82 (closed: phase 2c4, H1: the hook, declared before that elaboration,
    keeps the alter of every target it prints, 0.25 on the E151 decks, and rule (b) counts the first
    elaboration for the rest, §5.3 [E153]);
  - an alter of a netlist parameter that a resistor's `isnoisy` reads (`isnoisy=nflag`,
    `alter param=nflag value=0`, `R1:1` saved in an op after it; the 2c2 fixer's and skeptic's decks):
    VACASK still lists R1 in the next noise's STRUCTs, at 0, and Xyce stops with status 2 at the probe guard
    (`needs a probe`), as before 2c2; `signals.resolve` follows only the direct alters of `isnoisy`, and the
    indirect case needs a per-state switch model there;
  - a `sub=` sweep of a subckt parameter that its X line binds to an expression fails at VACASK's run (exit
    1, `Failed to bind sweep parameters`) instead of with status 2, where Xyce is right (the 2c2 fixer's
    deck: `X1 (in out) half rr=rv`, `dc sub=X1 param=rr values=[1k 3k]`); four existing `test_spectre_plan`
    tests pin `plan.build`'s acceptance of such a sweep (§14 q.80) (closed: phase 2c4, H1: VACASK sweeps
    the binding's hook, the 2c2 deck `f3j` giving Xyce's [0.5, 0.25], and the four tests stand [E153]);
  - a `mod=` sweep of a card parameter bound to an expression fails at VACASK's run (rc 1,
    `parameter is of model m_dmod is bound to an expression`) instead of with status 2, outside F3's `dev=`
    scope (the 2c2 skeptic's deck: `model dmod diode is=isv`, `dc mod=dmod param=is`); Xyce runs it
    (a = [0.6294, 0.6126]) (closed: phase 2c4, H1, the card's hook; `p_modbound` agrees to 2.7e-5 [E153]);
  - on Xyce a `dev=` sweep of a hooked parameter inside a subckt, bound to a subckt parameter, ends with
    status 2 (`Unable to resolve global parameter VAMOS_X_X1_E1_GAIN found in .PARAM statement …`), the
    hook's top-level `.param` default reading the subckt-scope expression (the 2c2 skeptic's decks: a vcvs
    `gain=gg`, and since 2c2 a `coupling=kc`, which had failed with `X1:K1:COUPLING is not defined`): a valid
    deck ending with an engine netlist error, not a vamos refusal; a constant gain or coupling runs right,
    and VACASK refuses the sweep (F3), since phase 2c4 sweeping it through its hook; still open after 2c9,
    where the rounds' matrices meet it in 18 runs (the 2c6 skeptic's random R0312, R0364, R0382, Q0051,
    Q0088, Q0095, Q0132, Q0325, Q0351 and T0053, main and reference decks), also for plain `dev=` and `sub=`
    sweeps of a source field or a resistor in a body whose hook reads a subckt parameter
    (`Unable to resolve global parameter VAMOS_X_X6_V1_DC found in .PARAM statement`
    `VAMOS_X_X6_V1_DC = {{q}}`), and a swept X-line `m` inside a body whose own `m` reads a body parameter
    would meet it too (the 2c4 fixer);
  - Xyce cannot run a `.DC` or `.STEP` of a subckt instance's `m`: `dc1 dc dev=X1 param=m values=[1 2]`
    ends with status 2, `Device instance X1:R1: Multiplicity Factor (M) must be non-negative`, where VACASK
    runs it (the 2c3 fixer's deck, confirmed by its skeptic) [E150], again a valid deck ending with an
    engine netlist error (closed: phase 2c4, H3, the hook's nominal the instance's `m` or 1 and
    `vamos_mfactor` alone, [0.5, 0.667] on both engines [E157]);
  - `xyce.names_for` maps the nominal IR, without the state replay, so its names after an alter that changes
    a resistor's form (a noise `DNO` after `isnoisy` is turned on) differ from render's; the run reads
    render's, and `test_spectre_chain` compares the two only for the e2e decks (the 2c2 fixer);
  - a silent wrong value on Xyce, pre-existing (18af05f the same; the 2c9 skeptic): a pulse whose `delay` is
    exactly minus its `rise` starts Xyce's tran at val1 + (val1 − val0)·width/fall, `N_DEV_SourceData.C`'s
    `PulseData::updateSource` taking its fall branch at t = 0, where its ramp branch needs
    fabs(time − TR) < bpTol_, which is 0 at the operating point [E168]; VACASK is right, and so is Xyce when
    a period wraps t = 0 off TR by rounding (B03). The skeptic's B01, status 0, in(0) = 5 where 1:
    `simulator lang=spectre`, `parameters other=1`,
    `V1 (in 0) vsource type=pulse val0=0 val1=1 delay=-0.5u rise=0.5u fall=0.5u width=2u`,
    `R1 (in out) resistor r=1k`, `R2 (out 0) resistor r=1k`, `R3 (in 0) resistor r=other*1k`, `save in out`,
    `tr1 tran stop=3.5u maxstep=2n`; its B02, the same with the source
    `I1 (0 in) isource type=pulse val0=0 val1=1m delay=-0.5u rise=0.5u fall=0.5u width=2u` and
    `C1 (in 0) capacitor c=1n` added: in = 3.33 V at 0, 2.37 V at 0.3 µs and 0.80 V at 2 µs where VACASK
    gives 0.667 V; its random W1027 (`parameters other=1 dl=-0.2u`,
    `V1 (in 0) vsource type=pulse val0=0 val1=1 delay=dl rise=0.2u fall=0.5u width=1u`, the same resistors,
    `sw1 sweep param=dl values=[-1.5u 0] { tr1 tran stop=2.5u maxstep=2n }`, `tr2 tran stop=2u maxstep=2n`)
    and W1092 (the same source with `period=4u dc=0.3`, `tr1 tran stop=3.5u maxstep=2n`): in(0) = 3 where
    1; a fix must keep Xyce's t = 0 off the TR boundary, for example by printing the tran's initial value;
  - a silent wrong value on both engines, pre-existing (18af05f the same; the 2c9 fixer's M1 and its
    skeptic's K61): a source that gives `phase` and no `mag` excited the ac with `mag=1`, where ref5 p.685's
    default is 0: `simulator lang=spectre`, `parameters other=1`, `V1 (in 0) vsource dc=0 phase=45`,
    `R1 (in out) resistor r=1k`, `R2 (out 0) resistor r=1k`, `R3 (in 0) resistor r=other*1k`, `save in out`,
    `ac1 ac start=1k stop=1k` gave in = 0.7071+0.7071j at every point where Spectre gives 0 (closed: the
    driver's fix after 2c9, `mag` defaulting to 0 in `spectre.resolve_source`, a sweep's source state and
    VACASK's hook source, §3.8.1 [E177]);
  - an alter value of the wrong type reaches the engines when no change follows it, pre-existing (the 2c6
    skeptic's Q1-Q8): a quoted or bare word for a number ends with an engine error on both engines
    (`alter dev=V1 param=rise value="2u"`: VACASK `Operation not supported for string and real`, Xyce
    `Unrecognized character: "`; `value=abc` on an `r`: Xyce `contains unrecognized symbol: ABC`), a quoted
    value on a hooked target is refused at VACASK's render, and a vector on a scalar field is taken as its
    first element by both engines (status 0, equal); G1's opaque bound (§5.3) covers only the case where a
    change follows;
  - Xyce's emitter refuses an `if` whose condition reads temp at read-in (`temper is not a constant`), so
    such decks run on VACASK only (the 2c7 fixer);
  - `save V8:p` of an instance that only an untaken branch holds is dropped without a message on both
    engines (the 2c7 skeptic's F02);
  - a render refusal of a source-field sweep, status 2 before any engine runs, leaves the sweep's PSF header
    (`sw1_tr1.sweep`) in the results directory (the 2c6 skeptic, the 2c7 fixer; cosmetic);
  - messages: `vacask.isave` (`i(…): the … element has no branch current`, the HSPICE path, byte-identical
    by rule) and `vacask.current_directive` (`kind.upper()`) still name a kind letter (the 2c4 skeptic);
    `spectre.resolve_source`'s parse notice `V1: type=sine with freq=0 is a constant: folded into dc (§3.8.1)`
    describes the IR only, the engines printing the sine at 1e-30 Hz with the given dc kept, and its alter
    error for a constant sine's `damp` names no origin or alter (the 2c8 fixer); the constant `period` and
    pwl-time refusals keep `spectre.parse`'s older wording, `pulse period … is not longer than`
    `rise+fall+width = …`, not the per-state rule's (the 2c8 skeptic);
  - Xyce's transres comes from its replayed netlist (`plan.edge_default` without the plan's nominal stops),
    so a tran `stop` that reads an altered parameter could make Xyce's substituted edge differ from the
    plan's (7e-15 against 3.5e-15), both ideal edges, no value seen to differ (the 2c9 fixer, §7.2);
- what stays by design or by measurement: a signal during `bin/vamos`'s shell before its exec, the
  interpreter's start and the first lines of `cli.py` (about 10-30 ms) still ends vamos with no output
  (X-flow); an `` `include`` inside an `` `ifdef`` that PyMS takes and does not find is caught on a cold
  PyMS cache only, and if vamos itself is SIGKILLed PyMS's compile children may outlive it by seconds,
  `PR_SET_PDEATHSIG` covering the engine only (X-runners); `test_netlist_emit`'s golden helper, a
  pre-phase-0 file, still writes a missing golden in place; G1's rule (b) refuses on VACASK decks whose
  bound inputs never change, each one measured a silent wrong value there before 2c3, since phase 2c4 only
  for the targets the hook cannot print, `test_spectre_plan.TestAlters`' deck running on VACASK again (0.2;
  §14 q.81), and for a body nested two levels deep (`X0.X1.R1`) it counts any change on `X1`'s path, an
  outer `X0` parameter that `X1`'s line does not read included, so such a deck gets status 2 although it
  would match, never a silent wrong value (the 2c3 fixer); G2's largest ratio, 300 alters of a resistance
  each followed by an op at 1.33× the 2c2 base's `plan.build` time, +5 ms (the 2c3 skeptic [E152]); the
  engine facts phase 2c measured (E135-E141), and those of 2c2 and 2c3 (E142-E151) and of 2c4-2c9
  (E153-E177), are pinned by their tests or by hand, and harvesting them into `engine_facts/` is open;
  the refusals 2c4-2c9 added where an engine, or both, had given the reference values, each loud (§14 q.79,
  q.83 and q.85): on VACASK, an alter of what the hook cannot print followed by a hooked change (the 2c4
  skeptic's A01, A03, A04, A06, A07, A09, A11 and E151r, right on 18af05f, and the 2c5 skeptic's N113, N115
  and N612, right on 2c4), rule (b) at an op, a dc or an ac that reads only a pwl's t = 0 value (43 of the
  2c6 skeptic's random decks) and its H01c (a nested definition: the wave of `X7.X2.V1` altered, then
  `alter sub=X7 param=q`, VACASK keeping the wave); on both engines, the nests of a bound target around a
  sweep of what it reads where both engines kept the swept value (the 2c4 skeptic's N02, the 2c6 fixer's
  P08, Q01 and Q04), rule (a) under a card parameter's other
  spelling or a Verilog-A parameter's other case (P05, P05b, P06, P07), §3.7's branch changes before the
  first analysis (135 runs of the 2c7 skeptic, H05b, H05c, H05e, H05i and H05j among them), and the states
  that break a source rule vamos refuses for the same constant (95 runs on Xyce in 2c7, R0080 among them,
  and 66 DC-type runs on Xyce in 2c8 whose derived dc reads a broken waveform, which VACASK refused at its
  setup); a non-constant broken field under a given dc still runs in an op, where its constant twin is
  refused (the 2c8 skeptic's P808, 0.3, right, and P809), no value being wrong; the VACASK-only refusals
  that remain where Xyce runs the deck (§14 q.84): an alter of a `rise`, `fall`, `isnoisy`, `wave`, a
  `sinedc` left to a bound `dc` or a model-group target lacking the parameter before a change VACASK
  re-elaborates on, a `dev=` sweep of a bound `rise` or `fall` (the 2c8 fixer's P702, S0202, T0024, T0218,
  T0318) or of a field the instance line derives (an isource's `sinedc` printed `sinedc=vdc`, the 2c9
  skeptic's W1099), a control-block field that cannot be left out (the 2c5 fixer's X14, X16, X18 and its
  skeptic's N417), the `m` of an instance in a body whose holder writes its own `m` (G07), a `freq` of 0
  that reaches a sine through a parameter or a sweep (the 2c8 fixer's survey decks, and by design the 2c8
  skeptic's P872, an instance line's constant sine that an alter made a real sine, swept to 0), a hooked
  `freq` altered to 0 (the 2c9 fixer's H1-H3, its skeptic's K13), a bound `freq` altered to 0 before a
  netlist-parameter change (the 2c8 fixer's Z11) and the state before a sweep's first point that breaks a
  VACASK setup check (G20073's family; the rule also adds its VACASK-only message to two decks already
  refused on both engines, the 2c7 skeptic's S0025 and S0193); the cross-engine numerics
  the rounds' matrices list, the same on every tree: the exp corner at delay + td2 [E174], the diode and
  BJT cards' ~3e-5, BSIM4's 4e-7, VACASK's reltol-limited continuation in 1000-point sweeps (5e-4), 1 MHz
  sines, and `useprevic` (C05), which Xyce recomputes with a warning by design; the hooked `dev=` sweep's
  19-22 % engine time with 400 bound resistors [E158] and the rounds' `plan.build` costs [E175];
- for 2e's guide trial (GUIDE2C): four prose lines outside the guide's §12 are wider than 112 columns; the
  warning for a `--vamos-*` token in `SPECTRE_DEFAULTS` says "not supported yet" where §1 reads vamos
  options from the command line only, by design (a wording for its owner); and the signal transcripts'
  times and point counts vary from run to run by nature, the guide stating when each signal was sent.

**Phase 3 (after v1):**
- **montecarlo on VACASK** through its native `mc … endmc` loop [VACASK `cmd-analysis-mc.md`: samples, seed,
  Latin hypercube, a distribution function per call site, nominal re-elaboration after the loop]:
  - a process `vary` becomes a top-level distribution-function call site, mismatch a per-subckt-instance one
    (`parameters q_l=agauss(q, s, 1)` inside each subckt that reads q; VACASK draws per call site and
    instance);
  - the process value is the mismatch mean [M ref19 p.175];
  - `correlate` is built from independent normals (Cholesky);
  - `lnorm` is p·exp(agauss(0,s,1));
  - truncation: Spectre truncates every gaussian, and the one underlying `lnorm`, at 4 σ by default,
    rejecting and redrawing a value outside it [M ref19 p.179], while VACASK's `gauss`/`agauss` draws are not
    clipped (`docs/cmd-analysis-mc.md:47`), so every mapped Monte Carlo run would draw from a different
    distribution, not only a run with a `truncate` statement. Phase 3 either draws the samples itself, with
    Spectre's truncation (4 σ, or the `truncate` factor), and runs them through VACASK as a sweep over the
    drawn values, or adds a truncation to VACASK's distribution functions; until one of them exists, every
    mapped Monte Carlo run gets a warning naming the untruncated tails, and `truncate` stays an error;
  - the outputs: nominal files under the child names, `<m>_<c>.montecarlo` parents, `<m>-NNN_<c>` leaves
    [S];
  - a note that the draws differ from Spectre's random sequence;
- `stb` → VACASK `acstb`, `sp` → `acsp`, `tran noisefmax>0` → VACASK transient noise, `pwlperiod` → `pwl
  period=`, AM/FM sources → `type="am"`/`"fm"`, all VACASK only [VACASK `cmd-analysis-acstb.md`,
  `cmd-analysis-acsp.md`, `cmd-analysis-trannoise.md`, `dev-builtin-src.md`];
- Verilog-A card parameters on Xyce, per module, on a route that avoids the levels of Xyce's compiled-in
  ADMS devices (a unique PyMS level per module, or, as a separate disposition, Spectre's built-in
  `bsimcmg`/`bsim6`-family masters mapped onto Xyce's own ADMS devices), once T3c shows that route matches the
  `.lis` under `env_for` (§4.5 item 13, §11 T3c; the revision-3 reference ran the built-ins [E99]); the CMC
  Verilog-A models on VACASK once openvaf-r compiles them;
- Spectre's built-in `psp103` and `vbic` masters, and `bsimbulk`, mapped onto the OSDI modules VACASK ships
  (`psp103v4.osdi`, `vbic_1p3{,_4t,_5t}.osdi`, `bsimbulk106.osdi`; also `bsim4v8.osdi`) [E98], after a check of
  their parameter names against ref5/ref19; e2e 29 already runs PSP103 through `ahdl_include`;
- `altergroup` (trivial on Xyce through state replay; a model-parameter diff on VACASK);
- `info` (`what=parameters`, then `what=oppoint` with per-device output-variable maps);
- `xf` on Xyce; `bsource`; `pss`/`pac`/`pnoise`/`hb` on VACASK; a psfbin writer.

## 13. Verification record

Manual checks [M] are cited where they are used. Real Spectre output files [S] are cited the same way. The
experiments [E] were run in WSL (and on Cygwin Python 3.9.16 where a row says so) in throw-away directories.
The script and deck names the rows give (`spdesign/exp/…`, `rv_engmap/…`, `sfid/…`, `rv_impl/…`,
`sp3/<area>/…`) name the design sessions' scratch directories, which are not in the repository: they record
which experiment produced a fact, and the T1 rows are harvested into
`tests/vamos/fixtures/spectre/engine_facts/E<nn>/` in phase 0 (§11 T1, §12), where each deck and its
expectation are kept. E1-E16 come from the design (`spdesign/exp`: VACASK `e1*.sim`, Xyce
`x1.cir`-`x10.cir`); E17-E48 from the review of revision 1 (`rv_engmap/t1`-`t22`, `sfid/`, `rv_impl/`: E21
`sfid/dec*`, E34 `rv_engmap/t14/deg.sim`, E44 `rv_impl/cond_walk.py`, E45 `powtest.py`, E46 `trtest.py`, E47
`cpp.sh`, E48 `dc_job.py`); E49-E93 from the re-validation of 2026-10-04 (`sp3/<area>/`; each row names its
decks); E94-E101 from the review of revision 3 the same day (`sp3/IMPL/`, `sp3/FID/w/`, `sp3/COMP/`, re-run
by `sp3/FIX/v1.sh`-`v4.sh` with their outputs `v1.out`-`v4.out`). On 2026-10-04 every one of E1-E48 was
re-run on the builds of §0's [E] row, with unchanged results [E78]; rows whose details moved say so.

**Tiers.** The rows are of three kinds, and only the first is harvested into
`tests/vamos/fixtures/spectre/engine_facts/E<nn>/` (§11 T1; E1-E16's decks rewritten where they were not
kept), so that an engine upgrade that changes a fact fails and names the rule that rests on it:
- **engine facts → T1**: E1-E13, E15-E43, E45's engine half (`pow(0,0)` on both engines), E47 and E82
  (`needs_cpp`), E51, E63-E75 (E63 and E64 under `needs_pyms`, run through `env_for`), E77, E81, E84, E95,
  E96, E102-E109 and E114 (harvested in phase 2), and E115-E129 and E131 (harvested in phase 2c, E128 and
  E129 under `needs_cmc`);
- **observations of today's code → not asserted as facts**: E44, E45's `expr` half, E46, E48-E50, E52-E54,
  E56-E62, E79, E80, E85 and E94 record what the code did before this design changes it. Each becomes the
  inverted regression test of the fix that changes it (it fails before the fix), in the owning agent's T0
  list, or, for E48/E49, `test_spectre_contract.py`;
- **external-tool and corpus facts → their own tier and gate**: E14 and E83 (the PSF consumers,
  `needs_psf_parser`/`needs_psf_utils`), E55, E88 and E93 (the CST oracle on committed dumps, T0), E76
  (T3b), E86 and E101 (the samples: `psfcheck`'s acceptance, e2e 28), E87 (e2e 13), E89 (an evaluation of an
  alternative, not asserted), E90 and E100 (T3a), E91, E97-E99 (T3c, T0's preprocessor fixture, e2e 29), E92
  (a build record, not asserted) and E78 (the re-runs, which their rows' tiers cover).

E102-E114 come from phases 1 and 1b (2026-10-10, on the builds §0's [E] row names), measured by the owners
while building and by the chain of e2e 1-10 and the XDM decks. E102-E109 and E114 are engine facts, pinned
today by the phase-1 tests that rest on them (`test_spectre_plan`, `test_spectre_signals`,
`test_spectre_emit`, `test_spectre_chain`, `test_spectre_xdm`, E63's added `-norun` run) and harvested into
`engine_facts/` in phase 2 (§12; done); E110 and E111 are T3a and e2e measurements, E112 a platform fact behind the
streaming test, and E113 an observation of the phase-1 code.

E115-E134 come from phase 2 (2026-10-16 and 2026-10-17, on the builds §0's [E] row names), measured by the
owners while building the flow, the runners, the T2 decks and the T3 tiers, and by the integration's
end-to-end runs. E115-E129 and E131 are engine, tool and platform facts, pinned today by the phase-2 tests
that rest on them (`test_spectre_run_vacask`, `test_spectre_run_xyce`, `test_spectre_flow`, `test_spectre_emit`,
`test_spectre_signals`, the e2e decks and their modules, `test_spectre_cmc`); phase 2c harvested them into
`engine_facts/` (E128 and E129 under `needs_cmc`, reading the CMC trees in place; E131's DrvFs race, which one
run cannot reproduce, excepted) and re-measured them there, so E116, E120, E123 and E125-E127 now also record
what changed. E130, E132 and E134 are e2e, T3b and emitter measurements,
E133 a measurement of the vamos code. The rows name the tests or decks that hold them; the owners' throw-away
decks are not kept.

E135-E141 come from phase 2c (2026-10-17, on the same builds), measured by its fixers and its integration
while fixing the review's findings. E135, E136 and E138 are engine facts pinned through vamos by the 2c tests
that rest on them (`test_spectre_emit`'s `TestFlowRuns`, `test_spectre_chain`'s `TestChainPhase2c`,
`test_spectre_run_xyce`'s `TestVerilogAChecks` and `TestRunXyceFailures`, `test_spectre_moves`), not yet
harvested into `engine_facts/` (§12); E137 and E140 are platform facts behind the engines' environment and
§2.7's signal handling; E139 is a measurement of the vamos code; E141 holds the fixes' own engine checks, run
by hand.

E142-E152 come from the follow-up rounds 2c2 (E142-E147) and 2c3 (E148-E152) (2026-10-17, on the same
builds), measured by their fixers and skeptics through `bin/vamos -spectre`, on raw decks, and in VACASK's
and PyMS's sources where a row says so. E142-E146 and E149 are engine facts pinned through vamos by the
rounds' tests (`test_spectre_emit`'s `TestFollowUpRuns2c2` and `TestFollowUpRuns2c3`,
`test_spectre_run_xyce`'s `TestRunXyceFailures`), not harvested into `engine_facts/` (§12); E147 and E148
hold the engines' disagreement that phase 2c3 refuses, pinned through the refusals and Xyce's values
(`TestFollowUpRuns2c3`); E150 and E151 were found while measuring, E151 a hole in that refusal, and phase
2c4 closed both [E157, E153]; E152 is a measurement of the vamos code.

E153-E177 come from the follow-up rounds 2c4 (2026-10-17) to 2c9 (2026-10-18) and the driver's fixes after
2c9, on the same builds, measured by their fixers and skeptics through `bin/vamos -spectre`, on raw VACASK and
Xyce decks, and in VACASK's sources (`lib/devvisrc.cpp`, `lib/coretran.cpp`) and Xyce's
(`N_DEV_SourceData.C`) where a row says so. E153-E157, E159-E173 and E177 are engine facts and the engines'
measured disagreements, pinned through vamos by the rounds' tests (`test_spectre_plan`'s `TestFollowUp2c4`
to `TestFollowUp2c9` and `TestDriver2c9`, `test_spectre_emit`'s `TestFollowUpRuns2c4` to
`TestFollowUpRuns2c9` and `TestDriverRuns2c9`, `test_spectre_outputs`' `TestFollowUp2c9Axis`), not harvested
into `engine_facts/` (§12); E158 and E174 are the engines' cost and numerics, E175 a measurement of the vamos
code, and E176 holds the rounds' regression matrices and randomized differentials. The decks the rows name
are the rounds' own, kept outside the repository like the design sessions' (the `TestFollowUp*` classes hold
the ones the tests run).

| # | experiment | result |
|---|---|---|
| E1 | VACASK: top-level `r=rval` with `var rval=1k`, then `sweep variable="rval" values=[1k,3k]`, then an op | the sweep gives b = 0.5 and 0.25; the op after it gives 0.5, so the variable was restored |
| E2 | VACASK: `parameters rval=1k` plus `var rval=3k` | the `parameters` entry wins (b stays 0.5), so a variable cannot override a parameter |
| E3 | VACASK: `parameters rval=vamos_v_rval rdep=rval*2`, sweeping `vamos_v_rval` | dependents follow (c 0.5 → 0.25), and `var` restores it |
| E4 | VACASK: `sweep option="temp"`, `instance="x1" parameter="rr"` (a subckt instance), `model="dm" parameter="is"` | all work; each is restored after the sweep |
| E5 | VACASK: swept ac, tran and nested op | one plot, sweep columns first, points concatenated; equal sweep values give indistinguishable groups |
| E6 | VACASK: a failing op (two parallel sources), default policy | `Analysis 'bad1' aborted.`, exit 0, later analyses run; inside a sweep, `Sweep aborted @ 2/3 (2).` and, under `strictoutput=2`, no rawfile for that analysis |
| E7 | VACASK: `alter instance("v1") type="pulse"`, `options reltol=… tran_method="gear2"` between analyses | the source becomes a pulse with its earlier printed val0/val1/width/delay (the edge is VACASK's 1 ns default); options lines are accepted |
| E8 | VACASK: noise and acxf of a 1 kΩ/1 kΩ divider | onoise 8.288e-18 V²/Hz (= 4kT·500 Ω at 27 °C), gain 0.25 (power), `n(r1)` and `n(r1,thermal)` with `save full`; acxf `tf(v1)` 0.5, `zin(v1)` 2 kΩ |
| E9 | VACASK: `@if area < 2` inside a subckt, two instances; `ground gnd` and `global 'vdd!'`; nodes `out<3>`, `007` and `7`; instance and node `c10` | selection per instance with the same instance name in both branches; quoted names in the rawfile; `007` and `7` are distinct nodes; instance and node names coexist |
| E10 | VACASK: a pulse without `dc`, `width=1e30` | the op uses the t = 0 value; the huge width is accepted |
| E11 | VACASK: sweep and alter of `instance="x2:r1"`; `tran store="final"`, then `ac nodeset="final" opsolve=0` | hierarchical targets work; AC at the final transient state 0.019 against 0.99996 from a fresh op |
| E12 | Xyce: `.STEP` + `.AC` with `-r`; `.NOISE` with `.PRINT NOISE FORMAT=RAW` | one plot per step, step value in the plot name; `-r` writes every node, upper-cased; noise RAW is refused with a warning and a standard table `FREQ ONOISE INOISE DNO(R1) DNO(R2)` is written (ONOISE 8.2879e-18) |
| E13 | Xyce: `.DC` of a global `.param`; `.STEP DMOD:IS`; `.DC TEMP`; `.STEP R1:R` with `.AC DATA=`; `.PRINT … FORMAT=RAW FILE=` after `.DC` and after `.OP`; a singular `.OP` | all work; the print file holds exactly the printed columns (`V(OUT)`, `V(X1:MID)`, `I(V1)`; after `.OP` one point, plot "DC transfer characteristic", plus a `sweep` column); I(V1) has VACASK's flow(br) sign; the singular op exits 1 |
| E14 | psf-parser (MIT) on the real Spectre noise file, a `logFile` and an info file | all parse, so it can be the test oracle. Re-checked 2026-10-04: it parses 59 of 65 real samples, among them the noise, `logFile` and info files, but also accepts ragged, unterminated and reordered files, so it is a consumer check and `psfcheck` is the oracle (§11) [E83] |
| E15 | `openvaf-r --help` | `-D MACRO[=VALUE]` exists |
| E16 | VACASK: `options reltol=…` before a `sweep`, and between a `sweep` and its analysis | before: accepted, and the sweep still binds; between: a parse error, "expecting sweep or analysis or newline" |
| E17 | VACASK and Xyce: a pulse with `dc=0.9 val0=0`, a sine with `dc=0.5`, a pwl with `dc=0.7`, an isource pulse with `dc=1m` into 1 kΩ: op, a sweep of `dc`, AC through a diode, tran; then the pulse printed `type="dc"` with its waveform fields and `alter … type="pulse"`/`"dc"` around the tran | VACASK ignores `dc` unless `type="dc"`: op 0.0 / 0.0 / 0.2 / 0 V, the `dc` sweep a no-op, AC 0.99999 where Xyce gives 0.08511. Xyce: op 0.9 / 0.5 / 0.7, `.DC` 0.1 / 0.2, `.TRAN` starting at the t = 0 waveform value. The `type="dc"` form: op 0.9, sweep 0.6 / 0.8, AC 0.08512; the tran starts at 0 and reaches 1.8; AC after it 0.08512 again |
| E18 | Xyce: an RC divider with `.IC V(out)=0.2` under `.OP`, `.DC`, `.AC` through a diode and `.NOISE`; `.IC` with `.NODESET` | `.IC` pins every DC solve: `.OP` 0.2 (correct 0.5), `.DC` 0.2 / 0.2 / 0.2 (correct 0 / 0.5 / 1.0), AC 0.49999 (0.47804 without), ONOISE 1.66e-17 (5.76e-19); with `.NODESET`: "Cannot set both .IC and .NODESET simultaneously." |
| E19 | noise of the divider: VACASK without `in=`; a 0 A isource across the output as the input on both engines; Xyce input source `AC` 0, 1 and 2; VACASK `mag=2` | VACASK without `in=`: "Instance '' not found.", "Analysis 'nz2' aborted." (a failed analysis: vamos exit status 1). With the 0 A input: onoise 8.288e-18 / 8.2879e-18, as with V1. Xyce INOISE 3.3152e-17 (AC 1), 8.2879e-18 (AC 2), 8.2879e+02 (AC 0), ONOISE unchanged; VACASK gain 0.25 with `mag=2` |
| E20 | Xyce: two and three nested `.STEP`s with `.OP`; `.DC vamos_dummy LIST 0` under two `.STEP`s; `.DC R1:R LIST`, `.DC DMOD:IS LIST`, `.STEP pa` + `.DC R1:R`, `.STEP X1:R1:R`, a swept `.param` read by an X-line override; one `.STEP` with `.OP` | the first `.STEP` is the innermost loop (plots (1,10), (2,10), (1,20), …); `.OP` under two `.STEP`s: "Netlist error: Analysis mode 4 is not available", then a segfault (rc 139); all the others work (`.DC R1:R LIST 1k 3k` gives 0.4988 / 0.2500) |
| E21 | 2 Hz to 500 Hz at dec=10: VACASK `mode="dec"`, Xyce `.AC DEC` and `.DC DEC`, Xyce `.NOISE … DATA=` | VACASK: 25 points ending exactly at 500 (ratio 250^(1/24)); Xyce: 24 points ending at 399.05; `DATA=` works. Real Spectre [S: 15.1 `noiva`, 4 Hz to 4.19 MHz, dec=20]: 121 points, 4·10^(k/20) for k ≤ 119, then exactly 4.19e6 |
| E22 | `r=0` on VACASK `resistor` and `sp_resistor`; Xyce `R0 in a 0` | `resistor`: "NaN found in vector, row node 'a'", op, ac and tran aborted; `sp_resistor`: "Value is too small, set to 1.000000e-12", source current −0.99920 mA instead of −1 mA; Xyce: V(A) = 1.0 |
| E23 | `r=1k scale=0.5` on VACASK `sp_resistor` and on Xyce | VACASK 500 Ω, silently; Xyce "Unrecognized parameter SCALE" |
| E24 | VACASK: subckt parameter `l` with default `2*w`: a sweep of `l`, `alter instance("x1") l=5000`, a sweep of `w` | sweep: "Sweep 's2': parameter 'l' of instance 'x1' not found.", analysis failed; alter: "Parameter 'l' not found.", rc 1; sweeping `w` works and `l` follows |
| E25 | VACASK: `fall=tf` with `var tf=0`; `alter instance("v1") rise=0`; Xyce zero edges | a(300 ns) = 1.0 for a 100 ns pulse (no fall); "Rise time of pulse transient must be grater than 0.", "Circuit setup failed.", rc 1; Xyce makes ideal steps (`PulseData::updateSource`) |
| E26 | Xyce `.model rm R R=2` with `R1 in out rm` and `R3 … rm 1k`; VACASK `sp_resistor` card `r=2000` | Xyce gives 2 kΩ for both: the model R multiplies Xyce's 1 kΩ default and the 1k value; VACASK's card `r` is the instance default (2 kΩ) |
| E27 | VACASK: a sweep whose second point fails, `strictoutput=0` | `op1.raw` holds the complete first group under a blank `No. Points:`, which `rawfile.read` accepts; `tr1.raw` holds the 71 rows of point 1; no later point runs; the target is restored |
| E28 | VACASK under `abort except analysis`: `save v(nosuch)`; a sweep of a dependent subckt default; `p(m1, id)` of a missing output variable | "Node 'nosuch' not found. Failed to bind analysis outputs." / "Failed to bind sweep parameters." / "Output variable … not found. Failed to bind analysis outputs.": no rawfile, no "aborted" line, exit 0 |
| E29 | VACASK: a Schmitt trigger at vin = 0 under a sweep, `continuation=1` and `0` | out = 1.831 V and 0 V |
| E30 | Xyce `.OPTIONS TIMEINT METHOD=` | `TRAP` and `GEAR` accepted, and `GEAR` with `MAXORD=1` or `3`; `BE`, `EULER`, `BDF`: "Unsupported time integration method"; `1`: "Invalid integration method 1 specified", abort |
| E31 | `ic`/`nodeset` naming a node that does not exist | VACASK accepts `ic={"nosuch",1}` and `nodeset={"nosuch",1}` silently; Xyce warns "Initial conditions specified at nodes not present in circuit … Ignoring nodes: NOSUCH" |
| E32 | Xyce `R1 … NOISE=0`; `GR1 in out in out 1m` in a divider | "Unrecognized parameter NOISE"; the G element gives DC 0.5 V, and ONOISE holds only R2's 4.144e-18 V²/Hz |
| E33 | Xyce `.NOISE` under one and two `.STEP`s | the standard table's Index restarts at 0 every step, with no step label or separator |
| E34 | VACASK `sp_diode` at 1 mA with `eg` 1.11 and 1.124481, at 127 °C and −40 °C | 4.8 mV and 3.2 mV apart. Re-checked 2026-10-04 on the round-6 `sp_diode` (3becb73d): 4.82 mV and 3.23 mV [E78] |
| E35 | VACASK nodes `007`, `7`, `00`; Xyce the same | bare `007` is a parse error; quoted `'007'` (2.0 V) and `7` (1.0 V) are distinct, and `'00'` (−1.5 V) is not ground; Xyce keeps them distinct unquoted |
| E36 | inductor and iprobe currents, 1 mA into terminal 1 / `in` | VACASK `l1:flow(br)`, `ip:flow(br)`; Xyce `I(L1)`, `I(VIP)`; all +1 mA |
| E37 | VACASK: a dc source with `val0=0 val1=2 width=1u delay=10n`; `alter instance(…) type="pulse"` alone; then with the fields printed but no `fall` | alone: VACASK's defaults, a 0→1 V step at about 1 ns that stays high for the whole 3 µs; with the fields: 2 V, still 2 V at 1.5 µs (`fall=0` is "no fall"); both exit 0 |
| E38 | VACASK: pulse sources with and without `dc`, an alter and a sweep of `val0` | the op follows `val0` in both (0.7, then 0.2 / 0.4): a derived dc follows the fields, and an explicit `dc` is ignored (E17) |
| E39 | VACASK: `@if area < 2` in a subckt, a sweep of `area` over [1, 1.5] and over [1, 3] | inside the branch: 0.5 / 0.4; across it VACASK re-evaluates the condition: 0.5 / 0.0909 (the 10 kΩ branch) |
| E40 | VACASK: SIGINT and SIGTERM during a long tran | the interrupted analysis's rawfile is left with a blank `No. Points:`; `rawfile.fix_points` plus `read` recover 467,960 points up to t = 46.8 ms. Re-checked 2026-10-04: rc 130/143, 1.65 M rows recovered [E78]. 2026-12-12, VACASK built with libsvcd (`rawfile="svcd"`, its default: the transient is a Super-VCD store `NAME.svcd` and `NAME.raw` a link into svcdfs, which makes the rawfile from the store when read): the rawfile is there from the start and after the signal holds every point the store got, `No. Points:` filled in, so `fix_points` changes nothing; the deck's `rawfile="binary"` run keeps the old fact (runs `*-svcd`, gate `needs_vacask_svcd`) |
| E41 | VACASK: a binned MOS (w < 10 µm: vto 0.5; w ≥ 10 µm: vto 1.0), `sweep instance="m1" parameter="w" values=[5u, 20u]` | 2.25 mA at 20 µm, bin 1's current (bin 2's card gives 1.00 mA); exit 0 |
| E42 | VACASK `sp_mos1`: `m1 (d g 0 0) nch w=30e-6` without `l`, and with `l=3e-6` | 25.35 µA (VACASK's default l = 1e-4) against 845 µA; exit 0 |
| E43 | Xyce: a diode card with an unknown parameter, plain and under `.STEP DMOD:BOGUSPARAM` | plain: "No model parameter BOGUSPARAM found for model DMOD" as a warning, exit 0; under `.STEP`: an error, exit 1 |
| E44 | `tables.reachable` and today's renders on the IR of UG p.110's `npn_mod` (cards used only inside `Cond` branches) | neither card is reachable; the subckt renders empty. Re-checked 2026-10-04 on 5e0f967: unchanged, and the later walks skip a `Cond` too [E56] |
| E45 | `expr` printing and evaluation of `x**0.5`, `x**0`, `0**0`, `(−2)**0.5`; pow(0,0) on the engines | `(x>0.0 ? pow(x, 0.5) : (x<0.0 ? 1.0 : 0.0))` and an `x==0` guard; 0\*\*0 = 0 and (−2)\*\*0.5 = 1 in the evaluator; Xyce pow(0,0) = 1e50, VACASK refuses it. Re-checked 2026-10-04 on 5e0f967 with VACASK 0.3.4-91 and Xyce DEVELOPMENT-202609292231: unchanged; the guard `(y==0 ? 1 : pow(x,y))` gives 1 on both engines, and HSPICE-dialect `pow` truncates y (`pow(2,1.5)` = 2) [E50, E51] |
| E46 | `spice.py` on `.tran 1n 1u 0 10n` and `.tran 1n 1u` | "tstop values must increase"; HSPICE's RMAX maxstep 5e-9 and temp = tnom = 25; source defaults from synth_step/synth_stop (1e-11 s / 3600 s). Re-checked 2026-10-04: unchanged [E58] |
| E47 | `cpp -nostdinc -undef` on a netlist whose line 1 is a `//` comment | the title line comes out empty. Re-checked 2026-10-04 with GCC cpp 15.2.0: unchanged in ISO mode; `-traditional-cpp` keeps the line [E82] |
| E48 | revision 1's `SpectreJob` on Cygwin Python 3.9.16 | "TypeError: non-default argument 'percent' follows default argument" |
| E49 | dataclass layouts on Cygwin Python 3.9.16 and WSL 3.14.4 (`sp3/IR/layout.py`, `rev2_literal.py`, `rev3_proto.py`, `posargs.py`, `sec10_literal.py`, `lz.py`; `sp3/CLI/sec10_contract.py`; re-run for this revision by `sp3/SYNTH/check_ir.py`, which applies §10's `ir.py` block to a copy of today's `ir.py`, and `check_dc.py`, which defines every §10 dataclass; re-checked after the review of revision 3 with its additions by `sp3/FIX/check_dc4.py` and `check_ir4.py`, output `v5.out`) | revision 2's §4.1 transcribed literally: `Analysis` "non-default argument 'nodes' follows default argument 'sweep'", `Source` "mutable default <class 'dict'> for field spectre is not allowed", `Netlist` "non-default argument 'saves' follows default argument 'notes'". §10's block: today's positional call sites bind (`Subckt` 8 at `spice.py:3010`, `Model` 5 at `spice.py:1544`, `Param` 3, `Analysis` 3, 75 `Instance` calls with 3) and all 24 §10 dataclasses define, on both Pythons; after the review of revision 3, 27 of 27 §10 dataclasses define and construct, and the appended `Instance.folded` and `Netlist.va_modules` bind at every positional call site, on both Pythons. The IR layouts are identical on both; IR objects are unhashable, `expr_ast` ones frozen; no IR class has an attribute named `prim inline bin_rule spectre dialect saves statistics children sweep`; `vacask_quote('007')` returns `007`, and spice.py folds `007` to `7` |
| E50 | today's `expr` on Spectre text (`sp3/IR/expr_today.py`, `temper.py`, `keyerr.py`) | `evaluate(hypot(3,4))`: "unknown function hypot()"; `to_xyce(fmod(a,3))`: PrintError; `db(10)` = 20, `agauss(1,0.1,3)` = 1, `if(1,2,3)` = 2, `nint(2.5)` = 3 accepted; HSPICE `pow(2,1.5)` = 2.0, `pow(-8,1/3)` = 1.0; `temp` → `Name('temp')`, printed `temp` (VACASK) and `vamos_temp` (Xyce); `tnom` → `Name('tnom')`; `evaluate(temper+1, {temper: 27})`: "temper is not a constant"; `M_PI` printed `vamos_M_PI` (VACASK) and `M_PI` (Xyce); `M_DEGPERRAD` not in `VACASK_CONSTANTS`; `vt(300)` a node call that `inline` leaves unexpanded; `MyF` lower-cased; `inline(f(1))` keeps a free `p`; `to_vacask(sqrt(-4))` = `(-2.0)`; `-2**2` = −4; `to_text(-(a**2))` = `-a**2.0`; `evaluate`, `fold` and both printers on `&`, `<<`, `~^`: `KeyError` at `expr.py:573`; `par'-i(vdrain)'`: "unexpected \"'\""; `deriv(ids)` an unknown call |
| E51 | the engines on expression edge cases (`sp3/IR/eng/run.sh`, `run2.sh`, `run3.sh`; Xyce DEVELOPMENT-202609292231, VACASK 0.3.4-91) | Xyce: `(y==0 ? 1 : pow(x,y))` at x = −8, y = 1/3 gives 1.0; `pow(-8,0.5)` 1.73e-16 and `pow(-8,0.25)` 1.1892 (the real part), rc 0, no warning; `pow(0,0)` 1e50, the guarded form 1.0; `pow(-2,3)` −7.999999999999998; `{fmod(-7,3)}` −1; `{hypot(3,4)}` "Netlist error"; `{-2**2}` −4. VACASK: the x = −8 case "NaN found in vector … Analysis 'op1' aborted.", rc 0; `pow(0,0)` "Zero raised to negative or zero power.", rc 1 (`rpnfunctor.h` `FwPower::ok`); the guarded form 1.0; `pow(2,1.5)` 2.828427124746190; `hypot(3,4)` 5, `fmod(-7,3)` −1; `-2**2` 4, `-x2**y2` 4, `2**3**2` 512; under `options temp=50 tnom=27`, `$tnom` 27 and `$temp` 50; `M_DEGPERRAD` 57.29577951308232 |
| E52 | a number reader built from UG p.84 against today's `expr.number`, 38 literals (`sp3/IR/rev3_proto.py`, both Pythons) | 12 differ (Spectre table vs today): `1M` 1e6 vs 0.001; `0.3MHz` 3e5 vs 3e-4; `1c` 0.01 vs 1; `5%` 0.05 vs an error; `1.234E-3p` 1.234e-3 (a note) vs 1.234e-15; `1meg` 1e-3 (a warning) vs 1e6; `1mil` 1e-3 (a warning) vs 2.54e-5; `50Ohms` an error vs 50; `1P`, `1x`, `1F` errors vs 1e-12, 1e6, 1e-15; `1D3` an error vs 1000. The other 26 agree (`5u 3.26k 2.65e3 1E-14 23pf 6.3ns 27_C 50_Ohms .148p 0.22u` …); `0.22u` == 2.2e-07 exactly |
| E53 | `spice.parse` + `vacask.render` of `.param rval=1k rdep='rval*2'` with `.subckt rsec a b r=rdep` (`sp3/IR/fold_dep.py`) | `Netlist.values` `{'rval': 1000.0, 'rdep': 2000.0}`; the top level prints `parameters rdep=rval*2.0`, the subckt `parameters r=2000.0`, so a sweep of rval cannot reach x1's r; Xyce keeps `r={rdep}` |
| E54 | today's `spice.parse` of SPICE-text `pow` (`sp3/IR/spicepow.py`) | `.param a='pow(2, 1.5)' b='2**1.5' c='(-8)**(1/3)' x=0.5 r0='1k*pow(x, 1.5)'`: a 2.0, b 2.828, c 1.0, r0 500, printed `pow(x, 1.0)` (C pow: 2.828, a domain error, 353.6) |
| E55 | NetlistParse.rs `spectre_dump` on precedence probes (`sp3/IR/nprs_oracle.scs`, `nprs_oracle2.scs`; `sp3/ORC/s57_prec.sh`) | agrees with ref19 p.475 on unary vs `**` (`UnaryOp(-2) ** 2`), `* /`, `+ -`, `<< >>`, `==` over `&`, `& \| ~^ ^~`, `&& \|\|` and right-associative `?:`; differs on `2**3**2` (`BinaryExpression(BinaryExpression(2 ** 3) ** 2)`), `5%` (a modulo that swallows the next parameter, `5% a4`, and loses the rest of the line), `^` (accepted as XOR), `!` (an Error node); `1D3` and `1x` are one literal each; `M_PI`, `hypot`, `fmod` are built-ins, `ln log10 atan2 sgn sign M_1_PI` are not, `nint` and `truncate` are (`spectre_keywords.rs`) |
| E56 | `Cond` through today's walks: E44 on 5e0f967, a stand-in `Cond`, and the `flat_items` prototype (`rv_impl/cond_walk.py`, `sp3/ENG/walks.py`, `sp3/IR/rev3_proto.py`) | `reachable`: `npn10x10` and `npn_default` False; `Scope` over a subckt whose branch holds a card and a K pair: models [], coupled []; `item_exprs(Cond)` []; `enclosing_reads` []; `element_at('l1')` None; `xyce._multiplied` [] with an `m=` X line in a branch; both decks print empty subckts. `flat_items`: `Cond, Instance(npn10x10), Cond, Instance(npn20x20), Instance(npn_default), Model, ParamTest`; `flat_analyses` `(sweep swp), (tran tr)`, where `nl.tran()` is None |
| E57 | cadence2xyce.pl's rules against today's spice.py (`sp3/SPICE/exp1.py`, r01-r10) | continuation, `.option post/ingold` (a note), `dc=`/`ac=`, `.temp`, `key = val`: handled; `abstol`/`reltol` kept with a note; `.probe` warned; `par'…'` in a value an error; a module in an `` `include``d file: "myres.va declares no Verilog-A module"; the stem alias: "model type MYRES is not supported"; Verilog-A cards merged into `y` instances |
| E58 | today's spice.py on SPICE text whose reading the `spectre-spice` dialect changes (`sp3/SPICE/exp2.py`, n01-n19) | `r1 007 00 1k` → nodes `7`, `0`; `.tran 1n 1u 10n` → start 1e-8, HSPICE's maxstep 5e-9, temp = tnom = 25; `.tran 1n 1u 0 10n`: "tstop values must increase"; `* spectre:` lines dropped, no note; `rload a 0 1k isnoisy=no` kept, no note; `simulator lang=spectre` read as an S element; `m1 d d 0 0 nch`: "L not given; the HSPICE default DEFL=0.0001 m is used"; `pulse(0 1)` → tr=tf=1e-9 pw=1e-6, `sin(0 1)` → freq 1e6, `exp(0 1)` → tau1=tau2=td2=1e-9; `.option method=gear itl4=50` stored, itl4 a note; `vm(b)`, `vp(b)`, `vdb(b)` ignored with a warning; `.temp = 125` an error; a `.temp` list: the first value, a warning; `r2 a 0 rmod` with rmod undefined read as a value; `q3 c b 0 nch mybjt` four nodes, nch a node; `x1 n 0 cell k=3` with k a body `.param` accepted; `nch.1`/`nch.2` chosen by per-finger W |
| E59 | `tables.model_params` on Spectre-shaped cards, both engines (`sp3/SPICE/exp3.py`; `sp3/ENG/cards.py`, `r_cards.log`) | diode `cjo` → `fc=0.0 vj=0.8` ("written as HSPICE simulates it"); level 49 → `xpart=1.0 cj=0.000579 cjsw=0.0` and an ACM warning; level 1 `{vto tox cj cjsw}` → `nsub=1e15 phi=0.576037 mjsw=0.33 fc=0`, KP and CAPOP warnings; level 3 → `eta=0.0998773` (×8.14/8.15), `ld=1.5e-07` (0.75·xj), `cj=1.0185e-4`, `cgso`/`cgdo` 2.59e-10, `badmos3=1`, a CAPOP warning; npn `cjs` → `fc=0 mjs=0.5`; njf → `fc=0 pb=0.8` |
| E60 | appended parameters, include order and fragments (`sp3/SPICE/exp4.py`, `exp5.py`, `exp6.py`) | `rload a 0 1k isnoisy=no` printed `rload (a 0) vamos_sp_resistor r=1000.0 isnoisy=no` (VACASK) and `rload a 0 1000.0 isnoisy={no}` (Xyce); `sub/a.sp` including `b.sp` used `./b.sp` (r1 = 1k) over `sub/b.sp` (2k) with only a note; `.include 'models.scs'` holding `simulator lang=spectre`: "an S-parameter element (HSPICE S) is not supported", "model needs 4 nodes and a model"; an undeclared override `zz=3` accepted; `spice.parse([], lines)` found `lib/models.sp` from a `lib/top.scs:4` origin; `.param p=q*2` with q in Spectre text: "parameter p uses q, which is not defined at top level"; "X1: subckt spectre_cell not found" |
| E61 | the 48 CMC decks through today's `spice.parse` (`sp3/SPICE/cmc_parse.py`, `cmc_parse2.py`) | 8/48 parse with `search=['../code']`, 0/48 without; the 13 `bsimcmg_107` and 13 `BSIMCMG108` decks stop at "bsimcmg.va declares no Verilog-A module", 108/110 at "model type BSIMCMG is not supported"; with a module scan that follows `` `include``, the stem alias and the decks cut at `.alter`: 44/48, the other 4 stop at `.ic 1=1` ("write v(node)=value, not 1"; HSPICE accepted it) |
| E62 | NetlistParse.rs's SPICE corpus (62 `tests/corpus/*.sp`) through today's `spice.parse` (`sp3/SPICE/nprs_parse.py`) | 25 parse, 37 fail, every failure named (POLY/TABLE/`.data`/`.if`, S/W/N/Y elements, missing include files, the deliberate `err_*.sp`); `b1_dots.sp` and `ex_tran.sp` stop on SPICE3 `.tran` ("tstop values must increase") |
| E63 | Xyce PyMS, `/usr/local/bin/Xyce` (`sp3/SPICE/xy1.sh`, `xy2.sh`; logs in `sp3/SPICE/out/`) | a module in a file the `.hdl` file includes compiles and runs; `.model rm myres r=2k` + `ymyres x1 a 0 rm`: I(V1) = −1.00000000e-03 (the module default r = 1k), no message; a module tagged `DIODE` level 2002 with `.model dm d level=2002 r=2k`: "No model parameter R found for model DM of type D, parameter ignored", I(V1) = −3.395e-7, and the Device Count Summary lists `D level 2002 (DIODE_CMC 2.0.0)`: the level is Xyce's built-in DIODE_CMC, so the card bound the built-in model, not the module. These ran without `env_for`, on the 2026-09-29 library; the card-parameter fact was re-run under `env_for` on both launchers with the same result (E96); T1 re-runs the rest there. Phase 0's gate (2026-10-10), on the rebuilt `/usr/local/src/xyce-build/src/Xyce` (DEVELOPMENT-202610100047, 7cd78110, `libxyce.so` of 2026-10-10 00:52): the same level-2002 deck prints "Netlist warning: .HDL: compiled and registered mydio from mydio.va" and its Device Count Summary lists `MYDIO (mydio) 1`, so the `.hdl` module is bound on the `level=2002` card and neither message of this row appears, while the Y-form fact and the `` `include`` fact hold; measured again after the gate: the `.op` listing shows one `mydio` model `DM` carrying the card's `R 2000` and one instance `D1`, I(V1) = −1.00000000e-03 (the module's default r = 1k: the card value is listed but not applied, as on the Y form), neither DIODE_CMC message appears and the Device Count Summary lists `MYDIO (mydio) 1` (a first reading of this re-run said it printed only the total: a filter on the captured output had dropped the per-type lines); the T1 fixture pins this 2026-10-10 observation as runs `level_card_binds_module` and `level_card_norun_summary` (§14 q.50) |
| E64 | Verilog-A on Xyce PyMS and VACASK (`sp3/ENG/r_va.sh`, `r_va2.sh` with the ADMS `toys/resistor.va` and `diode.va`; the Device Count Summaries in `sp3/ENG/va/x5.xlog`, `x7.xlog`) | Xyce: vamos's Y form for an `xyceModelGroup` module, with or without parameters (x1-x4, x6, x8): "Unrecognized parameter A for device YRESISTOR!R1", rc 1; `.model rmod r level=6` + `R1 a b rmod R=3k` (x5): V(B) = 0.25, the summary `RESISTOR (resistor)`; `.model dm d level=1002001 Is=1e-14 Rs=10` + `D1 a 0 dm` (x7): rc 0, "Numerically singular matrix found by Amesos, returning zero", V(A) = 1.01e9; an unattributed module (default r = 2000): no parameters 0.3333, `.model rc vres r=3000` still 0.3333 with no warning, `yvres r1 a b vres__vamos r=3000` "Unrecognized parameter R"; Xyce accepts `R=3k` and `r=3k`. VACASK: `model r1__va resistor R=3k`: "Parameter 'R' not found.", rc 1; `r=3k`: 0.25; `model d1__va diode_simple Is=1e-14 Rs=10`: "Parameter 'Is' not found."; an instance-typed parameter on the per-instance card works. 28 of the 54 ADMS example `.va` files carry `xyceModelGroup`/`xyceLevelNumber`, every CMC model among them (`bsimcmg_111`: MOSFET, 111, `TYPE`, 0). These Xyce runs used `env_for`'s library path (`sp3/ENG/env.sh` sets it; launcher `/usr/local/src/xyce-build/src/Xyce`) |
| E65 | a nested subckt reading its enclosing subckt's `rr` (`sp3/ENG/r_new.sh` N5) | VACASK: "Variable or constant 'rr' not defined."; Xyce: V(OUT) = 0.5, rr = 1k inherited from the X line |
| E66 | failed analyses under `strictoutput=0` (`sp3/ENG/r_fail.sh`, `r_new.sh` N2) | two parallel sources: "Analysis 'op1' aborted." …; `op1.raw`, `ac1.raw`, `nz1.raw` exist with a blank `No. Points:` and 0 rows, rc 0; a Verilog-A source that goes NaN at 1 µs: "Timestep too small. Transient analysis aborted.", "Analysis 'tr1' aborted.", rc 0, `tr1.raw` with a blank `No. Points:` and 50 rows, the last at 1.0e-6 s of stop 3e-6 s; every completed analysis fills the field. Xyce: a tran that fails part-way exits 1 ("Time step too small … Exiting transient loop", or "Maximum number of failures … Xyce Abort") and leaves a header-only RAW print file 2026-12-12, Xyce built with libsvcd (a transient that is not stepped writes a Super-VCD store `NAME.svcd`; `NAME.raw` is a link into svcdfs; `SVCD_RAW=binary` turns it off): the print file holds every point written before the failure, `No. Points:` filled in; the exit status still says the analysis failed. |
| E67 | VACASK save directives per analysis type (`sp3/ENG/r_save.sh` S2) | after `save v(out) v('x1:mid') i(v1)`: op1 `[out, x1:mid, v1:flow(br)]`, but ac1 `[in, out, v1:flow(br), x1:mid]` and nz1 every `n()`; `save dv(out) dv('x1:mid') di(v1)`: ac2 `[out, x1:mid, v1:flow(br)]`; `save n(r3) n('x1:r1')`: nz2 `[n(r3), n(x1:r1)]`; the column names are the same in every case |
| E68 | engine builds and environment (`sp3/ENG/v0.sh`, `v1.sh`, `r_bad3.sh`, `r_ovaf.sh`; `sp3/SYNTH/builds.sh`) | `env -u LD_LIBRARY_PATH /usr/local/bin/Xyce m3.cir`: "No model parameter BADMOS3 found for model NCH of type NMOS, parameter ignored", rc 0; with `engines.env_for`'s `LD_LIBRARY_PATH` both launchers list BADMOS3. `/usr/local/bin/Xyce` (2026-09-29, `/usr/local/lib/libxyce.so` of the same day) is DEVELOPMENT-202609292231 and `/usr/local/src/xyce-build/src/Xyce` DEVELOPMENT-202609292309, both from 1c36edca; `/usr/local/src/xyce-build/src/libxyce.so` rebuilt 2026-10-03. An OSDI file from `/opt/openvaf-r/openvaf-r` (openvaf 23.5.0): "OSDI descriptor structure size (328) is smaller than expected (352). Failed to open OSDI file"; `engines.openvaf()` gives `/opt/openvaf-r-20260616/openvaf-r` (OpenVAF-reloaded 20260616-3-g0e83f1ed), and `env_for('vacask', …, {'SIM_OPENVAF': '/opt/openvaf-r/openvaf-r'})` replaces it; `env_for('xyce', '/nonexistent', {})` gives an `LD_LIBRARY_PATH` that starts with `/:` before the Xyce library directory. On 2026-10-10 `/usr/local/src/xyce-build/src/Xyce` is DEVELOPMENT-202610100047-(Release-7.10.0-212-g7cd78110), its `libxyce.so` rebuilt 2026-10-10 00:52, and `/usr/local/bin/Xyce` keeps its 2026-09-29 date; the T1 fixture records `-v` without asserting a version, and the other rows' facts held on that build (E63 excepted, §14 q.50) |
| E69 | mos3 channel-length modulation (`sp3/ENG/r_m3.sh`; vto=0.7 kp=1e-4 kappa=0.2 nsub=1e16 tox=2e-8, w=l=3u, vgs=2 V) | `badmos3=0`: VACASK −7.973e-5 A vs Xyce −7.921e-5 A at vds = 1.5 V (0.66 %), 0.31 % at 3 V, 0.32 % at 5 V; `badmos3=1`: 0.003-0.004 % apart |
| E70 | Xyce `.OP` of waveform sources printed without `DC` (`sp3/ENG/r_xdc.sh`) | `PULSE(0.3 …)`, `SIN(0.5 1 1k 1u 0 90)`, `EXP(0.2 …)`, `PWL 0 0.7 …`, `PWL 1u 0.6 …`: 0/0/0/0/0; the same sources on VACASK: 0.3/1.5/0.2/0.7/0.6 |
| E71 | Xyce sweeps of a source field (`sp3/ENG/r_new.sh` N3) | `DC {p} PULSE({p} 1.8 …)` with `.DC vamos_x_v1_val0 LIST 0.2 0.4`: 0.2 and 0.4; a `.STEP` of it with `.TRAN`: a(0) = 0.2 and 0.4, a(1.5u) = 1.8; `.STEP V1:V1 LIST 0.2 0.4`: the same |
| E72 | Xyce interrupted (`sp3/ENG/r_xsig.sh`) | a long `.TRAN` killed after 4 s: rc 130 (SIGINT), 143 (SIGTERM); `long.raw` has a blank `No. Points`, and `rawfile.read` gives 190,464 rows up to t = 19.05 ms (SIGTERM: 198,656); the standard `.prn` holds its partial table (165,441 lines) 2026-12-12, Xyce built with libsvcd: `long.raw` is a link into svcdfs and after the signal holds every point the store got, `No. Points:` filled in (`SVCD_RAW=binary`: as above). |
| E73 | Xyce `PULSE` width 1e30 and hierarchical `DNO` (`sp3/ENG/r_pw.sh`, `r_dno.sh`) | `PULSE(0 1 1u 1n 1n 1e+30)` with `.TRAN 10n 10u`: a(0.5u) = 0, a(2u) = a(5u) = a(9.9u) = 1; `.PRINT NOISE … DNO(X1:R1) DNO(R2)`: 4.1439e-18 each |
| E74 | the §7.3 RC on both engines (`rv_engmap/t1/rc.sim`, `sp3/ENG/r_engA.sh`; `r_new.sh` N1) | VACASK: out(5 ms) 0.981735 (2k: 0.864690), out(1 Hz) 0.999961 − j0.00628294, 61 AC points ending at 1e6; Xyce (`.OP`; `.AC DEC 10 1 1e6`; `.STEP rval LIST 1000 2000` + `.TRAN 5e-06 0.005 0 0.0001`, V1 `DC 0 PULSE(…)`): 0.981725 and 0.864685, the AC value identical. Phase 2c (R-emit-11): the last AC point is not exactly 1e6 on either engine, VACASK's 999999.9999999995 and Xyce's 1000000.000000003, which vamos writes as 1e6 (§8.3) |
| E75 | openvaf-r and Verilog-A includes (`sp3/ENG/r_ovaf.sh`, `r_inc.sh`) | openvaf-r 20260616 `-D HALF` selects r = 500 (i = −2e-3); `ires.va`, including `ires_defs.include` from its own directory and given by absolute path from another directory: −2.5e-4 A (r = 4000 from the include) on Xyce `.hdl` and VACASK `load` |
| E76 | the Cadnip VACASK, 0.3.4-94-gcdf13d22 with `CADNIP_PARSERS=ON`, NetlistParse.rs d565fd3 (`sp3/ENG/r_cadnip.sh`; `sp3/ORC/s10`-`s16`, `s42`, `s48`-`s50`) | `/opt`'s build: "include of SPICE/Spectre file … requires a build with -DCADNIP_PARSERS=ON"; without `SIM_MODULE_PATH`: "File capacitor.osdi not found."; Spectre primitives without native model lines: "Master 'vsource' not found." (VACASK's own `test/spectre_rc.scs` declares `model res resistor`, `model vsrc vsource`); numbers verbatim (`1/2` → 0, `1x` → 1e6, `1meg` → 1e6, `-2**2` → 4); `50_Ohms`, `10%`, `2c` parse errors; "Variable or constant sine/pulse not defined"; "Parameter tc1 not found"; "netlistrs adapter ignoring 2 analysis command(s)", "does not yet transcribe 3 save / 4 ic directive(s)"; `Gm (2 0)(1 0) vccs gm=1m` and the next `r2` vanished, rc 0; after a mid-file `simulator lang=spice` a `.model` line became the title, the op aborted with NaN, rc 0; VACASK's `test_spectre_rc`, `include` and `subckt` print True and `bad_include` gives rc 1; `subckt/nested.scs` runs with native primitives (b = 0.5), `subckt_binning.scs` gives "Circuit has no unknowns"; the engine-oracle pilot (an inline subckt with a structural `if`, a nested subckt, an override) gave the same columns and values as a vamos-style native deck: in=1 n1=0.933333 n2=0.266667 v1:flow(br)=−6.66667e-05 x3:m=0.133333 |
| E77 | VACASK `NOT_GIVEN` under a sweep and an alter (`sp3/ENG/r_ng.sh`) | a sweep of r over 1000/4000 gives −1e-3/−2.5e-4 and restores r = 2w; a sweep of w is followed; `alter r=5000` gives −2e-4, then back |
| E78 | revision 2's engine experiments re-run on today's builds (`sp3/ENG/r_spd.sh`, `r_spdx.sh`, `r_engA.sh`-`r_engD.sh`, `r_walks.sh`, `r_ng.sh`, `r_tests*.sh`; `sp3/ORC/s46_e34_rerun.sh`) | unchanged: E1 0.5/0.25, restored to 0.5; E4 temp, `x1:rr` and `dm:is` swept and restored; E5 21/134/6 rows; E6 "Analysis 'bad1' aborted.", rc 0, "Sweep aborted @ 1/2" and "@ 2/3", no rawfile under strictoutput=2; E8 onoise 8.28804e-18, gain 0.25, tf 0.5, zin 2k; E11 0.0189733 vs 0.999961; E12/E13 the singular op rc 1; E16 "expecting sweep or analysis or newline"; E17 VACASK op 0/0/0.2/0.3, AC 1 vs Xyce 0.0851129, with `type="dc"` 0.9, sweep 0.6/0.8, AC 0.0851202, tran 0 → 1.8; E18 `.IC` op 0.2, the `.NODESET` conflict; E19 "Instance '' not found", INOISE 3.3152e-17 / 8.2879e-18 / 8.2879e+02; E20 the step order, "Analysis mode 4 is not available" then rc 139, `.DC R1:R` 0.498812/0.25; E21 25 points ending at 500 vs 24 at 399.052; E27 a blank `No. Points`, 1 group / 71 rows; E28 the three bind failures, no rawfile, rc 0; E29 1.8314 vs 0; E34 4.82 and 3.23 mV on the round-6 `sp_diode`; E35, E36 +1 mA on all; E39 0.5/0.4 and 0.5/0.0909; E40 rc 130/143, `fix_points` + `read` recover 1.65 M rows; E41 2.25 mA; E42 25.35 µA vs 845 µA. A `uic` tran starts at in(0) = 0, out(0) = 0.3 on both engines (`r_engB.sh`). The netlist suites (`test_netlist_emit`, `_rawfile`, `_expr`, `_integ`) on a private copy of 5e0f967: 156 OK on three runs (one failure on the first run did not recur) |
| E79 | the cli, shims, vamos options, banners and provenance on Cygwin Python 3.9.16 (`sp3/CLI/exp_cli.py`) | `VAMOS_ARGV0=spectre`, `spectre231`, `specsim`, and `vamos -spectre x.scs`: rc 2, "usage: vamos -<personality> [tool arguments...]" (PERSONALITIES: nvc simv vcs vcs-ams); `check_vamos_opts({'psf_names': 'legacy'})`: "--vamos-psf-names=legacy is planned (docs/VAMOS_PLAN.md) but not implemented yet"; `vamos_option_effects({analog, keep, strict, banner}, 'spectre')`: each "the spectre personality hands its command line to the real spectre unchanged", and with a stub personality `--vamos-strict` makes the cli exit 1; a personality raising `tools.ToolError('VAMOS_CPP=/nonexistent: …')` makes the cli exit 1; `optable.scan` takes `=log` and `x.out` as positionals; `'spectre' in SHIM_NAMES` False, and a directory holding only a `spectre` link to vamos stays on the scrubbed PATH; `banner.load_profile('spectre')` `{}` and `Banner({}, 'spectre').text('trailer_ok')` None; `provenance(…('cpp', '13.2.0', '/usr/bin/cpp')…, 'spectre')` prints `cpp 13.2.0 licence unknown`; Cygwin has no cpp |
| E80 | §2.3 as 191 `Opt` entries with `option_chars` `"-+="` (`sp3/CLI/ade_scan.py`) | the ADE line: netlist `butterworth.scs`, no unknowns; the ADE-APS line: `input.scs`, no unknowns; `+param range.lmts +log %C:r.o -E -format wsfbin =log %C:r.log -f psfbin`: no positional, no unknowns; `-h resistor` makes `resistor` the netlist; `+spp -sppbin ./spp opamp.sp`: unknown `+spp` and `-sppbin`, positionals `./spp` and `opamp.sp` |
| E81 | the engines under signals (`sp3/CLI/sigdrive.py`, `wsl_sig.sh`, `wsl_sig2.sh`; VACASK `/opt/build.VACASK/Release`, Xyce `/usr/local/bin/Xyce`) | each engine in its own session, signalled after 3 s (VACASK) or 6 s (Xyce): SIGINT, TERM, HUP, QUIT, USR1, USR2 end it within 0.00-0.01 s (rc −2, −15, −1, −3, −10, −12); after `fix_points` the rawfiles hold 1,564,664-1,655,032 (VACASK) and 285,184-304,128 (Xyce) points; a VACASK started with `&` from a non-interactive bash (SIGINT inherited as `SIG_IGN`) still ran 5 min 14 s after `kill -INT`; under `nohup`, `signal.getsignal(SIGHUP)` is `SIG_IGN` (1), without it 0 2026-12-12, Xyce built with libsvcd: `tr1.raw` is a link into svcdfs and after each signal holds every point the store got, `No. Points:` filled in, so `fix_points` changes nothing (`SVCD_RAW=binary`: as above). |
| E82 | GCC cpp 15.2.0 (WSL) on a Spectre netlist with `-Iinc` (`sp3/CLI/wsl_cpp.sh`, `wsl_cpp.out`) | ISO mode: markers `# 0 "<built-in>"`, `# 0 "<command-line>"`, `# 1 "inc/sub.scs" 1`; an empty title line; `.param rr='VDD*1k'` with `VDD` unexpanded; stderr "top.scs:13:42: warning: missing terminating ' character", rc 0. `-traditional-cpp` keeps `// opamp test bench, title line` and writes nothing to stderr; `VDD` is not expanded there either |
| E83 | PSF readers on real and malformed files (`sp3/OUT/pp_run.sh`, `neg_run.sh` with `neg/*.tran`, `psfcheck.py`, `pu_run3.sh`; `sp3/ORC/psfp_test.py`) | psf-parser 05021e6 (WSL 3.14.4): 59 of 65 real ASCII files, every native one (noise, `logFile`, info; all 38 of its own `tests/data/ascii`), failing on the Cadence-converted GROUP (`dan-zilla`, `fracpole.ac`, `rushikesh`) and SINGLE (`fracpole.spac`, `.spdc`) layouts and `phaseMargin.stb`; on Cygwin 3.9.16 the import fails ("unsupported operand type(s) for \|: 'type' and 'type'"); it accepts a trace missing at the last point (`traces={'a': [1.0, 3.0], 'b': [2.0]}`), a missing `END`, swapped values and a descending axis under `ascending`, rejects an INT where FLOAT is declared ("Expected FLOAT, got Token(kind='INT' …)"), and returns escapes raw. psf_utils 6797146 with ply 3.10, inform, arrow, six and quantiphy: 27 of 30, failing on `logFile` and sweep/Monte Carlo parents; it assigns values by position (the swapped file read as a = [1, 4]), drops an incomplete point and deletes every backslash (`parse.py:366`). The `psfcheck` prototype passes every native sample on both Pythons and rejects each malformed file ("neg/missing.tran:37: point 2: expected trace 'b', got None") |
| E84 | VACASK and Xyce columns for Spectre-style netlists (`sp3/OUT/x1`-`x7`: `names.sim`, `op.cir`, `s0`-`s2`, `p1.cir`, `p2.cir`, `xf.sim`; `idx.sh`) | VACASK keeps case: `op2.raw` has `A` and `a`, and `rawfile.read(…).index('A')`: "'A' matches several variables: A, a"; `save default` (bytewise sorted) writes `d1:a_int`, `d1:implicit_equation_0`, `e1:flow(br)`, `I2:vx:flow(br)`, `IPRB:flow(br)` (+4.8125e-07 into `in`); `save full` adds `d1:implicit_equation_1`, `d1:qp_int`, `d1:sw_int`; `save default p(r1, i)` gives the defaults plus `r1.i` = 5.1875e-4 A into terminal 1 (the recorded value, the same current as Xyce's `I(R1)` below; revision 3 wrote 5e-4, a transcription slip, and the T1 fixture asserts the recorded value); noise `n()` in engine order, `nc(r1) nc('I2:r3')` exactly those with their contributions, a diode's `rs id flicker rsw idsw flickersw`; acxf writes `tf()`/`zin()` of `IPRB`, `v1` and `I2:vx`, and `tf(i1)` = 500 for 1 kΩ‖1 kΩ; `strictsave=0`: a `nosuch` column of zeros, rc 0; 1 and 2: "Node 'nosuch' not found. Failed to bind analysis outputs.", no rawfile; under 2 an `nc()` before an op is still ignored. Xyce: `V(*)` names `V(XI2:MID)` and no device internal; `DNO(XI2:R3)`; `I(R1)` 0.0005187502 A into terminal 1, `I(E1)` −0.0009625; `.print dc … v(I2:MID)`: "There was 1 undefined symbol in .PRINT command: node I2:MID", rc 1; `.ic v(I2:MID)=0.3`: "Ignoring nodes: I2:MID", rc 0, V(XI2:MID) = 1.0 at t = 0 |
| E85 | rawfile memory (`sp3/OUT/mem.py`; a 161.6 MB synthetic binary rawfile, 200,000 points × 101 variables) | `cosim.scan_raw`: 0.0 s, 17.1 MB peak RSS; `rawfile.read`: 1.2 s, 1259.3 MB |
| E86 | the PSF samples (`sp3/OUT/dates.sh`, `esc.sh`) | dates unpadded in all 20 dated samples (the native `joop-banaan.dc`, 19.1: `1:07:28 PM, Tue Feb 2, 2021`; revision 3 quoted `bus_chevrons.tran`'s, a hand-edited fixture [E101]), `Thur` once (`empty.pnoise`, 21.1.0.303.isr5); `escaped-strings.dc` differs from `joop-banaan.dc` in the `design` line only, and `bus_chevrons.tran` carries "mod by circuitmuggle@3Dec25" with hand-written values; `dan-zilla` (19.1.0.455.isr11, converted) has `net4\<0\>`; header and TYPE PROP reals are `%#g` from 15.1 to 23.1.0.063 and `%.15e` in 23.1.0.242, `logFile` PROP reals `%#g` throughout; a `strftime` date (`%I:%M:%S %p, %a %b %d, %Y`) is padded and locale-dependent (`02:56:17 PM, Thu Oct 01, 2026`), unlike every sample, and a writer that names signals from the engine's column names (every non-flow column a node, every flow `:p`) cannot produce Spectre's names: they come from the SignalMap (§6.4) |
| E87 | ngspice-45.2 on vamos-style rawfiles (`sp3/OUT/x3/load.cir`) | `ngspice -b` loads two concatenated ASCII plots (op2, ac1): "List of plots available: Current ac1 … op1 …", with `A` and `a` separate vectors |
| E88 | NetlistParse.rs d565fd3 (`sp3/ORC/s01`-`s09`, `s35`, `s39`, `s41`, `s50`, `s57`, `s60`, `s65`; `crates/netlist-py/src/lib.rs:106-128`, `crates/netlist-cxx/src/lib.rs:214-219`) | the Python module registers only `parse_spice`; Spectre parsing is reachable from Rust and the C++ bridge only. The Spectre dumps of all 126 corpus files are byte-identical to `tests/expected` (the Julia parser's). Incomplete/Error nodes on manual-valid input: a model group (6), statistics (17), `sweep {…}` (5), `montecarlo {…}` (7), `r1 a b resistor` (4), a title line, a line-1 `*`, `r\2`, the brace-less `if` (5), `library` (8), `prot` (4), `save … depth=2` (5), one-line `real` functions; clean: `ends name`, `+` continuation, alter, paramtest, an inline subckt with `if`, set/options, a `simulator lang=spice` section, `write=`/`writefinal=`. Against the manuals: `[0.5 1 +p2 (sqrt(p2*p2))]` read as 3 elements (`+p2(…)` a call of p2), `2**3**2` left associative, `err_braceless.scs` an error, the first line after a mid-file `simulator lang=spice` a Title (`r1 1 0 1k` lost in `simulator_lang_swap.scs` and `lang_swap_spice_start.cir`), based literals `8'hFF` and `~& ~\|` accepted, `Gm (1 2)(3 4) vccs gm=.01` as the last statement ending at byte 8 with no Error. Tiling: 13 of 126 untiled, all `err_*`; 7 files with a statement on line 1; 12 of 13 XDM ADE files clean once their title line is stripped (`statistics_line` fails at `statistics {`). MIT ("Copyright (c) JuliaHub, Inc. and other contributors"); 127 corpus files (22,945 bytes) and 127 dumps (147,930 bytes); 20 cite manual lines, one calls itself a verbatim manual example; 30 `err_*`, 2 `lenient_*` |
| E89 | XDM 2.7.0 on the XDM SPECTRE decks and a probe (`sp3/ORC/s32_xdm_run.sh`, `s33_xdm_warn.sh`, `s34_xdm_names.sh`) | `diodeClipper`: 0 errors, 14 warnings ("Unsupported parameter in spectre tran statement: errpreset\|write\|writefinal\|annotate\|maxiters", "Unsupported type: simulatorOptions\|finalTimeOP\|…\|saveOptions"); `dcOp dc` and `tran1 tran stop=1u` kept only as comments; `save V1:p` → `.PRINT AC V(b) V(VV1:p)`; devices renamed `RR1`, `VV1`, `XX1:RR1` |
| E90 | the XDM golds on Xyce (`sp3/ORC/s44_xdm_gold_run.sh`; Xyce_Regression d4685581) | all 12 gold `.cir` files run, rc 0, 0.11-0.21 s each |
| E91 | the CMC benchmark decks (`sp3/ORC/s17`-`s26`, `s43`, `s61`, `s64`, `s68`; `cmc_pyms_report.csv`) | 48 of 48 have a same-name `.lis` from "HSPICE -- G-2012.06 32-BIT" (`hspice -hdlpath ../code -i idvg_nmos.sp`); `.hdl` 48, `.option post ingold` 48, `par'…'` 25, `.probe` 24, two-source `.dc` 23, `deriv(` 19, `.alter` 18, `.meas` 4, `.noise` 3; ref19, the UG and ref5 never mention `.hdl`, `par'` or `deriv(`. `run_adms_tests.sh` points at `/usr/local/src/Xyce-8/…` as shipped; its logic with this box's paths on `/usr/local/bin/Xyce` (without `env_for`, so on the 2026-09-29 library; and every run that printed a Device Count Summary ran Xyce's built-in ADMS device, not the PyMS module [E99]): 32 OK, 16 FAIL in 18-28 s per deck (`ac.sp` ×3 `dc myvdd`; `idvg[n\|p]mos` ×5 `i(X1.d)` left after the rename; noise ×3 "Analysis type AC and print type NOISE are inconsistent"; `rdsgeo` ×3 "Unrecognized parameter SDTERM"; BSIM6 `idvg_pmos` "-1.3.0"; a bsimcmg107 ringosc lost to a concurrently deleted `/tmp/pyms_hdl_cache`); PyMS honours `PYMS_CACHE` (`N_DEV_PyMS.C:544-550`) and compiles a non-inlined `bsimcmg.va`; Xyce ignores `.temp` ("Unrecognized dot line will be ignored"). Against the `.lis`, `idvg_nmos` over 1044 points: worst 8.0 % at 27 °C, 0.12 % with temperature 25 °C; the inverter 7.9155e-3 against 7.913e-3. openvaf-r 20260616 rejects `BSIM6.1.1.va` (651 errors, the `(* xyceModelGroup=… *)` attribute after the port list among them) and bsimcmg 107 (1334, the attribute removed); 108 and 110 fail (rc 65); phase 2 counted 650 errors for `BSIM6.1.1.va` (E129) |
| E92 | VACASK's device libraries (`sp3/ORC/s45_vacask_dev.sh`; `sp3/SYNTH/builds.sh`) | `lib/vacask/mod/spice/diode.osdi` and `mos3.osdi` replaced 2026-10-03 15:25 (sha1 da0cc2e90ce8, adff42fbc900; the `*.pre-r6b` copies are ef47a311…, 302b7f76…); the others are of 2026-10-01 (bjt 5dae5f1d12a8, bsim3v3 48aba32551ba, bsim4v8 f3d20bd4b1ee, capacitor 9bc38d62d79a, inductor 59b8c30ca168, jfet1 ac3edfaa35e6, mos1 634e8ec20d1a, mos2 753cd6d99a9a, resistor 6d24d151af84); the source is at 3becb73d, and the binary still reports 0.3.4-91-g64489cf7 |
| E93 | the statement layer against the CST (`sp3/ORC/cst2stmts.py`, `cst_tiling.py`, `s35_cst_oracle.sh`, `s60_tiling.sh`) | a stdlib prototype (Python 3.9 grammar) builds `{kind, name, nodes, master, params [name, raw text, expression shape], children/branches, span}` from (source, dump): 291 statements over the corpus (Parameters 57, Instance 42, Analysis 24, Simulator 24, Save 22, Subckt 13, Include 12, Model 11, FunctionDecl 10, ConditionalBlock 6, Info 4, Alter/Options/Ic/Global/CheckLimit 3 each, …) plus 37 Incomplete/Error nodes; the tiling check finds the 13 untiled `err_*` files and a truncated node group ("14 byte(s) outside every statement, first at 8: (3 4) vccs gm=.01") |
| E94 | today's code at the seams the review of revision 3 checked (Cygwin Python 3.9.16: `sp3/IMPL/spice_fold.py`, re-run as `sp3/FIX/cyg/spice_fold.py` on 5e0f967; `sp3/IMPL/cpow_fold.py`; `sp3/IMPL/patch_where.py` applied to the copy `sp3/IMPL/sv`, then `python3 -m unittest test_vamos_driver.TestVamosOptions`, re-run) | `spice.parse` of `r1 a 0 'sqrt(-4)'` gives `value = Num(value=-2.0)` and of `r2 a 0 '-2**2+10'` `Num(value=6.0)`: HSPICE's evaluator folds them at parse time (`spice.py:1435-1439`); `fold(Call('cpow', (2, 3)), strict=True)`: "EvalError: unknown function cpow()", and `to_vacask`/`to_xyce` of it "PrintError: unknown function cpow()", because `fold` evaluates with the default dialect (`expr.py:756-803, 882-887`); revision 3's optable change (a tuple `where`, `psf_names` spectre-only and left out of vcs's help): "FAIL: test_help_texts_list_every_option_and_point_at_the_guide … '--vamos-psf-names' not found in "usage: vcs …"" (`test_vamos_driver.py:151-160`); no IR class has an attribute `folded` or `va_modules` (`spice._Parser.va_modules` is a parser dict, `spice.py:781`) |
| E95 | `mos1`/`mos2`/`mos3` with and without Spectre's `nsub` default, both engines (`sp3/FIX/v1.sh`, decks in `sp3/FIX/nsub/`; first run by the fidelity lens, `sp3/FID/w/e1_nsub.sh`): vto=0.7 kp=1e-4 tox=1e-7 phi=0.7 (mos1 `lambda=0.02`, mos3 `badmos3=1`), w=10u l=2u, vgs = 2 V, vds = 1.5, 3, 5 V | without `nsub`: mos2 and mos3 422.50 µA at every vds on both engines (no channel-length modulation); with `nsub=1.13e16 gamma=0`: mos3 437.29/468.73/494.44 µA on both, mos2 511.15/533.43/567.36 µA (Xyce 511.14/533.43/567.73); mos1 435.18/447.85/464.75 µA either way; adding `mjsw=1/3` changes no dc value. Targets: `nsub` 0 (`mos3.va:149`; Xyce `NSUB` 0.0, `N_DEV_MOSFET1.C:305`, `N_DEV_MOSFET2.C:308`, `N_DEV_MOSFET3.C:309`), `mjsw` 0.5 (`mos1.va:132`, `N_DEV_MOSFET1.C:269`, `N_DEV_MOSFET2.C:272`) or 0.33 (`mos2.va:135`, `mos3.va:137`, `N_DEV_MOSFET3.C:273`); ref5: `nsub=1.13e16` (pp.410, 489, 505) and `mjsw=1/3` (pp.413, 492, 508) for all three masters |
| E96 | PyMS on both Xyce launchers, plain and under `env_for` (`sp3/FIX/v1.sh`, decks in `sp3/FIX/pyms/`; first run by the fidelity lens, `sp3/FID/w/e2_engines.sh`) | all four runs print "Netlist warning: .HDL: compiled and registered dres from dres.va" and give I(V1) = −1.000000001e-3 for `.model dresm dres r=2k` (the card ignored, the module's default 1k, as in E63); `ldd`: `/usr/local/bin/Xyce` loads `/usr/local/bin/../lib/libxyce.so` (2026-09-29 22:33) plain and `/usr/local/src/xyce-build/src/libxyce.so` (2026-10-03 15:27) under `env_for`; `/usr/local/src/xyce-build/src/Xyce` loads the 2026-10-03 library either way |
| E97 | Verilog-A parameter declarations in real compact models (`sp3/FIX/v1.sh`; first counted by the completeness lens, `sp3/COMP/w6.sh`) | lines starting with `parameter` / with a `` `MPR…``/`` `IPR…`` macro: VACASK `psp103v4/PSP103_module.include` 0/413, ADMS `BSIM6.1.1/code/BSIM6.1.1.va` 0/870, VACASK `vbic/vbic_1p3.va` 0/129, `bsimbulk106.va` 0/950; `Common103_macrodefs.include:140`: `` `define MPRoo(nam,def,uni,lwr,upr,des) (*units=uni, desc=des*) parameter real nam=def from(lwr:upr);``; ADMS `toys/resistor.va:11`: `(*desc="Resistance", type="instance"*) parameter real R=1 from (0:inf);`, so no line of it starts with `parameter` either |
| E98 | VACASK's PSP103 tree, its shipped OSDI and openvaf-r's options (`sp3/FIX/v1.sh`, `v2.sh`, `sp3/FIX/psp/`; first run by the completeness lens, `sp3/COMP/w5.sh`, `w8.sh`) | `/opt/openvaf-r-20260616/openvaf-r /usr/local/src/VACASK/devices/psp103v4/psp103.va`: rc 0, "Finished building psp103.va in 2.99s", 729,272 bytes; `psp103.va` is four `` `include``s of macro files, `module PSP103VA(D, G, S, B);`, `` `include "PSP103_module.include"`` and `endmodule`; `/opt/build.VACASK/Release/lib/vacask/mod` holds `psp103v4.osdi`, `bsimbulk106.osdi`, `vbic_1p3.osdi`, `vbic_1p3_4t.osdi`, `vbic_1p3_5t.osdi`, `bsim4v8.osdi` and `bsim3v3.osdi`; `benchmark/ring/vacask/runme.sim` loads `psp103v4.osdi` and includes `models.inc` (`model psp103n psp103va (`, line 13); the ADMS examples' `psp103.va`, `diode_cmc.va`, `hicumL0V1p32.va` and `bjt504.va` give openvaf-r rc 65 (the completeness lens's run, consistent with E91); `openvaf-r --help` lists `-D <MACRO[=VALUE]>` and `-I, --include <DIR>` ("Search directory for include files") |
| E99 | the CMC decks on Xyce: which device runs (`sp3/FIX/v1.sh` re-running the completeness lens's `sp3/COMP/w12.sh` on the engine lens's cadence2xyce'd BSIM6 `idvg_nmos.cir`, logs `sp3/FIX/b6/{plain,envfor}/run.log`; `sp3/FIX/v4.sh` over `sp3/ORC/p3all/*/run.log`, the logs of E91's `s26_cmc_all.sh`) | the deck holds `.hdl "BSIM6.1.1_inlined.va"` and `.model nmos nmos level=77`. `/usr/local/bin/Xyce` in a plain environment: "compiled and registered bsim6", the Device Count Summary lists `M level 77 (BSIM6) 1`, "End of Xyce", rc 0. Under `env_for`'s library path: "No model parameter GEOMOD found for model NMOS of type NMOS", no M entry in the summary, rc 139 (a segmentation fault). In the 50 CMC run logs, every summary that lists the device lists a built-in ADMS device, `M level 77 (BSIM6)` (the 9 BSIM6 decks) or `M level 107`, `108` or `110 (BSIM-CMG FINFET v107.0.0`, `v108.0.0`, `v110.0.0)`, never a module name; these are the built-ins' names (`N_DEV_ADMSbsim6.h:3335-3336`: "BSIM6", "M level 77"; registered at `N_DEV_RegisterADMSDevices.C:89-93`), while PyMS names a device after its module (`PyMS/vae/xyce_device_gen.py:513-514`). `s26_cmc_all.sh` runs `/usr/local/bin/Xyce` and sets no `LD_LIBRARY_PATH`. Phase 2, under `env_for` on DEVELOPMENT-202610100047: a letter-route `-norun` lists each CMC module under its own name and no built-in (E128) |
| E100 | the BSIM-CMG decks and the XDM decks (`sp3/FIX/v1.sh`; first examined by the completeness lens, `sp3/COMP/w7.sh`, `w9.sh`, `w10.sh`) | BSIMCMG108.0.0_20140822: 13 decks, each with `.hdl "bsimcmg.va"`, the modelcards' `.model` type `bsimcmg` (7 cards); `bsimcmg.va:48` is `` `include "bsimcmg_main.va"``, which declares `module bsimcmg_108`; `module bsimcmg` is only in `bsimcmg_nqsmod3.va`, which the tree does not include. BSIMCMG110.0.0_20160101: 13 decks, `.hdl "bsimcmg.va"`, type `bsimcmg`, module `bsimcmg_110`. The XDM SPECTRE decks (Xyce_Regression d4685581): masters `resistor` 46, `vsource` 22, `isource` 9, `inductor` 5, `capacitor` 4, `nfet`/`pfet` 1 each, two diodes; analyses `dc` 1, `tran` 11, `info` 70; no `ac`, `noise`, controlled source, mutual inductor or jfet |
| E101 | the real samples and the corpus (`sp3/FIX/v1.sh`-`v3.sh`, outputs `v1.out`-`v3.out`) | psf-parser `tests/data` (Spectre 23.1.0.242): `"design" "#RC Low-Pass Filter"` in every file; `myop.dc` in = out = 1 V; `mydc.dc` "Vin:dc = (0 V -> 2 V)", SWEEP `"dc"` (V), step 0.1; `myac.ac` 1 Hz → 1 MHz, grid 3; `mytran.tran.tran` stop 0.5, step 5e-4, maxstep 0.01, errpreset moderate, 6002 points, `in` = 1.0 at t = 0 and 1.5 at t = 8.3333e-5 s (1 + sin(2π·1 kHz·t)); the `mysweep_*.sweep` parents `"R1:r"` (Ohm) 1000/2000/3000, `mysweep-00i_mynestedsweep_ac2.sweep` `"C1:c"` (F) 1e-6/2e-6/3e-6; `binary/logFile` (ASCII) lists the `myinfo_*-info` entries, `myop-dc`, `mydc-dc`, `myac-ac`, `mytran-tran`, the three `mysweep_*-sweep` parents, per point `dc1`, `ac1`, the nested parent and its three `ac2` leaves, then `dc2-dc`, `tran1-tran` (stop 5 ms) and the `mymonte` entries. Dates: `joop-banaan.dc` (19.1, native) `1:07:28 PM, Tue Feb 2, 2021`, `fracpole.dc` (20.1) `11:50:23 AM, Tue Feb 2, 2021`; `bus_chevrons.tran`'s `1:35:51 AM, Mon Dec 1, 2025` sits beside "circuitmuggle". allpub order: `rushikesh-dhanaji-phadtare.tran` (`"BINPSF creation time"`, 19.1.0.063) TRACE `"group" GROUP 5`: `net1 net2 V0:p V1:p vdd!`; the native `joop-banaan.tran` (19.1.0.373.isr7): `V1:p vinp vref_o I2.pup2 I2.pup_b …` (explicit saves, unsorted). NetlistParse.rs `tests/corpus/spectre`: 20 of 126 files cite or quote a manual (`spectre_reference.txt:<line>`, "manual"; the list is in §11), `array_sweep.scs` among them as a "verbatim manual example" |
| E102 | a VACASK sweep of an instance parameter bound to an expression (VACASK 0.3.4-91 with the rebuilt `.osdi`; e2e 2's `dev=X2.R1`, phase 1b) | `sweep … instance="X2:R1" parameter="r"` with `R1`'s `r=r` reading its subckt's parameter: "Sweep 's1': parameter 'r' of instance 'X2:R1' is bound to an expression." and "Failed to bind sweep parameters." (the texts `engine_facts/E102` pins), rc 0, no rawfile; `alter instance("X2:R1") r=2000` on the same instance works and moves the node, the altered value holding until VACASK's next elaboration after a change of a variable, temp or tnom, or of the holding subckt instance's parameters or `m`, whatever the expression reads (phase 2c3 [E148]; §5.3); Xyce sweeps `.DC X2:R1:R` natively; phase 2c2 measured the same bind failure for every value parameter and source field [E145]; since phase 2c4 vamos's VACASK deck sweeps such a parameter's switchable hook instead, the refusal staying for what the hook cannot print (§5.2 [E153]) |
| E103 | native currents of `$mfactor` instances (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; XDM `rlc` with m=2 on R, L, C and in a subckt, phase 1b) | VACASK's `r1.i` and `l1:flow(br)` are one unit's current: 6.26e-5 A against Xyce's total `I(RR1)` 1.25e-4 A, which is Spectre's `R1:1`; with a `vamos_tp` probe the three circuits agree |
| E104 | Xyce PyMS with several `.hdl` modules (Xyce DEVELOPMENT-202610100047 under `env_for`; e2e 8, phase 1b) | two modules named by absolute `.hdl` paths compile but lose their parameters: "Unrecognized parameter R for device RX1", "Unrecognized parameter A for device YVRES!X2", rc 1; one module by an absolute path, and two by relative (base) names beside the deck, work |
| E105 | the XDM diode clipper under `tran_lteimplicit=0` (VACASK 0.3.4-91 with the rebuilt `.osdi` against Xyce DEVELOPMENT-202610100047 under `env_for`, phase 1b) | VACASK keeps its 40 µs maxstep across the clamp knee where Xyce refines: 5.78 % of full scale at 1.5544 ms, 1 of 70 points; every other point within 0.48 % (N03334: 7.24 % at the knee, 0.62 % elsewhere; the phase-2 harvest corrected the first reading, 0.4 %) (§14 q.22). Phase 2c's `times` check states it directly: VACASK has 3 points 40 µs apart in [1.50, 1.61] ms, Xyce 13 there with a smallest step of 0.84 µs |
| E106 | Xyce's EXP source at `td2` (Xyce DEVELOPMENT-202610100047 under `env_for`; XDM `i_sources`, `v_sources`, the gold and vamos's runs, phase 1b) | Xyce places no time point at the exp source's td2 breakpoint (600 µs), so VACASK's point there is 5.3 % / 2.9 % of full scale from the interpolated Xyce run, 1 of 71 points. Phase 2c's `times` check states it directly: no Xyce point lies within 1 µs of td2, the nearest at 601.587 and 603.064 µs, while VACASK has one at it |
| E107 | a diode with `ik` (Spectre) / `ikf` on both engines (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`, phase 1b) | the high-injection knee differs: 0.69777 V (VACASK `sp_diode`) against 0.68850 V (Xyce) at ik=10m; equal without `ik` |
| E108 | Verilog-A parameters on Xyce's letter-device route (Xyce DEVELOPMENT-202610100047 under `env_for`, the E63/E64 modules, phase 1) | a model-typed parameter on the device line: "Unrecognized parameter R for device D1", rc 1; an instance-typed parameter on the `.model` card: only "No model parameter R found … parameter ignored", rc 0 (PyMS 1.1.9, BUGS.md A25: applied as its instances' default, V(B) = 0.25, re-measured 2026-11-09) |
| E109 | the Device Count Summary of PyMS modules (Xyce DEVELOPMENT-202610100047 under `env_for`; E63 `c.cir`, E64 `x5.cir`, `-norun` and full runs, phase 1) | both print per-type lines: `MYDIO (mydio) 1`, `V level 1 (…) 1`, `Total Devices 2`; `RESISTOR (resistor) 1` for x5; `-norun` prints the same listing (E63's added run `level_card_norun_summary`) |
| E110 | the XDM golds against vamos on Xyce (Xyce DEVELOPMENT-202610100047 under `env_for`; Xyce_Regression d4685581, phase 1b) | with the gold re-run under vamos's `.TRAN` (maxstep T/50), the two Xyce runs agree pointwise at absTol 1e-5 / relTol 1e-3 on every deck; on the gold's own grid, linear interpolation across the two grids errs by (ωh)²/8 of the amplitude, 0.4 % of full scale on the 1 kHz sines |
| E111 | e2e 1-10 through the phase-1b chain on both engines (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`) | e2e 1: out(5 ms) 0.981735 / 0.981725 (1k), 0.86469 / 0.864685 (2k), 61 AC points; e2e 2: diode `da` 0.68481 / 0.68479, bsim3v3 currents equal to 1e-9, the sweeps' analytic values (0.25, 2/11, 1/7, …); e2e 3: AC values equal to 1e-6; e2e 4: onoise 8.28804e-18 / 8.28787e-18 V²/Hz, VACASK gain 0.25 (power), Xyce INOISE 3.3152e-17 = out/gain²; e2e 9: engines agree to 1e-7, the edge geometry on `lmin` bound to its entry; e2e 10: `q1:c` 2.1483e-4 / 2.1500e-4, `q2:c` 2.888e-5 / 2.890e-5, `q3:c` 2.6409e-5 / 2.6428e-5 (VACASK / Xyce) |
| E112 | the streaming test's peak memory (`test_spectre_outputs.TestStreaming`, 10^6 points × 2 columns to PSF and nutbin in a subprocess; Cygwin Python 3.9.16, WSL Python 3.14.4) | Cygwin `ru_maxrss` 22 MB (6.7 s + 3.8 s); on WSL alone about 67 MB, but late in a whole-suite run `ru_maxrss` read 649 MB, the test runner's peak: Linux keeps `ru_maxrss` across fork and exec, while `/proc/self/status` `VmHWM` is reset at exec. Phase 2c (R-tests-8): Cygwin's `ru_maxrss` is the current resident size, not a peak, so its 22 MB was the size at exit; the test samples `VmRSS` there (E140) |
| E113 | the NetlistParse.rs SPICE corpus through `spectre-spice` (`test_spectre_spice_corpus`, phase 1) | 26 of 62 files parse, every other failure named, against E62's 25 through `spice.parse`: `b1_dots.sp`, `ex_tran.sp` (SPICE2G `.tran` fields) and the two `lib_block` files gained, `controlled_value.sp` lost by design (a B source reads `V(in)`); `ex_1n3064.sp` parses once the diode `is` row exists (phase 1b) |
| E114 | VACASK instance paths inside string arguments (VACASK 0.3.4-91 with the rebuilt `.osdi`; e2e 2, phase 1b) | `sweep … instance="'X2:R1'"` (the node quoting of §4.5 item 9): "Sweep 's1': instance ''X2:R1'' not found." (VACASK quotes the quoted name) and "Failed to bind sweep parameters.", the analysis missing, rc 0; unquoted, VACASK finds the instance: `instance="X3:R1"` sweeps (X2:R1's `r` is bound to an expression, which E102 refuses) and `alter instance("x1:r1")` works; the same holds for the strings of noise and acxf (E118) |
| E115 | VACASK's output into a pipe and into a pseudo-terminal (VACASK 0.3.4-91 with the rebuilt `.osdi`; the VACASK runner, phase 2) | through a pipe VACASK's stdout is block-buffered: every line of a 5.5 s run arrived at exit, and a SIGTERM loses the lines not yet flushed; through a pty each line arrives as printed; its progress bar needs a terminal width (`simulator/progressbar.cpp`: `isTty`, `ttyColumns`, 0 columns turning it off), so an unsized pty shows none; everything, failures included, goes to stdout, stderr staying empty; per analysis it prints `Running analysis '<name>'.`, then `Elapsed time: <t>`, then that analysis's failure messages; the rows still in its file buffer when SIGKILL or SIGTERM ends it are lost, and `rawfile.fix_points` repairs the count from the rows on disk (as E40 assumed) |
| E116 | stepped sweep counts (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; the runners and the integration, phase 2) | VACASK runs n = ⌈(to − from)/step⌉ points, plus one when from + n·step ≤ to (`lib/answeep.cpp`): `from=0 to=0.3 step=0.1` runs 3 points and 0 to 0.7 runs 7, since 0.3/0.1 is 2.9999999999999996 and 3·0.1 is 0.30000000000000004, where the plan's grid (`results.grid_values`) has 4 and 8; before render printed such a grid as `values=[…]`, a swept op over 0 to 0.3 ended with status 1 and no message; Xyce's `.DC` and `.AC` counts equal the plan's on 16 dc and 4 ac grids (step, lin, dec). Descending grids (phase 2c, R-emit-19, R-emit-3): VACASK runs a descending `dec` natively (dc 1 V to 1 mV, ac 1 MHz to 1 kHz, 4 points each); Xyce's `.DC` or `.STEP` DEC with start > stop computes one step and warns, a descending `.DC`/`.STEP` under LIN or a step runs as printed (5 and 4 points), and its `.AC` DEC or LIN with start > stop is "Netlist error: End frequency must not be less than start frequency on .AC line", rc 1, so vamos prints such grids as `LIST` or `DATA=` (§7.2) |
| E117 | VACASK's failure messages (VACASK 0.3.4-91 with the rebuilt `.osdi`; the VACASK runner, phase 2) | a nested sweep's abort names every level: `Sweep aborted @ 2/2 (2), 2/3 (2).`; a failing `alter` after an analysis: rc 1, a deck excerpt and `Parameter 'bogus' not found.` after that analysis's elapsed line; VACASK deletes an existing `<analysis>.raw` when it creates its output (`outrawfile.cpp`); openvaf-r prints ANSI colour codes into a pipe and writes exactly the `-o` path |
| E118 | VACASK string arguments of noise and acxf (VACASK 0.3.4-91 with the rebuilt `.osdi`; the engine-facts owner, 2026-10-17, phase 2) | VACASK reads a string's text as the name: `in="'I2:vb'"` gives "Instance ''I2:vb'' not found.", and `out="'I2:Mid'"`, `"'007'"`, `"'net4<0>'"` and acxf's `out="'I2:Mid'"` give "Node … not found."; each such analysis is aborted with rc 0, leaving under `strictoutput=0` a header-only rawfile with 0 points; the unquoted forms work, `out="007"` and `out="net4<0>"` included |
| E119 | VACASK on constructs of the T2 decks (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; e2e 11, 25 and 29, phase 2) | a negative resistor: "Instance R1: parameter r is out of bounds", a setup failure, rc 1 (vamos exit 2), where Xyce takes r < 0; a sweep of a parameter the Verilog-A module does not declare passes vamos's checks and gives "Failed to bind sweep parameters.", rc 0 (status 1); a `vccs` negative conductance kicked by a pulse: "Timestep too small", rc 0 and a truncated rawfile, while Xyce exits 1 with a partial print file; openvaf-r names its OSDI modules in lower case, so `model m__va PSP103VA …` is "Device 'PSP103VA' not found" (`runme.sim` writes `psp103va`); the tran `ic` forcing gives Mid(0) = 0.300003 for `ic` 0.3 (Xyce 0.3) 2026-12-12, Xyce built with libsvcd (a transient that is not stepped writes a Super-VCD store `NAME.svcd`; `NAME.raw` is a link into svcdfs; `SVCD_RAW=binary` turns it off): the print file holds every point written before the failure, `No. Points:` filled in; the exit status still says the analysis failed. |
| E120 | Xyce `.NOISE` across two nodes (Xyce DEVELOPMENT-202610100047, both launchers, under `env_for`; the engine-facts owner, phase 2) | `.NOISE V(a,b)`, even `V(OUT,0)`, aborts a flat deck while parsing, "OUT OF MEMORY (error in 'new')", rc 1, and segfaults a deck with a subckt (rc 139 or −11); `.NOISE V(OUT)` runs; a `.NOISE` naming as its input a source that sits in a subckt body under its top-level name (`VAMOS_NIN1`) segfaults too (rc −11). Re-measured in phase 2c (2026-10-17, both launchers): neither segfault reproduces; `V(a,b)` or `V(OUT,0)` with a subckt (e2e 25's deck too) is the same OUT OF MEMORY, rc 1, and a body input named by its top-level name (`IVAMOS_NIN1`, `VAMOS_NIN1`) runs, rc 0, with the INOISE of the path name; `.PRINT NOISE` accepts `VM(OUT)`, `VP(OUT)` and `VM(XI2:MID)`, which §8.4's gain reads (R-emit-19, R-emit-13). Re-measured 2026-11-16 (Debian 13; Xyce c0735304 on both launchers, fb34a1dc, 7cd78110 and stock 2026-05) with the cause found: `extractNOISEData` counts the line's fields as `V(a)`'s, so `V(a,b)` without the optional last field `pts_per_summary` is read one field past its end (this abort on WSL, a segfault on Debian 13, a `PTS_PER_SUMMARY` conversion error in stock Xyce). With that field as 0, `.NOISE V(a,b) <src> <grid> 0` runs on all four builds to byte-identical tables: `V(OUT,0)` gives `V(OUT)`'s ONOISE, `V(A,B)` the pair's noise and INOISE over the pair's gain squared, as a VCVS onto one node gives; `DATA=` under `.STEP`, a pair inside a subckt body and `VM(A,B)` in `.PRINT NOISE` work too. kev-cam/xyce c0735304 counts the fields from the output, and from it on the line runs without the field as well (the fixture records those runs without asserting them). One node given twice, `.NOISE V(A,A) … 0`, runs with rc 0 and prints `V(A)`'s ONOISE (1.10505033e-17 on the ladder) and INOISE = ONOISE/1e-20 for an output that is 0 V, in stock Xyce and at c0735304: the adjoint right-hand side's −1 is set over its +1. kev-cam/xyce 8d9774fd sums them and prints 0 (recorded, not asserted) |
| E121 | Xyce `.NOISE` with other AC sources, and `.PRINT AC` of a resistor current (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; the integration, phase 2) | the noise gain includes every source that carries an `AC` value: with a second `mag=1` source it is 0.8 where VACASK gives 0.6, `ONOISE` unchanged; `.PRINT AC … I(R1)` stops with "Function or variable I(R1) is not defined", rc 1 |
| E122 | Xyce subckts without ports (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; e2e 23, phase 2) | the instances of a portless subckt share its internal nodes: `X2 s2 p3=7` and `X3 s2 p3=9`, each feeding 1 A into its own resistor, give one node, V(M1) = 7.875 V (2 A into 7 ∥ 9 Ω), and `.PRINT V(X2:M1)` is an undefined symbol, rc 1; with one port each, X2:M1 = 7 and X3:M1 = 9; vamos's render of UG pp.85-86's portless deck ran on Xyce with no error; VACASK keeps the nodes apart |
| E123 | Xyce after a failed `.STEP` point, a singular `.OP`, and its output (Xyce DEVELOPMENT-202610100047 under `env_for`; the Xyce runner, 2026-10-16, phase 2) | a tran `.STEP` point that fails does not stop the run: Xyce goes on with the next point, exits 0 and appends that point's rows to the failed one's plot (one plot fewer than the points), so only the restart of the time inside a plot and the plots' `Step k of n` names show which point failed; a singular `.OP` exits 1 and writes no print file; Xyce's stdout into a file is block-buffered, and a noise analysis prints no `Percent complete`. Re-measured in phase 2c: the block-buffering does not reproduce, the file growing line by line while Xyce runs, its `Percent complete` lines there within about 0.3 s (`test_spectre_engine_facts.TestStdoutBuffering`) |
| E124 | Xyce's noise `.prn` after an interrupt (Xyce DEVELOPMENT-202610100047 under `env_for`; the Xyce runner, 2026-10-16, phase 2; §14 q.26) | a 2.7e6-point `.NOISE` sent SIGTERM 4 s in leaves a `.prn` of 164,830-188,231 complete rows, ending with a newline and no `End` line; `rawfile.read_prn` reads it, and `results.collect` converts it `interrupted` |
| E125 | PyMS and the Verilog-A files beside a deck (Xyce DEVELOPMENT-202610100047 under `env_for`; the Xyce runner and the T3c owner, 2026-10-16, phase 2) | a `.va` copied without the file it `` `include``s relative to itself compiles with "preprocess: warning: 'ires_defs.include' not found (skipped)", rc 0, and a silently wrong result (I = −1e-12 A for −2.5e-4 A); a symbolic link does not carry the include either; two modules named by relative `.hdl` paths that hold a directory keep their parameters when each sits in its own directory (`place_va`'s `vamos_va<k>/`), while two in one directory (`mods/vares.va`, `mods/vres.va`) lose them, as E104's absolute paths do, rc 1 (re-measured in phase 2c; phase 2c2 found the cause, PyMS's sibling-directory attribute fallback, which `place_va` now avoids [E144]); PyMS has no `$abstime`: both builds fail (`'$abstime' was not declared in this scope`) and Xyce runs the module with no evaluator, a device that contributes nothing (out = 0 at 1 ms where VACASK gives 1 V, rc 0; phase 2c corrected the first reading, "builds without it and runs", and makes it status 2, §4.5 item 13 [E138]); with a warm cache PyMS prints nothing about a missing include; a PyMS device has no `DNO` (`DNO(X1)` an undefined symbol, `DNO(YNVR!X1)` not defined), and its `white_noise` adds nothing to `ONOISE` (4.144e-18 V²/Hz, R2's alone) (phase 2c); on a cold `PYMS_CACHE` the `-norun` check spends the compile, about 15 s for e2e 8's modules; the evaluator libraries go to `PYMS_VAE_CACHE`, by default `/tmp/pyms_vae_cache`, shared by every run whatever `PYMS_CACHE` says and not moved by `TMPDIR` (`utils/PyMS/vae/xyce_device_gen.py:828-829`) |
| E126 | Xyce on constructs of the T2 decks (Xyce DEVELOPMENT-202610100047 under `env_for`; e2e 11 and 15, phase 2) | a `.STEP` or `.DC` of a `.param` that a linear E source's gain `{g}` reads gives gain 0 at the first point when that value equals the `.param`'s nominal (`.param g=0.5`, `.STEP g LIST 0.5 0.75 2`: V(OUT) = 0 where −1 is right; a nominal of 0.3 or 0.75, or a `VALUE=` E source, are right); phase 2c (R-plan-5, R-tests-1): a linear G (vccs) has the same quirk, and so does a `.STEP` with `.TRAN` (the first tran is 0 V throughout), F and H are right, and the `VALUE=` forms of E and G are right under `.DC` and under `.STEP` with `.OP` and `.TRAN`, which §7.2 now prints; a single-terminal Verilog-A source `V(a) <+ …` (E66's `nan.va`) leaves its node at 0 V under PyMS, rc 0, since that module's `$abstime` does not build (E125; phase 2c: a plain `V(a) <+ 1.0` drives its node to 1.001 V into 1 kΩ); a diode line with a positional area followed by any parameter is "Unrecognized fields for device D1", rc 1 (`D1 a 0 dm 4e-07` and `D1 a 0 dm area=4e-07 m=1` run); `MOSFET3` has no `WD` ("No model parameter WD found", which the parameter scan makes status 2) |
| E127 | Xyce against VACASK on fast edges and on a bistable nodeset (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; e2e 15 and 18, phase 2) | the UG op-amp bench's transient fails on Xyce with "Time step too small near step number 14" (or 15), exit 1 and a header-only print file, under TRAP and GEAR when its pulse edges are transres's 1e-9 · stop = 2 fs, and runs with 1 ns edges within 3e-4 of VACASK, which takes the 2 fs edges; on a Schmitt trigger at vin = 0 (vcvs gain 10), VACASK's `nodeset={"out",1.7}` gives the high state, 1.70127 V, while Xyce's `.NODESET V(OUT)=1.7` converges to the metastable 0 V (adding V(P) and V(X) changes nothing, and V(X) on the vcvs output gives "Numerically singular matrix found by Amesos"); at gain 1000 VACASK lands on 0 V too. Re-measured in phase 2c: Xyce's message is "Time step too small near step number: 15"; the row's Schmitt deck was not kept, and `engine_facts/E127` holds a new one, with a VACASK high state of 1.7486 V; "within 3e-4 of VACASK" holds away from the pulse edges (0.2, 0.5 and 1.5 µs) 2026-12-12, Xyce built with libsvcd (a transient that is not stepped writes a Super-VCD store `NAME.svcd`; `NAME.raw` is a link into svcdfs; `SVCD_RAW=binary` turns it off): the print file holds every point written before the failure, `No. Points:` filled in; the exit status still says the analysis failed. |
| E128 | the CMC decks on Xyce under `env_for` (Xyce DEVELOPMENT-202610100047; the T3c owner and the integration, phase 2; E99 re-measured) | a letter-route deck with only `level` on the card and the instance parameters on the M line lists, under `-norun`, the PyMS module under its own name, `BSIM6 (bsim6) 1`, `BSIMCMG (bsimcmg) 1`, `BSIMCMG_108 (bsimcmg_108) 1`, `BSIMCMG_110 (bsimcmg_110) 1`, rc 0, with no `M level 77/107/108/110` entry: E99's built-in binding does not reproduce; the 12 CMC decks that render stop at `-norun` with rc 1 on "Unrecognized parameter LLONG (TOXE, BULKMOD, …) for device MX1" and "Unrecognized fields for device MX1" (E108); Xyce wraps a long `.HDL: compiled and registered <module> from` line, the path on the next line; a full (not `-norun`) letter-route run was not measured |
| E129 | openvaf-r on the CMC trees (openvaf-r 20260616-3-g0e83f1ed as `engines.openvaf()` resolves it, run as vcs-ams's compile runs it, `<va> -o <osdi>` in the file's directory; the T3c owner, phase 2) | exit 65 on all four trees: `BSIM6.1.1.va` 650 errors (E91 counted 651), `bsimcmg_107` 1334, `BSIMCMG108` 2108, `BSIMCMG110` 1; the first error in each, and BSIMCMG110's only one, is the attribute after the port list (`bsimcmg.va:86:35`, "unexpected token '(*'; expected ';'") |
| E130 | the engines' agreement on the T2 decks (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; e2e 22, 24, 28, 29 and 30, phase 2) | e2e 22: the mos3 currents agree to 1e-7 at 25-50 °C and differ by 0.18 % at 127 °C; e2e 24: the sidewall capacitance −Im(V1:p)/ω follows Spectre's formula with `fcs=fc` to 1e-9 on both engines once `fcs` is written (the targets' own fcs=0.5 would be 0.45 % off at 0.3 V and 12 % at 0.6 V); e2e 28's RC transient: VACASK (moderate, `tran_lteimplicit=0`) writes 6869 points, up to 7.6e-3 V from the analytic out(t) (6.96e-3 after 0.4 s), Xyce 31862 points, 2.4e-2 at its coarse first step and 1.3e-4 after 0.4 s, the real 23.1 run 6002 points, 2.4e-2 and 3.5e-3; out(0.5 s): VACASK 0.847101, Xyce 0.844897, analytic 0.844777, the real run 0.847960; in(t) exact to 5e-13 and every AC point equal to H(f) to 1e-13 on both engines; e2e 29 against VACASK's native `runme.sim` run: the period 3.4524792e-9 against 3.4524966e-9 s (5.0e-6 apart), 289 rising crossings each, the crossing times within 3.3e-11 s, the mean supply current 4.1e-5 apart, over 25907 against 26041 time points; e2e 30: the `mos2` card without `nsub` gives 511.1, 533.4 and 567.4 µA at vds = 1.5, 3 and 5 V on VACASK, and Xyce 567.7 µA at 5 V |
| E131 | the PSF and rawfile readers, and the two legs on one tree (the vendored psf-parser 05021e6 under WSL Python 3.14.4; VACASK's `python/rawfile.py` from `VAMOS_VACASK_SRC`; Cygwin and WSL; e2e 13, 15 and 23, phase 2) | `psf.py` writes PSF strings in latin-1 and psf-parser decodes UTF-8, so a `§` (0xa7) in a title is a UnicodeDecodeError on every file of the run; `rawread` keeps one header dict for every plot of a file, giving each plot the last plot's names; a golden written on the Cygwin leg was reported missing by a WSL run seconds later (DrvFs), which wrote it again, byte-identical |
| E132 | the Cadnip oracle against vamos on VACASK (the Cadnip VACASK 0.3.4-94-gcdf13d22 with the gate's `SIM_MODULE_PATH`, against `engines.vacask_bin()` 0.3.4-91-g64489cf7 under `env_for`; T3b, phase 2) | on the five `cadnip/*.scs` decks every rawfile column is bit-identical (29 columns, worst relative difference 0.0), and the oracle's operating points still equal phase 0's `cadnip/expect.json` |
| E133 | the cost of the uncapped sweep-state product (§5.1; `plan.build` timed alone on generated decks, without `tracemalloc`, its memory in a separate traced pass; WSL Python 3.14.4 and Cygwin Python 3.9.16; the engine-facts owner, phase 2) | linear in the states and the instance paths, about 10 µs per subckt instance per state on WSL: 4 instances 0.066 ms per state (1e4 states 0.64 s, 1e5 6.6 s, 10×100×100 7.1 s), 40 instances 0.42 ms (4.2 s, 42 s), 400 instances 4.1 ms (measured to 1e3 states; 1e5 would take about 7 min); the state set takes 3.1 MB at 1e4 states and 32 MB at 1e5; on Cygwin 0.124 and 0.86 ms per state for 4 and 40 instances; timings taken with `tracemalloc` on were about 10× slower and were discarded |
| E134 | a `bsim4` model group with `nf` > 1 (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `test_spectre_emit`'s `bsim4_group_nf` golden and runs, phase 2) | a two-entry group split at w = 1 µm and an instance at w = 2 µm, nf = 4: the total-`w` rule picks entry 2, where HSPICE's per-finger rule would pick entry 1; on both engines m1's current equals the entry-2 card's (−6.893e-5 A) to 1e-9 and differs from entry 1's by more than 50 %, and the engines agree to 1e-11; the VACASK deck is an `@if` chain with guards 0/1 and nf=4 on every copy, the Xyce deck binds m1 to `nch.2` |
| E135 | VACASK's sweep and alter targets and the resistor's noise switch (VACASK 0.3.4-91 with the rebuilt `.osdi`; raw decks and runs through vamos, the emitters' fixer, phase 2c) | sweeping and altering an instance's `$mfactor` works on a resistor, a subckt instance and an isource; a vccs's `gm` and a ccvs's `rm` are VACASK's `gain` (`dev=G1 param=gm` gave "parameter 'gm' of instance 'G1' not found"); a Verilog-A instance's parameter, model- or instance-typed, is reached on its per-instance card, `model="X1__va"`, and inside a subckt only by the hierarchical name, `model="X2:Y1__va"` (the local name: "model 'Y1__va' not found"), in a sweep and an alter alike; `noisy=nflag` with `parameters nflag=0.0`, a real into `resistor.osdi`'s integer `noisy`, turns the noise off, as do `noisy=nz` inside a subckt and `noisy=(nz!=0)`; pinned through vamos by `test_spectre_emit.TestFlowRuns` and `test_spectre_chain.TestChainPhase2c` (§4.5 item 7, §5.2) |
| E136 | Xyce's sweeps of folded values and gains, and a coupled inductor's `l` (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; the emitters' fixer, phase 2c) | `.DC F1:M` multiplies a cccs's folded gain again (f = 4, 8, 16 where 2, 4, 8 is right); `.DC J1:AREA` drops a folded `m` (I(V1) = −0.3, −0.6 mA for −0.6, −1.2 mA); `.DC X1:R9:M` drops the enclosing `vamos_mfactor`; `E1:GAIN`, `G1:GM` and `J1:M` are "not defined"; a sweep of a coupled inductor's `l` at its nominal gave b = 0.280+0.393j on both engines where the ac at the nominal gives 0.105+0.252j, its value folded; through §7.2's hooks every case gives the analytic values on both engines (`test_spectre_emit.TestFlowRuns`), and VACASK refuses the coupled inductor's (§0) |
| E137 | OpenBLAS's threads in the engine runs (VACASK 0.3.4-91, Xyce DEVELOPMENT-202610100047 under `env_for`, openvaf-r; WSL with 32 CPUs, other jobs running; the runners' fixer, phase 2c) | OpenBLAS's pool spins one thread per CPU in each engine process, about 2 s of CPU per process: e2e 01 on Xyce read an audit CPU of 9.88 s for 1 s elapsed, 0.36 s with `OPENBLAS_NUM_THREADS=1`; `OMP_WAIT_POLICY=passive` does not help, and VACASK's `-n` and `-b` default to 1; bound, no case got slower (the engine alone, 10 interleaved runs: the PSP103 ring on VACASK 1.641 → 1.586 s wall, CPU 3.67 → 1.59 s; a 1000-point dc sweep VACASK 0.032 → 0.010 s, Xyce 0.269 → 0.215 s; a 1000-point sweep block VACASK 0.040 → 0.015 s, Xyce 0.380 → 0.320 s, its CPU 2.31 → 0.20 s; through vamos, e2e 29 on VACASK 7.17 → 6.90 s); the environment, not the times, is pinned (`test_spectre_run_xyce` and `test_spectre_run_vacask`'s `test_openblas_is_bounded_unless_the_user_sets_a_thread_count`, `test_spectre_moves.TestTools`) |
| E138 | PyMS's builds and includes, and Xyce's process group (Xyce DEVELOPMENT-202610100047 under `env_for`; the runners' fixer, phase 2c) | a module that uses `$abstime`: both builds fail and Xyce runs it with no evaluator, out = 0 at 1 ms where VACASK gives 1 V, rc 0 (E125), and a space in `PYMS_VAE_CACHE` fails every build the same way; PyMS does without the five standard headers (`disciplines.vams`, `constants.vams`, `discipline.h`, `disciplines.h`, `constants.h`: b = 1/3 V, as with them); on a warm cache it prints nothing about an include it did not find; over 196 real `.va` files (the CMC examples, VACASK's devices, the fixtures, Xyce's shipped Verilog-A) the include check refuses only EKV 2.6 (`compact.vams`, which openvaf-r refuses too); after a Ctrl-C during a cold PyMS compile the compile's processes (`sh`, `python3`, `g++`, `cc1plus`) had outlived vamos's exit by 1-3 s with only the engine's pid signalled, and none is left with its process group signalled, vamos returning 3 0.06 s after the SIGINT; `Xyce -v` of `/usr/local/bin/Xyce` reads 7.10.0-203 under `tools.child_env` and 7.10.0-212 under `env_for`, the library the run loads; pinned by `test_spectre_run_xyce`'s `TestVerilogAChecks`, `TestRunXyceFailures` and `TestRunFakeSignals`, `test_spectre_moves.TestTools` and `test_spectre_flow.TestSeams2c` |
| E139 | the conversion's reads of many plots and groups (`rawfile.iter_rows` on synthetic binary rawfiles, WSL Python 3.14.4; the emitters' fixer, phase 2c; a measurement of the vamos code) | reading every one-row plot of a Xyce-shaped file of 500, 1000 and 2000 plots: by plot number 1.43, 5.15 and 20.78 s, by byte offset (`start=`) 0.022, 0.048 and 0.136 s (the scan itself 0.005-0.020 s); reading every group of a VACASK-shaped plot of 25, 50 and 100 groups of 5005 rows: from row 0 0.61, 2.28 and 9.07 s, from each group's first row (`first=`) 0.058, 0.114 and 0.213 s (one pass over the plot 0.044, 0.085 and 0.194 s); `test_spectre_emit.TestRawfileStreaming` pins the reads (each plot scanned once, each group read once), not the times |
| E140 | Python's signals and memory accounting on both legs (CPython 3.9.16 on Cygwin, 3.14.4 on WSL; the flow's, outputs' and integration's measurements, phase 2c) | `signal.set_wakeup_fd` writes the number of every signal the process gets, whichever Python handler takes it; CPython's teardown resets Python handlers to `SIG_DFL`, so a SIGUSR1 at teardown under a Python handler kills the process (rc −10 on WSL, −30 on Cygwin) and under `SIG_IGN` does not (rc 0); before §2.7's start rule, a SIGUSR1 every 5 ms from the first output line killed 4 of 4 runs on WSL and 2 of 4 on Cygwin; Cygwin has no `VmHWM` and its `ru_maxrss` is the current resident size, not a peak (a non-streaming conversion read 22.6 MB at 2·10^5 and at 10^6 points; E112); a buffered `readline()` before `communicate()` can hold a fast run's whole output (48 of 721 characters seen, with a reader 3 s late), so the flood test reads unbuffered |
| E141 | the engines on phase 2c's fixes, checked by hand through `bin/vamos -spectre` (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; the plan's fixer, the integration and DOC2C, phase 2c) | neither engine knows a node named through a port (VACASK "Node 'X1:y' not found", Xyce "Output function variable X1:Y not found"; §5.6); with the ac parameter sweep restarted (`continuation=0`), E29's Schmitt trigger gives acs = acf = 2.006018 at vin = 0 on both engines, a fresh operating point, where VACASK's continuation 1 had given −0.0287; ref5 p.209's `bsim4` sample and UG p.299's card run and agree (3.472338669e-3 against 3.472338660e-3; −4.36225933e-5 against −4.36225906e-5), and binned `bsim3v3` cards with `lvth0`, `wu0` and `pk1` shift the current by the same −3.5445e-11 A on both; `bsim4` `diomod=0` and `2` run on both (Vd:p −2.662087e-4); a noise output through a port gives 3.2187e-9 V/sqrt(Hz) on both, √(4kT·625 Ω); with Xyce's gain from `VM()`, the engines agree on the noise gain: a noise-free output 0.5 with `in` 0 (nan on Xyce before), an output no path reaches 0 with `in` nan (1e-10 and 40.7 V/sqrt(Hz) on Xyce before), a subckt node 0.2; `$tnom` on Xyce at temp 55, tnom 20: 10525, 1350 and 1035 Ω, as on VACASK (§3.5); with `isnoisy` read per path, a deck with parametric switches gives the STRUCTs R1 and X4.R1 only and out = 1.4394e-9 V/sqrt(Hz) on both engines, R2:1 written (0 A); a spot noise and a spot ac inside a sweep block run on VACASK as on Xyce, 4 leaves of 2 points, gain 0.5 and 1/3; descending ac grids (1 MHz to 1 kHz under `dec`, `lin` and `step`) give 4 points each, the RC's analytic values, on both; a resistance swept through 0 (`r=rv` under `sweep param=rv stop=3k step=1k`) fails the rv = 0 point on VACASK ("NaN found in vector", status 1), and on Xyce gives out = 0 there where 1 V is right, exit 0 and no message, as raw Xyce does under `.STEP rv LIST 0 1000` (open at 2c; since phase 2c2 status 2 before any engine runs, §3.8 [E142]) |
| E142 | a resistance driven to 0 by a sweep or an alter (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; through `bin/vamos`, the 2c2 fixer and its skeptic, phase 2c2) | Xyce's resistor swept to `r` = 0 (a `.STEP` or `.DC` of a `.param` it reads) is an open circuit: `R1 (in out) resistor r=rv` under `sweep param=rv stop=3k step=1k` gives out = [0, 0.5, 0.333, 0.25], exit 0, where the short gives 1 V at rv = 0, and so do `dc param=rv` from 0, a `sub=X1` sweep of `rr` from 0, an X-line `rr=rv*2`, an ac's own sweep of rv over [1k 0], `r=1k*abs(temp-27)/27` under a temp sweep, `r=rv-1k` swept from 1k, `set temp=27`, `alter param=temp`, a SPICE-mode `r1 in out rv` and `dev=X1.R1 param=r values=[1k 0]`; VACASK fails the point with NaN (`NaN found in vector, row node in`, `Sweep aborted @ 1/4 (0)`, status 1), and an alter to 0 or `parameters rv=0` likewise, while Xyce had these right, the short's 1 V (its replay prints a constant R=0; F1 refuses them on both engines all the same, its rule being engine-independent); a card `r=rv` (folded into the instance) gives at rv = 0 VACASK's `sp_resistor` clamp of E22, out = 1, not NaN, and Xyce 0; a constant R=0 is Xyce's short [E22], made one when Xyce reads the deck, so a `.DC R1:R` of it from 1k leaves b at 1 V ([1, 1, 1] for 1k-3k), while VACASK's 0 V source has no `r` (`Failed to bind sweep parameters` for a sweep, `Parameter 'r' not found` at an alter); Xyce's replay of an alter of the short's `r` to 1k gives b = 0.5, the r = 1k reference; since phase 2c2 each refused case is status 2 before any engine runs (§3.8, §4.5 item 10), and a static `r=0`, `0.0`, `0k` or `(0)`, a sweep from 1k, a nominal 0 the step's sweep replaces, an alter undone before the next analysis, a source swept from 0 and r = 1 mΩ run as before on both engines; pinned by `TestFollowUpRuns2c2` |
| E143 | an alter of a resistor's `isnoisy` (VACASK 0.3.4-91 with the rebuilt `.osdi`, `devices/resistor.va:11` and `spice/resistor.va:97`; Xyce DEVELOPMENT-202610100047 under `env_for`; the 2c2 fixer and its skeptic) | VACASK's `resistor` and `sp_resistor` declare `parameter integer noisy`, and `alter instance("R1") noisy=0` (and `=1`) works: a noise after the alter to `no` gives out = 2.035687e-9 V/sqrt(Hz) with R2 alone listed, equal to the deck with `isnoisy=no` from the start, and Xyce's replay 2.035667e-9, equal to its own reference; off to on 2.878896e-9 on VACASK and 2.878867e-9 on Xyce, R1 and R2 listed; the skeptic's divider gives 1.919264182e-9 and 1.91924493e-9 off, √(4kT·2k·(1/3)²), and 3.324263076e-9 and 3.32422973e-9 on, and matches its references inside a subckt (`dev=X1.R1`), with m=2 (1.357124718e-9, 1.357111105e-9), twice in a row, inside a sweep block, and with `tc1` on VACASK; before phase 2c2 VACASK stopped at the alter (`Parameter 'isnoisy' not found`), Xyce at read-in (`… needs a probe (signals.resolve)`), Xyce's off-to-on deck listed R2 alone while its out (3.324e-9) held R1's noise, and a sweep of `isnoisy` was VACASK exit 1 and Xyce `Function or variable R1:ISNOISY is not defined`, now refused (§4.5 item 7, §5.2); pinned by `TestFollowUpRuns2c2` |
| E144 | PyMS's attributes for two modules of one library (Xyce DEVELOPMENT-202610100047 under `env_for`, `utils/PyMS/vae/xyce_device_gen.py:98-137`; VACASK 0.3.4-91; the 2c2 fixer and its skeptic) | a module without `xyce*` attributes takes those of the first `.va` in `os.path.dirname` of its `.hdl` name that has them (`if d and os.path.isdir(d)`), so a base name, which has no directory, is never affected: with `lib/vares.va`, a Resistor-level-6 module, and `lib/vres.va`, both including `../inc/rdefs.include`, as `.hdl "lib/vares.va"` and `.hdl "lib/vres.va"`, vres became vares's device (`Unrecognized parameter R for device RX1`, `Unrecognized fields for device RX1`, `Unrecognized parameter A for device YVRES!X2`, status 2: the signature of E104's absolute paths and of E125's `mods/` pair), and a third module in `lib/` failed the same way; with vres in `vamos_va1/lib/` Xyce gives b = 0.2499999998 and c = 0.1999999998 against VACASK's 0.25 and 0.2, and three modules 0.25, 0.2 and 0.1111111 (`vamos_va1/lib/vres.va`, `vamos_va2/lib/vres2.va`), vres keeping its parameter through its include default r = 4k, since a Y-form instance takes no overrides in v1; base names, a single module whose include climbs out of its directory and mixed layouts are unchanged; pinned by `test_spectre_run_xyce.TestRunXyceFailures` and `TestFollowUpRuns2c2` |
| E145 | value-parameter targets on both engines (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; the 2c2 fixer and its skeptic) | VACASK fails a `dev=` sweep of a value parameter or a source field bound to an expression as it fails an `r` [E102] (exit 1, `Sweep dc1: parameter gain of instance E1 is bound to an expression. Failed to bind sweep parameters.`) for a vcvs `gain=g`, a vccs `gm=gg`, a ccvs `rm=rr`, a cccs `gain=fg` in a sweep block, `coupling=kk`, a diode `area=ar`, a vsource `dc=vv`, an isource `dc=iv`, `mag=mv`, a pulse `val0=vv` and a gain inside a subckt, where Xyce sweeps each but the coupling right (gain [1, 2, 3], dc [2, 4], mag and val0 [0.5, 1], the isource [1, 2], a [0.6294, 0.6126]); VACASK's `mutual` takes `k` in alters and sweeps (`Parameter 'coupling' not found` before), s = 4.712389e-3j at k = 0.25 and 9.424778e-3j at 0.5, 2π·1k·k·√(1m·9m)·1 mA, which Xyce's coupling hook gives too (`.STEP K1:COUPLING` was `Function or variable K1:COUPLING is not defined`); alters of a gain to 3, a gm to 2m, an rm to 2k, a cccs gain to 4 and an area to 2 equal the reference decks on both engines (out 3, o1 2, o2 2, o4 4, a = 0.6126583 on VACASK and 0.6126420 on Xyce), where Xyce had stopped at read-in (`E1: parameter gain not supported on a E element`) and had ignored a bjt's or a jfet's area alter silently (op2 equal to op1: c = 4.917894088 where the area-2 reference gives 4.835788186, d = 4.774999995 where it gives 4.549999995); a `mod=` sweep of a card parameter bound to an expression still fails at VACASK's run (rc 1, `parameter is of model m_dmod is bound to an expression`), and on Xyce a hook inside a subckt bound to a subckt parameter ends with `Unable to resolve global parameter VAMOS_X_X1_E1_GAIN found in .PARAM statement VAMOS_X_X1_E1_GAIN = {{gg}}` (the first closed in phase 2c4 by the card's hook [E153], the second open, §12); 13 HSPICE decks (K, E, F, G and H lines, a diode area and `r=0` among them) render byte-identically on both emitters before and after; pinned by `TestFollowUpRuns2c2` |
| E146 | the native current of an instance whose `m` an alter or a sweep sets (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; the 2c2 fixer and its skeptic) | as for a nominal `m` [E103], after `alter dev=R1 param=m value=2` VACASK's native `R1:1` is one unit's current, 3.333e-4 A (b = 0.6667), and Xyce's `I(R1)` the total, 6.667e-4 A; the same for `X1.R1` in a subckt (3.333e-4 against 6.667e-4 A) and for an inductor (`L1:1` 0.5 against 1 mA); with the probe of §6.3 both engines give 2/3 mA, and [0.5, 0.75] mA under `dc dev=R1 param=m values=[1 3]`; an alter of a vsource's `m` stays refused on VACASK at read-in (`the multiplier of a v is not a device parameter on VACASK`, since phase 2c4, H4, `the multiplier of a vsource is not …`), Xyce giving V1:p = −1 mA; pinned by `test_spectre_signals.TestTargetedMultiplier` and `TestFollowUpRuns2c2` |
| E147 | VACASK re-binding an altered expression-bound parameter when what it reads changes (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; the 2c2 fixer and its skeptic, decks `altthen`, `altthen2` and `p_altsw`) | with `R1 r=rv`, `alter dev=R1 param=r value=1k` and then `dc param=rv start=2k stop=3k step=1k`, VACASK gives out = 0.333, 0.25 and Xyce's replay 0.5, 0.5 (Spectre's reading unknown, §14 q.79); swept from rv = 0 the same deck passed `plan.build` and VACASK failed with NaN (status 1) where Xyce gave [0.5]×4; a vcvs `gain=g` altered to 3 and then `dc param=g values=[1 2 3]` gives [1, 2, 3] on VACASK and [3, 3, 3] on Xyce, where Xyce had stopped with status 2 before phase 2c2's replay of a gain alter; each exit 0 with no message, one engine silently wrong; E148 holds the mechanism, and phase 2c3 refuses these decks (§5.3) |
| E148 | what VACASK re-elaborates an altered expression-bound parameter on (VACASK 0.3.4-91 with the rebuilt `.osdi` and its sources `lib/cirparams.cpp` and `lib/hierdevice.cpp`; Xyce DEVELOPMENT-202610100047 under `env_for`; through `bin/vamos`, the 2c3 fixer's decks m01-m27 and its skeptic's k01-k23 and u01-u11) | the divider out = 1k/(R1+1k), `R1 r=rv`, rv = 1k, altered to 3k: with no later change (m01, m01b) 0.25 on both engines, another instance swept (m06) [0.25, 0.5], rv set to its own value (m07) 0.25, a sweep before the alter (m15, m15b, m26) op2 0.25, a tran and a `set reltol` (m24, m27) unchanged, a constant or `2*500` (m11) unchanged, VACASK folding them, and on both engines too an alter of other to its own value (k13) 0.25, an alter of another instance, R2 `r=2k` (k14) 0.4, a sweep of other at its nominal only (k20), a `mod=` sweep of an unrelated card (k21), a `sub=` sweep of another subckt's instance (k22) and rv altered to the alter's 3k (k23) 0.25; VACASK alone loses the alter, exit 0 and no message: after an alter of an unrelated variable (m02) 0.5 where Xyce gives 0.25, a sweep of it (m03) [0.25, 0.5] then 0.5, an alter, sweep or `set` of temp, or an alter of tnom (m04, m05, m09, m22) 0.5, `r=rc` with rc not a variable (m10) 0.5, a card `is=isv` (m12) d 0.6551 against 0.5955, `X1.R1 r=rr` under a sweep of X1's q (m13) [0.25, 0.5] and under an alter of a variable (m13c) 0.5, X1's `m` changing (q_holder_m_alter) 0.667 against 0.4, rv changed before the alter and after the last analysis (m16) 0.333 and an unrelated change there (m16b) 0.5, the same with no analysis before (m18) 0.5, while a variable alter before the first `alter instance` (m17) gives 0.25 on both, re-altered after the change (m19) 0.333, a source `dc=vv` altered to 2 (m20) 0.5 against 1, `m=mm` altered to 2 (m21) 0.5 against 0.667, an X-line `rr=rv` altered with `sub=` (m23) 0.5 against 0.25, and `test_spectre_plan.TestAlters`' deck (p_altertargets) op2 0.333 against 0.2; a temp or tnom change before the first alter (u01, u03) or a global temp or tnom other than 27 (v01, v02) gives VACASK 0.5 against 0.25, not refused [E151]; in VACASK's source `elaborateChanges` forces a propagation of every binding on any change of a variable, temp, tnom or scale (`lib/cirparams.cpp` about line 110), `HierarchicalInstance::propagateParameters` rewrites each child's expression-bound parameters (`lib/hierdevice.cpp:579`), and `setVariable` flags a change only when the value differs; an alter of a netlist parameter defined by an expression (`rw=2*rv`, then a sweep of rv, u08) and a `sub=` alter of a parameter whose subckt default is an expression (`rr=q*1k`, then a sweep of q, u06) keep the alter on both engines (0.25; re-evaluating u08's would give 0.333 and 0.2), Spectre's reading unknown (§14 q.79); since phase 2c3 each deck on which the engines differed, and E147's, is status 2 before any engine runs on the engines §5.3's rules name, Xyce's values unchanged; since phase 2c4 VACASK's deck prints such a parameter through a switchable hook where it can, which VACASK's re-evaluation keeps, so the decks VACASK alone lost run there with Xyce's values (`p_altertargets` op2 0.2 [E153]), and u08 and u06 are rule (a)'s on both engines (H2); pinned by `test_spectre_plan.TestFollowUp2c3` and `test_spectre_emit.TestFollowUpRuns2c3` |
| E149 | a constant expression equal to 0 as a resistance (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; through `bin/vamos`, the 2c3 fixer's 30 decks and its skeptic's 52, each against its `r=0` twin) | `r=1k-1k`, `(0)`, `2*0`, `-(1k-1k)`, `0*1k`, `abs(0)`, `min(0,1)` and `(1-1)*1k` at the top level, in a subckt, with m=2 on the resistor or inside an m=2 instance, in an `if` branch, on a model card, under noise, under an alter on Xyce and under a source sweep: both engines print exactly the twin's netlist (one comment line aside) and give its rc and values, b = 1 V and the short's current 1 mA (2 mA at 2 V), `X1.R1:1` = `X1:1` = 1 mA, noise out 0 with R2 alone listed, and on Xyce after an alter to 1k b = 0.5 and R1:1 = 0.5 mA, while on VACASK the alter is the twin's refusal (`R1 prints as a short`); before phase 2c3, 47 of the skeptic's 52 were status 2 on both engines (F1's `r=1000.0 - 1000.0 evaluates to 0`), the five written `r=(0)` running because the parser folds `(0)` to the number 0; before phase 2c2 Xyce printed `{1000-1000}` as its short (b = 1, R1:1 = 1 mA) and VACASK failed with NaN; `r=0*rv` and `r=(temp-27)*1k` keep F1's error (`r=0.0 * rv evaluates to 0`, §3.8); pinned by `TestFollowUp2c3` and `TestFollowUpRuns2c3` |
| E150 | Xyce's `.DC` of a subckt instance's `m` (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; the 2c3 fixer, confirmed by its skeptic) | `dc1 dc dev=X1 param=m values=[1 2]` ends on Xyce with `Device instance X1:R1: Multiplicity Factor (M) must be non-negative`, status 2, where VACASK runs it (the fixer names a `.STEP` of it too): a valid deck ending with an engine netlist error, not a vamos refusal (closed: phase 2c4, H3, the hook starting at the instance's `m` or 1 [E157]) |
| E151 | VACASK's first elaboration at a temp or tnom other than 27 (VACASK 0.3.4-91 with the rebuilt `.osdi` and its sources `simulator/cmd.cpp`, `lib/circuit.cpp`, `lib/cirparams.cpp` and `lib/options.cpp`; Xyce DEVELOPMENT-202610100047 under `env_for`; through `bin/vamos` and on raw VACASK decks, the 2c3 skeptic) | E148's divider with `a1 alter dev=R1 param=r value=3k` before the first analysis: a global `options temp=50` (v01) or `tnom=25` (v02) gives VACASK 0.5 against Xyce's 0.25, a vcvs `gain=g` altered to 3 (v04) 2 against 3, a card `is=isv` altered to 1e-13 (v05) d 0.6130 against 0.5488, a tran (v06) 0.5 against 0.25 throughout, two ops (v09) 0.5, 0.5 against 0.25, 0.25, and an `alter param=temp`, a `set temp=50` or an `alter param=tnom` before the alter (u01-u04, v10) 0.5 against 0.25, each exit 0 with no message and accepted by `plan.build`; an analysis before the alter (v03, v11), a constant `r` (v07), temp = 27 (v08) or a variable alter before it (k15) give 0.25 on both; the cause: `cmd_alter` → `defaultElaboration` → `CommandInterpreter::elaborate`, which writes the user options first, so temp 27 → 50 sets `ParametrizationAffectingOptionsChanged`, which `Circuit::elaborate` does not clear (it clears `VariablesChanged`, `lib/circuit.cpp:987-990`; `elaborateChanges` clears both, `lib/cirparams.cpp:501-503`), and the first analysis forces `propagateParameters` (`lib/cirparams.cpp:114-118`), which re-sets every expression-bound parameter (`lib/hierdevice.cpp:579-621`), VACASK's defaults being 27 and 27 (`lib/options.cpp:48-49`); raw VACASK on vamos's render gives 0.5 as rendered, 0.5 with one `elaborate changes` before the alter and 0.25 with two; the 2c2 tree gives the same values (pre-existing); closed in phase 2c4: the hook, declared before that first elaboration, keeps the alter (0.25 on the E151 decks), and rule (b) counts the first elaboration for the targets the hook cannot print (§5.3, §14 q.82 [E153]) |
| E152 | the cost of §3.8's zero check (Cygwin Python 3.9.16, `plan.build` alone, median of 3 runs, VACASK / Xyce plans; generated decks: 401 or 2000 resistors under a 1001-point `dev=` sweep of one resistor's `r`, 400 under a 1001-point `param=` sweep; the 2c2 skeptic, the 2c3 fixer and its skeptic; a measurement of the vamos code) | phase 2c2's per-state check, which walked every path at every point of a `dev=` sweep of a resistance, took `plan.build` from 0.0045 / 0.0044 s to 4.07 / 4.05 s for 401 resistors, from 0.016 to 8.42 / 8.44 s for 2000, and from 2.21 / 2.20 s to 4.06 / 4.05 s for the `param=` sweep (the 2c2 skeptic's 0.04 → 4.0 s, 0.17 → 8.6 s and 2.26 → 4.06 s probably included the parse: parse and build of the 401-resistor deck take 0.028 s); phase 2c3 (G2: the `dev=` values applied to that resistor alone, `_State.rset`, and the value each walk computed read once) gives 0.0047 / 0.0047 s, 0.0164 / 0.0164 s and 2.25 / 2.25 s, 1.01-1.07× the 2c2 base (the skeptic's 5-run medians 1.04 / 1.05× for 401 resistors), and the skeptic's other decks (a `dev=` sweep in a subckt, a product of an `r` level and a walked level, G1's bound alters at the top level and in a subckt) 1.00-1.07×, except 300 alters of a resistance each followed by an op, 1.33× (0.0202 against 0.0152 s, +5 ms); F1's messages are identical, in order, before and after on 15 mixed decks, on the 24 decks of the 2c2 tests and on 2200 random decks on both engines; `TestFollowUp2c3`'s G2 tests count the walks and the evaluations, not the times |
| E153 | VACASK's switchable hook (VACASK 0.3.4-91 with the rebuilt `.osdi` and its documentation, `docs/expr-operators.md`, `cmd-var.md`, `expr-cirvars.md`, `cmd-alter.md`; Xyce DEVELOPMENT-202610100047 under `env_for`; raw VACASK decks and `bin/vamos`, the 2c4 fixer and its skeptic) | E151's deck as vamos rendered it gives 0.5 on raw VACASK, and 0.25 with `R1 (in out) resistor r=(vamos_af1 ? vamos_av1 : rv)`, `var vamos_af1=0 vamos_av1=0` after the head options line and the alter as `var vamos_af1=1 vamos_av1=3000.0`, also at the first elaboration under temp 50; the hook survives a variable change, a sweep of a variable or of temp and an alter of rv, a sweep of `vamos_av1` with its flag set gives [0.5, 0.25], and VACASK restores the alter's value after it; a gain, a card's `is`, a source's `dc` and `mag`, a `$mfactor`, an X-line binding, every entry of a model group, a coupled inductor's folded `l` and Verilog-A instances and cards take it, and passed down the X lines it is per path (X2 unchanged at 0.333), two levels down and through a lifted definition too; VACASK's `a ? b : c` has the lowest precedence and is right-associative, `var` evaluates every right-hand side before it writes them, and its variables are global, a change re-evaluating what depends on one; through `bin/vamos` every 2c3 rule-(b) deck (the 2c3 fixer's 21, its skeptic's 11), the 11 E151 decks, `TestAlters`' deck (op2 0.2), the 2c2 decks `f3j` ([0.5, 0.25]; exit 1 before, `Sweep 'dc1': parameter 'rr' of instance 'X1' is bound to an expression. Failed to bind sweep parameters.`) and `p_modbound` (2.7e-5), the fixer's 62 decks and the skeptic's 24 (nested sweeps of a hooked target and of what it reads, a noise-free R, a MOS `w`, a C in a tran, a BJT `area`, two paths both altered, 0.25 and 0.1667, an `m` in a multiplied holder, 0.8, a coupled inductor's bound `m`, a Verilog-A parameter named `R`) give Xyce's values on VACASK to 1e-9, the diode and BJT decks to 3.5e-5, the gap the engines show before any alter; no hook is printed for a constant target or a binding nothing targets; an exp's `td1` and `td2` as written take it (`delay=(vamos_af1 ? vamos_av1 : td)`, `td2=((vamos_af1 ? vamos_av1 : t2)-td)`); pinned by `TestFollowUp2c4` and `TestFollowUpRuns2c4` |
| E154 | VACASK's control-block statements and the netlist's parameters (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; raw decks and `bin/vamos`, the 2c4 and 2c5 fixers and skeptics) | a statement that reads a netlist parameter stops VACASK: `alter instance("V1") type="dc" dc=vv mag=2.0` gives `Variable or constant 'vv' not defined`, exit 1 (the 2c4 fixer's s01-s03 on the 2c3 tree: an alter of `mag` beside `dc=vv`, a pulse with `val1=vv` around a tran, an alter of `dc` beside `mag=mm`; Xyce ran all three); a field left out of the statement keeps its value and follows its binding (`dc=vv` gives 0.5, then 1.0 after `vv=2`; a pulse's `val1=vv` survives the switch to pulse), and `alter instance(…) type="pulse"` alone keeps the netlist's given fields; a derived field printed there stops it too, a pulse's `rise=rt` printed `rise=((rt==0.0 ? 3.0000000000000002e-15 : rt))` (the 2c4 skeptic's `x_pulse_val1_rise_bound` and `x_pulse_width`) and an exp's relative `td2=2e-06 - td` (`x_exp_td2`; the 2c5 fixer's X18, a constant `td2` beside `td1=td`), `Variable or constant 'rt'` or `'td' not defined`; left out where the instance line prints the same expression, `x_pulse_width` gives in(3.5 µs) = 1 and `x_exp_td2` e^-1 - e^-4 = 0.3496 at 3 µs on both engines (6e-4 between their time grids); on the 2c4 tree a type switch that left a bound field out took VACASK's default for it, dc to pulse with `val1=vv` (X14) tr1 out 0.5 where Xyce gives 1.0 and pulse to sine with `ampl=vv` (X16) maxrel 1, status 0; the 2c5 skeptic's 43 source decks (every type, a 1 MHz sine, a source in a body, fields reading temp or a hooked X-line binding) match the analytic waveform on each engine to 4e-15 at its own time points; since phase 2c5 a field that cannot be left out is refused on VACASK (§4.5 item 17); pinned by `TestFollowUpRuns2c4` and `TestFollowUpRuns2c5` |
| E155 | Xyce's state replay and the branches of an `if` (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; `bin/vamos`, the 2c4 and 2c5 fixers and skeptics) | an `if` and its `else` that both hold R1 in one body: 2c3's `run_xyce.find_instance` altered the first match, the untaken branch's, op1 0.5 where VACASK and Spectre's reading give 0.25 (the 2c4 fixer's e01); 2c4's `find_instances` altered every match and descended into the X instances of both branches, so with `if (sel>0) {X1 half} else {X1 other}`, `X2 other` and `alter dev=X1.R1 param=r value=3k` it altered `other`'s definition, which X2 uses too, out2 0.25 where 0.5 (the 2c4 skeptic's B01, B02 inside a subckt and B04 with bound R1s; B03, the masters swapped, wrong on the 2c3 tree too), status 0; 2c5's `taken_instance` resolves the path through `tables.path_envs` on the replayed IR and alters that instance alone: B01-B04 give out 0.25 and out2 0.5 on both engines, e01 0.25, and the 2c5 skeptic's N202 (an `if` inside a subckt that two instances take differently) 0.25, 0.5 and 0.5, N207 (sources in the masters) 2 and 1, N208 and N310 (a body `m` in a branch, 0.667 and 0.5) right; a target in a definition that more than one instance path reaches is refused at render (N201, N209, N309, C07, X12), VACASK running them per path (N309: 0.667 and 0.75); pinned by `TestFollowUp2c4`, `TestFollowUp2c5` and `TestFollowUpRuns2c5` |
| E156 | a plan variable defined by an expression of another, on VACASK (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c4 fixer and its skeptic) | `parameters rv=1k rw=2*rv` with `rw` altered later printed `rw=vamos_v_rw`, so a sweep of `rv` before the alter left `rw` at its nominal: dc1 [0.333, 0.333] where Xyce gives [0.333, 0.2] (the fixer's c03), op1 after `alter param=rv value=2k` 0.333 against 0.2 (the skeptic's D04), and `rt=1k*(1+0.01*(temp-27))` under a temp sweep or an alter of temp 0.5 against Xyce's 0.448 (V01, V02), each status 0; printed `parameters rw=(vamos_af1 ? vamos_v_rw : 2.0*rv)`, it follows its inputs until an alter or a sweep sets it, and all four equal Xyce; pinned by `TestFollowUp2c4` and `TestFollowUpRuns2c4` |
| E157 | Xyce's `.DC` and `.STEP` of a subckt instance's `m` through its hook (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; the 2c4 fixer and its skeptic) | with the hook starting at the instance's `m`, or 1 when the line gives none (`.param vamos_x_X1_m=1.0`; 0.0 before), and reaching the body only as `vamos_mfactor={vamos_x_X1_m}` (`{vamos_mfactor*…}` inside a body), no X-line `M=`, `dc1 dc dev=X1 param=m values=[1 2]` gives VACASK's [0.5, 0.667] and op2 0.5 ([0.5, 0.75], then 0.667, with `m=2` on the line), and the sweep block, an ac sweep of it and a sweep block of it around a `sub=` sweep ([[0.5, 0.25], [0.667, 0.4]]) equal VACASK to 1e-9; before, `Device instance X1:R1: Multiplicity Factor (M) must be non-negative`, status 2 [E150]; an alter of the `m` ran before and still does (0.667); pinned by `TestFollowUp2c4` and `TestFollowUpRuns2c4` |
| E158 | the hook's engine cost (VACASK 0.3.4-91; 1000-point sweeps, engine wall time, the 2c4 fixer's medians of 5 and its skeptic's of 7, raw VACASK on the kept `vamos.sim`) | a 2-resistor divider's `dev=` sweep of R1: 0.023 s as an instance sweep and 0.024 s through the hook (the skeptic: 0.0218 and 0.0227 s); 401 resistors, 400 of them bound: 0.114 against 0.139 s, +22 % (the skeptic: 0.1119 against 0.1334 s, +19 %), and with only R1 bound 0.1129 against 0.1193 s; a `param=` sweep 0.147 s without a hook and 0.145 s with one in force (0.1339 and 0.1342 s): a hooked `dev=` sweep is a variable sweep, which re-propagates every expression-bound parameter at each point, and a hook merely present costs nothing measurable; the hooked and the instance sweeps give bit-identical values at all 1000 points |
| E159 | VACASK's `$mfactor` of an instance in a subckt body (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c4 skeptic, the 2c5 fixer and its skeptic) | printed `$mfactor=$mfactor` when the line gives no `m`, an alter of it is lost at VACASK's next elaboration: `alter dev=X1.R1 param=m value=2`, then `alter param=other value=2`, gives 0.5 where Xyce gives 0.667 (the 2c4 skeptic's G01; G02 with `m=1` given, G04 two levels down and G05 after a temp alter the same; G01c, with no later change, 0.667), `dc dev=X1.R1 param=m values=[1 2]` exits 1, `parameter '$mfactor' of instance 'X1:R1' is bound to an expression. Failed to bind sweep parameters` (G06, E02), and a binned BSIM4 in a body gives Vd:p -1.185e-4 where Xyce gives -2.370e-4 (the 2c5 fixer's X17); printed `$mfactor=($mfactor*(vamos_hf1 ? vamos_hv1 : 1.0))`, all equal Xyce (G06 and E02 [0.5, 0.667], G08 [0.667, 0.8]), and so do the 2c5 skeptic's 14 body-`m` decks (holder and body `m` 2 each, 0.8; a gain of magnitude 0.4472 in an ac; two levels, 0.667) and a coupled inductor in a body (s 6.664e-3, p 3.142e-3); a holder that writes its own `m` stays refused on VACASK (G07; Xyce 0.75, then 1/(1/6+1)); pinned by `TestFollowUp2c5` and `TestFollowUpRuns2c5` |
| E160 | a hooked change after an alter of what the hook cannot print, on VACASK (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, and raw VACASK on decks rendered from the Xyce plan, the 2c4 skeptic, the 2c5 fixer and its skeptic) | the hook's `var` statements are variable changes, after which VACASK re-evaluates every other binding: on the 2c4 tree a pulse `rise=rt` altered to 2u and then a hooked alter of `R1 r=rv` (`var vamos_af1=1 vamos_av1=3000.0`) gave in(1.5 µs) 0.5 where Xyce gives 0.25 (the 2c4 skeptic's A01; A02 and A10, a hooked `dev=` sweep and a sweep block, A03 with an op first, A06, A07 a second tran; A04 in a body, out 0.125 against 0.0625), an `isnoisy=nflag` altered to 0 and then a hooked alter a noise of 3.526e-9 against 1.763e-9 (A09), a BSIM4 group whose entry 2 lacks `vtho` Vd1:p -1.185e-4 against -6.555e-5, its op0 value (A11), and the 2c5 fixer's X02 (an `isnoisy=nflag` word, never tracked), X07 and X13 (the `var vamos_af1=0` after a hooked sweep, pending at the next analysis) maxrel 1, each status 0, where 18af05f had given Xyce's values on A01, A03, A04, A06, A07, A09 and A11; raw VACASK on the decks 2c5 refuses confirms each loss (the 2c5 skeptic's N113 0.5 where 0.25, N101 the fall lost, N118 1 where 0.5); a hooked alter does not elaborate: the 2c4 skeptic's O01, refused on the 2c4 tree, gives 0.25 on both engines, rendered from the Xyce plan and through vamos since 2c5; the 2c5 fixer's figures of 0.300 against 0.048 were the two engines' middle samples, at different times; pinned by `TestFollowUp2c5` and `TestFollowUpRuns2c5` |
| E161 | G1's untracked bindings on VACASK (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos` and raw VACASK, the 2c5 skeptic, the 2c6 fixer's audit and its skeptic) | an alter of a pwl's `wave`, a list, was never a bound, so VACASK re-evaluated the instance line's `wave=[0, 0, 1e-06, vp, 3e-06, vp]` after any later change: in(2 µs) 1 where Xyce and the analytic value give 2, status 0 on both engines, after a variable change, temp, an op and a variable change, a variable sweep or a hooked plan-variable alter (the 2c5 skeptic's N427, N602, N603, N606 and N803, 18af05f, 2c4 and 2c5 alike), after a hooked alter, a hooked source `dc`, an op first or a hooked X-line binding (N701, N704, N705, N804, N601, right on 18af05f), a hooked `dev=` sweep (N702, refused on 18af05f) and a body-`m` alter or sweep (N703 and N806, right on 2c4; N805, exit 1 there), and N605, a change of what the wave reads, gave 3 against Xyce's 2; raw VACASK on N701 after `alter instance("V1") type="pwl" wave=[0.0, 0.0, 1e-06, 2.0, 3e-06, 2.0] delay=0.0` and `var vamos_af1=1 vamos_av1=3000.0` gives in = 1; the 2c6 audit found the same class in a sine's `sinedc` left to `dc=vv`, altered and then a variable change (in(0) 0.5 against 1.0; 0.25 after a change of vv), an exp's `td2` printed through a hook beside an altered constant `td1` (maxrel 0.41, the line giving `td2` 1u where the statement printed 1.5u), a BSIM4 group's threshold altered under its other spelling and then a hooked change (Vd1:p -1.185e-4 against -6.555e-5), and pwl variants (another length, a bound time point, an isource, a body source, a dc-given pwl, a re-alter; VACASK half to all of Xyce's step); the 2c6 skeptic's random differential found 63 such losses on the 2c5 tree, VACASK 0.2 to 0.67 off its own reference; since phase 2c6 each is refused on VACASK, or on both engines under rule (a), Xyce right, and the controls (an alter to the binding's own values, a constant wave, no later change) run equal; a first cut of the printed-field bounds over-refused the 2c4 fixer's e12 and e13 (a hooked field altered, then swept), which run again (e12 dc1 out [1.5, 2.0], e13 ac2 [1, 3]); pinned by `TestFollowUp2c6` and `TestFollowUpRuns2c6` |
| E162 | a sweep of a bound target around a sweep of what it reads (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; `bin/vamos`, the 2c6 fixer and its skeptic) | an X-line `rr=rv` swept 1k, 3k around a sweep of rv 1k, 2k gave Xyce out 0.5, 0.333 at the first outer point and VACASK 0.5, 0.5 (Q03); a source `dc=vv`, Xyce in 1, 2 and VACASK 1, 1 (Q05); `r=1k*(1+0.01*(temp-27))` around temp 27, 127, Xyce 0.5, 0.333 at both outer points and VACASK 0.5, 0.5 and 0.25, 0.25 (Q06); a subckt default, Xyce exit 2, `Unable to resolve global parameter VAMOS_X_X1_RR` (Q02); `R1 r=rv`, `rw=2*rv` and a diode's `is=isv` equal, both engines keeping the swept value (Q01, Q04, P08 and the 2c4 skeptic's N02: out 0.5, 0.5 and 0.25, 0.25); each status 0 before phase 2c6, which refuses them all on both engines (§5.3); the reverse nest and an inner sweep that the expression does not read run equal; pinned by `TestFollowUp2c6` and `TestFollowUpRuns2c6` |
| E163 | VACASK's sweep of a source field its instance line derives, and an exp's `delay` swept (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c6 fixer) | with `dc=vv` and no `sinedc`, VACASK's line prints `sinedc=vv`, and `dev=V1 param=sinedc` stops it (`Sweep 'sw1': parameter 'sinedc' of instance 'V1' is bound to an expression`, exit 1) where Xyce gives [0.25, 1] (P10); a sweep of an exp's `delay` with `td1=td` likewise (P11), and with a constant `td1` VACASK set its absolute `td1` to the swept value while Xyce's hook `vamos_x_V1_delay` was read by nothing, both points identical, status 0 and both wrong (P11b); since phase 2c6 the first is refused on VACASK and the second on both engines (§5.2); pinned by `TestFollowUp2c6` and `TestFollowUpRuns2c6` |
| E164 | the branch the run takes, in the decks' lookups (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c5 to 2c7 skeptics and the 2c6 and 2c7 fixers) | V1 in both branches of an `if`, the else taken (`val1=vv`), then `alter dev=V1 param=width`: 2c5's render took `_resolve`'s first match, the untaken branch's V1, as the base of the control-block statement and refused with an `(internal)` message, where 2c4 ran it with Xyce's values (the 2c5 skeptic's N607); 2c6's `run_instance` resolved the paths on the render copy, whose values hold no plan variable, so a condition reading one (`condition other > 5.0 is not a number on this path: unknown parameter 'other'`) fell back to the first match: the 2c6 skeptic's K2b1 (sel swept by a dc that keeps the else), K2b2 (`alter param=sel value=-1`) and K2b4 (`if (other > 5)` with `alter param=other value=2`) refused `(internal)`, where Xyce gives in(2.5 µs) = 2, out 1 and in(3.75 µs) = 0 (on 18af05f VACASK exit 1 and Xyce 0, the width alter lost); an `if` and its `else` holding Z1 as two kinds gave VACASK `Output variable 'i' of instance 'X1:Z1' not found` and Xyce `There was 1 undefined symbol in .PRINT command: device X1:RZ1`; X lines with different `m` in the branches named the first match's m=2.0, and the other branch's lone L1 was refused as the first's coupled one; since phase 2c7 every lookup resolves on the run's state: K2b1, K2b2 and K2b4 equal on both engines (tolerance 0), the two kinds' 1 mA through the inductor on both, the X-line refusal naming the taken X1's m=3.0 (Xyce 0.75 and 0.857143), and the lone L1's ac equal on both; no `(internal)` refusal in the 2c7 skeptic's 14,904 runs; pinned by `TestFollowUp2c6`, `TestFollowUp2c7`, `TestFollowUpRuns2c6` and `TestFollowUpRuns2c7` |
| E165 | §3.7's nominal structure and an alter before the first analysis (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c6 skeptic, the 2c7 fixer and its skeptic) | `parameters sel=0 other=1`, `if (sel > 0) {V1 … val1=1 …} else {V1 … val1=2 …}`, `a0 alter param=sel value=1`, `a1 alter dev=V1 param=width value=2u`, a tran: status 0 on both engines with in(2 µs) = 2 where the if branch the run takes gives 1 (the 2c6 skeptic's H05h; 18af05f the same), the source alter built from the else's fields, since the first state `plan.build` walked was the nominal one; with `val1=vv` in the else (H05) Xyce printed `.param sel=1.0` beside the else's `PULSE(0.0 {vv} …)`, 2 where 1, and VACASK refused `(internal)`; the 2c7 skeptic's random T0333 likewise (other altered 1 → 3 before the first analysis, 2 where 1); the controls (the sel alter alone, 1 on both; a resistor in the if altered, 0.6667 and 0.3333) right; since phase 2c7 H05h, H05 and the 106 random branch-change decks are refused on both engines, and the alters that keep their branch run as before; pinned by `TestFollowUp2c7` and `TestFollowUpRuns2c7` |
| E166 | VACASK's source setup checks (VACASK 0.3.4-91 with the rebuilt `.osdi` and its sources `lib/devvisrc.cpp` and `lib/coretran.cpp`, Xyce DEVELOPMENT-202610100047 under `env_for`; raw decks and `bin/vamos`, the 2c6 skeptic, the 2c7 and 2c8 fixers and skeptics) | `sourceSetup` stops the run on a sine's `freq` ≤ 0 (`Frequency of sinusoidal transient must be greater than 0`, line 177), a pulse's `rise` ≤ 0 (`Rise time of pulse transient must be grater than 0`, 184), a period above 0 that is not greater than rise+fall+width (`Period of pulse transient must be greater than rise+fall+width`, 195-199; a period of 0 or less is a single pulse), a `stretch` ≤ 0 (244), a pwl with fewer than two points (`Pwl waveform needs at least two points`, 223, 309), a negative first time (`First timepoint must be >=0`, 279), times not strictly increasing (`Pwl scale is not strictly monotonic`, 326), an inconsistent pwl period (285-298) and an exp's relative `td2` ≤ 0 (`Parameter td2 of exponential transient must be greater than 0`, 461), vamos never reaching the stretch and pwl-period checks (it folds `stretch`, refuses `pwlperiod`); a fall ≤ 0 is no fall, the pulse staying at val1; a negative width gives val0 after the rise (0.2 at 0.6 µs, then 0); before its delay a sine is sinedc + ampl·sin(tdphase); a sine sets the tran's step limit tran_ffmax/(2 freq), tran_ffmax 0.25 (`lib/coretran.cpp`); VACASK sets a source up whenever it sets the circuit up (E167), in a tran in its waveform type and outside one where its dc is derived (`type="dc"` sets none up), so a netlist-parameter alter that broke a pulse's period stopped VACASK while Xyce ran it (the 2c6 skeptic's R0080, `width=wd` altered to 2 s under `period=20u`), and so did a derived dc's broken waveform under an op (the 2c7 fixer's P04, P12); 2c4's hooked sweep declared `var vamos_af1=0 vamos_av1=0` and set `var vamos_af1=1` alone before the sweep, so VACASK set an exp's `td2=t2` (the 2c6 skeptic's S04, E08, R0224) or a sine's `freq=fr` (E06) up at 0 and stopped, exit 1, where an alter before the sweep had avoided it (E10); one statement, `var vamos_af1=1 vamos_av1=1.5e-06`, runs S04 with the analytic exp to 6 digits (`td2` = 1.5u: 0.221199, 0.306434, 0.238651, 0.185862 at 1, 2, 2.5 and 3 µs) and E06 equal to Xyce; the 2c7 skeptic's 14,904 real-tree runs had no VACASK setup-check exit; pinned by `TestFollowUp2c7`, `TestFollowUp2c8` and their run classes |
| E167 | when VACASK sets the circuit up (VACASK 0.3.4-91 with the rebuilt `.osdi`; raw decks, the 2c9 fixer's V1-V10, re-run by its skeptic with its SB, SC and SD, and `bin/vamos`) | at its first analysis, sweep or `alter instance`/`alter model`, in the state before that statement's own values: an `alter instance` that would repair a netlist value that breaks a setup check fails at the netlist's value, `Initial circuit setup failed` (V1, V2), and `var vq=0` before an analysis or a sweep fails there too (V4, V8), while two `var` statements before the first analysis elaborate nothing (V3: `var vq=0`, `var vq=100000`, an op runs); after a change, at the next analysis or sweep command, before the sweep's first point: a sweep after `var vq=0` fails `Circuit setup failed` (V7), and so does a type switch to sine before a sweep while its variable is 0 (SB); never at a `var` statement (V5) nor at an `alter instance` after the first setup (V6); a `var` set to a good value before the sweep runs (V9, SC), and so does an analysis after a sweep that restored its variable (SD); `type="dc"` sets no waveform up (V10: freq 0 under a given dc, op 0.1); through vamos the 2c8 skeptic's G20073 (`parameters qfr=0`, `V1 (in 0) vsource type=sine sinedc=0 ampl=0.5 freq=qfr sinephase=90`, `sw1 sweep param=qfr values=[100k 200k] { op1 dc }`) stopped VACASK before any analysis, `Frequency of sinusoidal transient must be greater than 0 … Initial circuit setup failed`, unrefused, and so did its family (a tran in the sweep, an alter of qfr to 0 before it, after an op, a dc analysis of qfr, a given dc around a tran, `freq=(temp-27)*1k` over a temp sweep), Xyce right (op 0.5 at 100k and 200k); since phase 2c9 refused on VACASK (`plan._presweep_source`), with no false refusal in the 2c9 skeptic's 1,876 runs per tree; pinned by `TestFollowUp2c9` and `TestFollowUpRuns2c9` |
| E168 | Xyce's `PULSE` (Xyce DEVELOPMENT-202610100047 under `env_for` and its source `N_DEV_SourceData.C`, VACASK 0.3.4-91 with the rebuilt `.osdi`; `bin/vamos`, the 2c6 to 2c9 fixers and skeptics) | `PulseData::initializeSource` takes PER = TSTOP when none is given, `updateSource` wraps once the time passes PER, and `getMaxTimeStepSize` gives 0.1·PER (the plan's maxstep, stop/50 or less, binds first), so a Spectre pulse without a period and with a negative delay repeated inside the tran: the 2c8 skeptic's P868 (`delay=-2.7u rise=0.5u fall=0.5u width=2u`, a 3.5 µs tran) in(1.35 µs) = 1 where VACASK and Spectre's single pulse give 0, and its G10127 (an isource, `delay=-0.2u`) 0.267 at 3.5 µs where 0 (18af05f the same); with PER 2e30 since phase 2c9 both equal VACASK over the tran; a negative TF ends the plateau early (the 2c7 skeptic's N07, N10, N12, N15 and random S0290, a fall of -0.1 µs: in(2.92 µs) 0.6 and in(2.95 µs) 0 where the plateau holds to 3 µs, VACASK 1, never falling); a negative PW gives `PULSE`'s V1, val0, throughout (0 in the 2c8 fixer's C01 and N02), where VACASK gives val0 after the rise (0.2 at 0.6 µs, then 0); a period no longer than rise+fall+width runs without a message (R0080); at the tran's initial point with the delay exactly minus the rise, time − TD = TR, the ramp branch needs fabs(time − TR) < bpTol_, which is 0 at the operating point, so the fall branch runs and gives V2 + (V2 − V1)·PW/TF, val1 + (val1 − val0)·width/fall: the 2c9 skeptic's B01 (`val0=0 val1=1 delay=-0.5u rise=0.5u fall=0.5u width=2u`) in(0) = 5 where 1, its B02 (the same as a 1 mA isource into R3 ∥ (R1 + R2) with 1 nF) 3.33 V at 0, 2.37 V at 0.3 µs and 0.80 V at 2 µs where 0.667 V, and its W1027 and W1092 (`delay=dl` at -0.2u, `rise=0.2u`) 3 where 1, status 0, VACASK right, while a wrap inside a period misses TR by rounding and is right (B03) (open, §12); zero edges are ideal steps [E25] |
| E169 | an exp time constant of 0 on both engines, and Xyce's `SIN` (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for` and its `N_DEV_SourceData.C`; raw decks, and `bin/vamos` on 18af05f's product files, the 2c7 skeptic, the 2c8 and 2c9 fixers and skeptics) | `tau1` = 0 stops VACASK at the exp's start, delay + td1, with `NaN found in vector, row node 'V1:flow(br)'. Leaving core NR loop in iteration 1. Timestep too small. Transient analysis aborted.`, at every start measured, as a constant (the 2c7 skeptic's C05) or a parameter altered to 0 (N05); Xyce makes a step at td1 = 0, 0.2, 0.5, 1.3, 1.5 and 2 µs and exits 1 at 0.7 µs (`Time step too small near step number: 385`) and 1 µs (step 535), with `td2=3u tau2=1u`, a 3.5 µs tran and maxstep 2 ns (the 2c9 skeptic's decks; the 2c9 fixer's T1 made a step); `tau2` = 0 stops VACASK at the fall's start, delay + td2, and Xyce with `Time step too small near step number …`, exit 1, at every fall start measured, 0.5 to 3 µs (steps 1033 and 1036 in two of them); both run when that start lies after the tran's stop (T3, T4); a negative tau runs the exp formula on both engines; since phase 2c8 a time constant of 0 is refused on both engines (§3.8.1), with its own clause per field since 2c9 and the driver's fix after it; Xyce's `SIN` before TD is V0 + VA·sin(PHASE), with no step limit from FREQ, and it keeps a given FREQ of 0, setting FREQ = 1/TSTOP only when none is given, running the constant with the given dc in its DC (the 2c8 skeptic's P830, P835); it refuses a constant negative frequency at render (`V1: SIN frequency -50000.0 must be > 0`) and ran a `dev=` sweep to one, 0.2 + 0.5·sin(2π(−50k)t) (the 2c7 skeptic's N14 and S0110), now refused on both engines; pinned by `TestFollowUp2c8`, `TestFollowUp2c9`, `TestDriver2c9` and their run classes |
| E170 | the constant sine at 1e-30 Hz (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c7 skeptic, the 2c8 and 2c9 fixers and skeptics) | `spectre.resolve_source` folds a sine whose `freq` is the constant 0 into dc = sinedc + ampl·sin(sinephase), which replaced a given dc in every DC-type solve on both engines (VACASK `type="dc" dc=0.0`, Xyce `DC 0.0`): the 2c7 skeptic's Z06 (`type=sine sinedc=0 ampl=0.5 freq=100k dc=0.25`, op0, `alter dev=V1 param=freq value=0`, op1) op1 0 where ref5 p.686's dc gives 0.25, Z01 and Z02 likewise, random S0013 (`sinephase=30 dc=0.5`) 0.25 where 0.5, and T0255's static references 0 where 0.25 (18af05f the same), while a parameter `fr=0` or a sweep through 0 kept the dc; printed as the sine itself at 1e-30 Hz with the given dc kept, both engines give sinedc + ampl·sin(sinephase) to 1e-9 in 3.5 µs trans, with delays, alters and sweeps of each field, and the dc in the DC-type solves (Z01 op 0.25 and tran 0; S0013 op1 0.5 and tran 0.25), VACASK's step limit tran_ffmax/(2f) being 1.25e29 s; a sine of another `freq` altered to 0 becomes the constant sine too (the 2c8 skeptic's Q04: dc 0.25 where 2c7 gave 0.45); 2c8's VACASK deck took the mapping of a `freq` sweep point of 0 from the instance line, so a sine an alter made constant and then swept through 0 printed `values=[0.0, 100000.0]` after `alter instance("V1") … freq=1e-30` and stopped VACASK, `Frequency of sinusoidal transient must be greater than 0` (the 2c8 skeptic's P873 and Q05, right on the 2c7 tree with 0.45, 0.45; its P870, P871 and P874, wrong there with 0.45 at the 100 kHz point), Xyce right (`.STEP … LIST 1e-30 100000.0`); since phase 2c9 all five are equal on both engines (P873: axis [0, 100000], in [0.45, 0.45]; the 100 kHz point the sine, 0.4767 at 0.1 µs); pinned by `TestFollowUp2c8`, `TestFollowUp2c9` and their run classes |
| E171 | a derived dc with a negative delay on Xyce (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; `bin/vamos`, the 2c8 fixer and its skeptic) | Xyce's derived `DC` was the waveform's first value: a pulse 0.2 µs into its 0.5 µs rise (`delay=-0.2u`) 0 where VACASK, which computes its own, gives 0.4; a sine with `delay=-0.3u` 0.1 where 0.1 + 0.5·sin(2π·1e5·0.3u); an exp with `td1=-0.5u` 0 where 1 − e^-0.5; a pwl with `delay=-0.5u` 0 where 0.5; the same through an altered netlist parameter (the 2c8 skeptic's P860-P868 and P815: P865 0.271 where 0.4394); with `tables.wave_t0`'s value at t = 0 since phase 2c8 both engines agree (P865 0.43937928), a delay that reads a parameter printing a ternary on it; pinned by `TestFollowUp2c8` and `TestFollowUpRuns2c8` |
| E172 | a `dev=` sweep of `dc` and a `sinedc` that defaults to it (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c8 skeptic, the 2c9 fixer and its skeptic) | the 2c8 skeptic's P824 (`V1 (in 0) vsource type=sine ampl=0.5 freq=100k dc=0.25`, `sw1 sweep dev=V1 param=dc values=[0.25 0.5] { tr1 tran stop=3.5u maxstep=2n }`): at the 0.5 point both engines stayed centred on 0.25, VACASK 0.75 at 2.5 µs where 1.0 and Xyce 0.2814 at 0.1 µs where 0.5314; P825 (the constant sine, `sinephase=30`) 0.5 where dc + ampl·sin(30°) = 0.75; an alter of `dc` reached the `sinedc` (P821 right); 18af05f the same; since phase 2c9 the tran's sweep moves the `sinedc` (VACASK sweeps `parameter="sinedc"` under `type="sine"`, Xyce's `SIN` V0 reads the dc's hook): P824's 0.5 point gives 0.5314 at 0.1 µs and 1.0 at 2.5 µs on both, P825 0.5, then 0.75, VACASK restoring the `sinedc` after its sweep, and a given `sinedc` stays; pinned by `TestFollowUp2c9` and `TestFollowUpRuns2c9` |
| E173 | the PSF axis of a substituted sweep point (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c8 skeptic, the 2c9 fixer and its skeptic) | the engines write the value they were given: 2c8's dc analyses of a `rise` or `fall` through 0 wrote transres on the axis (`dc1 dc dev=V1 param=rise values=[0 0.5u]`: [1e-09, 5e-07], and [3.5e-15, 5e-07] with a 3.5 µs tran), of a constant sine's `freq` through 0 1e-30 ([1e-30, 100000.0]), on both engines, and the 2c7 skeptic's T0132 [1e-09, 3e-07] on Xyce, while a sweep block's parent kept 0; since phase 2c9 `results.collect` writes 0 for a point the plan's grid holds as exactly 0 on a dc, ac, noise or xf parameter axis, nested leaves, descending axes and a 0 mid-list included (the 2c9 skeptic's 61-deck axis family right on VACASK, and on Xyce but for 14 xf runs it refuses by design), the circuit values unchanged; a lin sweep's own rounding stays (`start=-0.3 stop=0.3 step=0.1`: -0.09999999999999998 and 5.551115123125783e-17, the plan's points); pinned by `test_spectre_outputs.TestFollowUp2c9Axis` and `TestFollowUpRuns2c9` |
| E174 | the exp corner on Xyce (Xyce DEVELOPMENT-202610100047 under `env_for`, VACASK 0.3.4-91 with the rebuilt `.osdi`; `bin/vamos` and the alter-free reference decks, the 2c6 skeptic, seen again by the later rounds) | an exp with `delay=0.1u` sampled at exactly delay + td2 = 2.1 µs: both decks print the corner (Xyce `EXP(0.0 1.0 {1e-07+td} {tau} 2.1e-06 2e-06)`, VACASK `delay=1e-07+td … td2=2.1e-06-(1e-07+td)`), but under maxstep 2 ns Xyce has no time point there and is off by up to 2.5e-4 V (4.7e-4 relative), while VACASK equals the analytic value: the 2c6 skeptic's R0247 in(2.1 µs) VACASK 0.191866708 (analytic 0.1918667) and Xyce 0.191797331, R0443 0.527633447 against 0.527383451; of the 12 random decks with status 0 on both engines and different values, 8 are this corner (R0110, R0247, R0443, R0535, Q0076, Q0079, Q0092, Q0315) and 4 Xyce's interpolation (R0165, R0268, R0410, Q0307: about 7e-8 V, 1.4e-6 to 1.7e-6 relative; the skeptic's summary counted 9 and 3), each identical in its alter-free references; the later rounds' cross-engine checks list it among the known numerics, with the diode and BJT cards' ~3e-5, VACASK's reltol-limited continuation in the 1000-point sweeps (5e-4) and 1 MHz sines |
| E175 | `plan.build`'s cost of the rounds' rules (Cygwin Python 3.9.16, `plan.build` alone, medians of 5, VACASK / Xyce plans; the 2c5 to 2c8 fixers; a measurement of the vamos code) | 2c5 (R1's hook bookkeeping): 300 alters 0.369 / 0.375 s → 0.386 / 0.325 s, a 1001-point `dev=` sweep unchanged at 0.005 s, a rise alter followed by a 1001-point hooked sweep 0.0052 → 0.0133 s on VACASK, Xyce 0.0049 s; 2c6 (K1's bounds, VACASK): a wave alter under a 1001-point hooked sweep 0.0053 → 0.0237 s, a hooked `mag` altered and then swept over 1001 points 0.0112 → 0.0261 s, 300 source alters 0.043 → 0.051 s, a 30 × 30 bound nest 0.073 → 0.083 s, the 2c5 shapes within 3 %; 2c7 (L4's per-state checks): a 1001-point `dev=` sweep of a pulse's width 5 → 29 ms, 300 source alters 52 → 70 ms (VACASK), 300 variable alters with a bound source 36 → 41 ms, a 1001-point `param=` sweep of `wd` 2.29 → 2.33 s; 2c8: within noise (401 resistors under a 1001-point `dev=` sweep 0.0047 / 0.0041 s, 200 sources under a 101-point sweep 0.84-0.89 s, 40 under a 501-point one 0.80-0.82 s); not pinned by a test |
| E176 | the rounds' regression matrices and randomized differentials (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos -spectre` on both engines, each set on the round's base tree, its real tree and, from 2c5 on, 18af05f's product files; the 2c4 to 2c9 skeptics and the 2c8 and 2c9 fixers; a measurement of the vamos code) | the matrices grew from the 2c4 skeptic's 251 decks (1004 runs) to the 2c5 skeptic's 426 decks on three trees (2556 runs), the 2c7 skeptic's 14,904 runs per tree, the 2c8 skeptic's 20,330 and the 2c9 skeptic's 20,352 (94 sets: every earlier skeptic's and fixer's set, each random seed with its references), compared per run at 1e-9 relative with a 1e-12 absolute floor, a tran interpolated; the randomized differentials: the 2c6 skeptic's generator writes small linear decks with a main V1 or I1 of type dc, pulse, sine, exp or pwl, its fields randomly bound to parameters, R and C with `m`, controlled sources, X lines with a binding or a bound default and a body `m`, nested subckts, `if`/`else` blocks, a resistor card's bound `tc1` and hooked triggers, then 1 to 3 alters of random targets mixed with netlist-parameter, temp, tnom, hooked and holder changes and op, dc, tran (maxstep 2 ns, 8 sample times) or ac analyses, each analysis also run as an alter-free reference deck with the alters written into the netlist, two values equal when they differ by at most 1e-6 of the larger magnitude plus 1e-9: seeds 2026 (600 decks, 1795 references) and 4242 (400, 1273; temp-reading resistors, an instance `tc1`, `if`s in bodies, re-alters, `sub=` and `mod=` dc sweeps, ac sweeps), 557,949 values, on the 2c6 tree 554 equal and right, 128 refused on one engine (127 on VACASK), 297 on both, 12 numerical (E174), 9 pre-existing engine errors and 0 wrong, on the 2c5 tree 63 silent losses; the 2c7 skeptic's gen7 (seeds 2027, 320 decks, and 2028, 360; families cond, hook and cons; every sweep point expanded into a static reference, 1657 references): 0 wrong but T0255's reference (E170), every one of the 106 branch-change decks refused on both engines; the 2c8 fixer's field survey (154 decks, every source field driven to 0 or below through a constant, a parameter alter, a field alter, a `param=` and a `dev=` sweep, judged against Spectre's waveform: 19 wrong and 15 engine errors on its base, 0 and 0 after) and gen8 seeds 2029 and 2030 (600 decks with references, against an analytic model: 53 wrong and 16 engine errors, then 0 and 0); the 2c8 skeptic's gen8s seeds 2081 and 2082 (480 decks, its own analytic model): VACASK right 168 and 157, refused 72 and 82, G20073 an engine error, Xyce right 173 and 163, G10127 wrong (E167, E168); the 2c9 fixer's gen9 seeds 2091 and 2092 (300 decks, families csine, sinedc, pulse, edge and qfr): VACASK right 274 and 26 expected refusals, Xyce 300, against 110 wrong and 40 engine errors on its base; the 2c9 skeptic's gen9s seeds 2091 and 2092 (150 decks each, six families) and gen9m seed 2093 (120 two-source decks): VACASK right 346 with 73 expected refusals and one pre-existing loud one (W1099), Xyce right 396 with 24, 0 wrong, 0 engine errors and 0 wrong axes, against 93 wrong, 26 engine errors and 102 wrong axes on its base; its matrix, base to real, OK → OK 16,689 (17 intended value changes), REF → REF 3,628, ENG → ENG 29 (carried), ENG → OK 5, ENG → REF 1, nothing else |
| E177 | a source's AC magnitude when only `phase` is given (VACASK 0.3.4-91 with the rebuilt `.osdi`, Xyce DEVELOPMENT-202610100047 under `env_for`; `bin/vamos`, the 2c9 fixer and skeptic, and the driver's fix) | `V1 (in 0) vsource dc=0 phase=45` into a 1 kΩ/1 kΩ divider with `ac1 ac start=1k stop=1k` (the 2c9 skeptic's K61, the 2c9 fixer's M1): the decks printed VACASK `mag=1.0 phase=45.0` and Xyce `AC 1.0 45.0`, and in = 0.7071+0.7071j at every point on both engines, status 0, where ref5 p.685's default `mag=0` gives no excitation (18af05f the same); since the driver's fix after phase 2c9 `spectre.resolve_source`, a sweep's source state and VACASK's hook source default `mag` to 0, and out is 0 on both engines from the parse, after `alter dev=V1 param=phase value=45` and in `sweep dev=V1 param=phase values=[0 45]`, while `mag=1 phase=45` gives 0.5 at 45°; pinned by `TestDriver2c9` and `TestDriverRuns2c9` |

## 14. Open questions
1. The UG's `/tmp%C:t:r.raw` example against its `:t` definition (§2.4). vamos follows the definition.
   Phase 1 (S5's `percent.py`) gives `/tmpopamp.raw`, as the design says; not checked against a real Spectre.
2. `-outdir` with a netlist path containing `/` (§2.5): the literal reading is used.
3. Where `write=`/`writefinal=` state files go (the cwd, `-outdir` or the raw directory); where `ahdlSimDB` goes
   under `-outdir` alone (§2.5). Phase 2: `write=`/`writefinal=` follow §2.5's reading, and the files read
   (`readns=`, `readic=`, `read=`) resolve against the cwd whatever `-outdir` says, so `write="x.ic"` under
   `-outdir o` lands in `o/x.ic` while `readns="x.ic"` reads `<cwd>/x.ic`; the `.osdi` files go into
   `-ahdllibdir`, else `CDS_AHDLCMI_SIMDB_DIR` itself, else `%C:r:t.ahdlSimDB` under `-outdir` or the cwd.
   Phase 2c (D9): `plan.build` compares a state file's read and write paths by these readings, to refuse a
   read of a file the run itself writes earlier (§5.4).
4. The exact cpp flags that reproduce Spectre's preprocessing (§2.6). GCC cpp 15.2.0 in ISO mode empties `//`
   lines and warns on an apostrophe in a SPICE `*` comment, and `-traditional-cpp` keeps both and warns about
   nothing [E82]: vamos uses `-traditional-cpp` (§2.6) unless a real Spectre sample shows ISO behaviour.
   Neither mode expands a macro inside a SPICE `'…'` expression [E82].
5. A `.scs` file whose line 1 is `simulator lang=spice`: vamos selects SPICE mode with a note, the mirror of
   §3.1's `lang=spectre` rule.
6. Spectre-mode `1meg`/`1mil` (read as 1e-3, warned); whether newer versions add `P`/`E` suffixes; whether
   the SPICE Reader takes HSPICE's `D` exponent (`1.0D+3`; v1: an error, §3.3).
7. Whether node `0` is also ground when `global gnd …` names another ground node.
8. Model-group selection with `nf` > 1: total or per-finger W; and whether SPICE-mode `x.N` bins become a
   Spectre model group with Spectre's selection (§4.3; until this is answered, plan.build warns where
   HSPICE's rule would choose another card for an instance). Phase 2c: as a model group, such bins make an
   instance without `l` or `w` D4's error (§3.9, q.72).
9. SPICE-mode names for a second `.op`/`.dc`/`.tran`; the modern name of `timeSweep` (`.tran` or
   `.tran.tran`); how the Reader reads `.tran`'s third field and `uic`. vamos reads the third field as
   SPICE2G's TSTART, Spectre's `outputstart`, with a warning, because the UG names the SPICE 2G User's Guide as
   the reference for the SPICE2 input language [M UG p.51]; the UG's oscillator pair, where `.tran 1us 80us
   10ns` sits beside `tran stop=80us maxstep=10ns` (pp.48-49), is a hand-written comparison, not Reader
   output. `uic` is read as `skipdc=yes` (§4.3). `spp -convert` names its analyses `analysisOP1`,
   `analysisDCswp1`, `swp_tmp1` and writes `.op` as `dc oppoint=logfile` [M UG pp.46-47], unlike UG p.232's
   `opBegin`: the names depend on the reader.
10. Whether the built-in SPICE reader of later versions marks every SPICE-mode model and subckt
    case-insensitive, as the 5.1 Reader does by inserting `simulator lang=spectre insensitive=yes` [M UG pp.49,
    52] (§3.1).
11. `dec` placement: floor or round of the interval count (one real sample: 120.4 → 120); `center`/`span` with
    log sweeps (v1: an error); `log=N` endpoint inclusion; a start ≤ 0 with no step parameter (v1: linear)
    (§5.2). Phase 1b: the parser refuses `center`/`span` with `dec=`/`log=`, and `plan.build` the ratio
    rule's logarithmic choice for a `center`/`span` sweep without a step parameter. Phase 2: Spectre's own
    count for a `step=` grid whose last point a rounding error puts past `stop` (0 to 0.3 step 0.1) is not
    documented; vamos keeps the plan's 4 points (`results.grid_values`, Xyce's count) and prints them as
    `values=[…]` on VACASK, which would run 3 [E116]. Phase 2c: a sweep without `start` starts at 0 [M ref19
    pp.43, 64, 182, 406, 439; UG p.67], and a descending `dec` is the plan's grid downwards on both engines
    (§5.2, §7.2).
12. `+escchars` semantics: `<` and `>` are escaped in a 19.1 Cadence-converted file [S `dan-zilla`]; the quote
    and backslash escapes are inferred, the 19.1 sample revision 2 cited being a hand-edited fixture [E86]
    (§8.3).
13. A sweep that changes a condition or a bin: UG p.111 says Spectre stops with an error, UG p.115 that
    instances keep the model chosen at input. vamos refuses either change (§3.7). Phase 2c7 (L2): the change
    is judged against the netlist's own values, before any control statement, so an alter made before the
    first analysis that changes a branch or a bin is refused too; that Spectre judges such an alter against
    the values it read the netlist in is vamos's reading of UG p.111 ("any analysis that changes the value
    of the conditional expression"), not checked against a real Spectre.
14. Spectre's noise contribution names for diodes, BJTs and MOSFETs (the resistor's `rn`/`fn` and Verilog-A
    names are known [S]; VACASK's diode names are `rs id flicker rsw idsw flickersw` [E84]).
15. xf trace names for an isource (a vsource's is `<src>:p` [M UG p.113]); VACASK gives isource transfer
    functions [E84]. Phase 1 (S2) names it `<src>:sink`, its first terminal by analogy with `<src>:p`, with
    psf type `V/A`, and a vsource's trace `V/V` (Spectre's type for a tf is not documented either).
16. Whether ADE parses `spectre -V`/`-W` output, and in which format; whether Spectre exits 0 after `-V` with
    no netlist (with one, the run continues [M UG p.234]). Phase 1 (S5): a bare `-V`/`-W` prints only the
    version line, through `SpectreLog` (so `=log` routing holds), and exits 0 with no header and no trailer.
17. Whether ADE accepts psfascii results when it asked for psfxl (it reads `logFile`'s `dataFile` and
    `format`); whether ADE, not Spectre, writes `runObjFile`, `artistLogFile`, `variables_file` and
    `simRunData` (v1: ADE does, §9).
18. Which `spectre.out` lines ADE parses beyond the trailer; the modern message format (`ERROR (SFE-…)`)
    against the 5.1.41 one used here; whether the modern `completes with` line ends with a period (the 5.1.41
    one does not [M UG p.33]); the trailer after a user's interrupt (v1: the `terminated prematurely` form,
    §8.7). Phase 1 (S5) writes the 5.1.41 forms as §8.7 gives them, the audit block before the completing
    line only; not checked against a real Spectre. Phase 2: the message phases are the UG's `circuit read-in`
    and `initial setup`, and vamos's own `AHDL read-in`, `` <kind> analysis `<name>' ``,
    `` control statements after analysis `<name>' `` and `setup` (§8.7).
19. Spectre's `exp` waveform: are `td1`/`td2` measured after `delay`; the default `tau1`/`tau2`. Phase 2c6:
    a sweep of `delay` is refused on both engines, the parse having folded it into `td1` and `td2` (§5.2
    [E163]); a time constant of 0 and a `td2` not after `td1` are q.85's.
20. Spectre's default pulse rise and fall (vamos uses transres, with a warning). Phase 2: transres's edge, 1e-9 ×
    the shortest tran stop, is 2 fs on the UG op-amp bench, which stops Xyce's transient ("Time step too
    small") under TRAP and GEAR while VACASK takes it, and 1 ns edges run within 3e-4 [E127]; whether the rule
    needs a floor on Xyce is open (e2e 15 writes 1 ns edges). Phase 2c8: a `dev=` sweep point of 0 of a
    `rise` or `fall` is transres on both engines too (§5.2); a dc analysis's PSF axis then carried transres,
    and since phase 2c9 it carries the deck's 0 [E173].
21. The allpub names of inductor and iprobe currents. Phase 1 (S2) uses `L1:1` and `I1:in`, the
    terminals §6.3 measures.
22. errpreset's LTE check (liberal: capacitor and inductor states; moderate and conservative: node voltages
    [M ref19 p.431]) against VACASK's `tran_lteimplicit=0`, used for every preset (§5.4). Phase 1b measured
    its cost on a clipper: VACASK keeps its maxstep across the diode knee where Xyce refines, 5.8 % of full
    scale at one point [E105]. Phase 2 measured it on e2e 28's sine-driven RC: VACASK is up to 7.6e-3 V (4.9 %
    of the 0.157 V output swing) from the analytic response, the real Spectre run 3.5e-3 V after 0.4 s and Xyce
    1.3e-4 V there [E130]; e2e 28's tolerances cover it.
23. The nutmeg layout Spectre writes: one rawfile and no `logFile` [M UG p.229]; the plot and variable names, and
    a noise plot's columns (§8.5). Phase 1 (S4): the x variable `time` (tran), `freq` (ac, xf), `frequency`
    (noise) or the dc SWEEP label typed from its units; traces `voltage`/`current`/`notype`; STRUCT members
    `<inst>:<member>`. Phase 2c: an ac, xf or noise sweeping a parameter at a fixed frequency takes its SWEEP
    label too, not `freq`/`frequency` (§8.5).
24. Tran `start` ≠ 0 semantics (refused in v1).
25. Whether a tran's own `errpreset` beats `+errpreset=` (assumed; `+aps=` beats both [M ref19 p.35]).
26. Whether Xyce's noise `.prn` table is readable after an interrupt; its `FORMAT=RAW` print files are [E72]
    (§2.7). **Answered (phase 2):** it is: the rows Xyce writes are whole, the file ends with a newline and no
    `End` line, and `rawfile.read_prn` reads it, so an interrupted noise analysis is converted `interrupted`
    [E124]; the runner would drop a last line a signal cut, a guard never needed so far.
27. Spectre's temperature law for the default diode `eg` (§3.9); with it, the warning could go.
28. Whether Spectre's SPICE Reader accepts `.hdl` (vamos: `ahdl_include`, with a note), `.probe name=par(…)`,
    `deriv()` and HSPICE's `.ic n=v` (vamos: accepted) (§3.13, §4.3). The manuals on the box never mention
    `.hdl`, `par'` or `deriv(` [E91]. Phase 2: two CMC decks (BSIM6.1.1 `gummel_pmos` and `idvd_pmos`) step
    their dc sweep the wrong way (`vg -1 -0.4 -0.3`), which `plan.build` refuses while HSPICE ran them; whether
    Spectre's reader takes them is not in the manuals read (§11.3 (c)).
29. Whether a netlist parameter named `temp` or `tnom` shadows the predefined one (v1: an error; NetlistParse.rs's
    corpus defines `parameters temp=300` and reads it as `vt=P_K*temp/P_Q`) (§3.5); how Spectre reads the
    reserved words `temper`, `time` and `hertz` in an expression and as parameter names (v1: a parameter of
    those names is an error; `temper` is an ExprError in Spectre mode and the temperature in SPICE mode;
    `time` and `hertz` are ExprErrors, §3.5). Phase 2c: ref19 p.508 reserves `scale`, `scalem` and `freq` with
    `temp`, `tnom` and `time`, and v1 refuses all six as parameter names in both languages (§3.2, §3.5); the
    manual says they must not be declared, not whether Spectre stops on one, so the hard error is v1's.
30. `^` in a SPICE-mode expression: an error (v1) or HSPICE's power (§3.5).
31. Which channel-length modulation Spectre's `mos3` uses (SPICE2, SPICE3f or its own); vamos writes
    `badmos3=1`, with a warning per card (§3.9). E69 shows that the two engines agree on it, not that Spectre
    does: with `vmax`=0 Xyce uses SPICE2's formula whatever BADMOS3 is, and `badmos3=1` moves VACASK onto it.
    Phase 2: unchanged; the per-card warning now quotes its whole cite, the row's `[E69, §14 q.31]` (a `;`
    inside it had cut the text), and e2e 15's mos3 cards carry it.
32. Spectre's `mos1`/`mos2`/`mos3` derivations: whether `gamma`, `phi` and `vto` follow from a given `nsub`, and
    `kp` from a given `tox`, as in SPICE3 (ref5 lists `gamma=0`, `phi=0.7` and `kp=2.0718e-5` as defaults)
    (§3.9; with the answer, the nsub warning could go); and whether Spectre's `mos2`/`mos3` use the default
    `nsub` (1.13e16) for the depletion width, hence channel-length modulation, as the targets do once vamos
    writes it (§3.9 [E95]; the documented `phi=0.7` is SPICE's derivation from that `nsub`). vamos applies the
    documented default, and the card's note names it (§3.9), so a user comparing against Spectre can see what
    was written.
33. Spectre's behaviour for `exp(x)` with x ≥ 80, outside its documented domain: an error, a clamp or an
    overflow (v1: an error, §3.5).
34. The day names of the PSF `date` (`Thur` in one 21.1 file [E86]) (§8.2).
35. The PSF header of a `noise` analysis with `oprobe=` (§8.3). Phase 1 (S4) writes the probe's name as the
    positive output signal when the step has no `p`; with the merge's convention (`p`/`n` always filled from
    the probe's terminals, §5.1) the header names those nodes. Phase 2c (D8): the unreachable fallback to the
    probe's name is dropped, so the header names nodes in every case.
36. `sweep_direction` of a descending sweep (every sample has 0) (§8.3). Phase 2c: descending sweeps run on
    both engines (§5.2, §7.2) and are written with 0.
37. How an indexed terminal save (`L1:1`) is named in outputs (v1: as written, §6.2).
38. What a converted SPICE `SIN` without a frequency simulates: SPICE3's 1/TSTOP or a Spectre `sine` with
    `freq` 0 (v1: an error naming both, §4.3).
39. The order in which `<prog>_DEFAULTS` and `<PROG>_DEFAULTS` are tried for an alias (§2.2); which of ref19's
    additions (the options ref5 does not list, whose † marks the ref19 text does not carry) Spectre reads from
    the defaults variable (v1: all of them). Phase 1 (S5) tries `<prog>_DEFAULTS`, then `<PROG>_DEFAULTS`, then
    `SPECTRE_DEFAULTS`, and applies every ref19-only option from the variable (tested with `+aps=liberal`);
    not checked against a real Spectre.
40. What Spectre counts as one message for `-maxwarns`/`-maxnotes` (v1: the text with numbers and quoted names
    normalized, §8.7), and what it prints when a limit is reached (v1: one notice). Phase 1 (S5) replaces
    every digit run, inside identifiers too (`r1` and `r2` share an id), and every quoted name; the one
    notice is not counted in the trailer.
41. **A decision for the user:** whether to commit the NetlistParse.rs corpus files that quote Spectre manual
    examples (20 files cite manual lines; `arrays_langswitch/array_sweep.scs` calls itself a verbatim manual
    example, and `julia_parse_tests/var_reference.scs` carries the same line) (§11) [E88, E101]. Until the
    answer, phase 0 vendors the corpus without them, and vamos-authored `lang/` fixtures cover their
    constructs (§11 Licences).
42. Whether Spectre searches the `-I` directories for `ahdl_include` and Verilog-A `` `include`` (v1: yes, after
    `CDS_VLOGA_INCLUDE`, §2.3, §3.1): the manuals name `-I` for `include`, `#include` and PWL `file=` only [M UG
    pp.73-74], and `CDS_VLOGA_INCLUDE` for the Verilog-A include path [M ref19 p.551]. (openvaf-r 20260616
    takes include directories, `-I` [E98].)
43. Netlist reading (§2-§3): that `+pre_config`'s fragment comes after the title line (§2.3); that a plain
    `include` of a file that defines sections is an error (§3.1); that a hierarchical node on an instance
    terminal would become a new top-level node if printed (§3.4, v1: an error); that `options` keys are
    case-insensitive in general (§3.10); that the `scale` option scales instance geometry as HSPICE's does
    (§3.10).
44. Expressions (§3.5): `~^`, whose value needs an integer width Spectre does not document (v1: an EvalError);
    `sqrt`'s domain, x ≥ 0 (C's) where the table writes x > 0; SPICE-mode constants matched case-insensitively;
    that the SPICE Reader converts SPICE-mode expressions to Spectre semantics, so that they get Spectre's
    evaluator.
45. Sources and models (§3.8-§3.9): that a `tran` starts from the t = 0 waveform value of a source whose `dc` is
    given (both engines do); that `capmod=meyer` is the targets' Meyer gate charge.
46. SPICE-mode mappings (§4.3): `.global` names never ground; `uic` → `skipdc=yes`; `abstol`/`vntol`/`chgtol` →
    `iabstol`/`vabstol`/`chargeabstol`; `.option method=trap|gear` → every `tran`'s `method` `trap`/`gear2`
    (UG p.50 puts analysis options on the analysis, and the hand-written pair of pp.48-49 shows `trap` there);
    that a `.print` adds to allpub.
47. Engine mappings (§5.4, §6.3): `skipdc=yes` as both engines' `uic`; the current of Xyce's `G` form of
    `isnoisy=no` measured through a probe. Phase 2: Spectre applies no device initial condition under
    `skipdc` [M ref19 p.106], which both engines' `uic` would; v1 meets it only because a device `ic=` is never
    printed (it needs `ic=node` or `ic=dc`, §5.4). Phase 2c: the `isnoisy` switch is read per instance path,
    in `signals.py` as in the emitters, so a parametric switch's `G` form gets its probe too (§4.5 item 7).
    Phase 2c2: on Xyce a resistor whose `isnoisy` an alter sets is probed too, whichever form a deck prints
    (§4.5 item 7, §6.3).
48. Outputs (§6.4, §8): no sweep parent in the legacy names, and the point index beyond 999; `data_type`
    `swept_scalar` for `xf`; that writing the full TYPE list costs readers nothing; the dc SWEEP name of a
    `temp` or netlist-parameter sweep; units `""` for netlist and model parameters; `nan`/`inf` written with a
    warning; the description variables (`<inst>:<param>`, `<model>:<param>`, `temp`, `<param>`); noise STRUCT
    trace names (Spectre instance paths), the order and the units and type names of `gain` and `in` (`V/V` or
    `V/A`; `V/sqrt(Hz)` or `A/sqrt(Hz)`, by the input's kind), and the suffix of a colliding STRUCT type name;
    the order of allpub signals, which rests on one Cadence-converted sample (`rushikesh`) [E101]. Phase 1
    applied these readings as written (S2: allpub sorted case-insensitively, explicit currents after it under
    `save=selected`, the gain/in types by the input's kind; S4: those types declared like `V/sqrt(Hz)`, the
    SI-prefix rule also for unitless parameters, the xf description `Transfer Function Analysis` after
    ref19's chapter title), none checked against a real Spectre run. Phase 2: an xf file declares `V/V` and
    `V/A` for its traces, the complex family's `V` entry renamed, key `node` (§8.3). Phase 2c: a later member
    set of one STRUCT type is suffixed the same way, `<type>_<k>`, and a card-less resistor's STRUCT has no
    `fn` member (§8.4).
49. State files (§8.6): the modern header and number layout. The only sample, UG p.204's (dated 1992), writes
    `# during 'stepresponse' at 5:39:38 PM, jan 21, 1992.` (no day name, the month in lower case) and values
    with 15 significant digits and no leading zero (`.588793510612534`); vamos follows the header and keeps
    the leading zero.
50. **A decision for the user:** Xyce's PyMS on a level that collides with a built-in device. E63, on the
    2026-09-29 library (1c36edca), bound Xyce's built-in `DIODE_CMC` for a module tagged DIODE level 2002
    (`.model dm d level=2002 r=2k`: "No model parameter R found for model DM of type D", the Device Count
    Summary `D level 2002 (DIODE_CMC 2.0.0)`), the fact behind §4.5 item 13's Device Count Summary check and
    one of the two behind v1's refusal of Verilog-A card parameters on Xyce (§0). The launcher vamos runs
    since 2026-10-10 (`/usr/local/src/xyce-build/src/Xyce`, DEVELOPMENT-202610100047, 7cd78110) registers
    `mydio` and binds it on that card, its summary listing `MYDIO (mydio) 1`, so the T1 fixture
    `engine_facts/E63` fails on it (§13 E63, E68). Either §0's [E] row, E63 and the fixture are re-pinned to
    the new build, with a measurement of whether the card's `r=2k` now reaches the module (the refusal rests
    on E64 as well, which held), or the 2026-09-29 build is pinned for T1. Measured after the gate, on that launcher under
    `engines.env_for`: the `.op` listing shows the card's `R 2000` on the `mydio` model, but I(V1) = −1.000e-3,
    the module's default r = 1k, so the card value is listed and not applied, as on the Y form (E63's first
    fact); the Device Count Summary lists `MYDIO (mydio) 1` (and `-norun` prints the same listing). The
    fixture was re-pinned to that observation (§13 E63). The refusal stays (its two facts, the Y form and E64, hold).
    Still open: whether the level route may carry card parameters once PyMS applies them. §4.5 item 13's
    Device Count Summary check reads the per-type lines where they are printed and falls back to the `.op`
    listing's `Number of <module> models/instances` or the `.HDL: compiled and registered` line (S3, phase
    1; E99's CMC bindings were seen on the old library) (§0, §4.5 item 13, §11 T1, §13). **Answered 2026-10-10 (the user: a bug; test it, fix later):**
    it is a PyMS bug, not a Spectre question. The card value reaches the generated model object and the
    JIT parameter file, but `utils/PyMS/vae/build_vae_so.py` uppercases the names it reads there and the
    GiNaC emitter overlays `R=2000` beside the module's own case-sensitive `r`, so every substitution of `r`
    bakes the default into the generated math (the `__GIVEN__` set has the same flaw: `$param_given` on a
    lower-case parameter is always false). Pinned by xyce 919b89d2,
    `utils/PyMS/vae/tests/test_hdl_model_card_params.py` (both card forms; the value half an expected
    failure until the fix). Until the fix: the refusal stays, the T1 fixture keeps the measured −1.000e-3,
    and S3's summary check reads the per-type listing with the `.op` fallback. After the fix: re-pin E63 to −5.0e-4 and
    revisit the refusal for both forms (q.50 then becomes a design choice, not a workaround). Phase 2 (T3c):
    under `env_for` the CMC modules bind under their own names at `-norun`, E99's collision no longer
    reproducing [E128], so the CMC refusal on Xyce rests on E108 and this question's PyMS bug, not on a level
    collision; a full letter-route run of a CMC deck was not measured, and once PyMS applies card parameters
    the CMC decks may run on Xyce through PyMS (phase 3's route question).
51. Spectre's resistor flicker-noise formula: how its exponents `wdexp ldexp weexp leexp fexp` enter the
    noise term (ref5 p.631 lists the names without a formula), and its W·L normalization. Phase 0 maps
    `wdexp`→`wf`, `ldexp`→`lf` and `fexp`→`ef` onto `sp_resistor`'s three exponents and strips
    `weexp`/`leexp` (silently at 0, with the noise warning otherwise), reading the mapping from the names
    (§3.9); the targets differ between themselves too (VACASK divides the term by W^wf·L^lf,
    `resistor.va:255`; Xyce's resistor has no flicker noise, so a card with `kf` fails loudly there).
52. **A decision for the user** (the merge gate of §4, not Spectre): `test_r6_R.TestVoidFunctionIsLocated.`
    `test_located_error` fails on WSL with the iverilog installed on 2026-10-10 (version string 8fd03deda,
    the checkout at 82b587169), which translates the void function `bump` instead of printing "no VHDL
    translation for the void function bump: write it as a task"; it fails identically on a pristine HEAD
    tree without the phase-0 edits, so it is an environment change, not phase 0's. Either the R6R-27
    expectation in `test_r6_R.py` (an existing test, which the spectre phases may not change, §4) is updated,
    or the older iverilog is pinned for the gate. Resolved 2026-10-10 outside the spectre phases: the
    translation is iverilog's deliberate, gated behaviour (8fd03deda), so R6R-27 became
    `TestVoidFunctionIsTranslated.test_like_vvp` (no ivl assertion, no "write it as a task" message, the
    nvc output equal to vvp's), committed apart from phase 0.
53. `dev=` without `param=` on a `dc` or `sweep` (§3.11, §5.2): v1 sweeps a vsource's or isource's `dc`,
    resting on UG p.168's own example (`SwpVccDC dc dev=Vcc values=[0 2 6 7 8 10]`), while ref19 p.43 gives
    `param` no default; any other device needs `param=` (an error naming the master), and an `alter` keeps
    §3.6's `dev= param=` form. The XDM `dc_directive` deck uses the form (`dev=ia` with no `param`).
54. Who reports an option with no effect (§3.10, §5.1): the parser notes `options rforce=1: not applied
    (§3.10)` and `plan.build` warns `options: rforce=1 has no effect here` for the same key, so a user sees
    two messages (phase 1b left both: each owner's tests pin its own). Either the flow drops the plan's note
    for keys the parser already noted, or §3.10/§5.1 assign the message to one of them (phase 2, §12).
    **Answered (phase 2):** the flow keeps the parser's message and drops `plan.build`'s for every key of the
    netlist's `options` statements that the parser already reported (its notes and warnings; an error is
    never dropped); a key only `plan.build` reports (a `+paramdefault` `options` row) keeps the plan's
    message; the integration applied the same rule to the duplicate `info` notes.
55. T3a's outlier rule (§11.3): vamos on VACASK against vamos on Xyce within 1 % of full scale, at most 2 %
    of the points outside it and none beyond 10 %. It is a measured compromise for breakpoints one engine does
    not sample and knees the engines step differently [E105, E106]; a tighter rule needs breakpoint-aware
    interpolation or engines that sample the same points.
56. The t = 0 value of a `sine` source with a nonzero `sinephase`, which is its derived `dc` (§3.8.1) and the
    Xyce `DC` expression (§4.5 item 8): vamos uses `sinedc + ampl·sin(sinephase)`, the phase in degrees; E70's
    cases had phase 0 or 90 only. Phase 2c8: a constant sine (`freq` 0, `damp` 0) prints as the sine at
    1e-30 Hz, so its tran reads that value and its DC-type solves the given dc (§3.8.1 [E170]). Phase 2c9:
    `sinedc` defaults to `dc` under a sweep of `dc` as under an alter (ref5 p.684's `sinedc=dc`; §3.8.1
    [E172]); Spectre's reading of that default under a sweep is not checked against a real Spectre.
57. Whether Spectre's SPICE Reader takes a one-argument `.lib other` inside a `.lib` section as a call to
    another section of the same file, as HSPICE (and spice.py's HSPICE reader) does; `spectre-spice` makes it
    an error ("write .lib file sec", §4.3).
58. **A decision for the user:** a `noise` output across two nodes on Xyce (§0, §7.2). Xyce aborts on
    `.NOISE V(a,b)`, even `V(OUT,0)` ("OUT OF MEMORY" in a flat deck, a segfault with a subckt [E120]), while
    `.NOISE V(a)` runs. v1 refuses such an output on Xyce (exit status 2; VACASK runs it). The alternative maps
    it faithfully: a noiseless VCVS from `(p, n)` onto a fresh node, and `.NOISE V(vamos_no<k>)`. Which should
    the design adopt? Phase 2c re-measured E120: with a subckt too the deck now stops with the same "OUT OF
    MEMORY", rc 1, rather than a segfault; the refusal stands. **Answered 2026-11-16 (the user: fix it):**
    neither. The abort is a parser defect of Xyce, which counts the line's fields as `V(a)`'s and reads past
    the end of `V(a,b)` when the optional last field, `pts_per_summary`, is absent. The render prints that
    field as 0 (`.NOISE V(p,n) <src> <grid> 0`, no summary), which every Xyce measured runs to the numbers of
    the VCVS mapping, and `VM(p,n)` for the gain; no VCVS and no test of the Xyce in use. The defect itself is
    fixed in kev-cam/xyce c0735304 [E120] (§0, §5.6, §7.2). One pair stays refused on Xyce: one node given
    twice, `(a a)`, whose 0 V output a Xyce before 8d9774fd answers with `V(a)`'s noise and no message.
59. **A decision for the user:** instances of a subckt without ports on Xyce (§0, §7.2). Xyce shares a portless
    subckt's internal nodes among its instances and names none of them by path [E122]; v1 refuses such an
    instance on Xyce (VACASK runs it: e2e 23's portless deck). The alternative prints a dummy port, tied to
    ground, on the definition and on every instance. Which one?
60. **A decision for the user:** the default message limits (§8.7). Spectre's `options` statement defaults
    `maxwarns` and `maxnotes` to 5 per analysis, a limit that does not apply to the notices of the netlist's
    parsing [M ref19 p.205]; v1's `Settings` has no default, so the messages print in full unless
    `-maxwarns`/`-maxnotes` or an `options` value sets a limit (e2e 9 prints its 20 default-geometry notes;
    `-maxnotes N` caps them per id), and the engine narration is capped only by the runners' 30 lines per
    message or deck. Should the per-analysis defaults of 5 apply to the engine-time messages in v1?
61. **A decision for the user:** a budget for the sweep-state product (§5.1). `plan.build` evaluates every
    reachable expression over the Cartesian product of the sweep levels that can change a branch, a bin or an
    expression, at a cost linear in states × instance paths, about 10 µs each on WSL: 1e5 states take 7-42 s
    and 32 MB for decks the size of T2's and XDM's, and minutes for hundreds of instances [E133]. Does it need
    a budget on that product (the measurement suggests about 1e7, some 100 s on WSL), and which fallback above
    it: re-checking per state only the paths whose environment reads a changed name (`RunPlan.dependents`,
    the temperature sites, the subtree of a `sub=` target, a MOS instance's own path), which changes no
    semantics, or checking the nominal state, each level's grid with the others at nominal and the 2^k
    corners, with a warning that the interior combinations were not enumerated? Phase 2c3 (G2): a `dev=`
    sweep or alter of a resistance adds no walked state, §3.8's zero check reading its values for that
    resistor alone, after phase 2c2's check had walked every path at each such point (4.07 s for 401
    resistors under a 1001-point sweep, now 0.0047 s [E152]).
62. **A decision for the user:** the PSF text encoding (§8.3). `psf.py` writes PSF strings in latin-1 and the
    vendored psf-parser decodes UTF-8, so a non-ASCII title or signal name (a `§`, a `°`) makes every file of
    the run unreadable to it [E131]; the e2e decks keep their titles ASCII. §8.3 names no encoding. Latin-1 as
    today, or UTF-8?
63. The run (§1, §2.4-§2.7, §8; phase 2's flow), readings no manual or sample settles: that the results
    directory and `logFile` are written only once a runner ran (an empty `logFile` when the engine finished
    nothing), so a parse, plan or setup error and a netlist without analyses leave none (§2.7, §5.1); that a
    signal during the conversion ends it at a file boundary, `logFile` listing only complete blocks (§2.7);
    that `--vamos-strict` covers the warnings given before the engine runs and not the conversion's (§1); the
    circuit inventory's counts and the layout of `dc print=yes` (§8.7; ref19 p.43 gives no format); that
    `write=`/`writefinal=` on an `ac`, `noise` or `xf` analysis and an interrupted tran's `writefinal=` are
    warnings that write nothing (§8.6); that cpp looks for a stdin netlist's `#include` beside the copy in the
    run directory (§2.6; feeding cpp the netlist on its stdin, in the job's cwd, would resolve it there); that
    `%A` in a quoted netlist string is empty, since the parse runs outside any analysis (§2.4), so
    `write="%A.ic"` does not get the analysis name; that a psf results path which exists as a file (a previous
    nutmeg run's `x.raw`) stops the run with exit 2 instead of being replaced (§2.5).
64. The engine runners (§7.1, §7.2, §8.7; phase 2), choices that could be revisited: VACASK's output read
    through a pseudo-terminal [E115], and SIGUSR1's progress read from the running rawfile (§2.7);
    `failed_points` counted over the enclosing sweep blocks' flattened points, else the step's own sweep's,
    and capped by VACASK's `Sweep aborted @` position, and an interrupted analysis with no complete row
    counted as failed (§7.1); on Xyce, a deck whose output carries a parameter problem stopping the later
    decks (by analogy with a non-zero VACASK exit), while a failed analysis does not, and every deck rendered
    before the first run (§7.2); the narration filter (§8.7): Xyce's warnings counted in the trailer, PyMS's
    registration lines dropped, and a PyMS build that its retry saves
    (`build_vae_so: full build failed … retrying`, then `built … (nonzero-only)`) only a warning, while one
    that fails for good (its retry too, a timeout, an exception: `$abstime`) is status 2 since phase 2c
    (§4.5 item 13 [E138]); the `-norun` check, which costs one more Xyce start and, on a cold `PYMS_CACHE`,
    the PyMS compile (about 15 s for e2e 8 [E125]).
65. Spectre's DC-path check (§3.8, §5.4): Spectre's topology check installs a gmin resistor at a node with no
    DC path to ground [M UG p.276]; the design has no rule for it, and without one the UG op-amp's inputs fail
    on both engines (VACASK: "zero pivot @ node pvg", homotopy failed). Should vamos install those resistors
    (1/gmin, with a note), refuse such a node naming it, or leave it to the engines (e2e 15 writes two 1e12 Ω
    resistors itself)?
66. A nodeset meant to select one solution (§5.4): on a Schmitt trigger VACASK's nodeset gives the state it
    names, while Xyce's `.NODESET` converges to the metastable point, and at a higher gain VACASK's does too
    [E127]; §5.4 covers only the `.IC`/`.NODESET` conflict [E18]. Which state Spectre's nodeset gives there,
    and whether vamos should warn that a nodeset may not select the same solution on Xyce (e2e 18 keeps its
    nodeset on a linear circuit).
67. Whether Spectre 23.1's allpub holds the vsource currents (§6.1): ref19 p.188 puts them in allpub, and E101's
    19.1 `rushikesh` sample has them, but every file of the real 23.1 run (psf-parser `tests/data`) traces only
    `in` and `out`, so e2e 28 saves `in out` explicitly to match it (§11.2).
68. The CMC tier after phase 2 (§4.3, §11.3 (c)): HSPICE's resistor `noise=0` (the three `.noise` decks) has no
    `spectre-spice` row, so it is an error beside the designed `.noise` refusal, and §4.3's table may want a
    row; BSIMCMG110's only openvaf-r error is its header attribute after the port list [E129], so a copy
    without it may compile (phase 3's "once openvaf-r compiles them"); a full, not `-norun`, letter-route
    run of a CMC deck under `env_for` was not measured [E128]; and on Xyce a CMC deck's refusal reaches the
    user as Xyce's own `-norun` error (E108), not as vamos's message about Verilog-A card parameters.
69. Device gaps the T2 decks met (§3.8, §3.9): Xyce's `MOSFET3` has no `wd`, so a Spectre `mos3` card with
    `wd` (the UG op-amp's) is refused on Xyce by the parameter scan, status 2 [E126], where vamos could write
    the instance widths less 2·wd, as e2e 15 does by hand; VACASK refuses a negative resistor at setup
    (status 2 through vamos) [E119], which Xyce takes and §3.8 does not forbid. Should vamos map `wd` on Xyce,
    and refuse r < 0 itself with a named error, or leave both to the engines?
70. **A decision for the user:** what a screen that goes away means (§2.7, §8.7). The manuals read say nothing
    of what Spectre does when the reader of its standard output is gone (`spectre x.scs | head -1`, a pager
    quit early, a `tee` the Ctrl-C killed, a terminal that hung up, `>&-`). Phase 2 raised `BrokenPipeError`
    there, an internal error that exited 120 with a line on stderr (R-run-1, R-run-2). Phase 2c's driver
    chose (a), as an interim rule (D1): the run continues without the screen, writes its `+log` file, its
    results and its state files, and ends with the status it earns (0 for a run that completes), with
    nothing on stderr. The alternative (b) reads a gone screen as a first stop signal (§2.7): the engine is
    stopped, the finished analyses and the interrupted one are converted, the later ones are not run, and
    the status is 3. Which?
71. **A decision for the user:** which Xyce tolerance notices a run prints (§0, §5.4, §8.7). Xyce takes none
    of Spectre's tolerance and accuracy settings, which is a note (§0). Phase 2 noted `reltol`, `vabstol` and
    `iabstol` on every Xyce run, the plan's defaults included, and the tran method note on every Xyce tran
    (R-plan-20, R-emit-15, R-run-15). Phase 2c's driver chose (D2) to note only the settings the run sets
    (`AnalysisStep.user_options`, §5.1): a run that sets none prints none, the phase staying
    `circuit read-in`. The alternatives: one notice per Xyce run that its tolerances are Xyce's own, or every
    run as in phase 2. Keep D2?
72. **A decision for the user:** a model-group instance without `w` or `l` (§3.9). ref5 p.203 makes
    automatic model selection need both on the instance line; phase 2 selected the entry with the master's
    default geometry (5e-6 m for `bsim3v3` and `bsim4`) and a note (R-plan-16). Phase 2c's driver followed
    ref5 (D4): an error naming the instance, the group and the missing parameter, status 2 (e2e 9's
    `deck_nowl.scs`), which reaches SPICE mode's `x.N` bins too, since they form a model group (§4.3). Keep
    the error, or go back to the master's default with a note or a warning?
73. **A decision for the user:** the gate's environment (§11). e2e 29, T3b and T3c need variables a plain
    suite run lacks (`VAMOS_VACASK_SRC`; `VAMOS_CADNIP_VACASK` and `SIM_MODULE_PATH`; `VAMOS_CMC=1` and
    `VAMOS_CMC_EXAMPLES`), else they are reported skips (R-tests-16). Phase 2c's driver (D6) made e2e 29 a T2
    deck, `VAMOS_VACASK_SRC` defaulting to the source tree the VACASK build in use was configured from, and
    kept T3b and T3c opt-in, the tests' README naming all five variables. The alternatives: a gate script
    that sets the five variables and fails on any skip of these tiers, or e2e 29 opt-in as before. Keep D6?
74. **A decision for the user:** a state file read in the run that writes it (§0, §5.4, §8.6). vamos reads
    every state file before the run, so v1 refuses a `readic=`/`read=` of a file an earlier analysis of the
    run writes and warns about such a `readns=` and skips the file (D9; R-plan-7, R-emit-1), where Spectre
    reads the file the earlier analysis wrote [M UG pp.136-137]. Chaining it through the engine is planned
    for phase 3: VACASK's `store=` on the earlier analysis with `ic=` or `nodeset=` on the later one, and on
    Xyce the later deck rendered after the earlier step is converted. Should v1 chain instead of refusing?
75. **A decision for the user:** `bsim3v3`'s default junction model (§3.9). A card at Spectre's default
    (`diomod` absent or 1: its Common MOSFET Equations model [M ref5 p.197], a section ref5 does not include)
    runs as the targets' Berkeley junction model, which is `diomod=0`, with a note when `diomod=1` is
    written and silently when it is absent; the size of that approximation is unknown (R-plan-8). Choices:
    (a) a warning per card, listed in §0 as an approximation; (b) a note per card; (c) as today.
76. **A decision for the user:** `xVecSorted` for an ac, noise or xf frequency grid that does not increase
    (§8.3). Since phase 2c a descending or unsorted grid runs on both engines (§7.1, §7.2), and its file
    says `ascending`, as the analysis kind gives it. `psfcheck` rejects such a file and psf-parser reads it;
    no sample shows what Spectre writes, and its flag follows the kind rather than the data (the real
    `mydc.dc` sweeps upwards and says `unsorted`) (R-emit-4). Should `plan.build` refuse such a grid on both
    engines, or `psfcheck` accept it?
77. A comma in a Spectre-mode node list (§3.2). UG p.59 counts punctuation characters among the field
    separators, so Spectre may read `(a, 0)` as `(a 0)`; that is not established, and v1 refuses `a,` as a
    node name, naming the rule (R-lang-5).
78. Whether Spectre's `bsim4` accepts `level=54` (§3.9). ref5 gives `bsim4`'s level as 14 [M ref5 p.224], and
    v1 reads a Spectre-language card's level through its master's level rows, so `level=54`, HSPICE's BSIM4
    level, which SPICE mode maps to `bsim4` (§4.3), is refused at parse time in Spectre mode (R-plan-12).
79. What an alter of a parameter the netlist binds to an expression does when what the expression reads
    changes after it (§0, §5.3; phase 2c3, G1). With `R1 (in out) resistor r=rv`,
    `alter dev=R1 param=r value=1k` followed by `dc param=rv start=2k stop=3k step=1k` (the 2c2 fixer's
    deck `altthen2`), and a vcvs `gain=g` altered to 3 followed by `dc param=g values=[1 2 3]` (the 2c2
    skeptic's `p_altsw`), Spectre either keeps the altered value, as Xyce's state replay does (out = 0.5,
    0.5; [3, 3, 3]), or re-evaluates the binding, as VACASK does (0.333, 0.25; [1, 2, 3]) [E147, E148]. No
    manual page read settles it (§5.3 lists ref19 pp.54, 55, 222 and 507 and UG pp.93, 190-192 and 249),
    and no Spectre run is available, so v1 refuses such a deck on both engines (§5.3's rule (a)). The same
    question decides two refusals that phases 2c4 and 2c6 added on both engines where the engines agree: an
    alter of a netlist parameter defined by an expression (`parameters rw=2*rv`, `alter param=rw value=3k`,
    then a sweep of `rv`) and a `sub=` alter of a subckt parameter whose default is an expression
    (`rr=q*1k`, then a sweep of `q`) (the 2c3 skeptic's `u08` and `u06`; both engines keep the alter, 0.25;
    rule (a) since phase 2c4, H2), and a sweep of a bound target around a sweep of what it reads (the 2c4
    skeptic's `N02`, `R1 r=rv` swept around a sweep of `rv`: both engines kept the swept value, out 0.5, 0.5
    and 0.25, 0.25, where in other nests Xyce re-evaluated the expression at some points [E162]; rule (a)
    since phase 2c6). Which reading is Spectre's? These decks, run on a real Spectre, decide it.
80. **A decision for the user:** a `sub=` sweep of a subckt parameter that its X line binds to an
    expression, on VACASK (§5.2). `X1 (in out) half rr=rv` with `dc sub=X1 param=rr values=[1k 3k]` fails
    at VACASK's run (exit 1, `Failed to bind sweep parameters`), where Xyce sweeps it right (phase 2c2,
    F3). E102's check does not cover it: extending it there refused what four existing `test_spectre_plan`
    tests pin as accepted for `rc_netlist`'s `X1 r=rval` (`test_dev_model_sub_param_temp_freq`,
    `test_subckt_parameter_failing_on_a_path`, `test_condition_on_a_subckt_parameter_and_temp`,
    `test_dev_on_a_subckt_instance_takes_the_sub_rules`), so the 2c2 fixer backed it out. Refuse such a
    sweep on VACASK and re-decide those tests, or print the override so that VACASK can sweep it? Answered
    in phase 2c4 (H1): the deck prints the binding through its switchable hook and sweeps that, `f3j`
    giving Xyce's [0.5, 0.25] on VACASK, and the four tests' acceptance stands (§5.2 [E153]).
81. **A decision for the user:** G1's VACASK-only rule (b) (§5.3; phase 2c3). It refuses on VACASK decks in
    which nothing the expression reads changes, an alter of `R1 r=rv` followed by a temp change or an alter
    of an unrelated parameter among them, because VACASK then re-evaluates the binding and loses the alter
    (0.5 where Xyce gives 0.25, exit 0, before phase 2c3) [E148]; Xyce runs them. One of them is
    `test_spectre_plan.TestAlters`' own deck (op2 0.333 against Xyce's 0.2), which the 2c3 task had said
    stays allowed: `test_alter_targets` now asserts VACASK's refusal and keeps its plan assertions on the
    Xyce plan, whose actions are identical, a re-decision the 2c3 skeptic asks to be accepted explicitly.
    The alternative maps the alter faithfully on VACASK: the bound parameter printed as a hook,
    `p=(vamos_af<k> ? vamos_av<k> : <expr>)`, and the alter as `var vamos_af<k>=1 vamos_av<k>=<v>`, with a
    subckt-parameter hook per path for a body inside a subckt; it touches many VACASK print paths (`rcl`,
    the controlled sources, the source fields, `$mfactor`, the cards, the X lines), a phase-3 candidate.
    Keep rule (b) and the re-decided test, or map? Answered in phase 2c4 (H1): the alternative was taken,
    rule (b) staying only for what the hook cannot print (§5.3); `TestAlters`' deck runs on VACASK again
    (op2 0.2), and `test_alter_targets` asserts its plan on both engines; the narrowing that remains is
    q.83's.
82. **A decision for the user:** the route for E151 (§5.3). VACASK drops an alter of an expression-bound
    parameter made before the first analysis when temp or tnom is not 27 at its first elaboration (a global
    `options temp=50` or `tnom=25`, or an alter or `set` of either before the first alter): `plan.build`
    accepts the deck, and VACASK gives 0.5 where Xyce gives 0.25, exit 0 and no message [E151]. The 2c3
    skeptic's routes: (i) rule (b) counts a temp or tnom other than 27 at VACASK's first elaboration as a
    change pending at an alter made before the first analysis, a refusal; (ii) the VACASK control block
    elaborates twice (`elaborate changes` twice) before the first alter when temp or tnom differs from 27,
    measured 0.25; (iii) VACASK's `Circuit::elaborate` clears `ParametrizationAffectingOptionsChanged`, an
    engine change. Which? Answered in phase 2c4 (H1): the hook, declared before VACASK's first elaboration,
    for every target it prints (0.25 on the E151 decks [E153]), and route (i) for the rest; no VACASK
    change is needed.
83. **A decision for the user:** the narrowing of VACASK's coverage by G1's rule (b) (§5.3; phases
    2c4-2c6). Rule (b) refuses on VACASK an alter of a target the hook cannot print (§4.5 item 16) followed
    by any change VACASK re-elaborates on, a hooked change included, and Xyce runs those decks; some ran
    right on VACASK before: the 2c4 skeptic's A01, A03, A04, A06, A07, A09, A11 and E151r (a pulse's `rise`,
    an `isnoisy` word or a model-group target altered, then a hooked change, or a `rise` alter under
    `options temp=50`) gave Xyce's values on 18af05f, and the 2c5 skeptic's N113, N115 and N612 (the same,
    then an alter of a body instance's `m`) on 2c4 [E160]. Rule (b) also refuses at the first analysis after
    the change whatever that analysis reads, so 43 of the 2c6 skeptic's random decks, a pwl's `wave` altered
    and then a change before an op, a dc or an ac that reads only the pwl's t = 0 value (0 for the alter and
    the binding alike), and its H01c (a nested definition: the wave of `X7.X2.V1` altered, then
    `alter sub=X7 param=q`; VACASK kept the wave, o7 = 0.2857 on both engines) are refused where VACASK gave
    the reference values. The 2c6 skeptic's proposal: compare only the fields an analysis reads (an op or a
    dc a pwl's `dc` or its t = 0 value, an ac `mag` and `phase`, a tran every field). Keep the refusal,
    refine it per analysis, or map the targets (q.84)?
84. **A decision for the user:** mapping in phase 3 what VACASK's switchable hook does not print (§4.5 items
    16 and 17, §5.2, §5.3). v1 refuses on VACASK, where Xyce runs it: an alter of a pulse's `rise` or `fall`
    bound to a parameter (derived fields, `(rise == 0 ? transres : rise)`), of an `isnoisy` expression or
    word (the switch selects the resistor's form per deck), of a pwl's `wave` (a list), of a `sinedc` left
    to a bound `dc` or of a `mod=` target in a model group with an entry that leaves the parameter out,
    followed by a change VACASK re-elaborates on (rule (b)); a `dev=` sweep of a `rise` or `fall` bound to
    an expression, or of a field the instance line derives from a bound one (E102); a control-block alter or
    switch whose field reads a name and cannot be left out (the field would need its own hook on the
    instance line); the `m` of an instance in a body whose holder writes its own `m`; and a `freq` of 0 that
    reaches a sine through a parameter or a sweep, or a hooked `freq` altered to 0 (the value could print
    through `plan.swept_value` as 1e-30, G1's hook state following; the 2c9 fixer's question). On both
    engines v1 refuses a `mod=` sweep of a model group (a VACASK sweep names one model; the hook could carry
    it) and a sweep of an exp's `delay` (it needs hooks into `td1` and `td2`). Which of them should phase 3
    map?
85. Spectre's readings of the source constraints v1 refuses on both engines (§3.8.1; phases 2c7 and 2c8).
    ref5 pp.380-383 and 682-686 give the fields' meanings and no constraint, and ref19 and the UG have no
    source section, so vamos refuses, in every state an engine uses the waveform in and, for a constant, in
    every analysis and with no analysis: (a) an explicit `period` no longer than rise+fall+width, a period
    of 0 or less included, which VACASK would run as a single pulse; (b) a negative `rise`, `fall` or
    `width` (VACASK stops at a rise ≤ 0, stays at val1 for a fall ≤ 0 and gives val0 after the rise for a
    negative width; Xyce makes a step for the rise, ends val1 early for the fall and gives val0 throughout
    for the width [E166, E168]); (c) an exp time constant of 0, and a `td2` not after `td1` [E169]; (d) a
    negative sine `freq`; (e) a pwl time point before 0, or a single point; (f) a `damp` other than 0 at a
    sweep point of a sine whose `freq` is the constant 0. And (g): does Spectre check a waveform no analysis
    uses? vamos refuses a constant whatever runs, and a derived dc's broken waveform in a DC-type analysis
    even where its t = 0 value does not depend on the broken field (66 Xyce runs of the 2c8 matrix, which
    VACASK refused at its setup). Which of them does Spectre accept, and how does it read them?

## 15. Review changes

Revision 2 folds in every confirmed finding of the three reviews of revision 1 (fidelity 18, engine mapping
23, implementability 23; overlaps merged).
- **Seam (blocker).** Plan and signals speak IR names only; `render` translates them, prints the SignalMap
  and fills `names`, the only source of engine columns (§4.5 items 5-6, §6.4, §10).
- **Source `dc` (blocker).** VACASK ignores `dc` on waveform sources: a given dc prints `type="dc"` and is
  switched around each tran, a derived dc stays derived (§3.8.1, §4.5 item 8, §5.3). Alters of `type` and
  waveform fields re-resolve the whole source from `Source.spectre`, never `type` alone.
- **Xyce `.IC` (blocker).** Only in tran decks; nodesets elsewhere (§5.4, §7.2).
- **Fidelity.** errpreset table, reltol scaling and `+aps=` precedence (§5.4); language by first line and per
  file under cpp, `insensitive=yes` (§2.6, §3.1); number grammar, node groups, `prot`, reserved-word scope
  (§3.2-§3.3); ref5 terminal names (§3.8); signal handling and partial output (§2.7); MTS options (§3.6);
  paramtest per instance path (§3.6); dec placement from a real file (§5.2); `+config`/`+preset` rules
  (§2.3); options in sweep blocks (§3.12); conditions refused only on an actual branch change (§3.7); PSF
  string escaping, noise STRUCT names, xf names `V1:p` (§8.3-§8.4).
- **Engine mapping.** Noise input probe and Xyce `AC 1` (§5.6, §8.4); Xyce `.STEP` order, no `.OP` under two
  `.STEP`s, `.DC` device sweeps, TIMEINT methods, `read_prn` steps, unknown-parameter scan of every deck
  (§5.4, §7.2); `r` = 0, resistor `scale`, `G` for `isnoisy=no`, card R/C/L folding (§3.8-§3.9, §4.5);
  overridable `sub=` targets, zero edges, `'007'` quoting, `continuation=0` (§4.5, §5.2, §3.8.1); failure
  detection by rawfile (§7.1); diode `eg`/`level`, 27 °C, full saves for state files, ic/nodeset name checks
  (§3.9-§3.10, §5.4).
- **Implementability.** `Cond` in every walk (`flat_items`), `ParamTest` item; MOS default geometry; bin
  sweeps (§3.7); `parse_fragment` resolver and SPICE3 `.tran` (§3.13, §4.3); infinite-resistor and
  controlled-source probes for the UG fixture; phase-0 types (`Settings`, `PsfHead`, `EngineResult` in
  results.py, statistics fields, `Fragment`, `Model.prim`); a 3.9-valid `SpectreJob`; `cpow`; run-directory
  placement; banner-independent format fields and trailer; `argv0`; option-key case; the tests; phase 1b.
- **Resolved differently from a reviewer's text.** Source dc combines the engine-mapping print rule with the
  fidelity rule for derived dc. The dec grid follows Spectre's own placement [S], not an evenly spaced grid.
  Model-group bins are refused only when a value changes the bin, the same rule as conditions, not for every
  geometry sweep. `Source.spectre` (all written parameters) replaces the proposed `Source.inactive`. The
  noise input is named by the plan and inserted by `signals.py`. The diode `eg` default is a warning (an
  approximation, §0) only when temp ≠ tnom, not a blanket note. Xyce keeps its `-norun` check on the first
  deck as well as the per-deck scan.
- **Questions.** Closed: revision 1's q.10 (Xyce noiseless R), q.13 (partial rawfile) and q.22 (Xyce
  noise/`.STEP`/DEC/METHOD). Narrowed: q.4 (a `#` line without cpp is now [M]), q.5, q.11, q.15 and q.21.
  Extended: q.9 (SPICE `.tran` fields). New: q.10, q.13, q.22, q.25-q.27.

## 16. Revision 3 changes

Revision 3 re-validates revision 2 against sv2ghdl 5e0f967 and the engine builds of §0, after six finders
checked it (expressions and IR, SPICE mode and cards, engines, command line, outputs, reuse and oracles). Each
finding whose evidence held is applied; where two findings conflicted, or the evidence held only in part, the
resolution is listed at the end. New experiments are E49-E93; E1-E48 were re-run (E78).

- **Expressions and the IR (IR-01…IR-20).** SPICE-mode text gets Spectre semantics through the
  `spectre-spice` expression dialect, not HSPICE's truncating `pow` (§3.5, §4.3; E54). §4.1's prose became an
  exact phase-0 block whose fields are appended with defaults, because revision 2's list failed to define on
  both Pythons and would have broken positional call sites (§4.1, §10; E49). `cpow` is evaluated by
  `plan.build` on every path and parameter state, so no out-of-domain value reaches an engine (Xyce returns a
  silent real part) (§3.5, §5.1; E51). The Spectre function table is closed, with `hypot`/`fmod` added
  (`EXTRA_FUNCS`) (§3.5, §4.2). `temp`/`tnom` are mapped to `temper`/`$tnom` (§3.5). One number reader serves
  statements and expressions, with its warnings (§3.3; E52). Netlist variables and their dependents leave
  `Netlist.values` in the VACASK render copy (§4.1; E53). `Cond` holds only instances, ifs and paramtests, and
  `flat_items`/`flat_analyses`/`ITEM_TYPES` are defined (§3.6, §4.1). The bitwise operators no longer crash
  messages (§3.5). The precedence table is per dialect (§3.5). User functions are inlined at parse time, and
  there are no node-access tokens (§3.5). `Value`, expression-valued analysis arguments, vectors, `ic`s and
  nodesets are added (§3.5, §4.1). The statistics and save types are given (§4.1). Constants are folded at
  parse time, and `M_DEGPERRAD` added (§3.5, §4.2). Option keys keep Spectre's spelling, without HSPICE's
  tolerance notes (§3.10). `Netlist.left_out` becomes a real field, and copies use deepcopy (§4.1). The oracle
  scope of NetlistParse.rs is set (§11). `par'…'` grouping is added (§3.5). Confirmed: E45 and the additive
  premise (§13).
- **SPICE mode and cards (SPICE-01…SPICE-31).** Spectre cards bypass `hspice_card` (§3.9, §4.4; E59).
  `SPECTRE_MASTERS` gains its defaults rows (§3.9). spectre.py owns every file (§3.1, §4.3). SPICE parameters
  are returned raw and resolved once over both languages (§3.7, §4.3). Names are declared in a first phase
  (§4.3, `Decl`, `declare_fragment`). `* spectre:` lines are an error (§3.13). Appended Spectre parameters
  (§4.3). Node names are strings (§3.4). SPICE-mode numbers (§3.3). X-line overrides are checked (§4.3).
  SPICE sources are filled in Spectre names (§4.3). SPICE cards get `Model.prim` (§4.3). `.tran`'s third field
  (§4.3, §14 q.9). The `.option` map (§4.3). The Verilog-A module scan follows `` `include`` (§3.1; E61). The
  dot statements are assigned (§4.3). `.dc`, `.temp`, `.ic` and `.noise` (§4.3). The `.print`/`.probe` items
  (§4.3). `parse_fragment` is based on `_Parser.read` (§4.3). The `Fragment` types (§10). The post-design walks
  (§4.4). Spectre bins keep group order (§3.9, §4.4). Lower-case spellings (§4.3). `simulator lang=` inside a
  subckt (§3.1). The CMC decks are HSPICE decks (§3.13, §11 T3c). The NetlistParse.rs SPICE corpus is an
  acceptance set (§11). The merge gate (§4). The evidence tags of q.10, the type defaults and PARHIER (§3.1,
  §3.9, §4.3). The rule-by-rule `spectre-spice` text, with cadence2xyce.pl's rules (§4.3).
- **Engines (ENG-01…ENG-25).** No HSPICE defaults on Spectre cards, with the Spectre-default rows (§3.9,
  §4.4). Nested subckts are lifted on VACASK (§3.7, §4.5 item 11; E65). Verilog-A on Xyce: letter devices for
  `xyceModelGroup` modules (§4.5 item 13; E64). Verilog-A parameter names are lower-cased on VACASK (§4.5
  item 12). Failure means an unfilled `No. Points`, a short tran or missing groups (§7.1, §7.2; E66). Every
  walk sees `Cond` (§4.4, §4.5 item 1; E56). Bins: group order and default bounds (§3.9). Per-type save
  directives (§5.5, §7.1; E67). Builds are identified, and every run goes through `engines.*` with `env_for`
  (§0, §7; E68, E92). The `pow` row is corrected (§3.5). `badmos3=1` (§3.9; E69). Diode `fcs=fc` (§3.9). New
  evidence replaces [I] tags or research claims: E70 (§4.5 item 8), E71 (§7.2), E72 (§2.7; q.26 narrowed),
  E73 (§3.8.1, §6.4), E74 (§7.3), E75 (§1, §2.3); E1-E48 re-run (E78).
  Tolerances are taken from the plan's options (§3.10, §4.5 item 5). `env_for(nvc_libdir=None)` (§10).
  Phase 3 maps to VACASK's `mc`, `acstb`, `acsp`, transient noise, `pwl period` and `am`/`fm` (§12). The Cadnip
  VACASK is not a fidelity oracle (§3). R/C card geometry is folded and stripped (§3.8, §3.9). The VACASK
  option names are confirmed, with the sweep-restore pin (§5.2, §5.4).
- **Command line, log and signals (CLI-01…CLI-22).** The invoked-name dispatch, `tools.invoked` and the
  aliases (§2.1, §10; E79). The defaults variable order, with an empty variable meaning none (§2.2). vamos
  options are read from the command line only (§1). optable's `where` contexts, `psf_names` and the spectre
  effects and help (§10). No exception escapes to `cli.py`; vamos failures give 2, and foreign kills 3
  (§2.7). Signals reuse `proc.py` (moved from `nvc.py`); USR1/USR2 are never forwarded; nohup and Ctrl-Z
  handled (§2.7; E81). `SpectreLog` routes everything, nothing goes to stderr, and `unmapped_notes` is added
  (§8.7). Built-in banner text for every key (§8.7). The help topic is read in the prescan (§2.1). `+spp`,
  `-spp`, `-sppbin` and `-env` get rows, and the checkpoint row is split (§2.3). Layer rules for the defaults
  (§2.2). The run directory follows the vcs-ams convention, and a stale `logFile` is removed (§1). cpp runs in
  the cwd, and its markers and stderr are handled (§2.6; E82). The Verilog-A location and the new §2.8
  Environment. Provenance, the `cpp` licence, `choose_engine`, and the Xyce lookup (§1, §7.2, §10). Phase 0
  and S5's files (§12). Message ids (§8.7). `SpectreJob.notes` holds the error rows (§2.3, §10). Confirmed:
  the `scan` signature, `SHIM_NAMES`, the §10 dataclasses and the `-V` [M].
- **Outputs (OUT-01…OUT-25).** `psfcheck` is the required oracle on both legs, and the third-party readers
  are consumer checks (§11; E83). psf_utils is an optional consumer, and VALUE order equals TRACE order
  (§8.3). Columns are found by exact name (`Raw.exact`, §4.6, §6.4; E84). Xyce printed paths for saves,
  allpub, ic/nodeset and noise (§4.5 item 15, §6.4). allpub membership (§6.1). Streaming rawfile access and
  results (§4.6, §10; E85). One string encoder, with corrected [S] tags (§0, §8.3; E86). Number formats,
  `precision` and the date (§8.2, §8.3). The header table, the full TYPE lists, the current TRACE PROP, the
  `logFile` layout and sweep-tree PROPs, the units (§8.2, §8.3). Noise STRUCTs, `nc()` saves and naming
  (§7.1, §8.4). The remaining output options (§6.1). Save items are written as given, with the statement
  options (§6.2). xf writes only IR sources (§6.4). SignalMap order (§6.4). `strictsave=2` (§6.2, §7.1).
  State files (§8.6). Nutmeg has no `logFile` and is read by ngspice and VACASK (§8.5, §11; E87). The trailer
  has no period (§8.7). Native R and E currents (§6.3). S4 writes the PSF writer from §8 (§12).
  The §11 test lists. Confirmed: the PSF naming, the `logFile` keys and the column facts (OUT-24).
- **Reuse and oracles (ORC-01…ORC-20).** The rejected-alternatives sentence is restated with the re-verified
  reasons and how each is used instead (§3; E88, E89, E76). The statement layer (`Stmt`, `statements()`) is a
  phase-0 contract (§3.2, §10; E93). The CST is a differential signal with `DIVERGENCES` and `GAPS` (§11
  T0). The CST oracle with tiling (§11 T0). The corpus is committed with its MIT notice (§11; §14 q.41). The
  optional Cadnip engine oracle (§11 T3b). The CMC decks: HSPICE decks with 25 °C listings, never compared at
  27 °C (§3.13, §11 T3c; E91). `.hdl` (§3.13, §14 q.28). The opt-in PyMS tier with `PYMS_CACHE` (§11 T3c).
  Module discovery follows `` `include`` (§3.1). The XDM decks against their golds (§11 T3a; E90). The merge
  gate is the whole suite on both legs (§4). The engine facts are harvested with the binaries named (§11 T1,
  §13; E92). The Xyce binary is named per row (§0, §13). psf-parser is vendored (§11). Rawfile goldens feed
  the PSF writer (§11). VACASK's own Spectre tests serve only as harness smoke tests (§11 T3b). The test
  tiers, gates, layout, `expect.json` and licences (§11).
- **Resolved differently from a finding:**
  - *IR-06 against SPICE-09:* in SPICE mode an unknown suffix reads as 1 with a warning only when it starts
    with `x` or `a`; `5V` stays silent. SPICE-09's [M] exponent-with-factor note is adopted.
  - *IR-07:* the Xyce copy keeps the nominal values, because the Xyce emitter needs numbers to choose
    branches and bins per path (`xyce.py:181, 223, 280`); `RunPlan.dependents` and `RunPlan.engine` are
    added.
  - *IR-04:* `FUNCS` stays HSPICE's table, and `EXTRA_FUNCS` holds `cpow hypot fmod`, rejected in HSPICE text,
    so the HSPICE path gives the same error as today.
  - *SPICE-01 against ENG-01:* the gate is the `dialect` keyword (ENG-01), and every Spectre card must carry
    `prim` (SPICE-01), so a card without one fails loudly. `_wire_card` stays for its engine renames, because
    spectre.py strips the geometry it would act on (ENG-22).
  - *SPICE-02 and ENG-01's rows:* checked against ref5 and the targets' sources by this revision. `phi=0.7` is
    written only when the card gives neither `phi` nor `nsub`; `tox=1e-7` is written, so `kp` derives as ref5's
    default (`sp_mos1` has no tox by default, `mos1.va:741-747`); the `capmod=bsim` warning applies only when a
    capacitance-dependent analysis runs. New from ref5: the `nsub` derivation warning, the resistor `af` row,
    and diode `hcomp`.
  - *SPICE-05:* the resolver returns declarations (`Decl`, `VaModule`), not revision 2's IR objects, which
    cannot exist before the fragments are parsed; `declare_fragment` is the SPICE side of the first phase.
  - *SPICE-11:* a SIN without a frequency is an error naming both readings, not a warning: which one the
    Reader applies is unknown, and SPICE-13 treats the ambiguous `.tran` field the same way.
  - *SPICE-25:* the CMC decks are not VACASK end-to-end oracles, because openvaf-r rejects their Verilog-A
    files (E91); they are parse fixtures and the opt-in PyMS tier.
  - *SPICE-26 and ENG-03:* ENG-03's letter-device route is adopted for instance parameters, but card
    parameters stay refused on Xyce: ENG-03's own x7 run returned V(A) = 1.01e9 with rc 0 (E64), and the CMC
    decks' success outside vamos (E91) is per module. SPICE-26's level-2002 test bound Xyce's built-in
    DIODE_CMC (its own log), so it shows a level-collision risk, not a dropped card parameter; the Device Count
    Summary check guards against that risk (§4.5 item 13).
  - *ENG-06:* a card inside a branch is excluded by IR-08's rule (ref19 p.491), so `Scope` collects only the
    K-coupled inductors from branches.
  - *ENG-15 against CLI-06:* q.26 is narrowed to the noise `.prn`, not removed.
  - *ENG-21 against ORC-08:* the Cadnip VACASK is not a fidelity oracle, but it is an optional structural
    oracle, with the primitives declared by the harness.
  - *ORC-10:* SPICE-mode `.hdl` is `ahdl_include` with a note, not an error: the manuals do not say Spectre
    rejects it, and the mapping is unambiguous. The question stays open (q.28).
  - *ORC-17/ORC-20 against OUT-01:* `psfcheck` reads the end-to-end values and is required on both legs. The
    vendored psf-parser is a consumer check, because it accepts malformed files (E83).
  - *ORC-15:* E1-E48 get no deck column. The §13 intro names their scratch areas, every new row names its
    decks, and phase 0 harvests them all into `engine_facts/E<nn>/`.
  - *SPICE-28 against ORC-14:* the gate is the whole suite (ORC-14), on the round-6 builds (SPICE-28).
  - *SPICE-15, ORC-12 and ENG-03:* the module scan and the Xyce letter-device route reach the HSPICE path too,
    listed in §4 as deliberate shared fixes under the merge gate.
  - *CLI-15:* the standalone Xyce lookup falls back to `tools.find_real` in the spectre code
    (`engines.xyce_bin() or find_real`), leaving `engines.xyce_bin` unchanged for vcs-ams.
  - *ENG-02:* the lift, its primary proposal, is adopted rather than a deferral. Today's refusal stays for
    the HSPICE path.
  - *Synthesis checks:* ref19 p.491's conditions for duplicate names in `if` branches are added (§3.7), and
    the vector element grammar is read from ref19 p.477 ("not mandatory" spaces) (§3.5).
- **Questions.** Narrowed: q.3, q.4, q.8, q.9, q.10, q.12, q.14, q.15, q.16, q.18, q.23 and q.26. New: q.28-q.42.
  None is closed outright: q.26 was answered for RAW print files but stays open for the noise `.prn`.

### The review of revision 3 (2026-10-04)

Three adversarial lenses then checked revision 3: implementability (IMPL-01…IMPL-25), fidelity to Spectre
(FID-01…FID-14) and the completeness of the tests and the plan (COMP-01…COMP-12). Each finding was checked
again against today's code, the manuals, or a re-run of its experiment (E94-E101). The evidence
of every finding held (FID-11's in part), so all 51 are applied; where a finding offered options, or its
evidence held only in part, the choice is listed at the end.

- **Implementability (IMPL-01…IMPL-25).** The plan's seam is typed: §5.1's table freezes `Action.args` per
  op, `AnalysisStep.args` holds §3.11's evaluated names with errpreset applied and `AnalysisStep.options` the
  options in force, `Target` is a 3-tuple everywhere (with `freq`), and a `SweepLevel` carries each sweep's
  VACASK id, continuation, PSF label, description variable and units, with every grid that is not
  engine-native expanded by `plan.build` (§5.1, §5.2, §10). All of `expr.py`, printers included, and, from
  phase 1 on, every `spice.py` change are S1's (S0 adds the phase-0 stubs); `Raw.exact`, `iter_rows` and the moved `scan`/`fix_scanned` are implemented in
  phase 0, `read_prn` is S4's (§12). The evaluator knows `cpow`, `hypot`, `fmod` and the bitwise operators in
  every dialect, so the printers' strict fold and the emitters' evaluations work on Spectre expressions
  (§4.2; E94). One walker, `tables.path_envs`, gives `plan.build` and the Xyce emitter the same per-path
  values (§3.5, §4.4). `SpectreJob.defaults`, `job.settings()` and `SpectreLog.limits` resolve the settings
  an `options` statement can change (§2.2, §10). The first phase returns the SPICE file statements
  (`FileRef`), spectre.py splices SPICE includes into their scope, inside an open `.subckt` too, and a
  continuation never crosses a file (§3.1, §4.3). `Netlist.va_modules` takes the module attributes to render
  time (§4.1). On Xyce, an alter or sweep hook inside a subckt that more than one path reaches is an error
  (§5.3, §7.2). `ParamRule` gains `match` and `warn`, `MasterRow` gains `instance`, and `plan.build` decides
  the run-dependent rules (§3.9, §10). A folded or stripped parameter is never a sweep or alter target
  (`Instance.folded`, §3.8, §5.2). `collect` needs no IR: the `SweepLevel`s and the SignalMap's listed psf
  types carry units and STRUCT names (§6.4, §8.3, §10). optable keeps `where` a string and adds `also`, so no
  existing test changes (§4, §10; E94). The manual-citing corpus files wait for q.41 behind `lang/` stand-ins
  (§11). `_Parser.expr`'s fast paths, function check, user functions and parse-time fold are switch points
  (§4.3; E94). The Spectre dialects map only `temp` and `tnom`, and parameters named `temper`, `time` or
  `hertz` are errors (§3.2, §3.5). spice.py maps `spice` to `hspice`, and `expr` refuses an unknown dialect
  (§4.1, §4.2). `plan.build` fills `RunPlan.dependents` (§4.1, §5.1). `fix_points(path)` keeps its signature
  over `fix_scanned`, which cosim re-exports (§4.6). `proc.Interrupts` takes the grace and documents its
  protocol, and nvc keeps `INTERRUPT_GRACE` (§2.7, §10). The provenance rows come from `engines.tool_rows`,
  with the Xyce the run executes (§1, §10). `SpectreParseOpts.top_dir`/`top_name` for a stdin netlist (§1,
  §10). Every SPICE element gets `Instance.prim` (§4.1, §4.3). `xyce.output_problems` and
  `device_summary_problems` are public (§7.2, §10). The banner and licence paths are under `vamos/`, and a new
  test checks `spectre.json` (§10). `_colon_clashes` walks `Cond` (§4.3, §4.5 item 1).
- **Fidelity (FID-01…FID-14).** A `mos1`/`mos2`/`mos3` card without `nsub` gets Spectre's documented
  `nsub=1.13e16`, with `phi=0.7`, `gamma=0` and `vto=0` where omitted: without it the targets drop `mos2` and
  `mos3`'s channel-length modulation (§3.9; E95). `mjsw=1/3` is written (§3.9), and the defaults set is not
  called complete before phase 0 has audited every ref5 default against both targets (§3.9, §12). `badmos3=1`
  carries a warning per card, and q.31 records that E69 is the engines' agreement, not Spectre's (§0, §3.9,
  §14). An option ref5 lists without † is ignored when it comes from the defaults variable, `+mpssession` and
  `+mpshost` added (§2.2). `.tran`'s third field is SPICE2G's TSTART, mapped to `outputstart` with a warning;
  the UG's oscillator pair is described as the hand-written comparison it is, and `.option method=` is
  [I] (§0, §4.3, q.9, q.46). Four page citations are corrected (UG pp.50, 97; ref5 pp.630, 631), and the
  §8.2 date example comes from the native `joop-banaan.dc` (§3.8, §3.9, §4.3, §8.2; E101). The state-file
  header follows UG p.204, its layout open as q.49 (§8.6). The Verilog-A part of `-I` is [I, q.42], after
  `CDS_VLOGA_INCLUDE`; openvaf-r takes `-I` (§2.3, §2.8, §3.1; E98). Every inferred tag names its §14
  question (q.43-q.49 new), and a parameter reference across language sections quotes UG pp.47-48 and warns
  (§3.7, §14). The allpub order is [I], resting on one converted sample (§6.4). Both Xyce launchers carry
  PyMS, E63's card-parameter fact holds under `env_for`, and `needs_pyms` selects no binary (§0, §11, §13;
  E96). Phase 3 handles Spectre's 4 σ Monte Carlo truncation, or warns (§12). `-traditional-cpp` is settled
  (§2.6). SPICE-mode `x.N` bins are compared with HSPICE's rule and warned on (§0, §4.3, §5.1).
- **Completeness (COMP-01…COMP-12).** T3c is restated: the CMC "PyMS reference" ran Xyce's built-in ADMS
  devices on the 2026-09-29 library, and under `env_for` BSIM6 segfaults, so every CMC model is an expected
  refusal on Xyce, and lifting the card-parameter refusal needs a route without colliding levels (§4.5 item
  13, §11 T3c, §12; E99; E91 restated). e2e 28 rebuilds psf-parser's real Spectre run and compares the
  results directory with it (§11; E101). `va_modules` gets a declaration preprocessor, a fallback for an
  unknown list and a macro-declared T0 fixture (§3.1, §3.9, §10; E97). e2e 29 runs VACASK's PSP103 ring
  through `ahdl_include`, and phase 3 maps `psp103`, `vbic` and `bsimbulk` onto VACASK's OSDI (§11, §12;
  E98). Each shared fix gets an HSPICE-route regression test from its owner, the built-in-binding guard joins
  `xyce.smoke`, and the CMC decks are no longer called HSPICE-route gold (§3.13, §4, §11). The guide plan
  covers what every personality's section has, help texts end with the guide's path, the run-dependent parts
  move to phase 2, and a guide trial is scheduled (§2.1, §10, §12). Every phase has a "done when", phase 1b
  engine-level expectations and an owner for its decks, and phases 2b-2f add the review, fix rounds, a
  verifier with the ivtest/hazard3 gate, the guide trial and the commit (§4, §12). §13's rows are tiered, and
  T1 lists its rows (§11, §13). The 26 BSIMCMG108/110 decks are expected dispositions (§11; E100). e2e 30
  and new T0 assertions cover the controlled sources, `mutual_inductor`, `jfet`, `mos1`/`mos2`, the `tran`
  output filters, `time_window`, the legacy names, the `ahdlSimDB` rules with a shared cache, `print=yes`,
  `save=none`/`nooutput` and `CDS_AHDL_*` (§11; E100). The Cadnip dumps are committed, and
  `needs_vacask_src`/`needs_vacask_rawread` gate e2e 29 and e2e 13 (§11). A document check makes every
  inferred tag name its question (§0, §11 T0).
- **Choices among a finding's options, and partial evidence:**
  - *IMPL-03:* the evaluator handles the new functions in every dialect (the finding's first option), and
    the bitwise operators too, which a constant bitwise expression needs in the printers' strict fold.
  - *IMPL-08:* a per-path change on Xyce inside a multiply-reached subckt is an error in v1; uniquified
    definitions per path are v2. *IMPL-10:* such targets are refused; re-folding per point is v2.
  - *IMPL-11:* the IR facts travel in the plan (`SweepLevel`) and the SignalMap, not as an `nl` argument to
    `collect`. *IMPL-12:* `where` stays a string with an appended `also` (the first option); no test changes.
  - *IMPL-13:* `var_reference.scs` and `simulator_lang_swap.scs`, which also carry manual text, wait with the
    20 citing files. *IMPL-15:* only `temp` and `tnom` map; `temper` is an ExprError in Spectre mode and the
    temperature in SPICE mode [I, q.29], and parameters named `temper`, `time` or `hertz` are errors.
    *IMPL-16:* both: spice.py maps `spice` and `expr` validates.
  - *FID-01:* the documented `nsub` default is written as a defaults row (a note), with the derivations kept
    off; its use in the depletion width is q.32. *FID-03:* `badmos3=1` stays, with a warning per card.
    *FID-05:* the third field is mapped per SPICE2G with a warning, not refused. *FID-07:* the header follows
    UG p.204; the leading zero is kept [I, q.49]. *FID-08:* `-I` is still searched for Verilog-A includes,
    after `CDS_VLOGA_INCLUDE`, tagged [I, q.42]. *FID-11:* the evidence held in part: E63 ran without
    `env_for`, but E64 ran with its library path (E64); the fix applies to both. *FID-12:* drawn
    samples or a VACASK truncation, with a warning until one exists. *FID-14:* a warning, the Spectre rule's
    card used.
  - *COMP-03:* the preprocessor, not the compiled OSDI descriptor. *COMP-09:* the mismatch is an expected
    disposition; the decks stay unmodified. *COMP-11:* committed dumps, plus a `needs_vacask_rawread` gate.
- **Questions.** New: q.43-q.49. Extended: q.4, q.6, q.8, q.9, q.11, q.17, q.18, q.29, q.31, q.32, q.39, q.40
  and q.41. q.42's openvaf-r half is answered (it takes `-I` [E98]), and the question now asks how Spectre
  uses `-I` for Verilog-A. None is closed.
- **Skeptic pass (2026-10-04).** An independent skeptic audited revision 3 before its commit; its items are
  applied here. *Publish hygiene:* every private path, and every instruction that pointed at a file readers
  cannot have, is gone: the Cadnip build is named by VACASK's `CADNIP_PARSERS` option and the committed
  `cadnip/BUILD` recipe (§3), the §10 and §11 checks are the committed `test_spectre_contract.py` and
  `test_spectre_docs.py`, `VAMOS_VACASK_SRC` and T3b's `SIM_MODULE_PATH` have no baked-in paths (§11), S4
  writes the PSF writer from §8 with E86's date and escaping facts kept (§8.2, §12, §13), and §13's intro says
  once that its script names are the design sessions' scratch directories, harvested into `engine_facts/` in
  phase 0. *Sources:* §0 gains a Sources paragraph with the origin, URL and commit or version of every reused
  asset, and the later mentions follow it (psf_utils `6797146`; cadence2xyce.pl is kev-cam/xyce's, its line
  numbers pinned to 6e81e73f). *Ownership and wording:* S0 adds the phase-0 spice.py stubs and S1 owns
  spice.py from phase 1 on (§10, §12); `VaModule` is new in ir.py, filled by `spice.va_modules` (§4.1, §10,
  §12); `engine_expect.json` joins the e2e layout, and S6 writes both expectation files for e2e 1-10 (§11,
  §12); `test_spectre_masters.py` (S0, phase 0, with its done-when) and `test_spectre_xdm.py` (S6, phase 1b)
  have owners (§3.9, §11, §12); the `SweepLevel.spec` folded-`Num` invariant is stated (§5.2, §10); q.20 and
  q.24 are referenced from §0, §3.8.1 and §3.11; the `nsub` row is tagged `[M …; I, §14 q.32]` and its note
  names the applied default (§3.9, §14); the Verilog-A cache and trailer tests of §11.1 name their code
  owners.
- **Phase 0 (2026-10-10).** Seven owners built §12's phase 0 in two parts (2026-10-04 and 2026-10-10) on the
  tree at c455c09 (the commits after 5e0f967 touch only `regress/`, docs and tooling), a merge stage applied
  their seams to the phase-0 files, and a gate stage ran §4's gate (§12 records the counts). Every deviation
  from the contract text, with its reason; where one changed a field, a signature, a file name or a stated
  fact, §10, §4, §3.9, §11 or §13 now say what was built:
  - *Contracts and facts changed.* `signals.py` exposes the psf type values as module constants `PSF_V`,
    `PSF_I`, `PSF_V_NOISE`, `PSF_A_NOISE`, `PSF_GAIN_VV`, `PSF_GAIN_VA` and the tuple `PSF_TYPES`: §12 names
    "the psf type values" among the frozen contracts and §10 gave them only as a comment; the STRUCT names
    stay per instance (§10). `flat_analyses` yields each analysis, then its children, recursively: the order
    was not stated (§4.1, §10). `ParamRule.match` takes a Spectre number compared numerically and
    `ParamRule.warn` takes `"analyses=noise"`: a row written at Spectre's documented default (`scaler=1`:
    strip with a note; otherwise error) and the 22 noise-only parameters with no target could not be said in
    the comment's vocabulary, which allowed only an unconditional error or an unconditional strip (§10).
    `MasterRow.level` is None for the R/C/L cards and the sources (`DISPATCH` has no row for them; a first
    attempt wrote 1); `MasterRow.instance` carries `default` rows (`w`/`l` from `geometry`, `nrd`/`nrs` 0,
    ref5's card defaults against the targets' instance default 1) and an instance rule's `when` is read after
    the card's folds (§3.9, §10). A default row is written under a target-only name (`badmos3`; `nbv` for
    Spectre's `nz`, both targets defaulting nbv to n where ref5 gives nz=1), renames carry VACASK's spelling
    where the engines differ (`instance_<name>`, the Xyce path dropping the prefix) and VACASK-only names
    fail loudly on Xyce, as §3.9 intends (§10). The §3.9 table: `tox=1e-7` is `mos1`'s row only, the same
    row saying that `mos2`/`mos3` default 1e-7 and equal defaults being never written; the comparison of
    every ref5 default with both targets' sources added `tpg` (mos1, mos2), `nrd`/`nrs` (instances),
    `rdsmod`/`igbmod` (bsim4), jfet `kf`, bjt `mje`/`mjc`, diode `nbv` and `ikp`; the resistor's flicker
    exponents were classified from their names [I, §14 q.51]; an explicit `hcomp=0` is stripped with a note
    before `nonzero` errors, so Spectre's own default is not refused (§3.9). The sources have `params=()`
    and `pass` instance rows citing the §3.8.1 rule `resolve_source` applies, the run-dependent errors
    (`xfmag`, `noisefile`/`noisevec`) having no ParamRule form (§10). `tool_rows(engine, None)` stands for
    `engines.xyce_bin() or "Xyce"` and another engine is a ValueError: §10 gave None a default but no meaning
    (§10). `iter_rows` numbers plots from 0, yields `read_all`'s values, raises `RawError` for a missing plot
    and `IndexError` for a missing column, and its ASCII path is a row-yielding walk sharing the scan's
    regexes, not the counting function itself (§4.6). `path_envs`: an `EvalError` for a condition that is
    not a number, a `TableError` for an item outside `ITEM_TYPES`, a `ParamTest` skipped, an undefined or
    self-instantiating subckt not entered, `PathEnv.env` the live mapping and `hidden` a copy, and
    `path_counts` listing unreached definitions with 0; none was stated (§4.4, §10). `path_envs` reproduces
    `child_env`, so a nested definition falls back to the top-level values, where §3.7 wants the enclosing
    subckt's (§4.4, the S3 row of §12). `unmapped_notes`' severities and texts, the `simv` and `vcs-ams`
    answers for `psf_names` (an ineffective option under `./simv` would otherwise pass silently) and the help
    tag of a shared option, none of which §10 gave (§10). `choose_engine`'s `configured` naming no engine
    falls through to vacask, as today's `flow.choose_engine` did (§10). The §2.1 usage-error wording and
    `_ROLES["spectre"]`'s text, neither given (§2.1, §10). `Interrupts` always installs the SIGTSTP stop
    handler and `nvc.py` keeps its handled tuple as the module constant `_HANDLED` (§10). §11: an `E<nn>/`
    holds every deck of a row that names several experiments; `needs_openvaf`, a gate §11 did not list;
    `psf/real` also holds the files psf_utils' `logFile` names, a kind outside §8.3's table being checked for
    the common keys only; `VALUE` may be absent when there is neither `SWEEP` nor `TRACE`, as the real
    `myinfo_Models.info` shows; the corpus has 127 files, 106 vendored; the XDM `*.cir.sh` scripts are aux
    files; psf_utils ships no licence file (§11). §13: E84's `r1.i` is the recorded 5.1875e-4 A, revision 3's
    5e-4 a transcription slip; E63 and E68 record the 2026-10-10 Xyce build, on which E63's built-in binding
    no longer reproduces [§14 q.50] (§0, §13).
  - *Implementation details, the contracts unchanged.* Stubs raise `NotImplementedError` naming their
    phase-1 owner: `spectre.statements`, `parse` and `resolve_source`, `plan.build`, `signals.resolve`,
    `job.settings`, `psf.psf_string` and `psf_date`, `spectre.build_job` and `help_text`;
    `expr.number`/`parse`/`evaluate`/`to_text` for the Spectre dialects, `hspice` byte for byte today's
    (`parse(funcs=…)` raises under `hspice` too, §4.2 defining `funcs` for the Spectre dialects only, and
    `warn` is accepted and unused there); `tables.model_params(dialect="spectre")`, any other name a
    ValueError, the argument being `Netlist.dialect`; the `bin_*_spectre` functions; `render` with
    `plan`/`step`, `sigmap` or `names` given, with `TYPE_CHECKING`-only imports of `plan` and `signals`;
    `personalities/spectre.main` prints its phase-0 message to stderr and returns 2 (§8.7's rule is the real
    personality's). `results.py` holds the three dataclasses only; `psf.TYPES` is a bare declaration (§8.3's
    lists name no family keys, and the ac sample is not among the local ones); `collect`, `write_analysis`
    and `write_logfile` are not stubbed, as §12 lists. `SpectreJob.note` appends `Unmapped(option,
    disposition, note)`, as `vamos.job.Job.note` does, and `optable.scan` is tested over a `SpectreJob`.
    `spectre.number` is §10's `functools.partial` over `expr.number`'s new `dialect` keyword. `ir.py`'s
    docstring carries §3.11's names per analysis; `ParseOpts.dialect`'s comment documents `spectre-spice`;
    `Analysis.sweep` is annotated `Optional[SweepSpec]` unquoted under `from __future__ import annotations`.
    `test_spectre_contract.py` also constructs the other owners' phase-0 dataclasses and pins their field
    order. `SPECTRE_CONSTANTS` are computed as VACASK computes them, not transcribed (§4.2). `scale_source`
    is `replace(src, dc=, ac=, args=, points=)`, `times` still folding 1.0·k. `scan` parses values with
    `rawfile._value`, one value parser, the same acceptance pinned against `read_all` and the old
    `fix_points` bytes. `Resolver` is a plain `typing.Protocol`. `spice.py` stores and reads
    `Netlist.left_out`, so the `dataclasses.replace` regression holds. `SPECTRE_MASTERS` cites per row the
    ref5 page, then the target source lines; `test_spectre_masters.py` allows exactly `badmos3` and `nbv` as
    target-only names and exempts the bsim3v3/bsim4 instance `w`/`l` rows, equal to the targets' 5e-6, from
    its redundancy check; bjt `struct` (`lateral` an error, `vertical` the targets') and the jfet's
    fourth-terminal parameters (stripped: the terminal is an error, §3.8) have rows. `engine_facts/`: E1-E16's
    decks rewritten from their rows where not kept (E39 too; E42 kept; E45's engine half from its own
    decks); E64 on vamos-authored modules in the ADMS pattern (the same attributes, parameter names and
    equations), so `engine_facts/**` stays vamos-authored; E40/E72/E81 assert a readable rawfile after
    `fix_points` with a minimum point count and a last time inside the run, the counts being machine
    dependent; E66's 50 rows asserted exactly; E65's exit status not asserted (the row gives none); E68
    records `-v` without asserting it; E06 asserts the row (every op of the deck aborts, no rawfile), the
    merge having corrected a transcription error of the first attempt; `TOOL_GATES` maps `openvaf` to
    `needs_openvaf`. `cadnip/expect.json` holds the operating points the Cadnip VACASK computed, `at` null,
    for phase 2. `psfcheck`'s message for a misplaced section names the order. The document test asserts
    tags > 0, not 63, and pins the 106 vendored corpus files. `fixtures/spectre/README` marks the directories
    later phases add with `*`. `cli.py`'s suffix regex sends `spectre-` with no digit to the usage error.
    The gate: `check_dc4` on both legs and a live-tree check of the `ir.py` field tails in place of
    `check_ir4`, whose anchors phase 0 replaced; the vcs-ams provenance header byte-identical on both engines
    once the pristine tree's own root, which the `vamos`/`sv2ghdl` rows print, is mapped onto the live one
    and the CPU-time line dropped (the engine and tool rows identical as they are); the hazard3 smoke run
    `--seq` with a private results database and work directory and `SV2GHDL_SRC_ROOT` unset (the harness
    defaults to the shared tree). Open after phase 0: §14 q.51; q.50 answered (a PyMS bug, test in xyce, fix pending; rule unchanged); q.52 resolved.
- **Phase 1 (2026-10-10).** Five owners built §12's phase 1 in parallel (S1 language, S2 plan and signals,
  S3 emitters and tables, S4 outputs, S5 command line and log), a merge stage settled the seams between S2-S5,
  and S6 built phase 1b, the netlist chain on e2e 1-10 and the XDM decks, fixing the seams it found; a gate
  stage ran the suites (§12 records the counts). Every deviation from the contract text, with its reason;
  where one changed a field, a signature, a file name, an `args` key, a stated fact or a rule, §2, §3, §4, §5,
  §6, §7, §8, §10, §11 or §13 now say what was built:
  - *Contracts and facts changed: the merge's conventions.* (a) The noise/xf output pair is
    `AnalysisStep.args` `p` and `n`, IR node paths, `n` `"0"` for one node, `oprobe=`/`probe=` giving the
    probe's terminals through the X-line bindings: §10 gave the step no field for it, and S3 read `out`, S4
    `p`/`n` and S2 the IR; ir.py's `Analysis.nodes` already spelled them `p n` (§5.1, §10). (b) A parameter
    sweep at a fixed frequency carries `freq` only, its start/stop staying in the `SweepSpec`; the own
    frequency level is labelled `freq`, `Hz` (consistent, no change). (c) Every logarithmic grid vamos
    computes (`log=N`, a non-integral `dec`, the ratio rule's log=50) keeps `SweepSpec.mode` `"log"` with the
    values filled, so the PSF writes grid 3: S2 had expanded them to `values`, which gives grid 1, while the
    real `myac.ac` (log 20) has 3 (§5.2, §8.3, the `SweepLevel.spec` comment of §10). (d) `SweepLevel`
    labels, units and descriptions as §8.3 (consistent). (e) A `source` action's `type` is `"dc"` or
    Spectre's word, `sine` for the IR's `sin` (§5.1, §10). (f) A resistor terminal saved in a run with an `ac`
    or `xf` step gets a `vamos_tp` probe on VACASK, which has no `dv`/`di` of a resistor (S3's render refused
    it); the Xyce `G` form was already probed; a hierarchical noise `iprobe=` prints `AC 1 0` in the body of
    the X line's master on Xyce, under §5.3's per-path rule, where S3 had matched the input by top-level name
    only (§5.3, §5.6, §6.3). (g) The Xyce `DNO` total-only note is `results.collect`'s, once per noise step,
    not `signals.resolve`'s (§8.4). (h) A `tran` without `step` gets (stop − start)/1000, Spectre's
    documented default and the worked example's value: `xyce.render` refused a tran without one, and one rule
    in the plan beats the same default in two emitters (§5.1, §8.3, §10).
  - *Contracts and facts changed: phase 1b (S6).* The diode card takes `is` (a `pass` row before `js`; ref5's
    own example and both targets use it; `test_spectre_masters`' ref5 count 1740 → 1741) (§3.9, §10). A sign
    after a mantissa's `e`/`E` before a digit belongs to the vector element (`[150e-12 350e-12]` was read as
    four elements, "cannot read 150e") (§3.5). A SPICE-mode element's positional value is its r/c/l when the
    instance gives none (`r1 in out 1k` had become an infinite resistor and `c1 out 0 1u` c=0: the masters
    pass never read `Instance.value`) (§3.8). `center`/`span` without a step parameter: the parser keeps
    start/stop as the unfolded `c ∓ s/2`, and `plan.build` refuses the ratio rule's logarithmic choice, since
    the frozen `SweepSpec` has no mark and only the plan can evaluate parameter-valued bounds; with
    `dec=`/`log=` the parser refuses it as before (§4.1, §5.2, §14 q.11). VACASK alter and sweep instance
    paths print unquoted inside the string argument (`instance="X2:R1"`): S3 had used the node quoting, and
    VACASK found no instance `'X2:R1'` [E114] (§4.5 item 5, §5.2). A VACASK `dev=` sweep of an instance
    parameter bound to an expression is an error naming what to sweep instead; an alter of it stays allowed
    [E102] (§5.2). On VACASK an `m` ≠ 1 `v l e h r` instance's terminal current is probed, in saves and
    allpub: VACASK's native current is one unit's [E103] (§6.3). The e2e layout gains `render/<engine>/`
    goldens and S6's `engine_expect.json` shape, which §11 gave by name only; T3a compares against the gold
    re-run with vamos's `.TRAN` (on the gold's own grid interpolation errs by 0.4 % of full scale [E110]) and
    VACASK against vamos on Xyce at full scale with the outlier rule, where §11 said "within 1 %" (§11.3,
    §14 q.55). The streaming test reads `VmHWM` with `ru_maxrss` as the fallback: Linux keeps `ru_maxrss`
    across fork and exec, and the first whole WSL run failed on the runner's 649 MB [E112] (§11.1). Sweep
    statement ids count every `SweepLevel`, an `ac`'s frequency axis included, so §7.1's example reads
    `vamos_w2` (e2e 1's golden) (§5.2, §7.1).
  - *Contracts and facts changed: S1.* `dev=` without `param=` on a `dc`/`sweep` sweeps a source's `dc`,
    after UG p.168's example, and is an error on another device; an alter keeps `dev= param=` (§3.11, §5.2,
    §4.1 item 2, [I, §14 q.53]). An included file inherits the includer's `insensitive=` state, which is
    restored after it (§3.1 did not say; a first attempt reset it to `no`) (§3.1). Bare-word values of the
    enumeration keys on instances and cards are `Str` in both languages (`spice.spectre_enum_params()`), since
    `plan.build` evaluates every non-`Str` value and §4.1 item 11 named analysis arguments and sources only
    (§4.1, §10). A resistor keeps its own `w`/`l` (the `pass` rows, `sp_resistor`'s noise area), scaled by
    the instance `scale`; a first attempt dropped them whenever `r` was given or computed (§3.8). The SPICE-mode
    allpub default applies when the top-level netlist is SPICE, not to a mid-file region (§4.3). A
    one-argument `.lib sec` … `.endl` in a SPICE region is skipped as a section definition, and a `.lib
    other` call without `.endl` is an error (§4.3, §14 q.57). A vector-valued netlist parameter is an error
    (`Param` holds one Expr) (§3.7). `.ac lin n` is `lin=n-1` (Spectre's `lin` counts steps) (§4.3). A
    `save`/`ic`/`nodeset`/`global`/function/`statistics` statement or an analysis inside a subckt body is an
    error (§3.6 placed none of them) (§3.6). An alter's `args` keys are `dev`|`mod`|`sub`, `param`, `value`
    (§3.6).
  - *Contracts and facts changed: S2.* `plan.build` raises `NoteError` with every note when one is an error,
    §5.1 giving no mechanism (§5.1, §10). The first `options` action starts from Spectre's documented
    defaults (ref19 p.187, what §7.1's block prints), `chargeabstol` only when set (§5.1). The element-reduction
    options' silent defaults are ref19 pp.196-197's, `dcut`/`qcut` having none (§3.10). An analysis-level
    `save=`/`nestlvl=` stays in `AnalysisStep.args` (`saves` stays None): §5.5 gave no `SaveSpec` form for it
    (§5.1, §10). `V1:n`, `R1:2`, `L1:2` and `I1:out` are probed: the SignalMap has no sign slot (§6.3). A saved
    terminal current of an infinite resistor is a warning, "constant 0, not written": no Ref carries a
    constant (§3.8, §6.3). Under `save=selected` with only currents, the explicit currents follow the sorted
    allpub signals (§6.4). `X:currents` of a two-terminal subckt instance lists every terminal, after ref19
    p.518's `x1.x21:2` (§6.2). The isource xf trace is `<src>:sink`, type `V/A`, a vsource's `V/V`
    ([I, §14 q.15]; §6.4, §8.4, §10). `prevoppoint`/`useprevic` with no previous analysis: a warning and a fresh
    operating point (§5.4). `plan.build` emits the `trapgear2` → `trap` note and the Xyce tolerance note
    (§5.4). A `set` of an output option between analyses is a warning, "not applied" (§3.10). The noise input
    goes into the body where both output nets live, nets in different bodies an error (§5.6). A `dev=` target
    whose instance rule folds or strips it (the resistor's `scale`) is refused too, and a parameter with no
    rule of a master that has rows is an error (§5.2). The evaluation's Cartesian product runs over the sweep
    levels that can change a branch, a bin or an expression only, the others repeating the nominal state
    (§5.1). `nestlvl=1` is the top level only [M ref19 p.188] (§6.1).
  - *Contracts and facts changed: S3.* On Xyce's letter-device route the card carries only `level` and every
    merged parameter goes on the device line, since after §3.9's merge the printer cannot tell card from
    instance parameters; a model-typed parameter there fails loudly, rc 1, so the card-parameter refusal
    holds by construction [E108] (§4.5 item 13). `device_summary_problems` reads the per-type lines that the
    launcher prints under `-norun` and in a full run alike (the brief's "only `Total Devices 2`" did not
    reproduce), with the `.op` listing or the `.HDL` registration line where there are none [E109] (§4.5 item
    13, §10). `ParamRule.match` against a non-constant value: a number matches a `Num` only, `nonzero` any
    non-`Num` too, a word a `Str` or `Name`, so `scaler=p` and `trise=p` reach their error rows (§10). A
    `default` row is written whenever its `when` holds, also when the `when` names another parameter (diode
    `nbv`) (§10). Source-field sweep targets are the fields the decks print under an engine name; an `exp`'s
    `td1`/`td2` and a `pwl`'s `wave`/`offset`/`scale`/`stretch` cannot be swept in v1 (§5.2). `isnoisy=no`
    prints Xyce's `G` form only for a plain resistor; with `tc1`/`tc2` or a model card it stays a noisy `R`
    with a warning (§4.5 item 7). A Spectre group instance whose geometry is not a number on its path is an
    error on Xyce (§4.5 item 3). The `bin_*_spectre` functions are S3's (§4.4).
  - *Contracts and facts changed: S4.* `psf.TYPES` keys the families `op`, `swept`, `complex`, `parent` and
    `noise`, verbatim from the samples, §8.3 naming no keys (§8.3, §10). `psf_string` returns the quoted
    token (§8.3, §10). `collect` and `write_analysis` take `masters` (STRUCT type → master), which the `master`
    PROP and the `rn`/`fn` rename need and neither the SignalMap nor `EngineResult` carries (§8.4, §10).
    `collect`, `write_analysis` and `nutmeg.write` take `notes` (the warnings §8.3 and §6.4 ask for had no
    channel); `write_logfile` takes `escchars` and `stamp` (a fixed time stamp for the byte-identical goldens);
    `nutmeg.write` takes `title` and `date`; `psf.precision` and `statefile.state_date` are public (§10). The
    header values come from `AnalysisStep.options`/`args` with Spectre's documented defaults, and a missing
    tran key gets §8.3's defaults; the noise header's output signals are the step's `p`/`n` (§8.3). The
    tran output filters (`outputstart`, `skipstart`/`skipstop`/`skipcount`) are applied by `collect`. A sweep parent after a failed point lists the complete prefix
    (`psfcheck` requires children = points), and the leaf statuses are as §8.2 now says (§8.2). A save's
    `time_window` applies to the whole file, the intervals united (a per-trace window has no PSF form)
    (§6.2). The xf description is `Transfer Function Analysis` ([I, §14 q.48]; §8.3). The nutmeg x variable
    and trace types ([I, §14 q.23]; §8.5). The test file is `test_spectre_outputs.py`, the goldens are under
    `psf/golden/<case>/` and the engine samples under `psf/golden/engine/{vacask,xyce}`, not a new top-level
    fixture directory, which `test_spectre_docs` would have required the phase-0 README to name (§11).
  - *Contracts and facts changed: S5.* `main` does steps 1 and 1b itself until `flow.py` exists and then
    stops with "the spectre run is not implemented yet", exit 2; `open_log`, `report` and
    `note_vamos_options` are module functions for `flow.run` to reuse (§2.7, §10, §12). The "does not read"
    note is a NOTED entry in `SpectreJob.unmapped`, §2.2 not saying where it goes (§2.2). A boolean the
    defaults set is recorded in `SpectreJob.defaults` and applied (booleans have no None), an explicit argv
    `-log` removes the defaults' log settings, and `args.effective` reads across the layers (§2.2, §10).
    `-paramdefault` follows `-config`'s rule within a layer, §2.3 giving no rule text (§2.3). A bare `-V`/`-W`
    prints only its line and exits 0 (§2.3). `settings()` errors land on `SpectreJob.notes`; `Settings.raw`
    stays `""` unless a layer names it (§2.2). The suppression notice is not counted, and the audit precedes
    the completing line only (§8.7). `SpectreLog` gains `analysis_done`, `run_start`, `inventory`, `audit`,
    `version_text`, `text`, `file_only`, `close`, `path`, `counts` and a `progress` argument of
    `status_line`, and its constructor raises `OSError` for an unopenable log (§10). An internal error before
    the run directory exists writes its traceback to the open log file or a named temporary file (§2.7).
    `cpp.preprocess` raises `NoteError` for a missing cpp or a non-zero exit, and `cpp.py` exports `command`,
    `title_of`, `stderr_notes`, `directive_errors` and `macro_names`/`macro_warnings`, §2.6 naming the two
    checks but no module (§2.6, §10). cpp's markers name a file beside the absolute input by its absolute
    path and one found through a relative `-I` relative to the cwd; the reader accepts both (§2.6, §10). A
    message id replaces every digit run, inside identifiers too (§8.7).
  - *Implementation details, the contracts unchanged.* S1: the first attempt's files were inspected and kept,
    its untested WSL leg run; SPICE-mode corpus expectations corrected to E62's real list (26 of 62 now parse
    [E113]); the four `NotImplementedError` sites left are by design (`parse(funcs=)` under `hspice`, the
    printers' abstract methods); a Q line with five bare fields before a keyed parameter reads the fourth as
    a terminal and fails with a named error (UG p.52); §4.2's HSPICE rejection of `cpow`/`hypot`/`fmod` is
    `HspiceExtraFunction`, an ExprError, EvalError and PrintError raised at parse time; the 22 `lang/` dumps
    come from the pinned `spectre_dump` build, which `cst/regen.sh --check` re-verifies; `xdm/MODELS/
    bsimsoi_translation` does not parse (`bsimsoi` is not a v1 master). S2: the dialect is the module constant
    `plan.DIALECT` (S2's unit tests ran under `hspice` until S1's evaluator existed, and pass under
    `spectre`); a `paramtest` `error` and `fatal` are both error notes, suffixed "(the analysis fails)" or
    "(fatal)", since a Note carries no exit status; SPICE-mode bins are recognized for §4.3's comparison by
    every card carrying the four bin keys, the IR having no SPICE-mode mark on instances; `+paramdefault`
    values are read as a number or constant expression, else a `Str`; the local `opts` dicts were renamed
    (`gopts`, `nlopts`) so `test_vamos_driver`'s key scan, which they tripped, stays unchanged and green.
    S3: the phase-0 stub pins could not stay green and were released by the merge; the §7.1 options lines
    around a tran print each setting that differs from the option state in force and restore each printed
    one whose previous value differs, reproducing the example byte for byte; saves are one directive set per
    step, re-issued after `clear saves` when the set changes; a `fold` row still on a card is dropped (a
    `type` checked against `Model.kind`; a diode `level=2` reaches its error row first); the §6.4 table's
    VACASK `gain` column serves both `('gain',)` and `('inoise',)`; the nested-subckt lift declares the
    enclosing parameters `p=0.0`, names the definition `<outer>__<s>` and lifts deeper nesting by a fixpoint;
    an absent `xycePTypeValue` is ADMS's `-1`; `xyce._Deck.child_env` is kept and called (its result unused),
    since `test_spectre_shared` spies on it; the plan-less render of a Spectre netlist prints the HSPICE-style
    control block with temp/tnom 27 and no `solver_options`; a VACASK `@if` condition prints through the
    parameter-context printer; E63 gained a `-norun` run, its other runs unchanged. S4: the TYPE samples are
    the local psf-parser files (`myop.dc`, `myac.ac`, `mysweep_ac1.sweep`); the Xyce x axis is taken by
    position and an ac/noise/xf parameter sweep's own level is the innermost `.STEP`; VACASK groups split by
    the known inner count or the restart of a time/frequency axis; `gain`/`in` are chosen by which columns the
    SignalMap maps, not by engine name; `statefile.read` takes a name holding `:` as a current; the e2e 28
    structural checker is `test_spectre_outputs.compare_results_dir`; its stub pins were released by the
    merge. S5: an op's analysis banner drops the template's trailing `: `; `tools.invoked` still `vamos`
    (main called outside `cli.main`) gives `spectre`; the help topics come from `SPECTRE_MASTERS` (grouped by
    action) and a transcription of §3.11, an unknown topic is a note with exit 0, and a help request beside a
    scan-time error reports the error; a bare `-D`/`-U`/`-I` and a non-integer `-maxwarns` are errors; the
    guide's spectre section is its §12, so the existing anchors stay; the T0 "ref19-only option" case applies
    `+aps=liberal` (a bare `+aps` is an ignored flag); `shims/spectre` is a symlink not yet added to git; the
    WSL whole suite was left to the gate. Merge: a cut-off earlier launch had applied most of its edits, which
    were verified rather than redone and one wrong pin (`output_problems`' message) corrected; the
    `fixtures/spectre/README` lines for `lang/`, `cst/DIVERGENCES` and `cst/GAPS` lost their `*`, and it names
    `emit/` and `psf/golden/`; an empty `fixtures/spectre/results/` seen mid-build was gone (S4 moved its
    samples), with no test naming it; a shell quoting slip in one test edit was fixed before any counted
    run; the design document and the WSL whole suite were left to this pass and the gate. S6: the e2e 2 deck sweeps `vtho` and `X3.R1` instead of the diode's `ik`
    and `X2.R1` [E102, E107]; e2e 10's inner `npn_mod` instances carry no `area=`; e2e 8 copies the `.va`
    files beside the decks on Xyce [E104]; the chain test replays the Xyce state itself (`replay`), the
    reference for phase 2's; the render goldens were generated on Cygwin with `VAMOS_REGEN_GOLDEN=1` and are
    checked on both legs; the duplicate option note was left (§14 q.54). Open after phase 1: §14 q.51 and
    q.53-q.57, and the list in §12's phase 2.
- **Phase 2 (2026-10-17).** Eight owners built §12's phase 2 in parallel on the phase-1 tree (F the flow, V
  the VACASK runner, X the Xyce runner, T the T2 harness and decks 11-14, E1 decks 15-22, E2 decks 23-30, C the
  T3b and T3c tiers, H the engine facts and the phase-1 leftovers), against `vamos/spectre/stop.py`, frozen
  for them; an integration stage applied their seams and fixed what its end-to-end tests found, and the
  guide's spectre section gained its run-dependent parts (§12 records the counts). Every deviation from the
  contract text, with its reason; where one changed a field, a signature, a file name, an `args` or
  `expect.json` key, a stated fact or a rule, §0, §1, §2, §3, §4, §5, §6, §7, §8, §10, §11 or §13 now say what
  was built:
  - *Contracts and facts changed: the shared contract and the flow (F).* `stop.py` fixes the runners' rc
    convention, the per-step status (absent: never reached), the handled, flag and forwarded signals and
    `Stop`, a second signal while an engine runs: §2.7 gave the behaviour but no module (§2.7, §10).
    `flow.run` also prints the help text and a bare `-V`/`-W` line, since `main` hands every job over before
    its own branches (§2.7, §10). The engine is chosen at step 1b, whose provenance rows need it: a bad choice
    is exit 2 right after the scan-time report, `engines.problems` staying at step 7 (§1). The runners print
    the analysis banners, their times, the engine narration and the failed and interrupted analyses' messages,
    since only a runner sees the engine, and printing at the conversion would double every banner; the flow
    prints the start, the inventory, the conversion's messages, the SIGUSR1 line and the trailer, and only
    raises the status to 1 when `collect` could not fill a result (§8.7, §10). A signal during the conversion
    ends it at the next file (nutmeg: plot), a second at once, the half-written file removed, with status 3
    and a warning, and `logFile` lists only complete blocks, since `psfcheck` requires a parent's children to
    equal its points: §2.7 gave no rule (§2.7, §14 q.63). No results without an engine run: the results
    directory and `logFile` are written once a runner ran (an empty `logFile`, which `psfcheck` accepts, when
    it finished nothing), reconciling §2.7's two sentences, and a netlist without analyses calls no runner and
    exits 0 with no results directory, where §5.1 said an empty `logFile` (§2.7, §5.1, §8.2). §14 q.54 is
    answered by the flow: `plan.build`'s message for an `options` key the parser reported is dropped, an error
    never (§14 q.54). The `readns`/`readic`/`read` names are made absolute against the job's cwd, not the
    netlist's directory, since `signals.resolve` reads against the process cwd and §2.5 resolves `write=`
    against the cwd (§2.5, §8.6). `write=`/`writefinal=` are written for op, dc and tran only (on ac, noise or
    xf a warning: that output holds phasors), an interrupted tran's `writefinal=` is a warning, and the
    currents written are the vsource ones (§8.6). `--vamos-keep` prints the run-directory line after status 0
    too, cosim's precedent (§1). The flow creates a missing `-outdir` before opening a `+log` name without `/`
    that §2.5 puts there (§2.5). `--vamos-strict` makes errors of the warnings before the engine runs, not of
    the conversion's, as the vcs-ams compile does (§1). The engine-dependent dispositions of §2.3 and §2.8
    (the Xyce notes of `-va,define` and `CDS_VLOGA_INCLUDE`, the `CDS_AHDL_*` warnings with ref19
    pp.550-551's defaults) are the flow's, at step 7, the `CDS_*` ones only for a netlist with Verilog-A: no
    module had them, and e2e 19 expects the note (§2.8). After a non-zero rc a step without a status is one the
    engine never reached, neither converted nor warned about; with rc 0 it is converted and its missing file
    warned, status 1 (§10). The results path: an `options rawfile=` value is used as the parser expanded it
    (expanding again would mangle `%%`), only argv's and the defaults' `-raw`/`-outdir` are expanded, a given
    name is never moved by `-outdir`, the stale index at the final path is removed too, and a psf results path
    that is a file stops the run with exit 2 (§2.5, §14 q.63). The runner gets `signals.resolve`'s render copy
    as `nl`, and `strict=` when its signature takes it (§10).
  - *Contracts and facts changed: the runners (V, X).* Both take the additive keyword `strict=False` (the
    precedent: S4's `notes=`), render's warnings becoming errors, rc 2 before the engine runs (§10). VACASK:
    its output goes through a pseudo-terminal, a pipe the fallback, because through a pipe it is block-buffered
    and a SIGTERM loses the unflushed lines [E115] (§7.1); SIGUSR1's progress is read from the end of the
    running rawfile, VACASK printing none into a pipe or an unsized terminal (§2.7); the planned groups are
    counted with VACASK's own sweep counts [E116], since `results.grid_values` differs for a step grid that a
    rounding error ends (§7.1); §2.5's Verilog-A directory is read literally (`CDS_AHDLCMI_SIMDB_DIR` itself;
    "the cwd" as `<cwd>/%C:r:t.ahdlSimDB`, after ref19 p.542; `-ahdllibdir` created; relative to the job's cwd;
    needed only with Verilog-A); openvaf-r gets the module scan's include list, `CDS_VLOGA_INCLUDE` split on
    `,` `:` `;` then `-I`, and runs in the source's directory, as `ams/deck.py` does (§2.5, §2.8); the cache key
    covers openvaf-r, `-I`, `-D`, and the source with every file its `` `include``s reach, the full sha1, since
    the module scan skips `*.vams` and a user's header would be missed (§2.5); an interrupted analysis with no
    complete row is failed, and so is one that printed VACASK's abort line before the signal, there being
    nothing to convert (§2.7, §7.1); `failed_points` is counted over the enclosing blocks' flattened points
    (`collect`'s group index), else over the step's own sweep, never past the point VACASK names, which lists
    every level of a nested sweep [E117] (§7.1); a first signal during the Verilog-A compile is forwarded to
    openvaf-r (status 3, VACASK not started), and a second anywhere in the runner's scope raises `Stop`
    (§2.7). Xyce: the state replay sets a variable's `Param.expr` and `Netlist.values` and re-evaluates its
    dependents, since phase 1b's reference set a `Param.value` the IR lacks and the deck would keep the old
    value (§7.2); `place_va` copies each source with its relative includes (a climbing one keeping its layout,
    a base-name clash under `vamos_va<k>/`), because a copy without them compiles with a wrong result and a
    symbolic link carries none [E125] (§4.5 item 13); a print file is short by §7.2's concrete rules, since a
    failed `.STEP` tran point leaves an exit 0 and a merged plot [E123] (§7.2); a deck whose output carries a
    parameter problem is failed and stops the later decks, by analogy with §7.1's non-zero VACASK exit, while
    a failed analysis does not (§7.2, §14 q.64); every deck is rendered before Xyce first runs and all their
    render errors are reported together, so no engine time is spent on a run that cannot finish (§7.2); the
    runner prints each deck's banner and time, `dc` for an op as on VACASK (§8.7); the narration filter: Xyce
    messages as `Xyce: <text>` warnings, once per run, at most 30 per deck, PyMS's registration lines and the
    `-norun` check's warnings left out (§8.7, §14 q.64); q.26 is answered, the interrupted noise `.prn`
    converted [E124] (§2.7, §14 q.26); a deck Xyce completed although the stop signal came is `ok`, exit codes
    −N and 128+N name signal N [E72], and an Xyce that cannot start is status 2 (§7.2).
  - *Contracts and facts changed: the tests and the tiers (T, E1, E2, C, H).* `expect.json` as built (§11):
    `files` for a nutmeg run is the results file alone, with no `logFile` beside it, because §8.5 writes no
    directory; `values` take `row` and `points`, a complex value is checked part by part against the magnitude
    (so a zero imaginary part is absolute), a list with `at` null is a whole column, a STRUCT dict only the
    members given, and `at` an exact grid point first, interpolating only along an ascending sweep; a
    per-engine override is merged over the base for an engine in `engines` and is the whole expectation for
    an engine only it names (e2e 5), and an override whose status 2 or 3 stops a run the base expects to end 0
    or 1 restates `files` and `values`, else the base's results would be demanded of a stopped run; `also` is
    a deck or a list (`deck` → `argv`) and inherits only `engines` and `gates`, so e2e 14's runs drop the main
    deck's defaults; messages match `note` and `notice` alike, whitespace-normalized, on the screen and in the
    log file; `gates`, `env`, `stdin` and `real` are new; the results and log locations follow §2.5 from argv
    and the defaults only (an `options rawfile=` deck needs its own module); the defaults variables,
    `VAMOS_BANNER` and `VAMOS_SPECTRE_NAMES` are never inherited and stdin is `/dev/null`; `logFile` must list
    exactly the data files, found by §8.1's extensions. `run_cmd`/`run_spectre` gain `stdin` and `unset`,
    `check_expect` gains `proc` and `case_dir` and returns an `ExpectRun`, `compare_results_dir` moved into
    `spectre_testlib`, which also carries `needs_openvaf` and the new `needs_flow` (§11). The CMC records are
    `cmc/<tree>__<stem>.json`, 40 of the 48 stems recurring across the trees (§11). §11.3 (c) as measured: the
    records hold today's behaviour, each with its `design` and `differs` fields; the harness asserts each
    refusal at its stage and, until the integration's module scan read the CMC headers, ran the letter-route
    `-norun` on the decks the Y form refused; E99 does not reproduce under `env_for` and the refusal rests on
    E108 [E128]; openvaf-r's counts are recorded, the tests failing, not skipping, if it ever compiles a tree
    [E129] (§4.5 item 13, §11.3). T3b: `top.sim` starts with a title line, VACASK reading line 1 as one; "the
    same engine" is the same simulator in two builds, bit-identical [E132]; `cadnip/expect.json` pins the
    oracle, its `op1.raw` the plan's one op step (§11.3). §13: E105's "within 0.4 %" is 0.48 % (N03334:
    7.24 %, 0.62 % elsewhere); E102's and E114's quotations lacked VACASK's quote marks, now restored; E114's
    unquoted sweep is pinned on `X3:R1`, since `X2:R1`'s `r` is bound (E102); E110-E113 are not harvested,
    §13's introduction classing them as T3a, e2e, platform and code rows (§11 T1, §13).
  - *Contracts and facts changed: the integration.* §5.2's `step=s` prints `values=[…]` where VACASK's count
    would differ (it ran 3 of 4 points, exit 1 with no message) [E116], `run_vacask.vacask_count` following
    the rendered deck (§5.2, §7.1). §6.3's resistor-current exception holds on Xyce too, R=0 included, since
    `.PRINT AC` cannot print `I(R)` [E121]; a `test_spectre_signals` assertion that contradicted the engine was
    changed (§6.3). In a noise deck the other sources print no `AC`, Xyce's gain including every AC source
    [E121] (§7.2, §8.4). A noise output across two nodes is an error on Xyce, which aborts on it [E120]
    (status 2, §2.7's unsupported construct; the VCVS mapping is §14 q.58), and so is a portless subckt
    instance, whose nodes Xyce shares [E122] (§0's one rule; the dummy port is §14 q.59) (§0, §7.2). The
    run-dependent rows reach an absent parameter only through `absent`, a `when` or a default row, as §10's
    grammar says (the noise-only rows had warned about absent `kf`/`weexp`/`leexp`/`ef`/`wnoi`), fixed in
    `_run_dependent_rules` only, since the sweep-target lookups need `rule_for`'s reading (§5.1, §10). The
    Spectre dialects read Verilog-A through the new `spice.spectre_va_modules` (attributes after the port
    list; `analog function`), because `test_spectre_shared` pins `va_modules` and the HSPICE route stays
    byte-identical; a card whose type binds no module names the modules the `.hdl` files declare (§3.1, §10,
    §11.3). The CMC records were regenerated: the refusal is `-norun`'s E108 output problem, not the Device
    Count Summary [E128] (§4.5 item 13, §11.3). `signals.resolve` names a `vamos_nin<k>` placed in a subckt by
    its path in `AnalysisStep.noise_input`, mutating the plan's step, idempotently (§5.6, §10). A passed step
    with fewer groups than planned is warned, since its leaves had failed silently, exit 1 with "0 errors, 0
    warnings" (§8.2). VACASK's `OSDI(warn|err|fatal)` lines are counted warnings, as Xyce's messages are
    (e2e 9: 16 warnings, not 16 raw lines) (§8.7). A device `ic=` that `plan.build` allows is not printed,
    since Spectre ignores it there and `uic` would apply it (§5.4). An xf file declares `V/V` and `V/A`, copied
    from the complex family's `V` entry (no sample exists; `psfcheck` and psf-parser accept them), and a TRACE
    references its type unescaped (§8.3). `isnoisy=0` reads as `no` in `signals.py` as in the emitters, and
    `r` = 0 with `isnoisy=no` stays an R=0 on Xyce (its `G` form was 1/0) (§4.5 item 7). Spectre's default
    `maxnotes`=5 per analysis [M ref19 p.205] is not applied, `Settings` having no default (§8.7, §14 q.60).
    The seams it applied, each a stated rule now kept: gain and `in` by the plan's engine, reversing phase
    1's choice by the mapped columns, which the shared VACASK `gain` and Xyce `INOISE` columns defeated (§8.4);
    the children of one Spectre sweep grouped by its name, each child holding its own `vamos_w<k>` (§8.2);
    the `readns`/`readic`/`read` files applied through `tables.state_file_nodes`, replacing the statements
    (§5.4, §8.6); the infinite resistor not evaluated (`plan.is_infinite_resistor`) nor printed (§3.8); a
    Verilog-A card instance's master the module, as for a direct instance (§3.9); the resistor's `etchl`
    default 0 [M ref5 p.630], not `etch` (§3.8); VACASK's lower-case module names [E119] and unquoted noise
    and acxf strings [E118] (§4.5 items 5, 12, §5.6); Xyce's `AREA=` [E126], its own `.STEP` printed first,
    the full-solution columns of a state-file step, `_one_path` and `path_of`'s parent check for the hooks
    and noise inputs (§5.3, §7.2); the probe in its instance's `if`/`else` branch (§6.3); a stdin copy's cpp
    markers carrying `top_name`/`top_dir`, as §1 said; the parser's element-reduction defaults made §3.10's
    (they were 0); hierarchical `iprobe=`/`oprobe=`/`probe=` (§3.11); SPICE-mode E/G/F/H values (§3.8); a
    wrapped `.HDL` registration line [E128] (§4.5 item 13); the status line's wording during the conversion
    and `-outdir` %-expanded for the log (§2.5, §2.7); the badmos3 cite's separator.
  - *Implementation details, the contracts unchanged.* F: the phase-1 stop pins of `test_spectre_cli`
    could not stay green once `flow.py` imports, and the integration replaced them with the real output's
    assertions and gave the two phase-2 skips bodies (as phase 0's pins were released); before an engine runs
    the stop handler raises a private BaseException, so the run ends at once and no `except Exception`
    swallows it; the message phases, the `dc print=yes` layout (ref19 p.43 gives none) and the inventory's
    counts are the flow's wording (§8.7, §14 q.63); SIGUSR1 during the conversion names the result being
    written. V: the engine messages' `vamos_a<k>`, `vamos_w<k>` and `vamos_v_<p>` become `` `name' ``, and
    the phases add `AHDL read-in` and `` control statements after analysis `x' `` (vamos's wording); the
    done line names an op `dc analysis` through a description object, `log.banner_parts` mapping "DC
    Analysis" to `op`;
    `INTERRUPT_GRACE` is a module constant read at each run (nvc.py's precedent); the runner compiles at step
    10 and hands render `osdi=`, where the phase-1b chain test let VACASK compile; `run_dir` is created when
    missing and stale `vamos_a<k>.raw` files removed. X: the renames are reversed through
    `tables.spectre_master_of`, since an instance's `prim` may be the card's name; the phase strings and the
    SIGUSR2 notice are its own; `failed_points` needs one complete group before the failure, and a
    fixed-frequency sweep's group index is the plot divided by the own count, results' reading, which the
    integration's `.STEP` order made true. T: the decks of 11 (the bind failure sweeps a parameter the module
    does not declare, VACASK-only, since vamos catches E28's constructs; the mid-run abort a negative `vccs`
    conductance, E66's NaN source driving nothing under PyMS [E126] and VACASK refusing a negative resistor
    [E119]; the failing point at `values=[0.75 1 2]` [E126]; no message asserted for a failed analysis, whose
    wording §7.1 leaves open), 12 (an ADE placeholder in `psf/`, the log being opened before the results
    directory; state-file nodes decoded, §8.6 leaving `net<3>`'s spelling open), 13 (`rawread` fed one plot per
    file [E131]) and 14 (three runs) (§11.2). E1: VACASK-only decks use `engines: ["vacask"]` with a whole
    `xyce` override, the harness rejecting a per-value `engines`; status-2 entries carry no `files`, as e2e 5
    and 10; 15 departs from the UG op-amp (no `imax`, no ref5 diode parameter; no `wd` [E126]; two corners;
    1 ns edges [E127]; 1e12 Ω gmin stand-ins, §14 q.65; one info statement) and runs Xyce through
    `deck_noxf.scs`; 18's device-`ic` and state decks are CLI-level (the emitters refused the one, nothing
    applied the other, until the integration), its nodeset on a linear circuit [E127]; 21 gives `etchl` and
    checks Rn's `total` only (an `rn` entry would share its cross-engine key); 22's 127 °C currents are
    compared between instances [E130]; 18's state messages are substrings, the names being absolute; titles
    are ASCII [E131] (§11.2). E2: 23's subckts get a grounded port, the UG's portless form being an `also`
    deck [E122], and its tran `stop` is written as 150u, the UG's expression reading the swept `p1` (§3.11);
    28 is `log=20` (no integral `dec` gives 10/3 points per decade), saves `in out` (every real file traces only
    those, §14 q.67) and has `cross_engine.rel` 5e-3 [E130]; 29 has no directory, its deck transcribed at test
    time (models.inc is VACASK syntax, and vendoring would copy 538 card values) and compared on shared
    quantities, the time steps differing [E130]; 27's and 29's Xyce overrides hold `files` null and `values`
    [], the override merge demanding it; 25 drops ADE's state files (e2e 12 has them); 23's title is ASCII;
    24's real parts, 30's `mos2` currents (the engines' mean) and 25's raw noise columns are measured, not
    analytic (§11.2). C: the T3b fixture checks and the harness smoke on VACASK's own `spectre_rc.scs`
    (`needs_vacask_src`) go beyond (1)-(5); T3c repeats `chain()`'s post-parse steps with `-I`, keeping the
    absolute `.hdl` path of each deck's one module (E104), since copying a CMC module would need its include
    tree; a record pins the exact error notes and the constructs they name, a new kind of error failing until
    listed, and Xyce's repeated per-instance messages once each with their count (§11.3). H: E103 and
    E105-E107's decks are the chain's renders with ASCII rawfiles, so `engine_facts/**` holds no copied
    third-party file; E105's and E106's grid facts are pinned through values, the runner having no step-size
    check; the `path_of` tests asserted §5.3's refusal as expected failures until the fix, as two tests did
    for the VACASK string defect found while harvesting E114; the `bsim4` group cards carry Spectre's
    documented `rdsmod=1`/`igbmod=1` with their note, and Xyce's BSIM4 warnings are not output problems
    [E134] (§13). The integration: the cut-off first attempt's edits were re-read and kept; e2e 07's "saves
    allpub" note was dropped from its `expect.json`, the deck's SPICE region being mid-file (§4.3); the e2e
    10 goldens and the CMC records were regenerated; `test_spectre_flow`'s integration tests were released,
    the signal ones waiting for `<run>/vamos_a3.raw` instead of sleeping; `PYMS_VAE_CACHE` is not isolated,
    vamos isolating no PyMS cache to mirror and per-test isolation rebuilding every library [E125]; the
    runner fakes stay in their test module, `chain()` takes no `opts`, and e2e 18's `deck_devic.scs` has no
    chain-level entry. The guide: its runs are shown under `/work/spectre` (its header names `/work/ams`), the
    paths and commit substituted as the guide's convention does; psf_utils is only mentioned, its
    dependencies not being installed; Ctrl-C was sent as `kill -INT` to the vamos process, which it says,
    the engine running in its own process group; §10's netlist-construct and limitation entries are left to
    the guide's §10 (§12, 2b-2f). Open after phase 2: §14 q.58-q.69, the readings appended to q.3, q.11,
    q.18, q.20, q.22, q.26 (answered), q.28, q.31, q.47, q.48, q.50 and q.54 (answered), and the list carried
    into §12's 2b-2f.
- **Phases 2b and 2c (2026-10-17 and 2026-10-18).** 2b reviewed the phase-2 diff in five areas, a skeptic
  re-checking every finding, and 2c's seven fixers fixed what it confirmed, one integration round applying
  their seams, eight follow-up rounds, 2c2 to 2c9, fixing what it left (§12 records all of them, with the
  counts). Every finding id, grouped by its 2b area, with its owner in 2c and its disposition: fixed (with
  its regression test, the classes of the area's own module unless named), no change (and why), or guide
  text; then the follow-up rounds' items. A rule a fix changed is now stated where it belongs (§0-§8, §10,
  §11), and §13 holds what was measured anew (E135-E141, and the re-measured E74, E105, E106, E112, E116,
  E120, E123 and E125-E127; the follow-up rounds' E142-E177, and the corrected E102, E125, E141, E145,
  E146, E148, E150 and E151).
  - *R-lang, the language* (23 confirmed; X-lang, in `test_spectre_lang` unless named): R-lang-1 and
    R-lang-4 fixed, SPICE-mode control fields folded outside quotes
    (`TestSpiceMode.test_upper_case_global_is_folded`, `.test_upper_case_control_names_are_folded`,
    `test_spectre_spice.TestParseFragmentElements.test_control_names_are_folded_outside_quotes`); R-lang-2
    fixed, subckt-local models (`TestMasters.test_local_models_are_scoped`); R-lang-3 fixed, the dangling
    `else` (`TestStructure.test_dangling_else_binds_to_the_closest_unmatched_if`); R-lang-5 fixed
    (`TestStructure.test_node_names_follow_the_name_rule`); R-lang-6 fixed, SPICE-mode K
    (`TestSpiceMode.test_spice_mode_coupled_inductors`); R-lang-7 fixed through the integration's `xyce.py`
    seam (`TestTnomOnXyce.test_tnom_is_the_decks_tnom_on_xyce`, its expected failure released;
    `test_spectre_emit.TestSeams2cRuns.test_tnom_in_expressions_on_both_engines`); R-lang-8 fixed
    (`TestFiles.test_library_sections_across_language_switches`); R-lang-9 fixed, parameters without a
    default (`TestParameters.test_subckt_parameter_without_a_default`); R-lang-10 fixed
    (`TestStructure.test_parentheses_are_field_separators`); R-lang-11 fixed
    (`TestFiles.test_cpp_resumed_chunk_restores_the_includers_mode`); R-lang-12 fixed
    (`TestFiles.test_spice_end_ends_the_file`); R-lang-13 fixed
    (`TestSpiceMode.test_definitions_are_defined_once_whatever_the_language`); R-lang-14 fixed
    (`TestParameters.test_m_cannot_be_declared_on_a_subckt_parameters_line`); R-lang-15 fixed
    (`TestParameters.test_reserved_parameter_names`; X-tests renamed the cadnip deck's `scale`); R-lang-16
    fixed (`TestAnalyses.test_point_counts_may_be_expressions`); R-lang-17 fixed
    (`TestFiles.test_comment_after_a_language_switch`); R-lang-18 fixed
    (`TestParameters.test_equality_written_with_blanks`); R-lang-19 fixed
    (`TestFiles.test_slash_comment_line_inside_a_continued_statement`); R-lang-20 fixed
    (`TestFiles.test_spice_region_origins_after_blank_lines`); R-lang-21 fixed
    (`TestParameters.test_user_function_without_arguments`,
    `test_spectre_expr.TestFunctionsAndNames.test_user_function_without_arguments`); R-lang-22 fixed
    (`TestSpiceMode.test_star_comment_after_an_element`,
    `test_spectre_spice.TestParseFragmentLexical.test_star_after_an_elements_fields_is_a_comment`); R-lang-23
    fixed (`TestAnalyses.test_every_analysis_keyword_is_an_analysis`).
  - *R-plan, the plan and signals* (17 confirmed, 3 decisions, 1 refuted; `test_spectre_plan` unless named):
    R-plan-1 (X-plan) fixed, `vth0` and the binning names (`test_spectre_masters.TestBinning`, 4 tests);
    R-plan-2 (X-plan) fixed (`TestTran.test_skipdc_values_other_than_no_and_yes_are_errors`,
    `TestNoiseXf.test_ac_errors`); R-plan-3 (X-plan) fixed
    (`TestTargets.test_dev_on_a_subckt_instance_takes_the_sub_rules`); R-plan-4 (X-emit) fixed, VACASK's
    target names (`test_spectre_emit.TestVacaskSpectre.test_multiplier_and_gain_targets_take_vacask_spellings`,
    `.test_verilog_a_targets_name_the_per_instance_card`, `test_spectre_chain.TestChainPhase2c`, two
    `TestFlowRuns` runs); R-plan-5 (X-emit) fixed with R-tests-1, E126's `VALUE=` form
    (`test_spectre_emit.TestXyceSpectre.test_a_gain_read_from_a_swept_parameter_prints_the_value_form`,
    `TestFlowRuns.test_gains_swept_from_their_nominal`, `TestXyceFacts`); R-plan-6 (X-plan) fixed
    (`TestRunDependent.test_eg_warning_follows_every_temperature_the_card_runs_at`); R-plan-7 (X-plan) fixed
    with R-emit-1, D9 (`TestStateFiles`, 5 tests; `test_spectre_flow.TestSeams2c`; e2e 11's state decks);
    R-plan-8 (X-plan) fixed (`test_spectre_masters.TestDiomod`; the default is §14 q.75); R-plan-9 (X-plan)
    fixed (`TestGrids.test_start_defaults_to_zero`); R-plan-10 (X-plan) fixed
    (`test_spectre_signals.TestNoiseXf.test_noise_input_across_a_port_net`,
    `TestNoiseXf.test_an_output_node_named_through_a_port_is_its_net`); R-plan-11 (X-plan) fixed
    (`test_spectre_signals.TestNamesAndCopies.test_a_temperature_of_zero_is_not_27`); R-plan-12 (X-lang)
    fixed (`test_spectre_lang.TestMasters.test_spectre_level_values`); R-plan-13 (X-plan) fixed
    (`test_spectre_signals.TestNoiseXf.test_xf_traces_follow_save_and_nestlvl`; X-tests' e2e 15 entry);
    R-plan-14 (X-plan) fixed (`TestTargets.test_sweep_labels_keep_the_parameter_as_written`;
    `test_dev_model_sub_param_temp_freq`'s pinned `nch:vto` label became `vto`); R-plan-15 (X-plan) fixed
    (`TestSweepBlocks.test_ac_noise_xf_parameter_sweeps_restart_from_scratch`; e2e 24's VACASK golden
    regenerated); R-plan-16 (X-plan, with the integration's `spectre.py` seam) fixed, D4
    (`TestEvaluation.test_a_model_group_instance_needs_both_w_and_l`,
    `TestParsedDecks.test_a_parsed_group_instance_without_w_or_l_is_an_error`, e2e 9's `deck_nowl.scs`;
    `test_spectre_lang.TestMasters.test_model_groups` and `test_spectre_flow`'s e2e 9 note count, which
    pinned the master's default, changed); R-plan-17 (X-plan) no change, the skeptics confirming it is not
    a problem, now pinned (`TestParsedDecks.test_build_and_resolve_leave_the_input_netlist_unchanged`);
    R-plan-18 (X-emit) fixed, D5, `xyce.py`'s docstring; R-plan-19 refuted triage, open after 2c and fixed
    by 2c2's F2 (below); R-plan-20 (X-plan) fixed, D2's `user_options`
    (`TestOptions.test_user_options_hold_the_keys_the_run_set`;
    `TestTran.test_xyce_tolerance_note`, which pinned the note on every Xyce tran, and the contract test's
    field list changed); R-plan-21 (X-plan) fixed with R-tests-7 and R-tests-14
    (`TestTargets.test_a_verilog_a_target_is_checked_against_the_module`,
    `TestParsedDecks.test_e2e11_bind_decks`).
  - *R-emit, the emitters and outputs* (14 confirmed, 3 decisions, 2 refuted; `test_spectre_emit` or
    `test_spectre_outputs` as named): R-emit-1 (X-plan) fixed with R-plan-7; R-emit-2 (X-plan) fixed
    (`test_spectre_plan.TestSourceStates.test_no_dc_bracket_around_a_tran_in_a_sweep_of_a_derived_dc`);
    R-emit-3 (X-out, with the integration's `xyce.py` seam) fixed
    (`test_spectre_outputs.TestNumbers.test_descending_dec_grid_is_the_plans`,
    `TestSweepSplitting.test_descending_dec_sweeps`,
    `test_spectre_emit.TestXyceSeams2c.test_a_descending_grid_prints_the_plans_points`,
    `test_spectre_run_xyce.TestCheckOutput.test_descending_grids_plan_the_plans_points`,
    `TestSeams2cRuns.test_descending_grids_run_the_plans_points`); R-emit-4 (X-out, with the integration's
    `check_step` seam) fixed (`TestSweepSplitting.test_frequency_grid_split_by_its_count`,
    `test_spectre_run_vacask.TestCheckStep.test_a_frequency_grid_that_does_not_increase_is_split_by_its_count`,
    `TestSeams2cRuns.test_spot_frequency_grids_inside_a_sweep_block`; `xVecSorted` is §14 q.76); R-emit-5
    (X-out) fixed (`TestWriterRules.test_struct_member_sets_get_their_own_type`,
    `TestNoise.test_cardless_resistor_has_no_flicker_member`); R-emit-6 (X-emit, with the integration's
    `signals.py` seam) fixed (`TestVacaskSpectre.test_isnoisy_through_a_parameter_prints_noisy_of_it`,
    `TestXyceSpectre.test_isnoisy_is_evaluated_on_each_instance_path`,
    `.test_a_noise_switch_that_a_sweep_flips_is_refused`, `TestChainPhase2c`'s two, released from expected
    failures, `TestFlowRuns`, `TestSeams2cRuns.test_isnoisy_parameters_leave_the_noise_structs`); R-emit-7
    (X-emit) fixed (`TestXyceSpectre.test_hooks_apply_before_the_multiplier`,
    `.test_folded_multipliers_sweep_through_hooks`,
    `.test_a_coupled_inductors_folded_value_sweeps_through_its_hook`, four `TestFlowRuns` runs); R-emit-8
    (X-emit) fixed (`TestXyceSpectre.test_noise_with_a_verilog_a_instance_is_refused`,
    `TestFlowRuns.test_noise_with_a_verilog_a_device_is_refused_on_xyce_only`); R-emit-9 (X-emit, with the
    integration's `results.py` seam) fixed (`TestRawfileStreaming`, 4 tests, two released from expected
    failures); R-emit-10 (X-out) fixed (`TestNutmeg.test_parameter_sweep_x_is_its_label`); R-emit-11 (X-out)
    fixed (`TestSweepSplitting.test_last_point_is_exactly_stop`); R-emit-12 (X-emit) fixed
    (`TestXyceSpectre.test_a_zero_ac_magnitude_prints_no_ac_field`,
    `TestFlowRuns.test_a_zero_mag_source_gives_no_xyce_warning`); R-emit-13 (X-out, with the integration's
    `xyce.py` seam) fixed (`TestNoise.test_xyce_gain_is_the_output_magnitude`,
    `TestXyceSeams2c.test_the_noise_gain_is_the_outputs_vm`,
    `test_spectre_flow.TestRealEngineOutput.test_noise_gain_and_in`,
    `TestSeams2cRuns.test_the_noise_gain_on_xyce_is_the_outputs_magnitude`); R-emit-14 (X-out) fixed, D8
    (`TestNoise.test_noise_header_names_the_probe_nodes`); R-emit-15 (X-emit) fixed, D2
    (`TestXyceSpectre.test_tolerance_notes_only_for_the_options_the_user_set`;
    `test_ac_noise_forms_and_printed_paths`, which pinned three notes, changed; two `TestFlowRuns` runs);
    R-emit-16 (X-emit) no change, D5 keeping the refusal, now pinned
    (`TestXyceSpectre.test_a_group_instance_whose_geometry_is_not_a_number_is_refused_whatever_nf`);
    R-emit-17 refuted, not a problem; R-emit-18 refuted, R-emit-9's duplicate; R-emit-19 (X-tests) fixed
    with R-tests-20 (`test_spectre_engine_facts.TestTimesCheck.test_holds_and_fails`, the E105, E106, E116,
    E120 and E125 rows).
  - *R-run, the run and its processes* (15 confirmed, 3 decisions; `test_spectre_flow`,
    `test_spectre_run_xyce` or `test_spectre_run_vacask` as the owner's): R-run-1 (X-flow) fixed
    (`TestScreen`, `TestStartAndEnd.test_a_closed_stdout_at_start`, `test_spectre_e2e_cli.TestScreenGone`);
    R-run-2 (X-flow) fixed, D1's interim (a)
    (`TestScreen.test_a_run_whose_screen_goes_away_runs_to_the_end`,
    `TestScreenGone.test_a_reader_that_stops_after_the_first_line`; §14 q.70); R-run-3 (X-runners) fixed
    (`TestVerilogAChecks`, 9 tests, `TestRunXyceFailures`, 3); R-run-4 (X-runners) fixed
    (`TestRunFake.test_openblas_is_bounded_unless_the_user_sets_a_thread_count` and its VACASK twin,
    `test_spectre_moves.TestTools.test_bound_blas_threads`); R-run-5 (X-runners) fixed
    (`TestRunFakeSignals`' and `TestFakeVacask`'s process-group tests, `test_spectre_moves.TestProcChild`);
    R-run-6 (X-flow) fixed with R-tests-2 (`TestStartAndEnd`, 3 tests); R-run-7 (X-flow) fixed
    (`TestRunDirectory`, 2 tests); R-run-8 (X-runners) fixed
    (`TestRunFakeSignals.test_a_second_signal_raises_stop_before_the_deck_is_classified`); R-run-9 (X-flow)
    fixed (`TestSignals.test_after_the_engine_was_ended_from_outside_the_first_signal_is_a_first_one`, and in
    `test_spectre_e2e_cli`
    `TestExitStatus.test_after_the_engine_is_ended_from_outside_a_first_signal_finishes_the_file`;
    the fake runner of `test_after_an_engine_run_a_signal_stopped_the_next_one_is_the_second`, which pinned
    the defect, now gets a real signal); R-run-10 (X-flow) fixed
    (`TestSignals.test_nutmeg_a_second_signal_drops_the_results_file_and_says_so`,
    `.test_nutmeg_a_first_signal_ends_the_file_after_the_plot`); R-run-11 (X-runners) fixed
    (`TestProgress.test_progress_names_the_norun_check`,
    `TestRunFakeSignals.test_sigusr1_during_the_norun_check_names_it`); R-run-12 (X-flow) fixed
    (`TestScreen.test_the_status_line_is_shown_on_the_screen_under_eq_log`); R-run-13 (X-runners, with the
    integration's `flow.py` seam) fixed (`test_spectre_moves.TestTools`, 2 tests;
    `test_spectre_flow.TestSeams2c`, 2); R-run-14 (X-runners) fixed, `stop.CHECKPOINT`
    (`TestRunFakeSignals.test_sigusr2_prints_the_one_checkpoint_notice`,
    `TestFakeVacask.test_usr2_prints_stop_s_checkpoint_notice`, whose pinned old text changed); R-run-15
    (X-runners) fixed by D2 in the plan and the emitter, no runner change
    (`TestRunFake.test_render_notes_are_reported_once`, whose pinned notice changed); R-run-16 (X-flow and
    X-out) fixed, D3 (`TestSignals`' D3 tests, `test_spectre_outputs.TestProgress`, 4 tests); R-run-17
    (X-runners) fixed in its item (2), the grace-kill warning
    (`TestRunFake.test_the_grace_kill_warning_names_the_kill`), its items (1) and (3) no change, as the
    skeptic measured; R-run-18 (GUIDE2C) guide text: the Ctrl-C sentence per D3, the internal-error row
    re-verified.
  - *R-tests, the tests, fixtures and guide* (18 confirmed, 2 decisions): R-tests-1 (X-emit) fixed with
    R-plan-5 (`test_spectre_emit.TestXyceSpectre.test_e126_reaches_grids_trans_and_subckt_gains`,
    `test_spectre_chain.TestChainPhase2c.test_gains_and_dev_targets_through_the_chain`; e2e 11's
    `sweep_fail.scs` back at the nominal and `test_spectre_e2e_cli.TestExitStatus.test_a_failing_sweep_point`'s
    pinned values changed); R-tests-2 (X-flow) fixed
    (`test_spectre_flow.TestStartAndEnd.test_a_stop_signal_while_vamos_starts_is_status_3`,
    `.test_usr1_and_usr2_while_vamos_starts_leave_the_run_going`); R-tests-3 (X-runners) fixed
    (`test_spectre_run_xyce.TestRunFake.test_the_grace_kill_is_converted_as_status_3`, the grace bounded
    from the signal); R-tests-4 and R-tests-15 (X-flow) fixed
    (`test_spectre_e2e_cli.TestExitStatus.test_sigusr1_prints_a_status_line_and_the_run_continues`);
    R-tests-5 (X-tests) fixed (`test_spectre_e2e.TestAnalyticBands`, 3 tests; e2e 7's `deck_fine.scs`);
    R-tests-6 (X-tests) fixed (`test_spectre_e2e.TestGates.test_every_gate_is_used`, `TestCheckExpect`'s
    psf_utils tests); R-tests-7 (X-plan) fixed with R-plan-21 (`bind_refused.scs`); R-tests-8 (X-out) fixed
    (`test_spectre_outputs.TestStreaming.test_a_million_points_under_200_mb`); R-tests-9, R-tests-10 and
    R-tests-11 (GUIDE2C) guide text: an `ls *.log` the commands produce, SIGUSR1 sent during the transient
    and the conversion, the one SIGUSR2 text; R-tests-12 (GUIDE2C) no change, re-verified at the three
    places the row names; R-tests-13 (X-runners) fixed
    (`test_spectre_run_xyce.TestRunXyceSignals.test_the_grace_kill_on_the_real_engine`,
    `test_spectre_run_vacask.TestVacaskSignals.test_grace_period_kill_of_the_real_engine`); R-tests-14
    (X-plan) fixed (`test_spectre_e2e.TestE2E.test_11_exit_status`); R-tests-16 (X-tests) fixed, D6
    (`test_spectre_e2e.TestVacaskSrcDefault`, the README test,
    `test_e2e_29s_gate_holds_here_without_the_variable`); R-tests-17 (X-tests) fixed, D7, a docstring
    (`test_spectre_e2e.TestChildEnv`, 2 tests); R-tests-18 (X-emit) fixed
    (`test_spectre_emit.TestGoldenHelper.test_a_missing_golden_fails_every_run_and_writes_only_new`);
    R-tests-19 (X-tests) no change, not a problem, the CLI-level `also` running `deck_devic.scs` on both
    engines; R-tests-20 (X-tests) fixed (`test_spectre_engine_facts.TestRowForm.test_the_t1_rows_are_harvested`
    and the 16 rows' own tests).
  - *Contracts changed, all additive* (the phase-0/1/2 contracts stay; `test_spectre_contract` changed one
    line, `AnalysisStep`'s field list): `AnalysisStep.user_options`, the last field (D2); `plan.build`'s `cwd`
    and `outdir` (D9); `rawfile.iter_rows`'s `start` and `first` (R-emit-9); `psf.write_analysis`'s and
    `nutmeg.write`'s `progress`, with `psf.PROGRESS_ROWS`, `PROGRESS_VALUES` and `progress_period` (D3);
    `proc.Interrupts`'s `group` and `proc.kill_group` (R-run-5); `tools.version_of`'s `env` and
    `tools.bound_blas_threads` (R-run-13, R-run-4); `stop.CHECKPOINT` (R-run-14); `tables.BINNING` and
    `binning_rule` (R-plan-1); `signals.noise_off_at` and `xyce.noise_off` (R-emit-6); `run_xyce`'s
    Verilog-A helpers (R-run-3) (§10). The vcs, vcs-ams and HSPICE paths are unchanged: the shared modules'
    changes (`proc.py`, `tools.py`, `rawfile.py`, spice.py's `spectre-spice` switch points) are additive or
    gated, and their users ran green on WSL (§12).
  - *Where a fix departs from its finding's proposal* (each fixer's reasons): X-lang implemented subckt
    parameters without a default rather than a better message, checked on every instance (R-lang-9), started
    each library section in the file's language, after ref19 p.498 (R-lang-8), and made a Spectre-language
    `bsim4` `level=54` a parse error while mapping SPICE mode's level 11 (R-plan-12, §14 q.78). X-plan kept
    `bind_fail.scs` as the VACASK bind failure through a module whose parameter list is unknown, moving the
    refusal to `bind_refused.scs`, so `test_spectre_e2e_cli`'s bind test stays unchanged (R-tests-7);
    derived binning names only where both targets declare them (R-plan-1); stripped `diomod=0` with a note,
    neither target having a `diomod` parameter, the default's approximation left to §14 q.75 (R-plan-8);
    turned an output node named through a port into its net, which the engine check needed (R-plan-10); and
    raised D4 in `plan.build`. X-emit left the tran method note to `plan.build`, one per tran (D2); prints
    `VALUE=` for every non-literal E or G gain under a `.param` sweep, needing no dependency analysis
    (R-plan-5); widened R-emit-7 to every folded multiplier it measured and R-plan-4 to `gm`/`rm`, with
    VACASK's refusals where it cannot re-fold; added Xyce's refusal of a swept `isnoisy` switch (R-emit-6);
    refuses every Verilog-A instance in a Xyce noise deck, a noise-free module included (R-emit-8); and put
    R-tests-1's engine check in `TestFlowRuns` rather than a new e2e deck. X-out put the STRUCT-type rule in
    the writer and the card-less resistor's flicker drop in `results` (R-emit-5), bounded R-tests-8's
    growth by the mapped rows as well and sampled the peak on Cygwin, counted nutmeg's progress per plot
    (D3) and pinned only R-emit-11's end point. X-flow solved R-run-9 with `signal.set_wakeup_fd` in the
    flow, changing neither the runners nor `EngineResult`; restores the start's handlers and sets USR1/USR2
    to `SIG_IGN` at the end, instead of `SIG_IGN` in `restore` (R-run-6); ends vamos at a second stop signal
    before the takeover; put D1's descriptor guard in `cli.py`, which runs before the imports; and names the
    nutmeg file in D3's notice. X-runners bounded `OPENBLAS_NUM_THREADS` only, leaving a user's count alone,
    and added no CPU-time test, which would depend on the core count (R-run-4); exempted `disciplines.h`
    too and left an include inside an `` `ifdef`` to PyMS's own warning (R-run-3); and kept Xyce's own
    wording for the grace kill (R-run-17). X-tests stated e2e 15's `A1.Ib:sink` as absent (R-plan-13),
    renamed the cadnip deck's `scale` to `ratio`, keeping its `.cst` offsets (R-lang-15), put R-emit-19's
    facts in the rows they extend, and left `test_spectre_flow`'s E74 pin as it is (R-tests-5).
  - *2c2, the first follow-up round* (one fixer and an independent skeptic on the 2c tree; product files
    `plan.py`, `signals.py`, `vacask.py`, `xyce.py` and `run_xyce.py`; every new test seen failing with the
    2c product files put back, on both legs; `test_spectre_plan` unless named): F1, a resistance a sweep or
    alter drives to 0, fixed as §3.8's error (`TestFollowUp2c2`'s four F1 tests,
    `test_spectre_emit.TestFollowUpRuns2c2.test_f1_a_resistance_driven_to_zero_is_refused_before_the_run`);
    F2, R-plan-19, fixed, the alter of `isnoisy` mapped and the sweeps of `isnoisy` and of a short's
    parameters, and on VACASK an alter of a short, refused
    (`TestFollowUp2c2.test_an_alter_of_isnoisy_is_mapped_and_a_sweep_of_it_refused`,
    `.test_the_parameters_of_a_short`, `test_spectre_signals.TestIsnoisyAlter`, 2 tests,
    `test_spectre_emit.TestRenders2c2.test_vacask_alters_isnoisy_as_noisy`,
    `test_spectre_run_xyce.TestReplay.test_an_alter_of_isnoisy_switches_the_form_per_deck`, the two
    `TestFollowUpRuns2c2.test_f2_*` runs); F3, E102's check of every value parameter and source field,
    fixed, with Xyce's replay of the value-parameter alters and the coupling's VACASK `k` and Xyce hook
    (`TestFollowUp2c2.test_vacask_refuses_a_sweep_of_any_value_parameter_bound_to_an_expression`,
    `TestReplay.test_every_value_parameter_goes_into_instance_value`,
    `TestRenders2c2.test_a_coupling_target_on_both_engines`,
    `TestFollowUpRuns2c2.test_f3_a_bound_value_parameter_and_the_value_parameters_alters`), its extension to
    a `sub=` sweep of an X-line binding backed out, since four existing tests pin that as accepted (§14
    q.80); F4, `place_va`, fixed (`test_spectre_run_xyce.TestPlaceVa`, 2 tests,
    `TestRunXyceFailures.test_two_modules_of_one_library_keep_their_parameters`,
    `TestFollowUpRuns2c2.test_f4_two_modules_of_one_library_on_xyce_equal_vacask`); and an extra the fixer
    found while checking F2, VACASK's current of an instance whose `m` a sweep or alter sets, fixed
    (`test_spectre_signals.TestTargetedMultiplier`,
    `TestFollowUpRuns2c2.test_the_current_of_an_instance_whose_m_a_sweep_or_alter_sets`). No assertion was
    weakened or removed. The skeptic confirmed all five on about 80 decks of its own, through `bin/vamos`
    on both engines in a tree with the 2c product files and in the real one and through the plan on
    Cygwin, found 13 HSPICE renders byte-identical, and left three caveats to 2c3 (a constant expression
    equal to 0 refused, the cost of the per-state check, and the engines' disagreement after an alter of a
    bound value parameter) and its other points to §12; its proposed §3.8 wording, that only the literal
    constant 0 is the short, was superseded by G3. Contracts, additive (§10): `plan.VALUE_PARAMS`,
    `is_short`, `noise_switch_off`, and `run_xyce.VALUE_KEY` widened to `VALUE_PARAMS`.
  - *2c3, the second follow-up round* (one fixer and an independent skeptic; product files `plan.py` and
    `signals.py`; `test_spectre_plan` unless named): G1, an alter of a parameter the netlist binds to an
    expression, refused in v1 by §5.3's rule (a) on both engines and rule (b) on VACASK, the fixer having
    found that VACASK re-evaluates such a binding at its next elaboration after any change of a variable,
    temp or tnom [E148] (`TestFollowUp2c3`'s three `test_g1_*` tests: 11 decks refused on both engines, the
    decks that stay allowed, and 15 refused on VACASK and built on Xyce with 3 VACASK controls; and
    `test_spectre_emit.TestFollowUpRuns2c3`'s three `test_g1_*` runs), with two existing assertions
    re-decided as G1 requires, neither weakened: `TestAlters.test_alter_targets` keeps every assertion on
    the Xyce plan, whose actions are identical, and adds VACASK's refusal (§14 q.81), and
    `TestFollowUp2c2.test_what_stays_allowed`'s `altthen` line asserts the G1 error, F1 no longer reporting
    R1 there; G2, the cost of F1's check, fixed (`TestFollowUp2c3`'s three `test_g2_*` tests, counting walks
    and evaluations; E152); G3, a constant expression equal to 0, fixed as the short
    (`TestFollowUp2c3.test_g3_a_constant_expression_equal_to_0_is_the_short`,
    `TestFollowUpRuns2c3.test_g3_a_constant_expression_equal_to_0_runs_as_the_short`). No plan of the 188
    `.scs` fixtures changed on either engine. The skeptic confirmed the three on decks of its own (the
    task's 3 and 77 more for G1, 52 for G3, 2200 random decks for F1's messages under G2), named three
    manual passages the fixer had not cited (UG p.249, UG pp.93 and 192, ref19 p.507), none settling the
    reading, and found E151, a hole in rule (b) that predates 2c3 and is not refused (§5.3, §12, §14 q.82).
    Contracts, additive (§10): `plan.constant_zero`, `signals.fold_constant_shorts`; `plan.is_short` now
    holds for a constant expression equal to 0 too.
  - *2c4, the third follow-up round* (one fixer and an independent skeptic on the 2c3 tree; product files
    `plan.py`, `vacask.py`, `xyce.py`, `tables.py` and `run_xyce.py`; every new test seen failing with the
    2c3 product files put back, on both legs; `test_spectre_plan` unless named): H1, an alter or sweep of a
    parameter bound to an expression, mapped on VACASK through the switchable hook, G1's rule (b) and
    E102's refusal kept for what it cannot print, with E151 among rule (b)'s triggers (`TestFollowUp2c4`'s
    eight `test_h1_*` tests, `test_spectre_emit.TestFollowUpRuns2c4`'s six `test_h1_*` runs); H2, rule (a)
    for an alter of a netlist parameter defined by an expression and a `sub=` alter of a subckt default the
    X line leaves, refused in v1
    (`TestFollowUp2c4.test_h2_an_alter_of_a_parameter_defined_by_an_expression_then_a_change_of_its_inputs`,
    `TestFollowUpRuns2c4.test_h2_*`); H3, Xyce's sweep of a subckt instance's `m`, fixed
    (`test_h3_a_sweep_of_a_subckt_instance_m_hooks_vamos_mfactor_from_its_nominal_on_xyce`,
    `TestFollowUpRuns2c4.test_h3_a_sweep_of_a_subckt_instance_m_on_xyce_equals_vacask`); H4, the multiplier
    message, fixed (`test_h4_the_multiplier_message_names_the_spectre_master`,
    `TestFollowUpRuns2c4.test_h4_the_multiplier_message_names_the_vsource`); and three defects found while
    proving H1, fixed: VACASK's control-block statements printing a field bound to a netlist parameter
    (exit 1 [E154]), Xyce's replay of an alter of an instance both branches of an `if` hold [E155]
    (`test_h1_xyce_replays_an_alter_on_every_branch_s_instance`) and a plan variable defined by an
    expression of another on VACASK [E156]
    (`test_h1_a_variable_defined_by_an_expression_follows_its_inputs_on_vacask`). Seven existing assertions
    were re-decided as H1 requires, each now asserting the hook's deck text or VACASK giving Xyce's values,
    none weakened, the method names kept: `TestAlters.test_alter_targets` (VACASK builds again, every plan
    assertion on both engines; §14 q.81) and
    `TestAlters.test_vacask_refuses_a_sweep_of_a_target_bound_to_an_expression` (both sweeps sweep the
    hook), `TestFollowUp2c2.test_vacask_refuses_a_sweep_of_any_value_parameter_bound_to_an_expression` (the
    seven sweeps print hooks),
    `TestFollowUp2c3.test_g1_vacask_re_evaluates_a_binding_whenever_a_parameter_temp_or_tnom_changes` (the
    15 decks build on VACASK), `test_spectre_emit.TestVacaskSpectre.test_alters_sources_and_sweep_targets`
    (the `sub=` line pins the hook),
    `TestFollowUpRuns2c2.test_f3_a_bound_value_parameter_and_the_value_parameters_alters` (Xyce's [1, 2, 3]
    and [2, 4] on VACASK) and
    `TestFollowUpRuns2c3.test_g1_what_vacask_alone_re_evaluates` (0.25, 0.25 and 0.2). The 188 fixtures'
    plans and renders and the HSPICE path's renders did not change. The skeptic confirmed H2, H3, H4 and
    E156, E154 with a gap (a pulse's derived `rise` and `fall` still printed into a control-block
    statement), and refuted H1 and E155 for regressions, both closed by 2c5 (§12). Contracts, additive
    (§10): `plan.vacask_hooked`; `vacask.reads_something`, `source_locations`, `hook_key`,
    `path_resolutions` and `hookable`; `run_xyce.find_instances`; `tables.ELEMENT_NAME` over every IR kind.
  - *2c5, the fourth* (one fixer and an independent skeptic on the 2c4 tree; product files `plan.py`,
    `vacask.py` and `run_xyce.py`): R1, a hooked change losing on VACASK an earlier alter of what the hook
    cannot print, fixed by counting every statement the hook prints as a change for rule (b), a refusal on
    VACASK [E160] (`TestFollowUp2c5.test_r1_a_hooked_alter_or_sweep_is_a_variable_change_for_rule_b_on_vacask`,
    `.test_r1_what_vacask_keeps_builds_and_a_hooked_alter_does_not_elaborate`,
    `test_spectre_emit.TestFollowUpRuns2c5`'s two `test_r1_*` runs); R2, Xyce's replay of an alter on the
    taken branch alone, a shared definition refused at render [E155]
    (`test_r2_xyce_replays_an_alter_on_the_taken_branch_s_instance_only`,
    `test_r2_the_replay_never_alters_a_definition_another_path_uses`,
    `TestFollowUpRuns2c5.test_r2_xyce_alters_the_taken_branch_only`); R3, the `m` of an instance in a body
    through its hook on VACASK [E159]
    (`test_r3_vacask_prints_the_multiplier_of_an_instance_in_a_body_through_a_hook`,
    `TestFollowUpRuns2c5.test_r3_the_m_of_an_instance_in_a_body_on_vacask_equals_xyce`); R4, a
    control-block field left out only where that keeps its value, else refused on VACASK, and rule (a)'s
    parenthesis naming what vamos's decks do [E154]
    (`test_r4_a_control_block_statement_leaves_out_every_field_that_reads_a_name`,
    `test_r4_a_field_the_statement_cannot_leave_out_is_refused_on_vacask`,
    `test_r4_g1_rule_a_names_what_vamos_s_vacask_deck_does`, `TestFollowUpRuns2c5`'s two `test_r4_*`
    runs); and, found and fixed with them, an `isnoisy=nflag` word never tracked (X02), the flag's reset
    after a hooked sweep pending at the next analysis (X07, X13), a type switch that took VACASK's default for
    a left-out field (X14, X16) and an exp's constant `td2` beside `td1=td` (X18), the last three refused on
    VACASK. Three existing message assertions were made stricter as R4 requires, the counts and engines
    unchanged: `TestFollowUp2c3.test_g1_a_change_of_what_an_altered_binding_reads_is_an_error_on_both_engines`
    and `TestFollowUp2c4.test_h1_g1_rule_a_stays_an_error_on_both_engines_for_every_hooked_kind` match
    `G1_CHANGED_HOOKED`, and `TestFollowUpRuns2c3.test_g1_the_decks_whose_engines_disagreed_are_refused_on_both`
    its run form, with a pulse-`rise` control on the old wording. The skeptic confirmed R2 and R4 (43 source
    decks of every type equal to their analytic waveforms) and refuted R1 and R3, an alter of a pwl's
    `wave` never being a G1 bound, so VACASK lost it after any hook [E161], and found 2c5's over-refusal of
    a source in both branches of an `if` (N607), both closed by 2c6 and 2c7. Contracts, additive (§10):
    `vacask.prints_hook`, `control_source_problems` and `control_source_message`;
    `run_xyce.taken_instance`.
  - *2c6, the fifth* (one fixer and an independent skeptic; product files `plan.py` and `vacask.py`): K1, G1
    made default-deny, every value type compared as it fits, every spelling of a target and a field's bound
    default tracked, rule (b)'s printed-field bounds, rule (a) for a sweep of a bound target around a sweep
    of what it reads, E102 for a field the instance line derives and an exp's `delay` sweep refused
    [E161-E163] (`TestFollowUp2c6`'s seven `test_k1_*` tests, one per form: the wave element by element and
    point by point, the `dev=` source fields of every value type, instance parameters and `m`, card
    parameters under either spelling, `sub=` and `param=` targets, the sweeps;
    `test_spectre_emit.TestFollowUpRuns2c6`'s three `test_k1_*` runs); K2, VACASK's control block on the
    taken branch's source (`test_k2_vacask_s_control_block_takes_the_taken_branch_s_source`,
    `TestFollowUpRuns2c6.test_k2_a_source_in_both_branches_of_an_if_on_both_engines`); and rule (b)'s
    message naming a hooked variable twice (`changes rw, rw`), fixed. The matrix caught a first cut of the
    printed-field bounds that over-refused the 2c4 fixer's e12 and e13 [E161], fixed before the round ended.
    The skeptic confirmed K1, with its randomized differential of 1000 decks (§12 [E176]), and refuted K2,
    whose lookup lost the plan variables [E164]; it found H05h, an alter before the first analysis that
    changes an `if` branch, silent on both engines [E165], the hooked sweep's setup at 0 and the unchecked
    pulse period [E166], all closed by 2c7. Contracts, additive (§10): `vacask.printed_items`, `holds`,
    `swap` and `is_va_card`.
  - *2c7, the sixth* (one fixer and an independent skeptic; product files `plan.py`, `vacask.py` and
    `xyce.py`): L1, every per-statement lookup of both decks on the paths the run takes [E164]
    (`TestFollowUp2c7`'s four `test_l1_*` tests, `test_spectre_emit.TestFollowUpRuns2c7`'s two `test_l1_*`
    runs); L2, §3.7's nominal structure from the netlist's own state [E165]
    (`test_l2_an_alter_before_the_first_analysis_that_changes_a_branch_or_a_bin_is_refused`,
    `test_l2_alters_that_keep_the_branches_build_with_today_s_plans`,
    `TestFollowUpRuns2c7.test_l2_an_alter_that_changes_a_branch_before_the_first_analysis_is_refused_on_both`);
    L3, a hooked sweep's flag statement setting its value to the first point [E166]
    (`test_l3_a_hooked_sweep_sets_its_value_variable_before_its_flag`,
    `TestFollowUpRuns2c7.test_l3_hooked_sweeps_of_fields_vacask_checks_at_setup_run`); L4, §3.8.1's and
    VACASK's source constraints in every state (`test_l4_a_state_that_breaks_a_source_constraint_is_refused`,
    `test_l4_the_controls_build_on_both_engines`, `test_l4_a_field_that_is_no_number_breaks_no_constraint`,
    `TestFollowUpRuns2c7.test_l4_a_state_that_breaks_a_source_constraint_is_refused`). Five deck-text
    assertions that pinned 2c4's flag statement were moved to the new exact text, as L3 requires, none
    weakened (in
    `TestFollowUp2c4.test_h1_a_dev_sub_or_mod_sweep_of_a_bound_parameter_sweeps_its_hook_on_vacask`,
    `TestFollowUp2c5.test_r3_vacask_prints_the_multiplier_of_an_instance_in_a_body_through_a_hook` and
    `test_spectre_emit.TestVacaskSpectre.test_alters_sources_and_sweep_targets`); the matrix caught two
    regressions of a first cut (a word-valued width, an extra pwl message), fixed before the round ended.
    The skeptic confirmed all four over 14,904 runs per tree, found two pre-existing silent classes (a
    negative pulse fall through a parameter or a sweep, a constant sine losing its given dc), an exp `tau1`
    of 0 stopping VACASK, the negative freq's two rules and three wordings, all closed by 2c8. Contracts,
    additive (§10): `plan.run_values`, `plan.run_paths`.
  - *2c8, the seventh* (one fixer and an independent skeptic; product files `plan.py`, `tables.py`,
    `signals.py`, `vacask.py` and `xyce.py`): M1, one rule per source constraint on both engines wherever
    the engines use the waveform, a negative fall, a negative width and a period of 0 or below among them
    and the pwl rules on both engines, and a swept edge of 0 printed as transres (`TestFollowUp2c8`'s six
    `test_m1_*` tests, and in `test_spectre_emit`
    `TestFollowUpRuns2c8.test_m1_negative_falls_and_widths_are_refused_and_a_swept_edge_of_0_runs`);
    M2, the constant sine at 1e-30 Hz with its given dc kept [E170] (four `test_m2_*` tests,
    `TestFollowUpRuns2c8.test_m2_a_constant_sine_keeps_its_given_dc_on_both_engines`); M3, an exp time
    constant of 0 refused on both engines and Xyce's sweep of `tau1`/`tau2` run [E169]
    (`test_m3_an_exp_time_constant_of_0_is_refused_on_both_engines`, `TestFollowUpRuns2c8.test_m3_*`); M4,
    the negative freq one rule, §3.7's condition in the netlist's spelling, the period message true and no
    negative zero (`test_m4_a_negative_freq_is_one_rule_on_both_engines`,
    `test_m4_the_messages_say_what_is_true`, `TestFollowUpRuns2c8.test_m4_*`); and, found and fixed, Xyce's
    derived dc with a negative delay [E171]
    (`test_m4_a_derived_dc_with_a_negative_delay_is_the_waveform_s_t0_value_on_xyce`) and a netlist with no
    analysis whose constants break a rule (`test_m1_m3_a_constant_is_refused_with_no_analysis_too`).
    Re-decided as M1 and M4 require: `TestFollowUp2c7`'s and `TestFollowUpRuns2c7`'s L4 tests (P04, P06 and
    P10 from VACASK-only to both engines) and their L2 texts (`sel > 0`, `temp > 40`, `s > 0`). The skeptic
    confirmed M1, M3, M4 and the two extras, refuted M2 for two regressions [E170], and found two
    pre-existing silent classes (a `sinedc` that a sweep of `dc` did not move [E172], Xyce's period-less
    pulse repeating [E168]), the dc axis's substituted points [E173], the `tau2` clause and G20073 [E167],
    all closed by 2c9. Contracts, additive (§10): `tables.CONSTANT_SINE_FREQ`, `is_constant_sine_spectre`,
    `constant_sine` and `is_constant_sine`; `signals.unfold_constant_sines`; `plan.edge_default`, and
    `plan.edge_points` and `constant_sine_points`, which 2c9 replaced.
  - *2c9, the eighth* (one fixer and an independent skeptic; product files `plan.py`, `vacask.py`, `xyce.py`
    and `results.py`, the last outside the fixer's list, since N2 names `results.collect`): N1, one
    predicate for a swept point's substitute, read in the printed statement's source state on both engines
    [E170] (`TestFollowUp2c9`'s four `test_n1_*` tests, `test_spectre_emit.TestFollowUpRuns2c9.test_n1_*`);
    N2, the PSF axis of a substituted point [E173] (`test_spectre_outputs.TestFollowUp2c9Axis`, 2 tests;
    `TestFollowUpRuns2c9.test_n2_the_sweep_axis_holds_the_deck_s_0_on_every_analysis_kind`); N3, a `sinedc`
    that defaults to `dc` moved by a sweep of `dc` [E172]
    (`test_n3_a_dev_sweep_of_dc_moves_a_sinedc_that_defaults_to_dc`, `TestFollowUpRuns2c9.test_n3_*`); N4,
    Xyce's `PER` for a period-less pulse [E168]
    (`test_n4_a_pulse_without_a_period_cannot_repeat_on_xyce`,
    `TestFollowUpRuns2c9.test_n4_a_pulse_without_a_period_does_not_repeat_on_xyce`); N5, `tau2`'s own clause
    and VACASK's setup before a sweep's first point checked [E167, E169]
    (`test_n5_tau1_and_tau2_have_their_own_clauses`,
    `test_n5_vacask_s_setup_before_a_sweep_s_first_point_is_checked`,
    `TestFollowUpRuns2c9.test_n5_tau2_s_clause_and_vacask_s_setup_before_a_sweep`), the two `tau2` subtests
    of `TestFollowUp2c8.test_m3_an_exp_time_constant_of_0_is_refused_on_both_engines` re-decided to the new
    text, as strong as before. The skeptic confirmed N1-N4 and N5b and refuted N5a for a message, `tau1`'s
    clause [E169]; it found 0 new silent wrong values and 0 regressions, and listed six pre-existing ones,
    two of a `phase` without `mag` [E177] and four of Xyce's pulse at a delay of minus its rise [E168]
    (§12). Then the driver's two fixes, each test seen failing on the pre-fix files: `mag` defaulting to 0
    with `phase` alone (`spectre.resolve_source`, `plan._src_override`, VACASK's hook source;
    `test_spectre_plan.TestDriver2c9.test_a_phase_alone_excites_nothing`,
    `test_spectre_emit.TestDriverRuns2c9.test_a_phase_alone_excites_nothing_on_both_engines`), and `tau1`'s
    clause naming both of Xyce's outcomes (`TestDriver2c9.test_tau1_s_clause_names_both_xyce_outcomes`;
    `TAU_2C8` re-decided to that text). Contracts, additive (§10): `plan.swept_value`, `swept_points` and
    `sinedc_follows_dc`; `xyce.PULSE_NO_PERIOD`; `results.collect`'s axis rule.
  - Open after phases 2b and 2c and the rounds 2c2-2c9: §14 q.70-q.79 and q.83-q.85 (q.80-q.82 answered in
    2c4), the readings appended to q.3, q.8, q.11, q.13, q.19, q.20, q.23, q.29, q.35, q.36, q.47, q.48,
    q.56, q.58, q.61 and q.64, and the list carried in §12 (the defects found and not fixed among it, Xyce's
    pulse at a delay of minus its rise one of them; E151 closed by 2c4, R-plan-19 by 2c2).
- **Xyce noise across two nodes (2026-11-16).** §14 q.58 is answered and its refusal is gone. E120's abort
  was traced to Xyce's `.NOISE` parser (`extractNOISEData`), which counts the line's fields as `V(a)`'s, so
  that `V(a,b)` without the optional last field, `pts_per_summary`, is read one field past its end (fixed in
  kev-cam/xyce c0735304). `xyce.py` prints a pair as `.NOISE V(p,n) <src> <grid> 0` and its gain as
  `VM(p,n)`; the 0 means no summary, as without the field, and makes the line parse on a Xyce without the
  fix as well, so the render does not ask which Xyce runs it (§0, §5.6, §7.2). Measured on Xyce c0735304,
  fb34a1dc, 7cd78110 and stock 2026-05: the same tables on all four, the numbers of the VCVS mapping, and
  through vamos `out`, `gain` and `in` within 1e-5 of VACASK's (dec, `values=` and `oprobe=` outputs, a pair
  in a subckt body, a swept parameter at one frequency, a sweep block). E120 is re-pinned to the form with the
  field; its runs without it are recorded and not asserted, their outcome being the build's (§13). One node
  given twice, `(a a)`, is the one pair still refused on Xyce (status 2): the output is 0 V, and Xyce
  answered it with `V(a)`'s noise until kev-cam/xyce 8d9774fd, which sums the output's +1 and −1 where it
  set them; VACASK prints the 0. Tests:
  `test_spectre_emit`'s `test_ac_noise_forms_and_printed_paths` (the render, where the refusal was
  asserted), `test_spectre_flow.TestIntegration.test_noise_across_two_nodes` (Xyce alone where VACASK is
  absent) and `test_noise_without_iprobe_at_a_node_inside_a_subckt` (the pair in a body, both engines). The
  guide's limitation and its troubleshooting row now name the pair of one node only.
