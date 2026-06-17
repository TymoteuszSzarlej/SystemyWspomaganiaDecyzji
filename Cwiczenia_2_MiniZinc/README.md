# Projekt usługi informatycznej: <br>**Silnik Optymalizacji Kombinatorycznej**
---

## Analiza wymagań

### Identyfikacja celów optymalizacyjnych

Pierwszym krokiem jest ścisłe zdefiniowanie reguł dla każdego z klasycznych problemów kombinatorycznych, które będą modelowane w systemie.

* **Problem Hetmanów:** Rozmieszczenie $N$ hetmanów na szachownicy $N \times N$. Cel: uniknięcie bicia w pionie, poziomie i na przekątnych.
* **Kolorowanie grafu:** Minimalizacja liczby barw użytych do pokrycia węzłów, gdzie połączone wierzchołki mają różną wartość barwy.
* **Sudoku:** Zapewnienie unikalności liczb w strukturach jedno- i dwuwymiarowych (wiersze, kolumny, bloki $3 \times 3$).
* **Magiczny Kwadrat i Seria:** Poszukiwanie stałej magicznej wyrażonej wzorem $S = \frac{n(n^2+1)}{2}$ dla macierzy, oraz mapowanie częstotliwości wystąpień dla serii.

### Mapowanie ograniczeń środowiskowych

Przed przystąpieniem do kodu należy określić złożoność problemu. Modele rozwiązujące systemy z dużą liczbą zmiennych (szczególnie macierze dla ogromnych magicznych kwadratów) będą wykazywać wykładniczy wzrost zapotrzebowania na zasoby. Konieczne jest wstępne oszacowanie limitów, upewniając się, że model matematyczny przy kompilacji i fazie poszukiwania (search phase) nie wymaga więcej pamięci systemowej, niż jest fizycznie dostępne w maszynie hostującej.

---

## Projektowanie rozwiązania

### Wybór struktury danych

Dla zachowania przejrzystości i wydajności:

* Zamiast macierzy $N \times N$ dla szachownicy, używamy jednowymiarowej tablicy przechowującej indeksy wierszy.
* W przypadku grafu modelujemy relacje jako listę krawędzi (pary wierzchołków).
* Sudoku oraz Magiczny Kwadrat zachowają strukturę dwuwymiarową, pozwalając na naturalne iterowanie po wierszach i kolumnach.

### Deklaracja predykatów i ograniczeń

Podstawowym narzędziem będzie globalne ograniczenie `alldifferent`, które nakłada warunek unikalności na zbiór zmiennych.

* **Dla przekątnych (Hetmany):** Zastosujemy algebraiczną własność szachownicy, gdzie suma współrzędnych $(wiersz + kolumna)$ jest stała dla jednej przekątnej, a różnica $(wiersz - kolumna)$ dla drugiej.
* **Dla rekurencji (Magiczna Seria):** Projektujemy system równań, w którym wartość pod indeksem $i$ determinuje liczbę wystąpień wartości $i-1$ w całym wektorze wyników. Wymaga to użycia rzutowania zmiennych logicznych na liczbowe (`bool2int`).

---

## Implementacja projektu

### Kodowanie modelu: Problem Hetmanów

```minizinc
int: N = 8; 
array[1..N] of var 1..N: rows; 

include "alldifferent.mzn";

constraint alldifferent(rows);
constraint alldifferent([rows[i] + i | i in 1..N]);
constraint alldifferent([rows[i] - i | i in 1..N]);

solve satisfy;

output [
    if j=rows[i] then "H " else ". " endif ++ 
    if j=N then "\n" else "" endif 
    | i in 1..N, j in 1..N
];

```

### Kodowanie modelu: Kolorowanie Grafu

```minizinc
int: nodesNumber = 5;
int: m = 6;
array[1..m, 1..2] of int: edges = [| 1, 2 | 1, 5 | 2, 3 | 3, 4 | 4, 5 | 5, 3 |];

var 1..nodesNumber: colorsNumber;
array[1..nodesNumber] of var 1..nodesNumber: nodes;

constraint colorsNumber = max(nodes);
constraint forall(i in 1..m)(nodes[edges[i,1]] != nodes[edges[i,2]]);

solve minimize colorsNumber;

output [show(colorsNumber), " colors \n", show(nodes)];

```

### Kodowanie modelu: Sudoku 9x9

```minizinc
include "alldifferent.mzn";

int: S = 3;   
int: N = S * S; 
set of int: PuzzleRange = 1..N; 

array[PuzzleRange, PuzzleRange] of 0..N: board = [
   |5,3,0,0,7,0,0,0,0
   |6,0,0,1,9,5,0,0,0
   |0,9,8,0,0,0,0,6,0
   |8,0,0,0,6,0,0,0,3
   |4,0,0,8,0,3,0,0,1
   |7,0,0,0,2,0,0,0,6
   |0,6,0,0,0,0,2,8,0
   |0,0,0,4,1,9,0,0,5
   |0,0,0,0,8,0,0,7,9|
];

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

```

### Kodowanie modelu: Magiczny Kwadrat i Magiczna Seria

Zgodnie z podziałem problemu, przygotowano dwie osobne interpretacje matematyczne.

**Interpretacja 1: Magiczny Kwadrat (Suma)**

```minizinc
include "alldifferent.mzn";

int: n = 3;
int: n2 = n * n;
array[1..n, 1..n] of var 1..n2: square;
int: magic_sum = n * (n * n + 1) div 2;

constraint alldifferent([square[i,j] | i, j in 1..n]);
constraint forall(i in 1..n)(sum(j in 1..n)(square[i,j]) = magic_sum);
constraint forall(j in 1..n)(sum(i in 1..n)(square[i,j]) = magic_sum);
constraint sum(i in 1..n)(square[i,i]) = magic_sum;
constraint sum(i in 1..n)(square[i, n-i+1]) = magic_sum;

solve satisfy;

output [show(square[i,j]) ++ if j=n then "\n" else " " endif | i, j in 1..n];

```

**Interpretacja 2: Magiczna Seria (Częstotliwości)**

```minizinc
int: len = 4;
array[1..len] of var 0..len: magic;

constraint forall(i in 1..len)(
    magic[i] = sum(j in 1..len)(bool2int(magic[j] == i - 1))
);

solve satisfy;

output ["Magic series: ", show(magic)];

```

---

## Testowanie implementacji

### Walidacja wyników

Po pomyślnej kompilacji skryptów niezbędne jest uruchomienie solvera (np. domyślnego Gecode) dla przypadków o znanych rezultatach. Weryfikacja dla Sudoku powinna dać pełne wypełnienie tablicy bez naruszeń wierszy, a Magiczna Seria dla `len = 4` musi zwrócić dokładnie `[1, 2, 1, 0]`.

### Audyt wydajnościowy

Kluczowe na tym etapie jest monitorowanie zużycia zasobów obliczeniowych, co jest szczególnie istotne w architekturach linuksowych. Zwiększanie rozmiarów parametrów (np. zmiana rozmiaru kwadratu z `n=3` na `n=10`) posłuży do testów obciążeniowych. Analiza logów systemowych pozwoli wykryć wąskie gardła procesora oraz momenty krytyczne w alokacji pamięci RAM.

---

## Wdrażanie rozwiązania

### Integracja systemowa

Aby modele mogły być wykorzystane komercyjnie lub w większym ekosystemie, należy opakować skrypty w interfejs API. Zbudowanie warstwy abstrakcji – na przykład w Pythonie z wykorzystaniem frameworka Django – pozwoli zintegrować solvery ze scentralizowanym pulpitem nawigacyjnym aplikacji biznesowych.

### Monitorowanie środowiska produkcyjnego

W ramach wdrożenia ustala się reguły logowania czasu wykonania poszczególnych problemów oraz parametryzację po stronie klienta (aby użytkownik końcowy mógł np. dynamicznie wprowadzać cyfry startowe Sudoku). Skonfigurowane rozwiązania stanowią niezawodny silnik analityczny, gotowy do asynchronicznego procesowania zadań bezpośrednio z chmury.