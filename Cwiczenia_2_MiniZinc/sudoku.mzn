include "alldifferent.mzn";

int: S = 3;   
int: N = S * S; 
set of int: PuzzleRange = 1..N; 

array[PuzzleRange, PuzzleRange] of 0..N: board = [|
    5,3,0,0,7,0,0,0,0
   |6,0,0,1,9,5,0,0,0
   |0,9,8,0,0,0,0,6,0
   |8,0,0,0,6,0,0,0,3
   |4,0,0,8,0,3,0,0,1
   |7,0,0,0,2,0,0,0,6
   |0,6,0,0,0,0,2,8,0
   |0,0,0,4,1,9,0,0,5
   |0,0,0,0,8,0,0,7,9 |];

array[PuzzleRange, PuzzleRange] of var PuzzleRange: puzzle;

% Przepisanie stałych
constraint forall(r, c in PuzzleRange where board[r,c] > 0)(puzzle[r,c] = board[r,c]);

% Unikalność
constraint forall(r in PuzzleRange)(alldifferent([puzzle[r,c] | c in PuzzleRange]));
constraint forall(c in PuzzleRange)(alldifferent([puzzle[r,c] | r in PuzzleRange]));
constraint forall(r, c in 1..S)(
    alldifferent([puzzle[(r-1)*S+i, (c-1)*S+j] | i, j in 1..S])
);

solve satisfy;

output [show(puzzle[i,j]) ++ if j mod S == 0 then " " else "" endif ++ 
        if j == N then if i mod S == 0 then "\n\n" else "\n" endif else "" endif 
        | i, j in PuzzleRange];