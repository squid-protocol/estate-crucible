       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAGST.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAGST - READ A GROUP UNTIL THE GET REPORTS THE LAST MESSAGE,
      * THEN READ A LOGICAL MESSAGE WHILE SEGMENTS REMAIN.
      *------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-QMGR                PIC X(48) VALUE 'QM01'.
       01  WS-HCONN               PIC S9(9) COMP VALUE 0.
       01  WS-HOBJ                PIC S9(9) COMP VALUE 0.
       01  WS-COMPCODE            PIC S9(9) COMP VALUE 0.
       01  WS-REASON              PIC S9(9) COMP VALUE 0.
       01  WS-OO-OPTIONS          PIC S9(9) COMP VALUE 0.
       01  WS-CO-OPTIONS          PIC S9(9) COMP VALUE 0.
       01  WS-BUFLEN              PIC S9(9) COMP VALUE 80.
       01  WS-DATALEN             PIC S9(9) COMP VALUE 0.
       01  WS-BUF                 PIC X(80).
       01  WS-MD.
           COPY MQSMD.
       01  WS-OD.
           COPY MQSOD.
       01  WS-GMO.
           COPY MQSGMO.
       01  WS-HSEG                PIC S9(9) COMP VALUE 0.
       01  WS-GRP-FLAG            PIC X VALUE 'N'.
           88  WS-GRP-END             VALUE 'Y'.
       01  WS-SEG-FLAG            PIC X VALUE 'N'.
           88  WS-SEG-END             VALUE 'Y'.
       01  WS-COUNT               PIC 9(5) VALUE ZERO.
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAGST CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.GRP' TO MQS-OBJNAME
           MOVE 2 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAGST OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.SEG' TO MQS-OBJNAME
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HSEG WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAGST SEGMENT OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-GET-GROUP UNTIL WS-GRP-END
           PERFORM 2000-GET-SEGMENTS UNTIL WS-SEG-END
           CALL 'MQCMIT' USING WS-HCONN WS-COMPCODE WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HSEG WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           DISPLAY 'MQSAGST PIECES ' WS-COUNT
           GOBACK.
       1000-GET-GROUP.
           MOVE 163843 TO MQS-GMO-OPTIONS
           MOVE 5000 TO MQS-GMO-WAITINT
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              ADD 1 TO WS-COUNT
              IF MQS-GMO-GROUPSTATUS = 'L'
                 SET WS-GRP-END TO TRUE
              END-IF
           ELSE
              CALL 'MQBACK' USING WS-HCONN WS-COMPCODE WS-REASON
              DISPLAY 'MQSAGST GROUP GET FAILED ' WS-REASON
              MOVE 8 TO RETURN-CODE
              SET WS-GRP-END TO TRUE
           END-IF.
       2000-GET-SEGMENTS.
           MOVE 294915 TO MQS-GMO-OPTIONS
           MOVE 5000 TO MQS-GMO-WAITINT
           CALL 'MQGET'
               USING WS-HCONN WS-HSEG WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              ADD 1 TO WS-COUNT
              IF MQS-GMO-SEGSTATUS NOT = 'S'
                 SET WS-SEG-END TO TRUE
              END-IF
           ELSE
              CALL 'MQBACK' USING WS-HCONN WS-COMPCODE WS-REASON
              DISPLAY 'MQSAGST SEGMENT GET FAILED ' WS-REASON
              MOVE 8 TO RETURN-CODE
              SET WS-SEG-END TO TRUE
           END-IF.
