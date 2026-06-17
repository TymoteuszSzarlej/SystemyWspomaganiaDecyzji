% listy-1.pl - Kompletny zbiór algorytmów z laboratorium

% --- 1. Wybieranie elementu ---
porownaj([_, _, X, X | _]).

zamien([A, B, C, D | Reszta], Wynik) :-
    Wynik = [A, B, D, C | Reszta].

% --- 2. Przynależność do listy ---
nalezy(X, [X|_]).
nalezy(X, [_|Yogon]) :-
    nalezy(X, Yogon).

% --- 3. Liczenie elementów ---
dlugosc([], 0).
dlugosc([_|Ogon], Dlug) :-
    dlugosc(Ogon, X),
    Dlug is X + 1.

% --- 4. Rekurencyjna analiza list ---
a2b([], []).
a2b([a|Ta], [b|Tb]) :- 
    a2b(Ta, Tb).

% --- 5. Sklejanie list ---
sklej([], X, X).
sklej([X|L1], L2, [X|L3]) :-
    sklej(L1, L2, L3).

nalezy1(X, L) :-
    sklej(_, [X|_], L).

% Ostatni z uzyciem sklej
ostatni1(Element, Lista) :- 
    sklej(_, [Element], Lista).

% Ostatni bez uzycia sklej
ostatni2(Element, [Element]).
ostatni2(Element, [_|Ogon]) :- 
    ostatni2(Element, Ogon).

% --- 6. Dodawanie elementów ---
dodaj(X, L, [X|L]).

% --- 7. Usuwanie elementów ---
usun(X, [X|Reszta], Reszta).
usun(X, [Y|Ogon], [Y|Reszta]) :-
    usun(X, Ogon, Reszta).

wstaw(X, L, Duza) :-
    usun(X, Duza, L).

nalezy2(X, L) :-
    usun(X, L, _).

% --- 8. Zawieranie list ---
zawiera(S, L) :-
    sklej(_, L2, L),
    sklej(S, _, L2).

% --- 9. Permutacje list ---
permutacja([], []).
permutacja([X|L], P) :-
    permutacja(L, L1),
    wstaw(X, L1, P).

permutacja2([], []).
permutacja2(L, [X|P]) :-
    usun(X, L, L1),
    permutacja2(L1, P).

% --- 10. Odwracanie list ---
odwroc([], []).
odwroc([H|T], L) :-
    odwroc(T, R),
    sklej(R, [H], L).

% --- 11. Listy a napisy ---
wypisz([]).
wypisz([H|T]) :-
    put(H),
    wypisz(T).

plural(Noun, PL) :- 
    name(Noun, L), 
    name(s, T), 
    append(L, T, NL), 
    name(PL, NL).

% Efektywność odwracania list (Z akumulatorem)
odwroc2(L, R) :-
     odwr2(L, [], R).
odwr2([H|T], A, R) :-
    odwr2(T, [H|A], R).
odwr2([], A, A).

% --- 12. Listy różnicowe ---
sklej_roznicowo(L - End, End - End2, L - End2). 

% ========================================================
% --- 14. Problemy do samodzielnego rozwiązania ---
% ========================================================

% Usunięcie 3 ostatnich elementów
usun_3_ost(L, L1) :-
    sklej(L1, [_,_,_], L).

% Usunięcie 3 pierwszych elementów
usun_3_pierw(L, L1) :-
    sklej([_,_,_], L1, L).

% Usunięcie 3 pierwszych i 3 ostatnich elementów
usun_3_oba(L, L2) :-
    usun_3_pierw(L, Tmp),
    usun_3_ost(Tmp, L2).

% Parzystość i nieparzystość list
parzysta([]).
parzysta([_,_|T]) :- parzysta(T).

nieparzysta([_]).
nieparzysta([_,_|T]) :- nieparzysta(T).

% Palindrom (wykorzystuje optymalne odwroc2)
palindrom(L) :-
    odwroc2(L, L).

% Przesunięcie rotacyjne o 1 element
przesun([H|T], L2) :-
    sklej(T, [H], L2).

% Przełożenie cyfr na słowa
znaczy(0,zero).   znaczy(1,jeden).  znaczy(2,dwa).    znaczy(3,trzy).
znaczy(4,cztery). znaczy(5,piec).   znaczy(6,szesc).  znaczy(7,siedem).
znaczy(8,osiem).  znaczy(9,dziewiec).

przeloz([], []).
przeloz([Cyfra|T1], [Slowo|T2]) :-
    znaczy(Cyfra, Slowo),
    przeloz(T1, T2).

% Generowanie wszystkich podzbiorów listy
podzbior([], []).
podzbior([H|T], [H|T2]) :- podzbior(T, T2).
podzbior([_|T], T2) :- podzbior(T, T2).

% Podział na dwie listy naprzemiennie (np. [1,2,3,4,5] -> [1,3,5], [2,4])
podziel([], [], []).
podziel([X], [X], []).
podziel([X,Y|T], [X|L1], [Y|L2]) :-
    podziel(T, L1, L2).

% Spłaszczanie zagnieżdżonych list do jednego wymiaru
splaszcz([], []).
splaszcz([H|T], Flat) :-
    splaszcz(H, FlatH),
    splaszcz(T, FlatT),
    sklej(FlatH, FlatT, Flat).
splaszcz(X, [X]) :-
    X \= [],
    X \= [_|_].

% Wydawanie reszty i rozmienianie monet
% (Baza dostępnych nominałów)
moneta(5). 
moneta(2). 
moneta(1). 

rozmien(0, []).
rozmien(Kwota, [M|Reszta]) :-
    Kwota > 0,
    moneta(M),
    Kwota >= M,
    Kwota1 is Kwota - M,
    rozmien(Kwota1, Reszta).