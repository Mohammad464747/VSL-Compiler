VSL Compiler Project
Compiler Design:-

This project implements a simple compiler for the VSL language.
The compiler is written using Flex and Bison and generates code
for the VAM abstract machine.


Supported features:
- Variable assignment
- Arithmetic expressions (+, -, *, /)
- If statements
- While loops
- Read and Write statements

if you are asking your self how to build it type the following commands:-

flex scanner.l
bison -d parser.y
gcc lex.yy.c parser.tab.c main.c -o vslc.exe

However to run type the following commands:-

vslc.exe < test.vsl
