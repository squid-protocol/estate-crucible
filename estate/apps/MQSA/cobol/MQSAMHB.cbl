       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSAMHB.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSAMHB - SET A PROPERTY ON A MESSAGE HANDLE, CONVERT IT TO A
      * BUFFER, DELETE THE PROPERTY, THEN CONVERT THE BUFFER BACK.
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
       01  WS-HMSG                PIC S9(18) COMP VALUE 0.
       01  WS-CMHO                PIC S9(9) COMP VALUE 0.
       01  WS-SMPO                PIC S9(9) COMP VALUE 0.
       01  WS-MHBO                PIC S9(9) COMP VALUE 0.
       01  WS-DMPO                PIC S9(9) COMP VALUE 0.
       01  WS-BMHO                PIC S9(9) COMP VALUE 0.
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
              DISPLAY 'MQSAMHB CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           CALL 'MQCRTMH'
               USING WS-HCONN WS-CMHO WS-HMSG WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMHB CREATE HANDLE FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-SET
           PERFORM 2000-TO-BUFFER
           PERFORM 3000-DELETE
           PERFORM 4000-FROM-BUFFER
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
              DISPLAY 'MQSAMHB SET PROPERTY FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF.
       2000-TO-BUFFER.
           MOVE SPACES TO WS-BUF
           CALL 'MQMHBUF'
               USING WS-HCONN WS-HMSG WS-MHBO MQS-PD-NAME WS-MD
               WS-BUFLEN WS-BUF WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE = 0
              DISPLAY 'MQSAMHB PROPERTY BYTES ' WS-DATALEN
           ELSE
              DISPLAY 'MQSAMHB CONVERT FAILED ' WS-REASON
              MOVE 8 TO RETURN-CODE
           END-IF.
       3000-DELETE.
           CALL 'MQDLTMP'
               USING WS-HCONN WS-HMSG WS-DMPO MQS-PD-NAME WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMHB DELETE FAILED ' WS-REASON
              MOVE 4 TO RETURN-CODE
           END-IF.
       4000-FROM-BUFFER.
           CALL 'MQBUFMH'
               USING WS-HCONN WS-HMSG WS-BMHO WS-MD WS-BUFLEN WS-BUF
               WS-DATALEN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSAMHB BUFFER TO HANDLE FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF.
