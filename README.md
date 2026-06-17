
# Dokumentacja Projektu: Systemy Wspomagania Decyzji

To repozytorium stanowi zbiór narzędzi, skryptów oraz projektów badawczych rozwijanych w ramach działalności RavaDev. Znajdziesz tu zarówno narzędzia wspomagające pracę programisty (np. eksploracja struktury plików), jak i kompletne laboratoria z zakresu miningu procesów, programowania z ograniczeniami (MiniZinc) oraz logiki (Prolog).

## 1. Narzędzia pomocnicze

### `tree.py`
Skrypt konsolowy do szybkiej eksploracji struktury plików w projekcie.
- **Funkcjonalność:** Wypisuje drzewo plików, umożliwia filtrowanie po rozszerzeniach i opcjonalnie wyświetla zawartość wybranych plików wewnątrz drzewa.
- **Użycie:** ```bash
  python tree.py
  # Podaj rozszerzenia po przecinku (np. py,html) lub naciśnij Enter dla wszystkich.



---

## 2. Projekty badawcze i laboratoryjne

### Mining Procesów (Python)

Zawiera skrypty do analizy procesów z wykorzystaniem bibliotek `pm4py` oraz `graphviz`.

* **Główny plik:** `CwiczeniaPythonMapowanieProcesow` (Notatnik Colab)
* **Cel:** Wczytywanie logów w formacie `.xes`, budowa grafów następstw, wyliczanie częstotliwości przejść oraz wizualizacja modeli procesów z wykorzystaniem algorytmów takich jak Alfa.

### MiniZinc (Optymalizacja kombinatoryczna)

Rozwiązania problemów optymalizacyjnych z zastosowaniem technik łamania symetrii i ograniczeń nadmiarowych.

* **Katalogi:** `Cwiczenia_3_MiniZinc/`, `Cwiczenia_4_MiniZinc/`
* **Problemy:**
* Problem N-Hetmanów (z optymalizacją przez `inverse`).
* Kolorowanie grafu.
* Problem wielu plecaków (z `lex_less`).
* Magiczne Kwadraty i Magiczne Serie.
* Problem stabilnych małżeństw (algorytm Gale'a-Shapleya).



### Prolog (Logika i bazy wiedzy)

Laboratorium poświęcone programowaniu logicznemu.

* **Katalog:** `Cwiczenia_5_Prolog/`
* **Zawartość:**
* Modelowanie relacji rodzinnych (`rodzina1.pl`, `fam2.pl`).
* Praca z listami w Prologu (`listy.pl`).
* Rozwiązywanie problemów typu maze (`maze.pl`).
* Programy modyfikujące własną bazę wiedzy (`learner.pl`).



---

## 3. Struktura plików

```text
├── tree.py                 # Narzędzie do wizualizacji struktury repo
├── Cwiczenia_3_MiniZinc/   # Raporty i modele optymalizacyjne
├── Cwiczenia_4_MiniZinc/   # Modele hetmanów i pakowania kwadratów
├── Cwiczenia_5_Prolog/     # Bazy wiedzy i laby z Prologu
└── ListyWPrologu/          # Implementacje algorytmów listowych

```

---

## Jak korzystać z repozytorium

1. **Do eksploracji projektu:** Uruchom `python tree.py` w głównym katalogu, aby zobaczyć aktualną strukturę plików.
2. **Do zadań z MiniZinc:** Użyj komendy `minizinc --solver Gecode <plik.mzn> <dane.dzn>`.
3. **Do zadań z Prologu:** Wczytaj pliki `.pl` do wybranego interpretera (np. SWI-Prolog) komendą `consult('nazwa_pliku.pl').`.

*© 2026 RavaDev. Wykończenie produkcji: grudzień 2026.*

```

Jeśli chciałbyś, abym dodał do pliku `README.md` konkretne fragmenty kodu, wyniki testów wydajnościowych z Twoich raportów lub inne szczegóły, daj znać!

```
