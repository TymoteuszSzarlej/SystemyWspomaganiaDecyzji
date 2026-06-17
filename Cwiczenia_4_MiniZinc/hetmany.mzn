include "alldifferent.mzn";

int: N = 16;
array[1..N] of var 1..N: rows;

% Ograniczenia podstawowe
constraint alldifferent(rows);
constraint alldifferent([rows[i] + i | i in 1..N]);
constraint alldifferent([rows[i] - i | i in 1..N]);

% Dodatkowe ograniczenia heurystyczne
constraint rows[1] = 1;
constraint rows[8] != 8;

solve satisfy;

output [
    if j=fix(rows[i]) then "H " else ". " endif ++ 
    if j=N then "\n" else "" endif 
    | i in 1..N, j in 1..N
];