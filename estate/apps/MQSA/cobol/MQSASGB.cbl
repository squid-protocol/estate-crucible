       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSASGB.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSASGB - PUT A LONG ORDER AS SEGMENTS IN LOGICAL ORDER; IF A
      * SEGMENT GOES OUT WITHOUT THE FLAG, BACK OUT THE WHOLE MESSAGE.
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
              DISPLAY 'MQSASGB CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.SEG' TO MQS-OBJNAME
           MOVE 16 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSASGB OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-PUT-SEGMENTS
           CALL 'MQCMIT' USING WS-HCONN WS-COMPCODE WS-REASON
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-PUT-SEGMENTS.
           MOVE 'ORDER ORD00031 PART 1 OF 2' TO WS-BUF
           MOVE 32770 TO MQS-PMO-OPTIONS
           MOVE 2 TO MQS-MSGFLAGS
           CALL 'MQPUT'
               USING WS-HCONN WS-HOBJ WS-MD WS-PMO WS-BUFLEN WS-BUF
               WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSASGB FIRST SEGMENT PUT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDER ORD00031 PART 2 OF 2' TO WS-BUF
           MOVE 0 TO MQS-MSGFLAGS
           CALL 'MQPUT'
               USING WS-HCONN WS-HOBJ WS-MD WS-PMO WS-BUFLEN WS-BUF
               WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              IF WS-REASON = 2242
                 CALL 'MQBACK' USING WS-HCONN WS-COMPCODE WS-REASON
                 DISPLAY 'MQSASGB MESSAGE BROKEN, BACKED OUT'
                 MOVE 8 TO RETURN-CODE
              ELSE
                 DISPLAY 'MQSASGB PUT FAILED ' WS-REASON
                 MOVE 12 TO RETURN-CODE
              END-IF
           END-IF.
