       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAAVL.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAAVL - GET ORDERS ONLY WHEN THE WHOLE GROUP OR ALL SEGMENTS
      * ARE HERE, AND GET ONE BY GROUP AND SEQUENCE OR BY MSGID.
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
       01  WS-WANT-GROUP          PIC X(24).
       01  WS-WANT-MSGID          PIC X(24).
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAAVL CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.GRP' TO MQS-OBJNAME
           MOVE 2 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAAVL OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.SEG' TO MQS-OBJNAME
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HSEG WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAAVL SEGMENT OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-ALL-MSGS
           PERFORM 2000-ALL-SEGS
           PERFORM 3000-BY-GROUP
           PERFORM 4000-BY-MSGID
           CALL 'MQCMIT' USING WS-HCONN WS-COMPCODE WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HSEG WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-ALL-MSGS.
           MOVE 163843 TO MQS-GMO-OPTIONS
           MOVE 0 TO MQS-GMO-MATCH
           MOVE 5000 TO MQS-GMO-WAITINT
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSAAVL GROUP COMPLETE ' WS-BUF
           ELSE
              DISPLAY 'MQSAAVL NO COMPLETE GROUP ' WS-REASON
           END-IF.
       2000-ALL-SEGS.
           MOVE 262147 TO MQS-GMO-OPTIONS
           MOVE 0 TO MQS-GMO-MATCH
           MOVE 5000 TO MQS-GMO-WAITINT
           CALL 'MQGET'
               USING WS-HCONN WS-HSEG WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSAAVL MESSAGE COMPLETE ' WS-BUF
           ELSE
              DISPLAY 'MQSAAVL NO COMPLETE MESSAGE ' WS-REASON
           END-IF.
       3000-BY-GROUP.
           MOVE 3 TO MQS-GMO-OPTIONS
           MOVE 12 TO MQS-GMO-MATCH
           MOVE 5000 TO MQS-GMO-WAITINT
           MOVE WS-WANT-GROUP TO MQS-GROUPID
           MOVE 2 TO MQS-SEQNO
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSAAVL SECOND OF GROUP ' WS-BUF
           ELSE
              DISPLAY 'MQSAAVL BY GROUP FAILED ' WS-REASON
              MOVE 4 TO RETURN-CODE
           END-IF.
       4000-BY-MSGID.
           MOVE 3 TO MQS-GMO-OPTIONS
           MOVE 1 TO MQS-GMO-MATCH
           MOVE 5000 TO MQS-GMO-WAITINT
           MOVE WS-WANT-MSGID TO MQS-MSGID
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMO WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSAAVL BY MSGID ' WS-BUF
           ELSE
              DISPLAY 'MQSAAVL BY MSGID FAILED ' WS-REASON
              MOVE 4 TO RETURN-CODE
           END-IF.
