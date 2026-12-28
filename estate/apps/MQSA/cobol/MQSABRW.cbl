       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSABRW.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSABRW - BROWSE THE ORDER QUEUE WITHOUT TAKING ANYTHING, THEN
      * TAKE THE ONE MESSAGE WHOSE CORRELATION ID MATCHES.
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
       01  WS-DONE-FLAG           PIC X VALUE 'N'.
           88  WS-DONE                VALUE 'Y'.
       01  WS-SEEN                PIC 9(5) VALUE ZERO.
       01  WS-WANT-CORREL         PIC X(24) VALUE 'ORD00002'.
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSABRW CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.IN' TO MQS-OBJNAME
           MOVE 10 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSABRW OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-BROWSE
           PERFORM 2000-NEXT UNTIL WS-DONE
           PERFORM 3000-TAKE
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           DISPLAY 'MQSABRW SEEN ' WS-SEEN
           GOBACK.
       1000-BROWSE.
           MOVE 16 TO MQS-GMO-OPTIONS
           MOVE 0 TO MQS-GMO-WAITINT
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              ADD 1 TO WS-SEEN
           ELSE
              SET WS-DONE TO TRUE
           END-IF.
       2000-NEXT.
           MOVE 32 TO MQS-GMO-OPTIONS
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              ADD 1 TO WS-SEEN
           ELSE
              SET WS-DONE TO TRUE
           END-IF.
       3000-TAKE.
           MOVE 1 TO MQS-GMO-OPTIONS
           MOVE 2 TO MQS-GMO-MATCH
           MOVE WS-WANT-CORREL TO MQS-CORRELID
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSABRW TOOK ' WS-BUF
           ELSE
              DISPLAY 'MQSABRW TAKE FAILED ' WS-REASON
              MOVE 4 TO RETURN-CODE
           END-IF.
