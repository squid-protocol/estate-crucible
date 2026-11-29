      * MQSDLH   - DEAD-LETTER HEADER, STAND-IN WRITTEN FOR THIS ESTATE
           05  MQS-DLH-STRUCID        PIC X(4) VALUE 'DLH '.
           05  MQS-DLH-VERSION        PIC S9(9) COMP VALUE 1.
           05  MQS-DLH-REASON         PIC S9(9) COMP VALUE 0.
           05  MQS-DLH-DESTQ          PIC X(48).
           05  MQS-DLH-DESTQMGR       PIC X(48).
           05  MQS-DLH-ENCODING       PIC S9(9) COMP VALUE 785.
           05  MQS-DLH-CCSID          PIC S9(9) COMP VALUE 0.
           05  MQS-DLH-FORMAT         PIC X(8) VALUE 'MQSTR   '.
           05  MQS-DLH-APPLTYPE       PIC S9(9) COMP VALUE 0.
           05  MQS-DLH-APPLNAME       PIC X(28).
           05  MQS-DLH-PUTDATE        PIC X(8).
           05  MQS-DLH-PUTTIME        PIC X(8).
