       IDENTIFICATION DIVISION.
       PROGRAM-ID.    HKEPUPD.
       AUTHOR.       KEEP SYSTEMS.
      *------------------------------------------------------------
      * HKEPUPD - HOLD A KEEP, REPLACE IT, HOLD IT AGAIN, DELETE IT.
      *------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GHU                 PIC X(4) VALUE 'GHU '.
       01  WS-REPL                PIC X(4) VALUE 'REPL'.
       01  WS-DLET                PIC X(4) VALUE 'DLET'.
       01  WS-IO-AREA             PIC X(80).
       01  SSA-KEEP.
           05  SSA-SEGNAME            PIC X(8) VALUE 'KEEP    '.
           05  SSA-LPAREN             PIC X VALUE '('.
           05  SSA-FLDNAME            PIC X(8) VALUE 'KEEPKEY '.
           05  SSA-OPER               PIC XX VALUE ' ='.
           05  SSA-FLDVAL             PIC X(8) VALUE 'K0001234'.
           05  SSA-RPAREN             PIC X VALUE ')'.
       LINKAGE SECTION.
       01  IO-PCB.
           05  IO-LTERM               PIC X(8).
           05  IO-RSV                 PIC X(2).
           05  IO-STATUS              PIC X(2).
       01  DB-PCB.
           05  DB-DBD                 PIC X(8).
           05  DB-LEVEL               PIC X(2).
           05  DB-STATUS              PIC X(2).
       PROCEDURE DIVISION USING IO-PCB DB-PCB.
       0000-MAIN.
           PERFORM 1000-REPLACE
           PERFORM 2000-DELETE
           GOBACK.
       1000-REPLACE.
           CALL 'CBLTDLI' USING WS-GHU DB-PCB WS-IO-AREA SSA-KEEP
           IF DB-STATUS = SPACES
              MOVE 'KEEP REVISED' TO WS-IO-AREA
              CALL 'CBLTDLI' USING WS-REPL DB-PCB WS-IO-AREA
           END-IF.
       2000-DELETE.
           CALL 'CBLTDLI' USING WS-GHU DB-PCB WS-IO-AREA SSA-KEEP
           IF DB-STATUS = SPACES
              CALL 'CBLTDLI' USING WS-DLET DB-PCB WS-IO-AREA
           END-IF.
