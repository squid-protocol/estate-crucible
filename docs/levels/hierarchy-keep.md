# Hierarchy Keep (Open World level 4, IMS)

gitgalaxy#7065, IBM IMS in batch (#4893). App `HKEP` (`generator/apps/hkep.py`; `estate/apps/HKEP/` is
generated, never hand-edited). Built before any IMS support lands, per Open World rule 5: the first run of
the scorer over this level is the first-time number, measured once, then it is development data.

## Slice 1 (this level doc's scope)

| horror | planted | IBM text it rests on |
|---|---|---|
| H-0096 | `HKEPDBD.asm`: DBD with SEGM KEEP, WALL (PARENT=KEEP), GATE (PARENT=WALL) | IMS 15 System utilities, DBD generation input record structure: SEGM statements in hierarchic order |
| H-0097 | `HKEPWALK.cbl` 1000-SCAN: unqualified GN through CBLTDLI, repeated until GB | IMS 15.4 APIs, GN/GHN call |
| H-0098 | `HKEPWALK.cbl` 2000-RESTART: a GN after GB | IMS 15.4 APIs, GN/GHN call |

New channels: `dli_calls`, `ims_gen` (SPEC section 3).

## Slice 2 (IMS 15.1 manual pages read; quotes in `spec/horrors.json`)

| horror | planted | IBM text it rests on |
|---|---|---|
| H-0117 | `HKEPPSB.asm`: PCB TYPE=DB, SENSEG KEEP, SENSEG WALL, PSBGEN | The database PCB statement; The SENSEG statement |
| H-0118 | `HKEPDB2.asm`: FIELD after each SEGM (KEEPKEY, WALLKEY) | FIELD statement overview; FIELD statements (NAME required for SSA fields) |
| H-0119 | `HKEPDB2.asm`: LCHILD NAME=(ENTRY,HKEPDB3) after KEEP's FIELD | LCHILD statement overview; LCHILD statements |
| H-0120 | `HKEPFIND.cbl`: GU with the qualified SSA `SSA-KEEP` | Segment search arguments (SSAs), Qualified SSAs |

Channel `ims_gen` gains FIELD, LCHILD, PCB, SENSEG and PSB kinds (SPEC section 3). New ids start at H-0117
(H-0114..H-0116 are the Bridge Road horrors; H-0111..H-0113 are on an open Warlords PR).

## Slice 3 (IMS 15.4 Application Programming APIs read; quotes in `spec/horrors.json`)

| horror | planted | IBM text it rests on |
|---|---|---|
| H-0148 | `HKEPUPD.cbl`: GHU with `SSA-KEEP`, then REPL on the held segment | REPL call, Usage (a Get Hold must precede REPL) |
| H-0149 | `HKEPUPD.cbl`: GHU again, then DLET on the held segment | DLET call, Usage (a Get Hold must precede DLET) |

Not asserted: status codes, PROCOPT sensitivity (the PSB stays PROCOPT=G), dependents removed by the DLET.

## Slice 4 (IMS 15.4 Application Programming APIs read; quotes in `spec/horrors.json`)

| horror | planted | IBM text it rests on |
|---|---|---|
| H-0150 | `HKEPADD.cbl`: ISRT of a root with one unqualified SSA | ISRT call, Usage (an unqualified SSA is used when a root is inserted) |
| H-0151 | `HKEPADD.cbl`: ISRT of a child with a qualified parent SSA, then an unqualified SSA | ISRT call, Usage (qualified SSAs for higher levels, the last SSA unqualified) |

Not asserted: status codes, insert rules (FIRST / LAST / HERE), PROCOPT sensitivity (the PSB stays PROCOPT=G), command codes.

## Not yet planted (no IBM quote verified yet, so nothing planted)

DBD DATASET / XDFLD, PROCOPT values, SENSEG PARENT=, LCHILD POINTER= / PAIR=, command codes, multiple qualification statements, GNP, PROCOPT=A / R on a SENSEG,
EXEC DLI, the `DFSRRC00` batch step and its `PARM`, IMS TM and MFS. Each needs its manual page read and quoted verbatim first.
This work is tracked in gitgalaxy#4893 (moved from gitgalaxy#7065).

## First-time run

| date | engine commit | scan | translate | result |
|---|---|---|---|---|
| 2026-11-21 | `d00f3016d` (key v0.8.0) | 3 of 7 horrors pass; H-0096, H-0117, H-0118, H-0119 fail (the DBD / PSB macro reader kept no rows) | 2 programs: 2 whole | measured once; development data from here |

The numbers live in gitgalaxy's `tests/estate_crucible/levels.json`. Following Open World rule 5 this row is not re-measured.
