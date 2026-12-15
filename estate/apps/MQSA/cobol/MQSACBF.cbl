       IDENTIFICATION DIVISION.
       PROGRAM-ID.    MQSACBF.
       AUTHOR.       ORDER SYSTEMS.
      *------------------------------------------------------------
      * MQSACBF - REGISTER A CALLBACK NAMED BY FUNCTION POINTER, START
      * DELIVERY, STOP IT, DEREGISTER. BATCH ONLY. LINKED WITH MQSACB3.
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
       01  WS-CBDESCF.
           COPY MQSCBDF.
       01  WS-CTLOPTS.
           COPY MQSCTLO.
       01  WS-CB-OP               PIC S9(9) COMP VALUE 0.
       01  WS-CTL-OP              PIC S9(9) COMP VALUE 0.
       PROCEDURE DIVISION.
       0000-MAIN.
           CALL 'MQCONN' USING WS-QMGR WS-HCONN WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSACBF CONNECT FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 'ORDERS.IN' TO MQS-OBJNAME
           MOVE 1 TO WS-OO-OPTIONS
           CALL 'MQOPEN'
               USING WS-HCONN WS-OD WS-OO-OPTIONS WS-HOBJ WS-COMPCODE
               WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSACBF OPEN FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           PERFORM 1000-REGISTER
           PERFORM 2000-RUN
           CALL 'MQCLOSE'
               USING WS-HCONN WS-HOBJ WS-CO-OPTIONS WS-COMPCODE
               WS-REASON
           CALL 'MQDISC' USING WS-HCONN WS-COMPCODE WS-REASON
           GOBACK.
       1000-REGISTER.
           SET MQS-CBDF-FUNCTION TO ENTRY 'MQSACB3'
           MOVE 1 TO WS-CB-OP
           CALL 'MQCB'
               USING WS-HCONN WS-CB-OP WS-CBDESCF WS-HOBJ WS-MD WS-GMO
               WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSACBF REGISTER FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF.
       2000-RUN.
           MOVE 1 TO WS-CTL-OP
           CALL 'MQCTL'
               USING WS-HCONN WS-CTL-OP WS-CTLOPTS WS-COMPCODE WS-REASON
           IF WS-COMPCODE NOT = 0
              DISPLAY 'MQSACBF START FAILED ' WS-REASON
              MOVE 12 TO RETURN-CODE
              GOBACK
           END-IF
           MOVE 2 TO WS-CTL-OP
           CALL 'MQCTL'
               USING WS-HCONN WS-CTL-OP WS-CTLOPTS WS-COMPCODE WS-REASON
           MOVE 2 TO WS-CB-OP
           CALL 'MQCB'
               USING WS-HCONN WS-CB-OP WS-CBDESCF WS-HOBJ WS-MD WS-GMO
               WS-COMPCODE WS-REASON.
