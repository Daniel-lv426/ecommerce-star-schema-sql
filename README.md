# Projekt: Budowa modelu pod analizę transakcji e-commerce (dane syntetyczne)

## O projekcie
Ćwiczenie w PostgreSQL polegające na sprawdzeniu surowych danych transakcyjnych e-commerce (ok. 150 tys. wierszy), ich uporządkowaniu i zbudowaniu na tej podstawie modelu gwiazdy. 

Projekt kończy się na etapie SQL — nie robiłem do niego raportu w Power BI.

## Co jest w repozytorium
* **`01_audit.sql`** — zapytania sprawdzające surowe dane: braki, duplikaty, zakresy dat, typy kolumn i podstawowe wartości liczbowe.
* **`02_star_schema.sql`** — utworzenie struktury tabel wymiarowych oraz tabeli faktów w układzie gwiazdy.
* **`03_clean_data.sql`** — czyszczenie i porządkowanie surowych danych przed przeniesieniem ich do modelu docelowego.
* **`04_load_star_schema.sql`** — zasilenie tabel wymiarowych oraz tabeli faktów oczyszczonymi danymi.

## Uwagi do danych
* Zbiór zawiera dane syntetyczne i posłużył jako poligon do ćwiczenia SQL-a oraz projektowania struktury tabel.
* Podczas przeglądania wierszy posortowanych po najwyższej cenie (`unit_price`) zauważyłem, że w części rekordów kwota `gross_amount` nie zgadza się z tym, co wychodzi z ceny jednostkowej, ilości, rabatu i kosztu dostawy.
* Ze względu na te rozbieżności w samym źródle odpuściłem budowanie raportu w BI i zamknąłem projekt na poziomie samej bazy i skryptów SQL.

## Użyte narzędzia
* PostgreSQL
* TablePlus