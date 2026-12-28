       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSACB2.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSACB2 - THE MESSAGE CONSUMER MQSACBK REGISTERS BY NAME. THE
      * QUEUE MANAGER ENTERS IT; NO CALL AND NO STEP NAMES IT.
      *------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COMPCODE            PIC S9(9) COMP VALUE 0.
       01  WS-REASON              PIC S9(9) COMP VALUE 0.
       LINKAGE SECTION.
       01  LK-HCONN               PIC S9(9) COMP.
       01  LK-MD.
           COPY MQSMD.
       01  LK-GMO.
           COPY MQSGMO.
       01  LK-BUFFER              PIC X(80).
       01  LK-CBC.
           COPY MQSCBC.
       PROCEDURE DIVISION USING LK-HCONN LK-MD LK-GMO LK-BUFFER LK-CBC.
       0000-MAIN.
           IF MQS-CBC-COMPCODE = 0
              PERFORM 1000-CONSUME
           ELSE
              DISPLAY 'MQSACB2 DELIVERY FAILED ' MQS-CBC-REASON
           END-IF
           GOBACK.
       1000-CONSUME.
           DISPLAY 'MQSACB2 ORDER ' LK-BUFFER
           CALL 'MQCMIT' USING LK-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSACB2 COMMIT FAILED ' WS-REASON
           END-IF.
