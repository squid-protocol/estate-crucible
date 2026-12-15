       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSACB3.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSACB3 - THE MESSAGE CONSUMER MQSACBF REGISTERS BY POINTER.
      * LINK-EDITED INTO MQSACBF; THE QUEUE MANAGER ENTERS IT.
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
              DISPLAY 'MQSACB3 DELIVERY FAILED ' MQS-CBC-REASON
           END-IF
           GOBACK.
       1000-CONSUME.
           DISPLAY 'MQSACB3 ORDER ' LK-BUFFER
           CALL 'MQCMIT' USING LK-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSACB3 COMMIT FAILED ' WS-REASON
           END-IF.
