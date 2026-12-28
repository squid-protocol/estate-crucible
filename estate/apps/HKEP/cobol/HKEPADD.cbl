       IDENTIFICATION DIVISION.
       PROGRAM-ID.    HKEPADD.
       AUTHOR.       KEEP SYSTEMS.
      *------------------------------------------------------------
      * HKEPADD - ADD A KEEP, THEN ADD A WALL UNDER ANOTHER KEEP BY KEY.
      *------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ISRT                PIC X(4) VALUE 'ISRT'.
       01  WS-IO-AREA             PIC X(80).
       01  SSA-KEEP-U             PIC X(9) VALUE 'KEEP     '.
       01  SSA-WALL-U             PIC X(9) VALUE 'WALL     '.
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
           PERFORM 1000-ADD-ROOT
           PERFORM 2000-ADD-CHILD
           GOBACK.
       1000-ADD-ROOT.
           MOVE 'K0005678 NEW KEEP' TO WS-IO-AREA
           CALL 'CBLTDLI' USING WS-ISRT DB-PCB WS-IO-AREA SSA-KEEP-U.
       2000-ADD-CHILD.
           MOVE 'W0000001 NEW WALL' TO WS-IO-AREA
           CALL 'CBLTDLI'
               USING WS-ISRT DB-PCB WS-IO-AREA SSA-KEEP SSA-WALL-U
           IF DB-STATUS = 'GE'
              DISPLAY 'PARENT KEEP MISSING'
           END-IF.
