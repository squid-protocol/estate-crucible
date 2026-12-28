       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSASTA.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSASTA - ASK THE QUEUE MANAGER FOR THE STATUS OF THE
      * ASYNCHRONOUS PUTS MADE UNDER THIS CONNECTION (MQSTAT).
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
       01  WS-STAT-TYPE           PIC S9(9) COMP VALUE 0.
       01  WS-STAT.
           COPY MQSST.
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSASTA CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-STATUS
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-STATUS.
           CALL 'MQSTAT'
               USING WS-HCONN WS-STAT-TYPE WS-STAT WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSASTA PUTS OK ' MQS-ST-PUTOK
              DISPLAY 'MQSASTA PUTS FAILED ' MQS-ST-PUTFAIL
           ELSE
              DISPLAY 'MQSASTA STATUS FAILED ' WS-REASON
              MOVE 4 TO RETURN-CODE
           END-IF.
