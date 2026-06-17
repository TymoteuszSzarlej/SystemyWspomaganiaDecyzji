include "diffn.mzn";
include "cumulative.mzn";

int: n;
array[1..n] of int: sizes = [i | i in 1..n];

% Definicja granic przestrzeni
var sum(sizes)..sum([sizes[i]*sizes[i] | i in 1..n]): area;
var sum(sizes)..sum(sizes)*2: width;
var sum(sizes)..sum(sizes)*2: height;

array[1..n] of var 0..100: x;
array[1..n] of var 0..100: y;

constraint area = width * height;

% Ograniczenia granic kontenera
constraint forall(i in 1..n)(x[i] + sizes[i] <= width);
constraint forall(i in 1..n)(y[i] + sizes[i] <= height);

% Brak nakładania się (diffn)
constraint diffn(x, y, sizes, sizes);

% Zapasowe ograniczenie cumulative dla osi (poprawa wydajności)
constraint cumulative(x, sizes, sizes, height);
constraint cumulative(y, sizes, sizes, width);

% Dodatkowe ograniczenia przestrzenne
constraint x[n] = 0; % Największy kwadrat dociśnięty do lewej krawędzi
constraint width <= 3 * height div 2; % Proporcja kontenera

solve minimize area;

output [
    "Area: ", show(area), "\n",
    "Width: ", show(width), ", Height: ", show(height), "\n",
    "X coords: ", show(x), "\n",
    "Y coords: ", show(y), "\n"
];