       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAFLR.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAFLR - A GET WITH A MATCH OPTION INSIDE A GROUP, AND A PUT
      * THAT BREAKS A GROUP; TELL THE FAILURES BY REASON CODE.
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
       01  WS-PMO.
           COPY MQSPMO.
       01  WS-HPUT                PIC S9(9) COMP VALUE 0.
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAFLR CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.GRP' TO MQS-OBJNAME
           MOVE 2 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAFLR OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 16 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HPUT WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAFLR PUT OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-GET-MATCH
           PERFORM 2000-PUT-BROKEN
           CALL 'MQCMIT' USING WS-HCONN WS-COMPCODE WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HPUT WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-GET-MATCH.
           MOVE 32771 TO MQS-GMO-OPTIONS
           MOVE 1 TO MQS-GMO-MATCH
           MOVE 5000 TO MQS-GMO-WAITINT
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSAFLR GOT ' WS-BUF
           ELSE
              IF WS-REASON = 2247
                 DISPLAY 'MQSAFLR MATCH OPTIONS NOT VALID IN A GROUP'
                 MOVE 4 TO RETURN-CODE
              ELSE
                 DISPLAY 'MQSAFLR GET FAILED ' WS-REASON
                 MOVE 8 TO RETURN-CODE
              END-IF
           END-IF.
       2000-PUT-BROKEN.
           MOVE 'ORDER ORD00030 LINE 1' TO WS-BUF
           MOVE 32770 TO MQS-PMO-OPTIONS
           MOVE 8 TO MQS-MSGFLAGS
           CALL 'MQPUT'
               USING WS-HCONN WS-HPUT WS-MD WS-PMO WS-BUFLEN WS-BUF
               WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAFLR FIRST PUT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDER ORD00030 LINE 2' TO WS-BUF
           MOVE 0 TO MQS-MSGFLAGS
           CALL 'MQPUT'
               USING WS-HCONN WS-HPUT WS-MD WS-PMO WS-BUFLEN WS-BUF
               WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              IF WS-REASON = 2241
                 CALL 'MQBACK' USING WS-HCONN WS-COMPCODE WS-REASON
                 DISPLAY 'MQSAFLR GROUP BROKEN, BACKED OUT'
                 MOVE 8 TO RETURN-CODE
              ELSE
                 DISPLAY 'MQSAFLR PUT FAILED ' WS-REASON
                 MOVE 12 TO RETURN-CODE
              END-IF
           END-IF.
