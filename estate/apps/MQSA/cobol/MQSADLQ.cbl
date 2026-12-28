       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSADLQ.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSADLQ - PUT A REJECTED ORDER ON THE DEAD-LETTER QUEUE.
      * DATA IS PREFIXED WITH THE DEAD-LETTER HEADER (MQDLH).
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
       01  WS-DLMSG.
           03  WS-DLH.
               COPY MQSDLH.
           03  WS-DL-BODY             PIC X(80).
       01  WS-DLLEN               PIC S9(9) COMP VALUE 252.
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSADLQ CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'SYSTEM.DEAD.LETTER.QUEUE' TO MQS-OBJNAME
           MOVE 16 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSADLQ OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-PUT-DLQ
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-PUT-DLQ.
           MOVE 'ORDERS.IN' TO MQS-DLH-DESTQ
           MOVE WS-QMGR TO MQS-DLH-DESTQMGR
           MOVE 2053 TO MQS-DLH-REASON
           MOVE 'ORDER ORD00007 REJECTED' TO WS-DL-BODY
           MOVE 'MQDEAD  ' TO MQS-FORMAT
           MOVE 1 TO MQS-PMO-CONTEXT
           CALL 'MQPUT'
               USING WS-HCONN WS-HOBJ WS-MD WS-PMO WS-DLLEN WS-DLMSG
               WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSADLQ DEAD LETTER PUT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF.
