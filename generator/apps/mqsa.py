"""MQSA -- Warlords of the Message Seas, the third Open World level estate (gitgalaxy#7065, #4892 MQ).
A batch shop that feeds orders to a queue, drains them, replies, and inspects queue depth through the
MQ programming interface from COBOL. The programs CALL the MQI verbs; the structures are stand-in
copybooks written for this estate (IBM's MQ copybooks are not shipped, so no field here is a copy of one).

Planted: H-0086 (MQPUT1 with no MQOPEN), H-0087 (MQGET with wait, loop ends on reason 2033), H-0088 (MQCMIT
and MQBACK), H-0089 (MQINQ over a selector block), H-0090 (the MQI structures arrive by COPY), H-0091 (the
batch step: STEPLIB concatenation holding the MQ load libraries).
Slice 2: H-0092 (MQCONNX, the connect call that takes an options structure by COPY) and H-0093 (MQSET, the
attribute-setting sibling of MQINQ, opened with the set option).
Slice 3: H-0100 (the MQI verbs called through a data item, CALL identifier) and H-0101 (a trigger-monitor
program that gets the MQTM trigger message from an initiation queue). Slice 4: H-0111 (RRS batch: SRRCMIT / SRRBACK, linked with CSQBRSTB and ATRSCSS), H-0112 (a program started
by a trigger monitor, receiving the MQTMC2 character structure) and H-0113 (an MQ-only back-out: MQBACK, linked
with CSQBSTUB). Slice 5: H-0139 (MQSUB, a managed publish/subscribe subscription). Distribution lists are not planted:
IBM documents them as not supported on IBM MQ for z/OS, and this is a z/OS estate.
Slice 6: H-0140 (message handle and properties: MQCRTMH, MQSETMP, MQINQMP, MQDLTMH, the 8-byte handle) and H-0141
(the dead-letter header MQDLH in front of a message put on the dead-letter queue).
Slice 7: H-0142 (MQCB registers a message-consumer callback, MQCTL starts and stops its delivery; z/OS batch)."""

from ..data import I
from ..stmt import call, goback, if_, para, perform, raw

H86, H87, H88, H89, H90, H91 = "H-0086", "H-0087", "H-0088", "H-0089", "H-0090", "H-0091"
H92, H93 = "H-0092", "H-0093"
H100, H101 = "H-0100", "H-0101"
H111, H112, H113 = "H-0111", "H-0112", "H-0113"
H139 = "H-0139"
H140, H141 = "H-0140", "H-0141"
H142 = "H-0142"

COPYBOOKS = [
    {"member": "MQSMD",
     "header": [" MQSMD    - MESSAGE DESCRIPTOR, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-MSGTYPE", "S9(9)", "COMP", value="8"),
               I(5, "MQS-FORMAT", "X(8)", value="'MQSTR   '"),
               I(5, "MQS-PERSIST", "S9(9)", "COMP", value="1"),
               I(5, "MQS-MSGID", "X(24)"),
               I(5, "MQS-CORRELID", "X(24)"),
               I(5, "MQS-REPLYQ", "X(48)")]},
    {"member": "MQSOD",
     "header": [" MQSOD    - OBJECT DESCRIPTOR, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-OBJTYPE", "S9(9)", "COMP", value="1"),
               I(5, "MQS-OBJNAME", "X(48)"),
               I(5, "MQS-OBJQMGR", "X(48)")]},
    {"member": "MQSGMO",
     "header": [" MQSGMO   - GET OPTIONS, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-GMO-OPTIONS", "S9(9)", "COMP", value="0"),
               I(5, "MQS-GMO-WAITINT", "S9(9)", "COMP", value="0"),
               I(5, "MQS-GMO-MATCH", "S9(9)", "COMP", value="0")]},
    {"member": "MQSPMO",
     "header": [" MQSPMO   - PUT OPTIONS, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-PMO-OPTIONS", "S9(9)", "COMP", value="0"),
               I(5, "MQS-PMO-CONTEXT", "S9(9)", "COMP", value="0")]},
    {"member": "MQSCNO",
     "header": [" MQSCNO   - CONNECT OPTIONS, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-CNO-VERSION", "S9(9)", "COMP", value="2"),
               I(5, "MQS-CNO-OPTIONS", "S9(9)", "COMP", value="0"),
               I(5, "MQS-CNO-APPNAME", "X(28)")]},
    {"member": "MQSSD",
     "header": [" MQSSD    - SUBSCRIPTION DESCRIPTOR, STAND-IN FOR THIS ESTATE"],
     "items": [I(5, "MQS-SD-OPTIONS", "S9(9)", "COMP", value="0"),
               I(5, "MQS-SD-TOPICSTR", "X(64)"),
               I(5, "MQS-SD-SUBNAME", "X(48)")]},
    {"member": "MQSTM",
     "header": [" MQSTM    - TRIGGER MESSAGE, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-TM-STRUCID", "X(4)", value="'TM  '"),
               I(5, "MQS-TM-VERSION", "S9(9)", "COMP", value="1"),
               I(5, "MQS-TM-QNAME", "X(48)"),
               I(5, "MQS-TM-PROCESS", "X(48)"),
               I(5, "MQS-TM-TRIGDATA", "X(64)"),
               I(5, "MQS-TM-APPTYPE", "S9(9)", "COMP", value="0"),
               I(5, "MQS-TM-APPLID", "X(256)"),
               I(5, "MQS-TM-ENVDATA", "X(128)"),
               I(5, "MQS-TM-USERDATA", "X(128)")]},
    {"member": "MQSTMC2",
     "header": [" MQSTMC2  - TRIGGER MESSAGE 2 (CHAR), STAND-IN FOR THIS ESTATE"],
     "items": [I(5, "MQS-TMC-STRUCID", "X(4)", value="'TMC '"),
               I(5, "MQS-TMC-VERSION", "X(4)", value="'   2'"),
               I(5, "MQS-TMC-QNAME", "X(48)"),
               I(5, "MQS-TMC-PROCESS", "X(48)"),
               I(5, "MQS-TMC-TRIGDATA", "X(64)"),
               I(5, "MQS-TMC-APPTYPE", "X(4)"),
               I(5, "MQS-TMC-APPLID", "X(256)"),
               I(5, "MQS-TMC-ENVDATA", "X(128)"),
               I(5, "MQS-TMC-USERDATA", "X(128)"),
               I(5, "MQS-TMC-QMGRNAME", "X(48)")]},
    {"member": "MQSPD",
     "header": [" MQSPD    - PROPERTY DESCRIPTOR, STAND-IN FOR THIS ESTATE"],
     "items": [I(5, "MQS-PD-OPTIONS", "S9(9)", "COMP", value="0"),
               I(5, "MQS-PD-SUPPORT", "S9(9)", "COMP", value="1"),
               I(5, "MQS-PD-NAME", "X(32)")]},
    {"member": "MQSDLH",
     "header": [" MQSDLH   - DEAD-LETTER HEADER, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-DLH-STRUCID", "X(4)", value="'DLH '"),
               I(5, "MQS-DLH-VERSION", "S9(9)", "COMP", value="1"),
               I(5, "MQS-DLH-REASON", "S9(9)", "COMP", value="0"),
               I(5, "MQS-DLH-DESTQ", "X(48)"),
               I(5, "MQS-DLH-DESTQMGR", "X(48)"),
               I(5, "MQS-DLH-ENCODING", "S9(9)", "COMP", value="785"),
               I(5, "MQS-DLH-CCSID", "S9(9)", "COMP", value="0"),
               I(5, "MQS-DLH-FORMAT", "X(8)", value="'MQSTR   '"),
               I(5, "MQS-DLH-APPLTYPE", "S9(9)", "COMP", value="0"),
               I(5, "MQS-DLH-APPLNAME", "X(28)"),
               I(5, "MQS-DLH-PUTDATE", "X(8)"),
               I(5, "MQS-DLH-PUTTIME", "X(8)")]},
    {"member": "MQSCBD",
     "header": [" MQSCBD   - CALLBACK DESCRIPTOR, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-CBD-OPTIONS", "S9(9)", "COMP", value="0"),
               I(5, "MQS-CBD-TYPE", "S9(9)", "COMP", value="1"),
               I(5, "MQS-CBD-FUNCTION", "X(8)", value="'MQSACB2 '")]},
    {"member": "MQSCTLO",
     "header": [" MQSCTLO  - CONTROL OPTIONS, STAND-IN WRITTEN FOR THIS ESTATE"],
     "items": [I(5, "MQS-CTLO-OPTIONS", "S9(9)", "COMP", value="0")]},
]

AUTHOR = "ORDER SYSTEMS"
ERA = {"era": 2, "era_evidence": "END-IF (COBOL-85); the MQI is a static CALL interface with no later construct"}


def _common_ws(*extra):
    return [
        I(1, "WS-QMGR", "X(48)", value="'QM01'"),
        I(1, "WS-HCONN", "S9(9)", "COMP", value="0"),
        I(1, "WS-HOBJ", "S9(9)", "COMP", value="0"),
        I(1, "WS-COMPCODE", "S9(9)", "COMP", value="0"),
        I(1, "WS-REASON", "S9(9)", "COMP", value="0"),
        I(1, "WS-OO-OPTIONS", "S9(9)", "COMP", value="0"),
        I(1, "WS-CO-OPTIONS", "S9(9)", "COMP", value="0"),
        I(1, "WS-BUFLEN", "S9(9)", "COMP", value="80"),
        I(1, "WS-DATALEN", "S9(9)", "COMP", value="0"),
        I(1, "WS-BUF", "X(80)"),
        *extra,
    ]


def _fail(prog, text):
    return if_("WS-COMPCODE NOT = 0",
               [raw(f"DISPLAY '{prog} {text} ' WS-REASON", "MOVE 12 TO RETURN-CODE"), goback()])


MQSAPUT = {
    "member": "MQSAPUT", **ERA,
    "program_id": "MQSAPUT", "author": AUTHOR,
    "remarks": ["MQSAPUT - PUT TWO ORDERS ON THE ORDER QUEUE AND COMMIT."],
    "ws": _common_ws(I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]),
                     I(1, "WS-PMO", copy=["MQSPMO"])),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSAPUT", "CONNECT FAILED"),
             perform("1000-OPEN"),
             perform("2000-PUT"),
             call("MQCMIT", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback()),
        para("1000-OPEN",
             raw("MOVE 'ORDERS.IN' TO MQS-OBJNAME", "MOVE 16 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSAPUT", "OPEN FAILED")),
        para("2000-PUT",
             raw("MOVE 2 TO MQS-PMO-OPTIONS", "MOVE 'ORDER ORD00001 100' TO WS-BUF"),
             call("MQPUT", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-PMO", "WS-BUFLEN", "WS-BUF",
                                  "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSAPUT", "PUT FAILED"),
             raw("MOVE 'ORDER ORD00002 250' TO WS-BUF"),
             call("MQPUT", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-PMO", "WS-BUFLEN", "WS-BUF",
                                  "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSAPUT", "PUT FAILED")),
    ],
}

MQSAGET = {
    "member": "MQSAGET", **ERA,
    "program_id": "MQSAGET", "author": AUTHOR,
    "remarks": ["MQSAGET - DRAIN THE ORDER QUEUE UNDER SYNCPOINT.",
                "THE LOOP ENDS ON REASON 2033 (NO MESSAGE)."],
    "ws": _common_ws(
        I(1, "WS-MD", copy=["MQSMD"], horror=H90), I(1, "WS-OD", copy=["MQSOD"], horror=H90),
        I(1, "WS-GMO", copy=["MQSGMO"], horror=H90),
        I(1, "WS-DONE-FLAG", "X", value="'N'", kids=[I(88, "WS-DONE", value="'Y'")]),
        I(1, "WS-COUNT", "9(5)", value="ZERO")),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSAGET", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.IN' TO MQS-OBJNAME", "MOVE 1 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSAGET", "OPEN FAILED"),
             perform("1000-GET", until="WS-DONE"),
             perform("3000-FINISH"),
             goback()),
        para("1000-GET",
             raw("MOVE 3 TO MQS-GMO-OPTIONS", "MOVE 5000 TO MQS-GMO-WAITINT"),
             call("MQGET", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-GMO", "WS-BUFLEN", "WS-BUF",
                                  "WS-DATALEN", "WS-COMPCODE", "WS-REASON"], horror=H87),
             if_("WS-COMPCODE = 0", [perform("2000-HANDLE")],
                 [if_("WS-REASON = 2033", [raw("SET WS-DONE TO TRUE")],
                      [perform("9000-BACKOUT")])]),
             horror=H87),
        para("2000-HANDLE",
             raw("ADD 1 TO WS-COUNT")),
        para("3000-FINISH",
             call("MQCMIT", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"], horror=H88),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             raw("DISPLAY 'MQSAGET ORDERS ' WS-COUNT")),
        para("9000-BACKOUT",
             call("MQBACK", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"], horror=H88),
             raw("DISPLAY 'MQSAGET BACKED OUT ' WS-REASON", "MOVE 8 TO RETURN-CODE", "SET WS-DONE TO TRUE")),
    ],
}

MQSAREP = {
    "member": "MQSAREP", **ERA,
    "program_id": "MQSAREP", "author": AUTHOR,
    "remarks": ["MQSAREP - ONE REPLY WITH MQPUT1: NO MQOPEN, NO MQCLOSE."],
    "ws": _common_ws(I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]),
                     I(1, "WS-PMO", copy=["MQSPMO"])),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSAREP", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.REPLY' TO MQS-OBJNAME", "MOVE 'ORDER ORD00001 ACCEPTED' TO WS-BUF"),
             call("MQPUT1", using=["WS-HCONN", "WS-OD", "WS-MD", "WS-PMO", "WS-BUFLEN", "WS-BUF",
                                   "WS-COMPCODE", "WS-REASON"], horror=H86),
             if_("WS-COMPCODE NOT = 0", [raw("DISPLAY 'MQSAREP PUT1 FAILED ' WS-REASON")]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback(), horror=H86),
    ],
}

MQSAINQ = {
    "member": "MQSAINQ", **ERA,
    "program_id": "MQSAINQ", "author": AUTHOR,
    "remarks": ["MQSAINQ - DEPTH OF THE ORDER QUEUE, ONE MQINQ."],
    "ws": _common_ws(
        I(1, "WS-OD", copy=["MQSOD"]),
        I(1, "WS-SEL-COUNT", "S9(9)", "COMP", value="2"),
        I(1, "WS-SEL-BLOCK", kids=[I(5, "WS-SEL-DEPTH", "S9(9)", "COMP", value="3", horror=H89),
                                   I(5, "WS-SEL-MAX", "S9(9)", "COMP", value="15", horror=H89)]),
        I(1, "WS-INT-COUNT", "S9(9)", "COMP", value="2"),
        I(1, "WS-INT-BLOCK", kids=[I(5, "WS-DEPTH", "S9(9)", "COMP", value="0"),
                                   I(5, "WS-MAXDEPTH", "S9(9)", "COMP", value="0")]),
        I(1, "WS-CHAR-LEN", "S9(9)", "COMP", value="0"),
        I(1, "WS-CHAR-ATTRS", "X(8)")),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSAINQ", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.IN' TO MQS-OBJNAME", "MOVE 32 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSAINQ", "OPEN FAILED"),
             call("MQINQ", using=["WS-HCONN", "WS-HOBJ", "WS-SEL-COUNT", "WS-SEL-BLOCK", "WS-INT-COUNT",
                                  "WS-INT-BLOCK", "WS-CHAR-LEN", "WS-CHAR-ATTRS", "WS-COMPCODE",
                                  "WS-REASON"], horror=H89),
             if_("WS-COMPCODE = 0", [raw("DISPLAY 'MQSAINQ DEPTH ' WS-DEPTH ' OF ' WS-MAXDEPTH")]),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback()),
    ],
}

MQSACNX = {
    "member": "MQSACNX", **ERA,
    "program_id": "MQSACNX", "author": AUTHOR,
    "remarks": ["MQSACNX - CONNECT WITH MQCONNX AND AN OPTIONS STRUCTURE."],
    "ws": _common_ws(I(1, "WS-CNO", copy=["MQSCNO"], horror=H92), I(1, "WS-OD", copy=["MQSOD"])),
    "units": [
        para("0000-MAIN",
             raw("MOVE 'MQSACNX' TO MQS-CNO-APPNAME", "MOVE 2 TO MQS-CNO-OPTIONS"),
             call("MQCONNX", using=["WS-QMGR", "WS-CNO", "WS-HCONN", "WS-COMPCODE", "WS-REASON"],
                  horror=H92),
             _fail("MQSACNX", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.IN' TO MQS-OBJNAME", "MOVE 1 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSACNX", "OPEN FAILED"),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback(), horror=H92),
    ],
}

MQSASET = {
    "member": "MQSASET", **ERA,
    "program_id": "MQSASET", "author": AUTHOR,
    "remarks": ["MQSASET - INHIBIT PUTS ON THE ORDER QUEUE, ONE MQSET."],
    "ws": _common_ws(
        I(1, "WS-OD", copy=["MQSOD"]),
        I(1, "WS-SEL-COUNT", "S9(9)", "COMP", value="1"),
        I(1, "WS-SEL-BLOCK", kids=[I(5, "WS-SEL-INHIBIT", "S9(9)", "COMP", value="6", horror=H93)]),
        I(1, "WS-INT-COUNT", "S9(9)", "COMP", value="1"),
        I(1, "WS-INT-BLOCK", kids=[I(5, "WS-INHIBIT-PUT", "S9(9)", "COMP", value="1", horror=H93)]),
        I(1, "WS-CHAR-LEN", "S9(9)", "COMP", value="0"),
        I(1, "WS-CHAR-ATTRS", "X(8)")),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSASET", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.IN' TO MQS-OBJNAME", "MOVE 64 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSASET", "OPEN FAILED"),
             call("MQSET", using=["WS-HCONN", "WS-HOBJ", "WS-SEL-COUNT", "WS-SEL-BLOCK", "WS-INT-COUNT",
                                  "WS-INT-BLOCK", "WS-CHAR-LEN", "WS-CHAR-ATTRS", "WS-COMPCODE",
                                  "WS-REASON"], horror=H93),
             if_("WS-COMPCODE NOT = 0", [raw("DISPLAY 'MQSASET SET FAILED ' WS-REASON")]),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback()),
    ],
}

MQSADYN = {
    "member": "MQSADYN", **ERA,
    "program_id": "MQSADYN", "author": AUTHOR,
    "remarks": ["MQSADYN - PUT ONE AUDIT MESSAGE; THE MQI VERB NAMES",
                "ARE HELD IN DATA ITEMS SO A TRACING STUB CAN REPLACE THEM."],
    "ws": _common_ws(
        I(1, "WS-V-CONN", "X(8)", value="'MQCONN'", horror=H100),
        I(1, "WS-V-OPEN", "X(8)", value="'MQOPEN'", horror=H100),
        I(1, "WS-V-PUT", "X(8)", value="'MQPUT'", horror=H100),
        I(1, "WS-V-CLOSE", "X(8)", value="'MQCLOSE'", horror=H100),
        I(1, "WS-V-DISC", "X(8)", value="'MQDISC'", horror=H100),
        I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]), I(1, "WS-PMO", copy=["MQSPMO"])),
    "units": [
        para("0000-MAIN",
             call("MQCONN", ident="WS-V-CONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"],
                  horror=H100),
             _fail("MQSADYN", "CONNECT FAILED"),
             perform("1000-PUT"),
             call("MQDISC", ident="WS-V-DISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"],
                  horror=H100),
             goback(), horror=H100),
        para("1000-PUT",
             raw("MOVE 'AUDIT.LOG' TO MQS-OBJNAME", "MOVE 16 TO WS-OO-OPTIONS"),
             call("MQOPEN", ident="WS-V-OPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ",
                                                      "WS-COMPCODE", "WS-REASON"], horror=H100),
             _fail("MQSADYN", "OPEN FAILED"),
             raw("MOVE 'AUDIT RUN COMPLETE' TO WS-BUF"),
             call("MQPUT", ident="WS-V-PUT", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-PMO", "WS-BUFLEN",
                                                    "WS-BUF", "WS-COMPCODE", "WS-REASON"], horror=H100),
             _fail("MQSADYN", "PUT FAILED"),
             call("MQCLOSE", ident="WS-V-CLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS",
                                                        "WS-COMPCODE", "WS-REASON"], horror=H100)),
    ],
}

MQSATRG = {
    "member": "MQSATRG", **ERA,
    "program_id": "MQSATRG", "author": AUTHOR,
    "remarks": ["MQSATRG - READ ONE TRIGGER MESSAGE FROM THE INITIATION QUEUE",
                "AND NAME THE QUEUE THAT FIRED IT."],
    "ws": _common_ws(
        I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]), I(1, "WS-GMO", copy=["MQSGMO"]),
        I(1, "WS-TM", copy=["MQSTM"], horror=H101)),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSATRG", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.INITQ' TO MQS-OBJNAME", "MOVE 1 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSATRG", "OPEN FAILED"),
             perform("1000-GET"),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback()),
        para("1000-GET",
             raw("MOVE 3 TO MQS-GMO-OPTIONS", "MOVE 30000 TO MQS-GMO-WAITINT",
                 "MOVE 684 TO WS-BUFLEN"),
             call("MQGET", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-GMO", "WS-BUFLEN", "WS-TM",
                                  "WS-DATALEN", "WS-COMPCODE", "WS-REASON"], horror=H101),
             if_("WS-COMPCODE = 0",
                 [raw("DISPLAY 'MQSATRG TRIGGERED BY ' MQS-TM-QNAME", "DISPLAY 'MQSATRG PROCESS ' MQS-TM-PROCESS")],
                 [raw("DISPLAY 'MQSATRG NO TRIGGER ' WS-REASON", "MOVE 4 TO RETURN-CODE")]),
             horror=H101),
    ],
}


MQSARRS = {
    "member": "MQSARRS", **ERA,
    "program_id": "MQSARRS", "author": AUTHOR,
    "remarks": ["MQSARRS - PUT ONE ORDER AND COMMIT THROUGH RRS.",
                "LINKED WITH CSQBRSTB: THE SYNCPOINT IS SRRCMIT / SRRBACK."],
    "ws": _common_ws(I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]),
                     I(1, "WS-PMO", copy=["MQSPMO"]), I(1, "WS-RRS-RC", "S9(9)", "COMP", value="0")),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSARRS", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.IN' TO MQS-OBJNAME", "MOVE 16 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSARRS", "OPEN FAILED"),
             raw("MOVE 2 TO MQS-PMO-OPTIONS", "MOVE 'ORDER ORD00003 75' TO WS-BUF"),
             call("MQPUT", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-PMO", "WS-BUFLEN", "WS-BUF",
                                  "WS-COMPCODE", "WS-REASON"]),
             if_("WS-COMPCODE = 0", [call("SRRCMIT", using=["WS-RRS-RC"], horror=H111)],
                 [call("SRRBACK", using=["WS-RRS-RC"], horror=H111)], horror=H111),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback()),
    ],
}

MQSATMC = {
    "member": "MQSATMC", **ERA,
    "program_id": "MQSATMC", "author": AUTHOR,
    "remarks": ["MQSATMC - THE PROGRAM A TRIGGER MONITOR STARTS FOR ORDERS.IN.",
                "THE MONITOR PASSES THE CHARACTER FORM OF THE TRIGGER (MQTMC2)."],
    "ws": _common_ws(I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]),
                     I(1, "WS-GMO", copy=["MQSGMO"])),
    "linkage": [I(1, "LK-TMC", copy=["MQSTMC2"], horror=H112)],
    "using": ["LK-TMC"],
    "units": [
        para("0000-MAIN",
             raw("DISPLAY 'MQSATMC STARTED FOR ' MQS-TMC-QNAME", "MOVE MQS-TMC-QMGRNAME TO WS-QMGR"),
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSATMC", "CONNECT FAILED"),
             raw("MOVE MQS-TMC-QNAME TO MQS-OBJNAME", "MOVE 1 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSATMC", "OPEN FAILED"),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback(), horror=H112),
    ],
}

MQSABKO = {
    "member": "MQSABKO", **ERA,
    "program_id": "MQSABKO", "author": AUTHOR,
    "remarks": ["MQSABKO - MQ-ONLY BACK-OUT: PUT UNDER SYNCPOINT, THEN MQBACK.",
                "NO OTHER RESOURCE MANAGER IS TOUCHED: MQBACK IS ENOUGH."],
    "ws": _common_ws(I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]),
                     I(1, "WS-PMO", copy=["MQSPMO"])),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSABKO", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.IN' TO MQS-OBJNAME", "MOVE 16 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSABKO", "OPEN FAILED"),
             raw("MOVE 2 TO MQS-PMO-OPTIONS", "MOVE 'ORDER ORD00004 DRAFT' TO WS-BUF"),
             call("MQPUT", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-PMO", "WS-BUFLEN", "WS-BUF",
                                  "WS-COMPCODE", "WS-REASON"]),
             raw("DISPLAY 'MQSABKO DRAFT REJECTED, BACKING OUT'"),
             call("MQBACK", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"], horror=H113),
             _fail("MQSABKO", "BACKOUT FAILED"),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback(), horror=H113),
    ],
}


MQSASUB = {
    "member": "MQSASUB", **ERA,
    "program_id": "MQSASUB", "author": AUTHOR,
    "remarks": ["MQSASUB - SUBSCRIBE TO THE ORDER TOPIC WITH A MANAGED QUEUE,",
                "READ ONE PUBLICATION, THEN CLOSE THE QUEUE AND THE SUBSCRIPTION."],
    "ws": _common_ws(I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-GMO", copy=["MQSGMO"]),
                     I(1, "WS-SD", copy=["MQSSD"], horror=H139),
                     I(1, "WS-HSUB", "S9(9)", "COMP", value="0")),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSASUB", "CONNECT FAILED"),
             raw("MOVE 'ORDERS/NEW' TO MQS-SD-TOPICSTR", "MOVE 34 TO MQS-SD-OPTIONS"),
             call("MQSUB", using=["WS-HCONN", "WS-SD", "WS-HOBJ", "WS-HSUB", "WS-COMPCODE", "WS-REASON"],
                  horror=H139),
             _fail("MQSASUB", "SUBSCRIBE FAILED"),
             perform("1000-GET"),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQCLOSE", using=["WS-HCONN", "WS-HSUB", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback(), horror=H139),
        para("1000-GET",
             raw("MOVE 1 TO MQS-GMO-OPTIONS", "MOVE 5000 TO MQS-GMO-WAITINT"),
             call("MQGET", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-GMO", "WS-BUFLEN", "WS-BUF",
                                  "WS-DATALEN", "WS-COMPCODE", "WS-REASON"]),
             if_("WS-COMPCODE = 0", [raw("DISPLAY 'MQSASUB PUBLICATION ' WS-BUF")],
                 [raw("DISPLAY 'MQSASUB NO PUBLICATION ' WS-REASON", "MOVE 4 TO RETURN-CODE")])),
    ],
}


MQSAPRP = {
    "member": "MQSAPRP", **ERA,
    "program_id": "MQSAPRP", "author": AUTHOR,
    "remarks": ["MQSAPRP - ATTACH A PROPERTY TO A MESSAGE HANDLE, READ IT BACK,",
                "THEN DELETE THE HANDLE. THE HANDLE IS AN 8-BYTE BINARY ITEM."],
    "ws": _common_ws(I(1, "WS-HMSG", "S9(18)", "COMP", value="0", horror=H140),
                     I(1, "WS-CMHO", "S9(9)", "COMP", value="0"),
                     I(1, "WS-SMPO", "S9(9)", "COMP", value="0"),
                     I(1, "WS-IMPO", "S9(9)", "COMP", value="0"),
                     I(1, "WS-DMHO", "S9(9)", "COMP", value="0"),
                     I(1, "WS-PD", copy=["MQSPD"]),
                     I(1, "WS-PTYPE", "S9(9)", "COMP", value="0"),
                     I(1, "WS-VALLEN", "S9(9)", "COMP", value="8"),
                     I(1, "WS-VALUE", "X(8)")),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSAPRP", "CONNECT FAILED"),
             call("MQCRTMH", using=["WS-HCONN", "WS-CMHO", "WS-HMSG", "WS-COMPCODE", "WS-REASON"], horror=H140),
             _fail("MQSAPRP", "CREATE HANDLE FAILED"),
             perform("1000-SET"),
             perform("2000-INQ"),
             call("MQDLTMH", using=["WS-HCONN", "WS-HMSG", "WS-DMHO", "WS-COMPCODE", "WS-REASON"], horror=H140),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback(), horror=H140),
        para("1000-SET",
             raw("MOVE 'ORDER.PRIORITY' TO MQS-PD-NAME", "MOVE 'HIGH    ' TO WS-VALUE"),
             call("MQSETMP", using=["WS-HCONN", "WS-HMSG", "WS-SMPO", "MQS-PD-NAME", "WS-PD", "WS-PTYPE",
                                    "WS-VALLEN", "WS-VALUE", "WS-COMPCODE", "WS-REASON"], horror=H140),
             _fail("MQSAPRP", "SET PROPERTY FAILED")),
        para("2000-INQ",
             raw("MOVE SPACES TO WS-VALUE"),
             call("MQINQMP", using=["WS-HCONN", "WS-HMSG", "WS-IMPO", "MQS-PD-NAME", "WS-PD", "WS-PTYPE",
                                    "WS-VALLEN", "WS-VALUE", "WS-DATALEN", "WS-COMPCODE", "WS-REASON"],
                  horror=H140),
             if_("WS-COMPCODE = 0", [raw("DISPLAY 'MQSAPRP PRIORITY ' WS-VALUE")],
                 [raw("DISPLAY 'MQSAPRP PROPERTY MISSING ' WS-REASON", "MOVE 4 TO RETURN-CODE")])),
    ],
}

MQSADLQ = {
    "member": "MQSADLQ", **ERA,
    "program_id": "MQSADLQ", "author": AUTHOR,
    "remarks": ["MQSADLQ - PUT A REJECTED ORDER ON THE DEAD-LETTER QUEUE.",
                "DATA IS PREFIXED WITH THE DEAD-LETTER HEADER (MQDLH)."],
    "ws": _common_ws(I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]),
                     I(1, "WS-PMO", copy=["MQSPMO"]),
                     I(1, "WS-DLMSG", horror=H141, kids=[
                         I(3, "WS-DLH", copy=["MQSDLH"], horror=H141),
                         I(3, "WS-DL-BODY", "X(80)")]),
                     I(1, "WS-DLLEN", "S9(9)", "COMP", value="252")),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSADLQ", "CONNECT FAILED"),
             raw("MOVE 'SYSTEM.DEAD.LETTER.QUEUE' TO MQS-OBJNAME", "MOVE 16 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSADLQ", "OPEN FAILED"),
             perform("1000-PUT-DLQ"),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback()),
        para("1000-PUT-DLQ",
             raw("MOVE 'ORDERS.IN' TO MQS-DLH-DESTQ", "MOVE WS-QMGR TO MQS-DLH-DESTQMGR",
                 "MOVE 2053 TO MQS-DLH-REASON", "MOVE 'ORDER ORD00007 REJECTED' TO WS-DL-BODY",
                 "MOVE 'MQDEAD  ' TO MQS-FORMAT", "MOVE 1 TO MQS-PMO-CONTEXT"),
             call("MQPUT", using=["WS-HCONN", "WS-HOBJ", "WS-MD", "WS-PMO", "WS-DLLEN", "WS-DLMSG",
                                  "WS-COMPCODE", "WS-REASON"], horror=H141),
             _fail("MQSADLQ", "DEAD LETTER PUT FAILED"), horror=H141),
    ],
}


MQSACBK = {
    "member": "MQSACBK", **ERA,
    "program_id": "MQSACBK", "author": AUTHOR,
    "remarks": ["MQSACBK - REGISTER A CALLBACK ON THE ORDER QUEUE, START",
                "DELIVERY, STOP IT, DEREGISTER. BATCH ONLY (NOT IMS ADAPTER)."],
    "ws": _common_ws(I(1, "WS-MD", copy=["MQSMD"]), I(1, "WS-OD", copy=["MQSOD"]),
                     I(1, "WS-GMO", copy=["MQSPMO"]),
                     I(1, "WS-CBDESC", copy=["MQSCBD"], horror=H142),
                     I(1, "WS-CTLOPTS", copy=["MQSCTLO"], horror=H142),
                     I(1, "WS-CB-OP", "S9(9)", "COMP", value="0"),
                     I(1, "WS-CTL-OP", "S9(9)", "COMP", value="0")),
    "units": [
        para("0000-MAIN",
             call("MQCONN", using=["WS-QMGR", "WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             _fail("MQSACBK", "CONNECT FAILED"),
             raw("MOVE 'ORDERS.IN' TO MQS-OBJNAME", "MOVE 1 TO WS-OO-OPTIONS"),
             call("MQOPEN", using=["WS-HCONN", "WS-OD", "WS-OO-OPTIONS", "WS-HOBJ", "WS-COMPCODE",
                                   "WS-REASON"]),
             _fail("MQSACBK", "OPEN FAILED"),
             perform("1000-REGISTER"),
             perform("2000-RUN"),
             call("MQCLOSE", using=["WS-HCONN", "WS-HOBJ", "WS-CO-OPTIONS", "WS-COMPCODE", "WS-REASON"]),
             call("MQDISC", using=["WS-HCONN", "WS-COMPCODE", "WS-REASON"]),
             goback(), horror=H142),
        para("1000-REGISTER",
             raw("MOVE 1 TO WS-CB-OP"),
             call("MQCB", using=["WS-HCONN", "WS-CB-OP", "WS-CBDESC", "WS-HOBJ", "WS-MD", "WS-GMO",
                                 "WS-COMPCODE", "WS-REASON"], horror=H142),
             _fail("MQSACBK", "REGISTER FAILED")),
        para("2000-RUN",
             raw("MOVE 1 TO WS-CTL-OP"),
             call("MQCTL", using=["WS-HCONN", "WS-CTL-OP", "WS-CTLOPTS", "WS-COMPCODE", "WS-REASON"],
                  horror=H142),
             _fail("MQSACBK", "START FAILED"),
             raw("MOVE 2 TO WS-CTL-OP"),
             call("MQCTL", using=["WS-HCONN", "WS-CTL-OP", "WS-CTLOPTS", "WS-COMPCODE", "WS-REASON"],
                  horror=H142),
             raw("MOVE 2 TO WS-CB-OP"),
             call("MQCB", using=["WS-HCONN", "WS-CB-OP", "WS-CBDESC", "WS-HOBJ", "WS-MD", "WS-GMO",
                                 "WS-COMPCODE", "WS-REASON"], horror=H142)),
    ],
}


def _dd(name, dsn=None, disp=("SHR",), **kw):
    return {"name": name, "dsn": dsn, "disp": disp, **kw}


LOADLIB = "PROD.MQSA.LOADLIB"


def _mq_steplib(horror=None):
    return [_dd("STEPLIB", LOADLIB, horror=horror),
            _dd("", "MQM.SCSQAUTH", concat=True, horror=horror),
            _dd("", "MQM.SCSQLOAD", concat=True, horror=horror)]


JOBS = [{
    "name": "MQSARUN",
    "title": "MQSA ORDER FLOW",
    "accounting": "(MQSA,0100)",
    "comments": ["PUT, DRAIN, REPLY AND INQUIRE; THE MQ LOAD LIBRARIES RIDE IN THE STEPLIB CONCATENATION"],
    "steps": [
        {"name": "PUT010", "pgm": "MQSAPUT", "dds": [*_mq_steplib(H91), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "GET020", "pgm": "MQSAGET", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "REP030", "pgm": "MQSAREP", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "INQ040", "pgm": "MQSAINQ", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "CNX050", "pgm": "MQSACNX", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "SET060", "pgm": "MQSASET", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "DYN070", "pgm": "MQSADYN", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "TRG080", "pgm": "MQSATRG", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "RRS090", "pgm": "MQSARRS", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "TMC100", "pgm": "MQSATMC", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "BKO110", "pgm": "MQSABKO", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "SUB120", "pgm": "MQSASUB", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "PRP130", "pgm": "MQSAPRP", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "DLQ140", "pgm": "MQSADLQ", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
        {"name": "CBK150", "pgm": "MQSACBK", "dds": [*_mq_steplib(), {"name": "SYSOUT", "sysout": "*"}]},
    ],
}, {
    "name": "MQSALNK",
    "title": "MQSA LINK-EDIT WITH THE MQ STUBS",
    "accounting": "(MQSA,0100)",
    "comments": ["LINK THE RRS PROGRAM WITH CSQBRSTB AND THE CALLABLE SERVICES STUB, THE MQ-ONLY PROGRAM WITH CSQBSTUB"],
    "steps": [
        {"name": "LKRRS10", "pgm": "IEWL", "parm": "LIST,MAP", "horror": H111, "dds": [
            {"name": "SYSPRINT", "sysout": "*"},
            _dd("SYSLIB", "MQM.SCSQLOAD", horror=H111),
            _dd("", "SYS1.CSSLIB", concat=True, horror=H111),
            _dd("SYSLMOD", LOADLIB),
            _dd("OBJLIB", "PROD.MQSA.OBJLIB"),
            {"name": "SYSLIN", "horror": H111, "inline": [
                ("INCLUDE", " INCLUDE SYSLIB(CSQBRSTB)"),
                ("INCLUDE", " INCLUDE SYSLIB(ATRSCSS)"),
                ("INCLUDE", " INCLUDE OBJLIB(MQSARRS)"),
                ("NAME", " NAME MQSARRS(R)"),
            ]},
        ]},
        {"name": "LKBKO20", "pgm": "IEWL", "parm": "LIST,MAP", "horror": H113, "dds": [
            {"name": "SYSPRINT", "sysout": "*"},
            _dd("SYSLIB", "MQM.SCSQLOAD"),
            _dd("SYSLMOD", LOADLIB),
            _dd("OBJLIB", "PROD.MQSA.OBJLIB"),
            {"name": "SYSLIN", "horror": H113, "inline": [
                ("INCLUDE", " INCLUDE SYSLIB(CSQBSTUB)"),
                ("INCLUDE", " INCLUDE OBJLIB(MQSABKO)"),
                ("NAME", " NAME MQSABKO(R)"),
            ]},
        ]},
    ],
}]

APP = {
    "id": "MQSA",
    "era": 2,
    "era_evidence": "END-IF (COBOL-85); static CALLs to the MQI and plain EXEC steps",
    "title": "Warlords of the Message Seas (batch MQ: the MQI beyond the core calls)",
    "style": "batch COBOL over the MQ programming interface: MQPUT1, MQGET with wait, MQCMIT / MQBACK, MQINQ, MQCONNX, MQSET",
    "copybooks": COPYBOOKS,
    "dclgen": [],
    "programs": [MQSAPUT, MQSAGET, MQSAREP, MQSAINQ, MQSACNX, MQSASET, MQSADYN, MQSATRG, MQSARRS, MQSATMC, MQSABKO, MQSASUB, MQSAPRP, MQSADLQ, MQSACBK],
    "jcl": JOBS,
    "procs": [],
}
