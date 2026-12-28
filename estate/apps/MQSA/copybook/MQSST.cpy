      * MQSST    - STATUS STRUCTURE (V1), ESTATE STAND-IN
           05  MQS-ST-STRUCID         PIC X(4) VALUE 'STAT'.
           05  MQS-ST-VERSION         PIC S9(9) COMP VALUE 1.
           05  MQS-ST-COMPCODE        PIC S9(9) COMP VALUE 0.
           05  MQS-ST-REASON          PIC S9(9) COMP VALUE 0.
           05  MQS-ST-PUTOK           PIC S9(9) COMP VALUE 0.
           05  MQS-ST-PUTWARN         PIC S9(9) COMP VALUE 0.
           05  MQS-ST-PUTFAIL         PIC S9(9) COMP VALUE 0.
           05  MQS-ST-OBJTYPE         PIC S9(9) COMP VALUE 1.
           05  MQS-ST-OBJNAME         PIC X(48).
           05  MQS-ST-OBJQMGR         PIC X(48).
           05  MQS-ST-RESOBJ          PIC X(48).
           05  MQS-ST-RESQMGR         PIC X(48).
