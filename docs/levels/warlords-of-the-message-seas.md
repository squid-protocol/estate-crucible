# Warlords of the Message Seas (Open World level 3)

gitgalaxy#7065, IBM MQ in batch (#4892). App `MQSA` (`generator/apps/mqsa.py`; `estate/apps/MQSA/` is
generated, never hand-edited). Slice 1: the static-CALL MQ verbs, MQ structures as estate-written
stand-in copybooks (IBM's are never shipped), and the STEPLIB concatenation of a batch MQ step.

| member | what it plants | horrors |
|---|---|---|
| `MQSAREP` | MQCONN, MQPUT1 and MQDISC as static CALLs with long USING lists wrapped over rows | H-0086 |
| `MQSAGET` | MQGET with a GMO wait interval, looped until reason 2033 | H-0087 |
| `MQSAGET` | MQCMIT in the finish paragraph, MQBACK in the error paragraph | H-0088 |
| `MQSAINQ` | MQINQ with selector words held as data items | H-0089 |
| `MQSAGET` | `COPY MQSMD` / `MQSOD` / `MQSGMO` under 01 groups | H-0090 |
| `MQSARUN` step `PUT010` | `//STEPLIB` followed by `MQM.SCSQAUTH` and `MQM.SCSQLOAD` concatenations | H-0091 |
| `MQSACNX` | MQCONNX with a connect options structure from `COPY MQSCNO` | H-0092 |
| `MQSASET` | MQSET (opened with the set option) over one-word selector and integer blocks | H-0093 |
| `MQSADYN` | the MQI verbs called through data items: `CALL WS-V-CONN USING ...` with `VALUE 'MQCONN'` | H-0100 |
| `MQSATRG` | MQGET of the trigger message structure from an initiation queue, `COPY MQSTM` | H-0101 |
| `MQSARRS` + `MQSALNK` step `LKRRS10` | SRRCMIT / SRRBACK; IEWL link-edit with CSQBRSTB and ATRSCSS | H-0111 |
| `MQSATMC` | LINKAGE `COPY MQSTMC2` (MQTMC2 character trigger message), `PROCEDURE DIVISION USING` | H-0112 |
| `MQSABKO` + `MQSALNK` step `LKBKO20` | MQ-only MQBACK; link-edit with CSQBSTUB | H-0113 |
| `MQSASUB` + `MQSARUN` step `SUB120` | MQSUB with a managed queue (`COPY MQSSD`), MQGET on the returned handle, MQCLOSE of the queue and subscription handles | H-0139 |
| `MQSAPRP` + `MQSARUN` step `PRP130` | MQCRTMH / MQSETMP / MQINQMP / MQDLTMH over an 8-byte `S9(18)` message handle, property descriptor `COPY MQSPD` | H-0140 |
| `MQSADLQ` + `MQSARUN` step `DLQ140` | MQPUT to the dead-letter queue of a buffer that starts with the MQDLH structure (`COPY MQSDLH`, 172 bytes) | H-0141 |
| `MQSACBK` + `MQSARUN` step `CBK150` | MQCB register / deregister and MQCTL start / stop over `COPY MQSCBD` and `COPY MQSCTLO` (z/OS batch; IBM: not supported in the IMS adapter) | H-0142 |
| `MQSASRQ` + `MQSARUN` step `SRQ160` | MQSUB with publications on request, MQSUBRQ (action 1) over `COPY MQSSRO`, then MQGET of the retained publication | H-0143 |
| `MQSAMHG` + `MQSARUN` step `MHG170` | MQCRTMH, then MQGET with the message handle in the version-4 get options (`COPY MQSGMOH`, 8-byte `S9(18)` handle), MQINQMP on it, MQDLTMH | H-0144 |
| `MQSACB2` | the callback routine `MQSCBD` names: five LINKAGE parameters, MQCMIT inside it; no CALL and no step names it | H-0145 |
| `MQSAPMH` + `MQSARUN` step `PMH180` | MQPUT with message handles in the version-3 put options (`COPY MQSPMOH`, 8-byte `S9(18)` handles) | H-0146 |
| `MQSACBF` + `MQSACB3` + `MQSARUN` step `CBF190`, `MQSALNK` step `LKCBF30` | callback named by function pointer: `SET ... TO ENTRY`, `COPY MQSCBDF` (`FUNCTION-POINTER`), both objects link-edited into one load module | H-0147 |
| `MQSABRW` + `MQSARUN` step `BRW210` | MQOPEN with the browse option, MQGET BROWSE_FIRST then BROWSE_NEXT in a `PERFORM UNTIL` loop, then a destructive MQGET matching on the correlation id | H-0153 |
| `MQSAMDL` + `MQSARUN` step `MDL220` | MQOPEN of a model queue (`COPY MQSODM`, dynamic queue name `ORDREP.*`), the temporary queue named as reply-to in an MQPUT, MQCLOSE with the delete option | H-0154 |
| `MQSALCK` + `MQSARUN` step `LCK230` | MQGET browse with the lock option (`BROWSE_FIRST` + `LOCK` = 528), `BROWSE_MSG_UNDER_CURSOR` + `LOCK` (2560) to re-read it, then MQGET with `UNLOCK` (1024) | H-0155, H-0156 |
| `MQSAUCR` + `MQSARUN` step `UCR240` | MQGET `BROWSE_FIRST` + `LOCK` (528), then a non-browse MQGET with `MSG_UNDER_CURSOR` (256) removes the locked message | H-0157 |
| `MQSAMRK` + `MQSARUN` step `MRK250` | `MARK_BROWSE_HANDLE` + `BROWSE_FIRST` (1048592), `UNMARKED_BROWSE_MSG` + `BROWSE_NEXT` (16777248), `UNMARK_BROWSE_HANDLE` + `BROWSE_MSG_UNDER_CURSOR` (8390656) | H-0158 |
| `MQSACOP` + `MQSARUN` step `COP260` | MQOPEN with `MQOO_CO_OP` (131082), `MARK_BROWSE_CO_OP` + `BROWSE_FIRST` (2097168), `UNMARK_BROWSE_CO_OP` + `BROWSE_MSG_UNDER_CURSOR` (4196352) | H-0159 |
| `MQSAGRP` + `MQSARUN` step `GRP270` | MQPUT under `MQPMO_LOGICAL_ORDER` + syncpoint (32770): flags `MSG_IN_GROUP` (8) twice, then `LAST_MSG_IN_GROUP` (16); queue `ORDERS.GRP` | H-0160 |
| `MQSASEG` + `MQSARUN` step `SEG280` | MQPUT of app-made segments, `MQMF_SEGMENT` (2) then `MQMF_LAST_SEGMENT` (4) with GroupId `LOW-VALUES` and Offset 0 / 80 (no logical order); then `SEGMENTATION_ALLOWED` (1); queue `ORDERS.SEG` | H-0161, H-0162 |
| `MQSAGLO` + `MQSARUN` step `GLO290` | MQGET `LOGICAL_ORDER` + syncpoint + wait (32771) in a loop ending on 2033 | H-0163 |
| `MQSAGCM` + `MQSARUN` step `GCM300` | MQGET `COMPLETE_MSG` + `ACCEPT_TRUNCATED_MSG` + syncpoint + wait (65603) | H-0164 |
| `MQSAAVL` + `MQSARUN` step `AVL310` | MQGET `ALL_MSGS_AVAILABLE` + `LOGICAL_ORDER` + syncpoint + wait (163843) on `ORDERS.GRP`; `ALL_SEGMENTS_AVAILABLE` + syncpoint + wait (262147) on `ORDERS.SEG`; MatchOptions 12 (`MATCH_GROUP_ID` + `MATCH_MSG_SEQ_NUMBER`); MatchOptions 1 (`MATCH_MSG_ID`) | H-0165, H-0166, H-0167, H-0168 |
| `MQSAGST` + `MQSARUN` step `GST320` | MQGET loop on `ORDERS.GRP` (163843) ending when GroupStatus is `'L'`; MQGET loop on `ORDERS.SEG` (294915) while SegmentStatus is `'S'` | H-0169, H-0170 |
| `MQSAP1G` + `MQSARUN` step `P1G330` | MQPUT1 per group member (flags 8, then 16; options 2, no `LOGICAL_ORDER`); CompCode 1 with Reason 2241 / 2242 tested after each MQPUT1 | H-0171, H-0172 |
| `MQSAMHB` + `MQSARUN` step `MHB360` | MQCRTMH, MQSETMP, then MQMHBUF (handle to buffer, DataLength tested), MQDLTMP (one property deleted by name), MQBUFMH (buffer back into the handle), MQDLTMH; handle is an 8-byte `S9(18)` | H-0176, H-0177, H-0178 |
| `MQSAPUT` | MQOPEN / MQPUT / MQCLOSE (no dedicated horror) | |

Slice 2 adds `MQSACNX`, `MQSASET`, the stand-in copybook `MQSCNO` and `MQSARUN` steps `CNX050`, `SET060`.
All six programs compile under `cobc -std=ibm` (`make check`, `make scale-smoke` pass).

Generator change: `op_call` in `generator/cobol.py` now wraps a long `USING` list onto continuation rows
(a one-line `CALL ... USING` went past column 72 for MQOPEN and MQGET). The call_sites fact line is the CALL line.

The MQ CALLs are keyed as `call_sites` with `resolves_to` null and as `gaps` (no estate member holds the
MQ stub). The gitgalaxy scorer has no MQ-specific channel, so no new scoring fields were added.

Slice 3 adds `MQSADYN`, `MQSATRG`, the stand-in copybook `MQSTM` (the nine MQTM fields at IBM's lengths, 684 bytes)
and `MQSARUN` steps `DYN070`, `TRG080`. `CALL identifier` is keyed form `identifier` with the target taken from the
item's VALUE, as in the other apps; no generator change was needed.

Not planted, on purpose: MQPUT with a distribution list. IBM's MQPUT page marks distribution lists "Not supported on
IBM MQ for z/OS", and this is a z/OS estate, so the member would be invalid there. It stays out until an estate
targets a distributed queue manager.

## First-time run

| date | engine commit | scan | translate | result |
|---|---|---|---|---|
| 2026-11-21 | `d00f3016d` (key v0.8.0) | 13 of 13 horrors pass | 8 programs: 0 whole, 8 with holes (their MQI calls) | measured once; development data from here |

The numbers live in gitgalaxy's `tests/estate_crucible/levels.json`. Following Open World rule 5 this row is not re-measured.

Slice 4 adds `MQSARRS`, `MQSATMC`, `MQSABKO`, the stand-in copybook `MQSTMC2` (ten character fields, 732 bytes),
`MQSARUN` steps `RRS090`, `TMC100`, `BKO110`, and the link-edit job `MQSALNK`. Citations are from IBM MQ 9.3
(`release` set on each horror). H-0110 is taken by the Alternate Index Archipelago slice 3 (PR #25).

Slice 5 adds `MQSASUB`, the stand-in copybook `MQSSD` and `MQSARUN` step `SUB120` (citations: IBM MQ 9.3 MQSUB page,
`release` set). The key asserts the call shapes only; the MQSD option values are the estate's own and unasserted.

Slice 6 adds `MQSAPRP`, `MQSADLQ`, the stand-in copybooks `MQSPD` and `MQSDLH` and `MQSARUN` steps `PRP130`, `DLQ140`
(citations: IBM MQ 9.4, `release` set; the MQ 9.4 developing-applications reference is the local copy the layouts were
read from). The key asserts call shapes, the 8-byte handle width and the copybook field lengths; it models no
property storage and no dead-letter behaviour.

Slice 7 adds `MQSACBK`, the stand-in copybooks `MQSCBD` and `MQSCTLO` and `MQSARUN` step `CBK150` (citations: IBM MQ 9.4 MQCB and
MQCTL pages, `release` set). Those pages confirm z/OS use: CICS special values, the z/OS UNIX and POSIX(ON) requirements
for asynchronous callbacks, and "not supported within the IMS adapter". The key asserts call shapes only. The callback
routine itself (the CALLBACKFUNCTION target) is not planted.

Slice 8 (MQSTAT) plants nothing. The IBM MQ 9.4 MQSTAT page (`topic=calls-mqstat-retrieve-status-information`) and the MQSTS page
state no platform support for z/OS, either way: the only z/OS text is the CICS `MQHC_DEF_HCONN` note shared by every MQI call, and
the MQI call index names man pages for AIX and Linux only. Absence of a "not supported" line is not confirmation, so MQSTAT stays out
(as distribution lists do) until an IBM page for a z/OS release, such as the z/OS COBOL copy-file reference (CMQSTSV) or a z/OS
availability table, confirms it. Page shape for when it does: `CALL 'MQSTAT' USING HCONN, STATTYPE, STAT, COMPCODE, REASON`.

Slice 9 adds `MQSASRQ` (MQSUBRQ, H-0143), `MQSAMHG` (message handle in the MQGET get options, H-0144), the stand-in copybooks
`MQSSRO` (16 bytes) and `MQSGMOH` (version, options, wait interval, 8-byte handle) and `MQSARUN` steps `SRQ160`, `MHG170`.
Per-call z/OS check against the IBM MQ 9.4 developing applications reference: MQSRO's availability list names z/OS and the
MQSUBRQ page gives the COBOL invocation with the CMQSROV copy file, so MQSUBRQ is planted. The MQGMO page has no availability
list, but it documents z/OS behaviour for the structure (the Signal1 field declared as a pointer on z/OS, in the same field table
as MsgHandle, and the MQGMO option notes "On z/OS, ..."), and MQGET is a core z/OS call; MsgHandle is a version-4 field of that
structure, so the handle on MQGET is planted. The key asserts call shapes, the COPYs and the 8-byte handle width only. Not
planted: the OriginalMsgHandle / NewMsgHandle fields of MQPMO (the MQPMO page was not read for z/OS in this slice).

Slice 10 adds `MQSACB2` (the callback routine, H-0145), `MQSAPMH` with `MQSARUN` step `PMH180` (message handles on MQPUT,
H-0146) and the stand-in copybooks `MQSCBC` and `MQSPMOH`. z/OS: the MQCBC page's availability list names z/OS, and the MQPMO
page says version 3 "is supported in all environments" (version 2, the distribution-list one, is not listed for z/OS). Two
slice 7 corrections: `MQSCBD` held the routine name in an 8-byte item called `MQS-CBD-FUNCTION`, but IBM's CallbackFunction is a
function pointer and the name field is CallbackName, `PIC X(128)`, so the item is now `MQS-CBD-NAME PIC X(128)`; and
`MQSACBK` declared its get options with the put-options stand-in `MQSPMO`, now `MQSGMO`. The key asserts no call edge from
`MQSACBK` to `MQSACB2`.

MQSTAT, re-read in slice 10: the MQSTAT, MQSTS, structure data types and COBOL programming (copy files) pages of IBM MQ 9.4
still give no z/OS statement, so it stays out.

Slice 11 adds `MQSACBF`, `MQSACB3` (H-0147), the stand-in copybook `MQSCBDF`, `MQSARUN` step `CBF190` and `MQSALNK` step
`LKCBF30`. z/OS: the MQCBD page's CallbackFunction field says "On z/OS, the function must expect to be called with OS linkage
conventions". The Enterprise COBOL Programming Guide says that under NODYNAM and NODLL a `SET ... TO ENTRY` literal must name an
entry point in the same program object, hence the link step that includes both objects. The IBM i (RPG) description of the same
field names CICS on z/OS as unsupported; the plant is batch. GnuCOBOL has no `FUNCTION-POINTER`, so `MQSACBF` is `ibm-only` with
a compile-check variant (`PROGRAM-POINTER`). `generator/data.py` now sizes a `FUNCTION-POINTER` item (4 bytes, LP(32)). The key
asserts no call and no reference edge from `MQSACBF` to `MQSACB3`.

Slice 13 plants MQSTAT (`MQSASTA`, H-0152, the stand-in copybook `MQSST`, `MQSARUN` step `STA200`), superseding the "plants
nothing" notes of slices 8 and 10. The earlier runs read the MQ 9.4 call pages, which carry no platform line. The z/OS confirmation
is in the IBM MQ 9.4 Developing Applications book, Table 159 "Call names for dynamic linking": `MQSTAT  CSQBSTAT  CSQCSTAT  MQSTAT`
(batch non-RRS, CICS, IMS), with the CICS footnote that MQSTAT needs the CICS-supplied stub `DFHMQSTB`. The reference's MQSTAT page
gives the COBOL invocation and `MQSTAT_TYPE_ASYNC_ERROR` (0) as the type that works on every connection; the reconnection types are
client-connection only (reason 2012 otherwise) and are not planted. The plant is batch and links nothing new. The key asserts the
call shape, the COPY and the 224-byte version-1 MQSTS layout only. Still not planted: MQBEGIN (see PR #55) and MQPUT distribution
lists (IBM: not supported on z/OS).

Slice 14 adds `MQSABRW` (H-0153) and `MQSAMDL` (H-0154), the stand-in copybook `MQSODM` (148 bytes) and `MQSARUN` steps `BRW210`,
`MDL220`. Citations are IBM MQ 9.4 (`release` set); the quotes were read from the local copy of the Developing Applications
Reference (`mq94.refdev`), and the page URLs follow the topic slugs of the earlier slices (not fetched: the IBM site answers
a redirect only). Browse, match-by-correlation-id and model queues are MQI behaviour on every platform, z/OS included (MQOPEN and
MQGET are core z/OS calls); the plant is batch. Not planted: MQGMO_BROWSE_MSG_UNDER_CURSOR with MQGMO_LOCK and MQGMO_UNLOCK (the next
browse slice would), MQPUT with grouping and segmentation, and MQBEGIN (PR #55). The key asserts call shapes and flow only.

Slice 15 adds `MQSALCK` (H-0155, H-0156) and `MQSARUN` step `LCK230`; no new copybook. Citations are IBM MQ 9.4 (`release` set),
quoted from the local copy of the Developing Applications Reference (`mq94.refdev`, MQGMO Options: Browse options and Lock
options; page URLs as in slice 14, not fetched). The option words are the IBM constants summed (BROWSE_FIRST 16, LOCK 512,
UNLOCK 1024, BROWSE_MSG_UNDER_CURSOR 2048). The plant avoids the combinations IBM marks invalid (LOCK with syncpoint, UNLOCK with
BROWSE_MSG_UNDER_CURSOR). Not planted: MQGMO_MSG_UNDER_CURSOR (destructive get of the locked message), MQGMO_MARK_BROWSE_HANDLE /
CO_OP, MQPUT with grouping and segmentation, MQBEGIN (PR #55). The key asserts call shapes and flow only. PR #55 also edits
this file's tail; keep both notes on merge.

Slice 16 adds `MQSAUCR` (H-0157), `MQSAMRK` (H-0158), `MQSACOP` (H-0159) and `MQSARUN` steps `UCR240`, `MRK250`, `COP260`; no new
copybook. Citations are IBM MQ 9.4 (`release` set), quoted from the local `mq94.refdev` (MQGMO Options: Browse options, Lock options;
MQOPEN Options: MQOO_CO_OP); page URLs as in slice 14, not fetched. The mark options carry no z/OS restriction in that text (only
MARK_SKIP_BACKOUT is marked z/OS-only). Option words are the IBM constants summed; the plant avoids every combination IBM marks invalid
(MARK_* or UNMARK_* with LOCK or UNLOCK, UNMARK_BROWSE_HANDLE with UNMARKED_BROWSE_MSG). Not planted: MQPUT with grouping and
segmentation (MQMF_* flags, MQGMO_LOGICAL_ORDER / COMPLETE_MSG on the get side; next slice), the MQRC_MSG_MARKED_BROWSE_CO_OP failure
path, MQBEGIN (PR #55). The key asserts call shapes and flow only.

Slice 17 adds `MQSAGRP` (H-0160), `MQSASEG` (H-0161, H-0162), `MQSAGLO` (H-0163), `MQSAGCM` (H-0164) and `MQSARUN` steps `GRP270`,
`SEG280`, `GLO290`, `GCM300`. The stand-in copybooks grow: `MQSMD` gains `MQS-MD-VERSION`, `MQS-MSGFLAGS`, `MQS-GROUPID`, `MQS-SEQNO`,
`MQS-OFFSET`; `MQSGMO` gains `MQS-GMO-VERSION`, `MQS-GMO-GROUPSTATUS`, `MQS-GMO-SEGSTATUS`, `MQS-GMO-SEGMENTATION` (every MQSA program
that copies them re-keys; nothing else changes). Citations are IBM MQ 9.4, quoted from the local `mq94.refdev` (MQMD MsgFlags and GroupId;
MQPMO_LOGICAL_ORDER; MQGMO_LOGICAL_ORDER, COMPLETE_MSG); page URLs follow the slice-14 slugs, not fetched. z/OS shapes the plant respects:
the queue manager does not segment (so the segments are cut by the program); `MQMF_SEGMENT` is unsupported on a `MQIT_GROUP_ID` queue while
`MQGMO_LOGICAL_ORDER` needs that index, hence separate queues `ORDERS.SEG` and `ORDERS.GRP` (queue definitions are outside the estate and
not modelled). Not planted: `MQGMO_ALL_MSGS_AVAILABLE` / `ALL_SEGMENTS_AVAILABLE`, `MQMO_MATCH_GROUP_ID`, the get-side `GroupStatus` /
`SegmentStatus` tests, MQPUT1 with groups, and the failure reasons (`MQRC_INCOMPLETE_GROUP`, `MQRC_INCOMPLETE_MSG`); MQBEGIN stays in
PR #55. The key asserts call shapes and flow only.

Slice 18 adds `MQSAAVL` (H-0165..H-0168) and `MQSARUN` step `AVL310`: one get program with a paragraph per option. Citations are IBM MQ 9.4,
quoted from the local `mq94.refdev` (MQGMO Options: ALL_MSGS_AVAILABLE, ALL_SEGMENTS_AVAILABLE; MatchOptions); page URLs follow the earlier
slices' slug, not fetched (the IBM site served only its index to the fetch tool). No copybook changes. Not planted: `MQMO_MATCH_OFFSET`
(IBM: not supported on z/OS), `MQMO_MATCH_MSG_TOKEN` (cannot combine with `MQGMO_WAIT`; needs a version-4 get-options structure), the
get-side `GroupStatus` / `SegmentStatus` tests, MQPUT1 with groups and the failure reasons (`MQRC_INCOMPLETE_GROUP`,
`MQRC_INCOMPLETE_MSG`, `MQRC_MATCH_OPTIONS_ERROR`); MQBEGIN stays in PR #55. The key asserts call shapes and flow only.

Slice 19 adds `MQSAGST` (H-0169, H-0170) and `MQSARUN` step `GST320`: the get-side `GroupStatus` and `SegmentStatus` tests. Citations are IBM MQ 9.4,
quoted from the local `mq94.refdev` (MQGMO GroupStatus, SegmentStatus); page URLs follow the earlier slices' slug, not fetched. No copybook changes
(`MQSGMO` already carries both fields). IBM: on z/OS the queue manager always sets SegmentStatus to MQSS_NOT_A_SEGMENT, so the H-0170 loop runs once
there; it is planted as written. Not planted: MQPUT1 with groups, the failure reasons (`MQRC_INCOMPLETE_GROUP`, `MQRC_INCOMPLETE_MSG`); MQBEGIN stays in
PR #55. The key asserts call shapes and flow only.

Slice 20 adds `MQSAP1G` (H-0171, H-0172) and `MQSARUN` step `P1G330`: MQPUT1 of group members and the group warnings. Citations are IBM MQ 9.4,
quoted from the local `mq94.refdev` (MQPUT1, MQPMO LOGICAL_ORDER, MQMD MsgFlags); page URLs follow the earlier slices' slug, not fetched. IBM lists
MQRC_INCOMPLETE_GROUP and MQRC_INCOMPLETE_MSG as MQCC_WARNING reasons of MQPUT1 but also says the queue manager does not check group and segment
information for MQPUT1, so the H-0172 test is planted as written, not as a statement of when IBM returns them. No copybook changes. Not planted: the
MQRC_MATCH_OPTIONS_ERROR failure on the get side, MQRC_GROUP_ID_ERROR; MQBEGIN stays in PR #55. The key asserts call shapes and flow only.


Slice 21 adds `MQSAFLR` (H-0173, H-0174) and `MQSARUN` step `FLR340`: the get-side `MQRC_MATCH_OPTIONS_ERROR` (2247) test and the put-side
`MQRC_INCOMPLETE_GROUP` (2241) failure test with an MQBACK. Citations are IBM MQ 9.4, quoted from the local `mq94.refdev` (MQGMO MatchOptions;
MQMD MsgFlags; the MQGET and MQPUT reason lists); page URLs follow the earlier slices' slug, not fetched. No copybook changes. Not planted:
`MQRC_GROUP_ID_ERROR` (2258; the text found documents it for the distribution-list put-message-record GroupId, which z/OS does not support).
The key asserts call shapes and flow only; whether a real call returns 2247 or 2241 depends on queue state the estate does not model.

Slice 22 adds `MQSASGB` (H-0175) and `MQSARUN` step `SGB350`: the segment twin of H-0174, an MQPUT under `MQPMO_LOGICAL_ORDER` that puts `MQMF_SEGMENT`
then flags 0, with a `MQRC_INCOMPLETE_MSG` (2242) test and an MQBACK. Citations are IBM MQ 9.4, quoted from the local `mq94.refdev` (MQMD MsgFlags;
the MQPUT reason list, under MQCC_FAILED; 2242 is also listed there under MQCC_WARNING, the manual's own wording). Page URLs follow the earlier slices' slug, not fetched.
`MQRC_MATCH_OPTIONS_ERROR` is already planted in slice 21 (H-0173), from the local manual, so the older blocker is closed.

Slice 23 adds `MQSAMHB` (H-0176 MQMHBUF, H-0177 MQDLTMP, H-0178 MQBUFMH) and `MQSARUN` step `MHB360`: the last three message-property calls the level had not planted. IBM MQ 9.4 lists all three for z/OS batch in the *Developing applications* "Call names for dynamic linking" table (Table 159: CSQBMHBF, CSQBDTMP, CSQBBFMH; local `mq94.develop` txt L55555-55575). Citations are quoted from the local `mq94.refdev` (MQMHBUF, MQDLTMP, MQBUFMH pages); page URLs follow the earlier slices' slug, not fetched. No copybook changes; the options structures (MQMHBO, MQDMPO, MQBMHO) are inert `S9(9)` words, as MQSAPRP does for MQCMHO. The property name is passed as the `MQS-PD-NAME` item, the estate's stand-in for the MQCHARV. Not planted: MQINQMP / MQSETMP wildcard names (`%`), MQRC_PROPERTY_VALUE_TOO_BIG on a short buffer. The key asserts call shapes and flow only.

Slice 12 plants nothing (MQBEGIN z/OS check, as slice 8 did for MQSTAT; MQSTAT was later confirmed and planted in slice 13) and records the stand-in copybooks as an assumption.
IBM MQ 9.4 *Developing applications*, "Sync point calls": "IBM MQ for z/OS provides the MQCMIT and MQBACK calls", with RRS use
"MQCMIT and MQBACK or SRRCMIT and SRRBACK as appropriate". MQBEGIN, which starts a queue-manager-coordinated global unit of work,
is described under "Global units of work on AIX, Linux, and Windows"; the MQBEGIN page has no z/OS statement. Absence of a "not
supported" line is not confirmation, so MQBEGIN stays out until a z/OS release page confirms it. Page shape for when it does:
`CALL 'MQBEGIN' USING HCONN, BEGINOPTIONS, COMPCODE, REASON` (MQBO begin options). The z/OS unit-of-work calls are already planted
(MQCMIT / MQBACK, H-0088; SRRCMIT / SRRBACK, H-0111; MQ-only MQBACK, H-0113).

## Stand-in copybooks: an assumption (owner ruling 2026-12-07, gitgalaxy#7065)

Every `MQS*` / `MQB*` copybook in `MQSA` and `MQBR` is an estate-written stand-in laid out from the public IBM MQ 9.3 / 9.4
*Developing applications reference* field tables (the estate's own names, IBM's field lengths, versions and the 8-byte message
handle). IBM's copybooks (`CMQV`, `CMQMDV`, ...) are never copied or shipped. The owner's exception to the "MQ copybooks stay
refused" wording is scoped to this level estate: the stand-ins are not translator support and appear in no burned estate. The key
asserts call shapes, COPYs, handle widths and copybook field lengths only; values it does not assert are the estate's own. The
register entry is gitgalaxy `docs/language_status/register/W9.md`. Case and proof work on a non-burned MQ program stays out of
scope (mainframe-evidence-policy section 2).

Remaining slices: none for the MQI group/match reasons; MQBEGIN (blocked on a z/OS confirmation, see above).
