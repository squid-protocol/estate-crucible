       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAP1G.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAP1G - PUT ONE ORDER AS A GROUP OF TWO LINES WITH MQPUT1, ONE
      * CALL PER MESSAGE, AND TELL A WARNING FROM A FAILURE.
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
       01  WS-PMO.
           COPY MQSPMO.
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAP1G CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDER ORD00020 LINE 1' TO WS-BUF
           MOVE 8 TO MQS-MSGFLAGS
           PERFORM 1000-PUT1-ONE
           MOVE 'ORDER ORD00020 LINE 2' TO WS-BUF
           MOVE 16 TO MQS-MSGFLAGS
           PERFORM 1000-PUT1-ONE
           CALL 'MQCMIT' USING WS-HCONN WS-COMPCODE WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-PUT1-ONE.
           MOVE 'ORDERS.GRP' TO MQS-OBJNAME
           MOVE 2 TO MQS-PMO-OPTIONS
           CALL 'MQPUT1'
               USING WS-HCONN WS-OD WS-MD WS-PMO WS-BUFLEN WS-BUF
               WS-COMPCODE WS-REASON
           PERFORM 2000-CHECK-PUT1.
       2000-CHECK-PUT1.
           IF WS-COMPCODE = 1
              IF WS-REASON = 2241
                 DISPLAY 'MQSAP1G GROUP NOT COMPLETE'
              ELSE
                 IF WS-REASON = 2242
                    DISPLAY 'MQSAP1G LOGICAL MESSAGE NOT COMPLETE'
                 ELSE
                    DISPLAY 'MQSAP1G PUT1 WARNING ' WS-REASON
                 END-IF
              END-IF
           ELSE
              IF WS-COMPCODE NOT = 0
                 CALL 'MQBACK' USING WS-HCONN WS-COMPCODE WS-REASON
                 DISPLAY 'MQSAP1G PUT1 FAILED ' WS-REASON
                 MOVE 12 TO RETURN-CODE
                 GOBACK
              END-IF
           END-IF.
