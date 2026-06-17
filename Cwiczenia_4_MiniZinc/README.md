# Projekt usługi informatycznej: <br>**Silnik Alokacji Przestrzennej i Łamania Symetrii**

---

## Analiza wymagań

### Identyfikacja założeń dla problemu Hetmanów

Celem jest rozmieszczenie 16 hetmanów na szachownicy 16x16 w sposób uniemożliwiający wzajemne bicie (w pionie, poziomie i po przekątnych). Podstawowy model zostanie rozszerzony o reguły heurystyczne zawężające przestrzeń poszukiwań. Zgodnie z wytycznymi, dodatkowe reguły (np. zablokowanie konkretnych pozycji lub wymuszenie asymetrii) nie mogą wykluczać odnalezienia poprawnego wyniku dla szachownicy wariantu N=16.

### Analiza parametrów pakowania kwadratów

Zadanie polega na upakowaniu mniejszych kwadratów (o bokach od 1 do n) wewnątrz większego prostokątnego kontenera, którego pole powierzchni (width * height) jest minimalizowane. Proces ten nie dopuszcza obracania elementów ani ich nakładania się. Do optymalizacji posłużą ograniczenia przestrzenne, w tym wymuszenie odpowiednich proporcji wymiarów kontenera oraz zablokowanie swobody przesunięć (tzw. łamanie symetrii).

---

## Projektowanie rozwiązania

### Architektura plików pomocniczych

Aby zachować modułowość, logika globalnych ograniczeń zostanie wyabstrahowana do osobnych plików `.mzn`. Wykorzystamy własne definicje predykatów, które zastąpią wbudowane biblioteki MiniZinc, pozwalając na pełną kontrolę nad procesem weryfikacji warunków brzegowych. Utworzony zostanie również oddzielny plik konfiguracyjny `.dzn` do inicjalizacji danych wejściowych.

### Logika dodatkowych ograniczeń

W przypadku Hetmanów zastosujemy dwie dodatkowe reguły: "zakotwiczenie" pierwszego hetmana w lewym górnym rogu oraz zakaz umieszczania hetmana na przecięciu ósmej kolumny i ósmego wiersza. W problemie Kwadratów wprowadzimy sztywne proporcje dla bounding boxa i zmusimy największy kwadrat do dociśnięcia do lewej krawędzi kontenera, co diametralnie zmniejszy liczbę kombinacji sprawdzanych przez solver.

---

## Implementacja projektu

### Konfiguracja plików pomocniczych

Zapisz poniższe definicje jako oddzielne pliki w katalogu głównym projektu.

**Plik: `alldifferent.mzn**`

```minizinc
predicate alldifferent(array[int] of var int: x) =
    forall(i, j in index_set(x) where i < j)(x[i] != x[j]);

```

**Plik: `inverse.mzn**`

```minizinc
predicate inverse(array[int] of var int: f, array[int] of var int: g) =
    let {
        int: n = length(f)
    } in
    forall(i in 1..n)(g[f[i]] = i) /\
    forall(j in 1..n)(f[g[j]] = j);

```

**Plik: `diffn.mzn**`

```minizinc
predicate diffn(array[int] of var int: x,
                array[int] of var int: y,
                array[int] of int: dx,
                array[int] of int: dy) =
    forall(i, j in index_set(x) where i < j)(
        x[i] + dx[i] <= x[j] \/
        x[j] + dx[j] <= x[i] \/
        y[i] + dy[i] <= y[j] \/
        y[j] + dy[j] <= y[i]
    );

```

**Plik: `cumulative.mzn**`

```minizinc
predicate cumulative(array[int] of var int: s, 
                     array[int] of int: d,      
                     array[int] of int: r,      
                     int: b) =      
    forall(t in min(s)..max(s) + max(d)) (
        sum(i in index_set(s)) (
            bool2int(s[i] <= t /\ t < s[i] + d[i]) * r[i]
        ) <= b
    );

```

**Plik danych: `squares_placement.dzn**`

```minizinc
n = 6;

```

### Implementacja modelu 1: N-Queens (Hetmany)

```minizinc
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

```

### Implementacja modelu 2: Kwadraty w prostokącie

```minizinc
include "diffn.mzn";
include "cumulative.mzn";

int: n;
array[1..n] of int: sizes = [i | i in 1..n];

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

% Dodatkowe ograniczenia przestrzenne z polecenia
constraint x[n] = 0; % Największy kwadrat po lewej
constraint width <= 3 * height div 2; % Proporcja kontenera

solve minimize area;

output [
    "Area: ", show(area), "\n",
    "Width: ", show(width), ", Height: ", show(height), "\n",
    "X coords: ", show(x), "\n",
    "Y coords: ", show(y), "\n"
];

```

---

## Testowanie implementacji

### Weryfikacja przestrzeni dla N=16

Testowanie problemu Hetmanów należy wykonać przy użyciu domyślnego solvera (np. Gecode). Należy zweryfikować, czy zmienna decyzyjna `rows[1]` faktycznie zwraca wartość 1 oraz czy układ 16x16 zostaje wygenerowany w czasie nieprzekraczającym standardowych limitów obliczeniowych (zazwyczaj ułamki sekund dla jednej instancji w przypadku tak restrykcyjnych reguł brzegowych).

### Ewaluacja ułożenia kwadratów

Ze względu na optymalizacyjny charakter drugiego modelu (`solve minimize area`), należy uruchomić kompilację, wskazując w argumencie plik ze stałymi: `minizinc --solver Gecode kwadraty.mzn squares_placement.dzn`. Weryfikacji podlega pole powierzchni, a także to, czy największy kwadrat ma na pewno współrzędną `x = 0`. Ograniczenie `cumulative` posłuży tu do natychmiastowego obcinania błędnych gałęzi drzewa poszukiwań.

---

## Wdrażanie rozwiązania

### Proces dystrybucji skryptów

Wszystkie 7 plików (dwa główne modele, plik parametrów `.dzn` oraz cztery predykaty `.mzn`) należy przechowywać w jednym katalogu środowiskowym. Modułowy podział pozwala na swobodne wymienne testowanie i ewentualne użycie predykatu `alldifferent` lub `diffn` w zupełnie innych, przyszłych zagadnieniach kombinatorycznych.

### Obsługa terminala i środowisk ujednoliconych

Wywołanie komend odbywa się analogicznie do poprzednich etapów. Utrzymanie poprawnej konfiguracji CLI dla profilu użytkownika zagwarantuje, że skrypty wygenerują czytelne tekstowe macierze wyników bez żadnych zakłóceń z poziomu bufora terminala.