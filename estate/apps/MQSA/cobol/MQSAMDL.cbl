       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAMDL.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAMDL - OPEN A MODEL QUEUE TO MAKE A TEMPORARY REPLY QUEUE,
      * NAME IT IN A REQUEST, THEN DELETE IT WITH MQCLOSE.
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
       01  WS-MODEL-OD.
           COPY MQSODM.
       01  WS-HREPLY              PIC S9(9) COMP VALUE 0.
       01  WS-DEL-OPTIONS         PIC S9(9) COMP VALUE 1.
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMDL CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-MAKE-REPLYQ
           PERFORM 2000-REQUEST
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HREPLY WS-DEL-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-MAKE-REPLYQ.
           MOVE 'ORDERS.REPLY.MODEL' TO MQS-ODM-OBJNAME
           MOVE 'ORDREP.*' TO MQS-ODM-DYNQNAME
           MOVE 1 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-MODEL-OD WS-OO-OPTIONS WS-HREPLY
               WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMDL MODEL OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF.
       2000-REQUEST.
           MOVE 'ORDERS.IN' TO MQS-OBJNAME
           MOVE 16 TO WS-OO-OPTIONS
           MOVE MQS-ODM-DYNQNAME TO MQS-REPLYQ
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMDL OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 2 TO MQS-PMO-OPTIONS
           MOVE 'STATUS ORD00001' TO WS-BUF
           CALL 'MQPUT'
               USING WS-HCONN WS-HOBJ WS-MD WS-PMO WS-BUFLEN WS-BUF
               WS-COMPCODE WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON.
