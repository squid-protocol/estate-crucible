       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAMHG.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAMHG - GET AN ORDER WITH A MESSAGE HANDLE IN THE GET OPTIONS,
      * THEN READ ITS PRIORITY PROPERTY FROM THE HANDLE.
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
       01  WS-GMOH.
           COPY MQSGMOH.
       01  WS-HMSG                PIC S9(18) COMP VALUE 0.
       01  WS-CMHO                PIC S9(9) COMP VALUE 0.
       01  WS-DMHO                PIC S9(9) COMP VALUE 0.
       01  WS-IMPO                PIC S9(9) COMP VALUE 0.
       01  WS-PD.
           COPY MQSPD.
       01  WS-PTYPE               PIC S9(9) COMP VALUE 0.
       01  WS-VALLEN              PIC S9(9) COMP VALUE 8.
       01  WS-VALUE               PIC X(8).
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMHG CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.IN' TO MQS-OBJNAME
           MOVE 1 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMHG OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           CALL 'MQCRTMH'
               USING WS-HCONN WS-CMHO WS-HMSG WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMHG CREATE HANDLE FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-GET
           CALL 'MQDLTMH'
               USING WS-HCONN WS-HMSG WS-DMHO WS-COMPCODE WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-GET.
           MOVE 1 TO MQS-GMOH-OPTIONS
           MOVE 5000 TO MQS-GMOH-WAITINT
           MOVE WS-HMSG TO MQS-GMOH-MSGHANDLE
           CALL 'MQGET'
               USING WS-HCONN WS-HOBJ WS-MD WS-GMOH WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              PERFORM 2000-PROP
           ELSE
              DISPLAY 'MQSAMHG NO ORDER ' WS-REASON
              MOVE 4 TO RETURN-CODE
           END-IF.
       2000-PROP.
           MOVE 'ORDER.PRIORITY' TO MQS-PD-NAME
           MOVE SPACES TO WS-VALUE
           CALL 'MQINQMP'
               USING WS-HCONN WS-HMSG WS-IMPO MQS-PD-NAME WS-PD WS-PTYPE
               WS-VALLEN WS-VALUE WS-DATALEN WS-COMPCODE WS-REASON
           DISPLAY 'MQSAMHG PRIORITY ' WS-VALUE.
