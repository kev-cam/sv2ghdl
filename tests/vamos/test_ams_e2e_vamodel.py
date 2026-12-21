"""End-to-end vcs-ams tests: Verilog-A models as PDKs ship them.

A model split over several files, `include`d by relative names, and a module
whose name has capitals, as PSP 103 is in the IHP SG13G2 PDK (`module PSP103VA`,
with PSP103_module.include and others beside it).  Both failed: the .hdl file is
compiled from a copy, where its neighbours were not found ("failed to read ...:
entity not found"), and the module name went to VACASK as spelled, where a
compiled module is only known in lower case ("Device 'PSP103VA' not found").

The last two classes are a PDK's device wrappers as ngspice reads them: a
.subckt that holds the model card and picks one of several N device lines
with .if on its own parameters (IHP SG13G2's sg13_lv_nmos), and plain
elements under .if on both engines.  Last, a module with one name for Xyce
and another elsewhere (`ifdef __XYCE__), read as one module on both engines.

Run (WSL):  python3 -m unittest -v test_ams_e2e_vamodel   (from tests/vamos)
"""

from __future__ import annotations

import os
import re
import unittest

from ams_e2e_lib import AmsCase, needs_ams

VA = """\
// A resistor in the manner of a compact model: its body and its default value
// are in files beside it, and its name has capitals.
`include "disciplines.vams"
`include "parts/VResDefs.include"

module VResModel(a, b);
    inout a, b;
    electrical a, b;
`include "parts/VResBody.include"
endmodule
"""

DEFS = """\
`define VRES_DEFAULT 2000.0
"""

BODY = """\
    parameter real r = `VRES_DEFAULT from (0:inf);
    analog I(a, b) <+ V(a, b) / r;
"""

CELL = """\
* a divider of two Verilog-A resistors
.hdl "va/VResModel.va"
.subckt vadiv in out out2
e1 buf 0 in 0 1
* r=1k on the instance: out = 3k/(1k+3k) = 0.75 in
xr1 buf out VResModel r=1k
r2 out 0 3k
* the default from the included file, 2k: out2 = 2k/(2k+2k) = 0.5 in
xr2 buf out2 VResModel
r3 out2 0 2k
.ends
.tran 1n 200n
"""

TB = """\
`timescale 1ns/1ps
module tb;
  reg clk = 0;
  wire o, o2;
  always #50 clk = ~clk;
  vadiv u1 (.in(clk), .out(o), .out2(o2));
  always @(o) $display("%0t o=%b", $time, o);
  initial #200 $finish;
endmodule
"""

INIT = """\
choose xa analog/cell.sp;
d2a hiv=1.8 lov=0 node=tb.u1.in;
a2d loth=0.9 hith=0.9 node=tb.u1.out;
"""

FILES = {"tb.sv": TB, "vcsAD.init": INIT, "analog/cell.sp": CELL, "analog/va/VResModel.va": VA,
         "analog/va/parts/VResDefs.include": DEFS, "analog/va/parts/VResBody.include": BODY}


@needs_ams
class TestE2EVaModelFilesAndNames(AmsCase):
    """A .hdl model with relative includes and a capitalised module name, on VACASK."""

    def setUp(self):
        super().setUp()
        if "vacask" not in self.engines():
            self.skipTest("VACASK not available")

    def test_compiles_and_runs(self):
        d = self.case("vamodel", FILES)
        self.compile(d, "-sverilog", "tb.sv", engine="vacask")
        with open(os.path.join(d, "simv.daidir", "ams", "deck", "vamos.sim")) as f:
            deck = f.read()
        # the module as VACASK knows it, on both instances' cards
        self.assertEqual(len(re.findall(r"(?m)^\s*model \S+ vresmodel\b", deck)), 2, deck)
        self.assertIsNone(re.search(r"(?m)^\s*model \S+ VResModel\b", deck))
        self.assertTrue(os.path.isfile(os.path.join(d, "simv.daidir", "ams", "va", "1_VResModel.osdi")))
        self.simv(d)
        raw = self.raw(d)
        # 1.8 V in: the instance value gives 0.75, the included default 0.5
        self.assertAlmostEqual(raw.at("n_u1_out", 95e-9), 1.35, delta=0.01)
        self.assertAlmostEqual(raw.at("n_u1_out2", 95e-9), 0.9, delta=0.01)
        self.assertAlmostEqual(raw.at("n_u1_out", 145e-9), 0.0, delta=0.01)



WRAP_CELL = """\
* a device wrapper in the manner of a PDK's ngspice library
.hdl "va/VResModel.va"
.subckt wrap a b big=0 w=1
.model rc VResModel r='1k*w'
.if (big == 0)
    .if (floor(floor(w/2+0.501)*2+0.001) != w)
        Ndev a b rc
    .else
        Ndev a b rc r='3k*w'
    .endif
.else
    Ndev a b rc r=9k
.endif
.ends
.subckt wdiv in o1 o2 o3
e1 buf 0 in 0 1
* w odd: the card's 1k*w = 1k; with 3k below, 0.75 in
x1 buf o1 wrap w=1
r1 o1 0 3k
* w even: 3k*w = 6k; with 6k below, 0.5 in
x2 buf o2 wrap w=2
r2 o2 0 6k
* big: 9k; with 1k below, 0.1 in
x3 buf o3 wrap big=1
r3 o3 0 1k
.ends
.tran 1n 200n
"""

WRAP_TB = """\
`timescale 1ns/1ps
module tb;
  reg clk = 0;
  wire o1, o2, o3;
  always #50 clk = ~clk;
  wdiv u1 (.in(clk), .o1(o1), .o2(o2), .o3(o3));
  always @(o1) $display("%0t o1=%b", $time, o1);
  initial #200 $finish;
endmodule
"""

WRAP_INIT = """\
choose xa analog/cell.sp;
d2a hiv=1.8 lov=0 node=tb.u1.in;
a2d loth=0.9 hith=0.9 node=tb.u1.o1;
"""

WRAP_FILES = {"tb.sv": WRAP_TB, "vcsAD.init": WRAP_INIT, "analog/cell.sp": WRAP_CELL,
              "analog/va/VResModel.va": VA, "analog/va/parts/VResDefs.include": DEFS,
              "analog/va/parts/VResBody.include": BODY}


@needs_ams
class TestE2EDeviceWrapper(AmsCase):
    """N devices picked by .if inside a wrapper subckt, on VACASK."""

    def setUp(self):
        super().setUp()
        if "vacask" not in self.engines():
            self.skipTest("VACASK not available")

    def test_each_instance_takes_its_branch(self):
        d = self.case("wrapper", WRAP_FILES)
        self.compile(d, "-sverilog", "tb.sv", engine="vacask")
        with open(os.path.join(d, "simv.daidir", "ams", "deck", "vamos.sim")) as f:
            deck = f.read()
        # the conditionals go to VACASK as its own, nested
        self.assertEqual(len(re.findall(r"(?m)^\s*@if\b", deck)), 2, deck)
        self.assertEqual(len(re.findall(r"(?m)^\s*@else\b", deck)), 2, deck)
        self.assertEqual(len(re.findall(r"(?m)^\s*ndev \(a b\)", deck)), 3, deck)
        self.simv(d)
        raw = self.raw(d)
        for node, frac in (("n_u1_o1", 0.75), ("n_u1_o2", 0.5), ("n_u1_o3", 0.1)):
            self.assertAlmostEqual(raw.at(node, 95e-9), 1.8 * frac, delta=0.01, msg=node)
            self.assertAlmostEqual(raw.at(node, 145e-9), 0.0, delta=0.01, msg=node)


COND_CELL = """\
* plain elements under .if
.subckt rsel a b sel=1
.if (sel == 1)
r1 a b 1k
.elseif (sel == 2)
r1 a m 1k
r2 m b 2k
.else
r1 a b 9k
.endif
.ends
.subckt cdiv in o1 o2 o3
e1 buf 0 in 0 1
x1 buf o1 rsel
r1 o1 0 3k
x2 buf o2 rsel sel=2
r2 o2 0 3k
x3 buf o3 rsel sel=5
r3 o3 0 1k
.ends
.tran 1n 200n
"""

COND_FILES = {"tb.sv": WRAP_TB.replace("wdiv", "cdiv"), "vcsAD.init": WRAP_INIT, "analog/cell.sp": COND_CELL}


class _CondElements:
    ENGINE = ""

    def setUp(self):
        super().setUp()
        if self.ENGINE not in self.engines():
            self.skipTest("%s not available" % self.ENGINE)

    def test_each_instance_takes_its_branch(self):
        d = self.case("cond", COND_FILES)
        self.compile(d, "-sverilog", "tb.sv", engine=self.ENGINE)
        self.simv(d)
        raw = self.raw(d)
        # 1k over 3k, 1k + 2k over 3k, 9k over 1k
        for node, frac in (("n_u1_o1", 0.75), ("n_u1_o2", 0.5), ("n_u1_o3", 0.1)):
            self.assertAlmostEqual(raw.at(node, 95e-9), 1.8 * frac, delta=0.01, msg=node)


@needs_ams
class TestE2ECondElementsVacask(_CondElements, AmsCase):
    ENGINE = "vacask"


@needs_ams
class TestE2ECondElementsXyce(_CondElements, AmsCase):
    ENGINE = "xyce"

# A module that has one name for Xyce and another elsewhere, as IHP SG13G2's PSP 103 has (PSP103_VA under
# __XYCE__, which Xyce's own build of a module defines, PSP103VA without).  vamos reads one text for both
# engines, the one without the macro; from PyMS 1.1.13 on, which defines the macro by itself, the Xyce run
# asks for that text (engines.pyms_portable_defines).  The Xyce form is 9k: taken, o would be 0.25.
TWO_VA = """\
`include "disciplines.vams"
`ifdef __XYCE__
module tworx(a, b);
`define TWOR_R 9000.0
`else
module twor(a, b);
`define TWOR_R 1000.0
`endif
    inout a, b;
    electrical a, b;
    analog I(a, b) <+ V(a, b) / `TWOR_R;
endmodule
"""

TWO_CELL = """\
* a Verilog-A resistor whose module name depends on __XYCE__
.hdl "va/twor.va"
.subckt tdiv in out
e1 buf 0 in 0 1
* 1k over 3k: out = 0.75 in
xr1 buf out twor
r2 out 0 3k
.ends
.tran 1n 200n
"""

TWO_TB = """\
`timescale 1ns/1ps
module tb;
  reg clk = 0;
  wire o;
  always #50 clk = ~clk;
  tdiv u1 (.in(clk), .out(o));
  always @(o) $display("%0t o=%b", $time, o);
  initial #200 $finish;
endmodule
"""

TWO_FILES = {"tb.sv": TWO_TB, "vcsAD.init": INIT, "analog/cell.sp": TWO_CELL, "analog/va/twor.va": TWO_VA}


class _TwoNames:
    ENGINE = ""

    def setUp(self):
        super().setUp()
        if self.ENGINE not in self.engines():
            self.skipTest("%s not available" % self.ENGINE)

    def test_the_portable_module_on_this_engine(self):
        d = self.case("twonames", TWO_FILES)
        self.compile(d, "-sverilog", "tb.sv", engine=self.ENGINE)
        self.simv(d)
        self.assertAlmostEqual(self.raw(d).at("n_u1_out", 95e-9), 1.8 * 0.75, delta=0.01)


@needs_ams
class TestE2ETwoNamesVacask(_TwoNames, AmsCase):
    ENGINE = "vacask"


@needs_ams
class TestE2ETwoNamesXyce(_TwoNames, AmsCase):
    ENGINE = "xyce"


class TestPymsPortableDefines(unittest.TestCase):
    """engines.pyms_portable_defines: the -U__XYCE__ word, by the version of the PyMS the run uses."""

    def _pyms(self, version):
        import tempfile
        d = tempfile.mkdtemp(prefix="vamos-pyms-")
        self.addCleanup(__import__("shutil").rmtree, d, True)
        os.makedirs(os.path.join(d, "vae"))
        open(os.path.join(d, "vae", "xyce_device_gen.py"), "w").close()
        with open(os.path.join(d, "vae", "__init__.py"), "w") as f:
            f.write("__version__ = '%s'\n" % version)
        return d

    def test_by_version(self):
        from vamos.ams import engines
        new, old = self._pyms("1.1.13"), self._pyms("1.1.12")
        self.assertEqual(engines.pyms_portable_defines({"PYMS_DIR": new, "PYMS_DEFINES": ""}), "-U__XYCE__")
        # an older PyMS never defined the macro and refuses the word
        self.assertIsNone(engines.pyms_portable_defines({"PYMS_DIR": old, "PYMS_DEFINES": ""}))
        # ahead of the variable's own words, which may define it again
        self.assertEqual(engines.pyms_portable_defines({"PYMS_DIR": new, "PYMS_DEFINES": "A=1 B"}),
                         "-U__XYCE__ A=1 B")
        # the variable already speaks of the macro: left alone
        for own in ("__XYCE__", "-U__XYCE__", "A __XYCE__=1"):
            self.assertIsNone(engines.pyms_portable_defines({"PYMS_DIR": new, "PYMS_DEFINES": own}), own)

    def test_in_the_environment_of_a_xyce_run(self):
        from vamos.ams import engines
        new = self._pyms("1.2.0")
        env = engines.env_for("xyce", None, {"PYMS_DIR": new, "PYMS_DEFINES": "A=1"})
        self.assertEqual(env["PYMS_DEFINES"], "-U__XYCE__ A=1")
        self.assertNotIn("PYMS_DEFINES", engines.env_for("vacask", None, {"PYMS_DIR": new}))


if __name__ == "__main__":
    unittest.main()
