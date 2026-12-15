       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAPMH.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAPMH - PUT AN ORDER WHOSE PROPERTIES RIDE ON A MESSAGE HANDLE
      * NAMED IN THE VERSION-3 PUT OPTIONS.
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
       01  WS-PMOH.
           COPY MQSPMOH.
       01  WS-HMSG                PIC S9(18) COMP VALUE 0.
       01  WS-CMHO                PIC S9(9) COMP VALUE 0.
       01  WS-SMPO                PIC S9(9) COMP VALUE 0.
       01  WS-DMHO                PIC S9(9) COMP VALUE 0.
       01  WS-PD.
           COPY MQSPD.
       01  WS-PTYPE               PIC S9(9) COMP VALUE 0.
       01  WS-VALLEN              PIC S9(9) COMP VALUE 8.
       01  WS-VALUE               PIC X(8).
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAPMH CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.IN' TO MQS-OBJNAME
           MOVE 16 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAPMH OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           CALL 'MQCRTMH'
               USING WS-HCONN WS-CMHO WS-HMSG WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAPMH CREATE HANDLE FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-SET
           PERFORM 2000-PUT
           CALL 'MQDLTMH'
               USING WS-HCONN WS-HMSG WS-DMHO WS-COMPCODE WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-SET.
           MOVE 'ORDER.PRIORITY' TO MQS-PD-NAME
           MOVE 'HIGH    ' TO WS-VALUE
           CALL 'MQSETMP'
               USING WS-HCONN WS-HMSG WS-SMPO MQS-PD-NAME WS-PD WS-PTYPE
               WS-VALLEN WS-VALUE WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAPMH SET PROPERTY FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF.
       2000-PUT.
           MOVE 'ORDER ORD00009' TO WS-BUF
           MOVE 0 TO MQS-PMOH-ORIGHANDLE
           MOVE WS-HMSG TO MQS-PMOH-NEWHANDLE
           MOVE 0 TO MQS-PMOH-ACTION
           CALL 'MQPUT'
               USING WS-HCONN WS-HOBJ WS-MD WS-PMOH WS-BUFLEN WS-BUF
               WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAPMH PUT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF.
