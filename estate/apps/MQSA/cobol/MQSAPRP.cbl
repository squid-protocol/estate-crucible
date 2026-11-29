       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAPRP.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAPRP - ATTACH A PROPERTY TO A MESSAGE HANDLE, READ IT BACK,
      * THEN DELETE THE HANDLE. THE HANDLE IS AN 8-BYTE BINARY ITEM.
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
       01  WS-HMSG                PIC S9(18) COMP VALUE 0.
       01  WS-CMHO                PIC S9(9) COMP VALUE 0.
       01  WS-SMPO                PIC S9(9) COMP VALUE 0.
       01  WS-IMPO                PIC S9(9) COMP VALUE 0.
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
              DISPLAY 'MQSAPRP CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           CALL 'MQCRTMH'
               USING WS-HCONN WS-CMHO WS-HMSG WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAPRP CREATE HANDLE FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-SET
           PERFORM 2000-INQ
           CALL 'MQDLTMH'
               USING WS-HCONN WS-HMSG WS-DMHO WS-COMPCODE WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-SET.
           MOVE 'ORDER.PRIORITY' TO MQS-PD-NAME
           MOVE 'HIGH    ' TO WS-VALUE
           CALL 'MQSETMP'
               USING WS-HCONN WS-HMSG WS-SMPO MQS-PD-NAME WS-PD WS-PTYPE
               WS-VALLEN WS-VALUE WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAPRP SET PROPERTY FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF.
       2000-INQ.
           MOVE SPACES TO WS-VALUE
           CALL 'MQINQMP'
               USING WS-HCONN WS-HMSG WS-IMPO MQS-PD-NAME WS-PD WS-PTYPE
               WS-VALLEN WS-VALUE WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSAPRP PRIORITY ' WS-VALUE
           ELSE
              DISPLAY 'MQSAPRP PROPERTY MISSING ' WS-REASON
              MOVE 4 TO RETURN-CODE
           END-IF.
