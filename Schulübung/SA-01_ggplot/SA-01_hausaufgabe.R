# ============================================================================
#  SA-01 - Daten visualisieren (ggplot2) - Hausaufgabe UE 1
# ----------------------------------------------------------------------------
#  Name:   Patrice Kuta
#  Datum:  2026-12-15
#  Fach:   PMM - HTL Spengergasse (4AHWIT-X)
#  Quelle: GRG-PMM/unterricht/SA-01-datenvisualisierung-ggplot/hausaufgabe.md
# ----------------------------------------------------------------------------
#  Ausfuehren in RStudio:  Ctrl + Shift + S  (ganzes Skript)
#  Einzelne Zeilen:        Cursor in die Zeile, dann  Ctrl + Enter
# ============================================================================


# 1) Setup + erstes Ritual ---------------------------------------------------

# --- nur einmal pro Rechner noetig (Anfuehrungszeichen beachten) ------------
# install.packages("tidyverse")
# install.packages("palmerpenguins")

# --- einmal pro Sitzung (ohne Anfuehrungszeichen) ---------------------------
library(tidyverse)
library(palmerpenguins)

# Ausgabe: (keine Ausgabe, wenn die Pakete ohne Fehler geladen werden)


glimpse(penguins)

# Ausgabe:
# Rows: 344
# Columns: 8
# $ species           <fct> Adelie, Adelie, Adelie, Adelie, Adelie, ...
# $ island            <fct> Torgersen, Torgersen, Torgersen, Torgersen, ...
# $ bill_length_mm    <dbl> 39.1, 39.5, 40.3, NA, 36.7, 39.3, 38.9, 39.2, ...
# $ bill_depth_mm     <dbl> 18.7, 17.4, 18.0, NA, 19.3, 20.6, 17.8, 19.6, ...
# $ flipper_length_mm <int> 181, 186, 195, NA, 193, 190, 181, 195, 193, ...
# $ body_mass_g       <int> 3750, 3800, 3250, NA, 3450, 3650, 3625, 4675, ...
# $ sex               <fct> male, female, female, NA, female, male, female, ...
# $ year              <int> 2007, 2007, 2007, 2007, 2007, 2007, 2007, 2007, ...
#
# Antworten Aufgabe 1:
#   Wie viele Zeilen (Pinguine)?  344
#   Wie viele Spalten?            8
#   Welchen Typ hat species?      factor (fct)  (kategorial)
#   Welchen Typ hat body_mass_g?  integer (int)  (numerisch, ganzzahlig)


# 2) Die Einstiegsfrage nachbauen --------------------------------------------

ggplot(penguins,
       aes(x = flipper_length_mm, y = body_mass_g, color = species)) +
  geom_point() +
  labs(x = "Flossenlaenge (mm)", y = "Koerpermasse (g)",
       title = "Lange Flosse, schwerer Koerper")

# Ausgabe: Streudiagramm im Plots-Pane, drei Farben + Legende.
#
# Antworten Aufgabe 2:
#   Steigt die Koerpermasse mit der Flossenlaenge fuer alle drei Arten?
#     -> JA. Alle drei Punktewolken zeigen einen klar positiven Zusammenhang
#        (laengere Flosse = hoehere Masse).
#
#   Welche Art ist am schwersten?
#     -> GENTOO (im Mittel ca. 5076 g, deutlich schwerer als
#        Chinstrap ~3733 g und Adelie ~3701 g).


# 3) Vorhersagen (ohne R - erst hinschreiben!) -------------------------------

# a) Was unterscheidet diese beiden Zeilen im Ergebnis?

# Variante A - color = "red"  -> Einstellung (Deko), keine Information:
ggplot(penguins, aes(x = species, y = body_mass_g)) +
  geom_point(color = "red")

# Variante B - color = species -> Mapping, Spalte wird zur Farbe + Legende:
ggplot(penguins, aes(x = species, y = body_mass_g, color = species)) +
  geom_point()

# Vorhersage:
#   Bei A sind ALLE Punkte rot und es gibt KEINE Legende (die Art ist nur
#   ueber die x-Achse erkennbar). Bei B bekommt jede Art eine eigene Farbe
#   und ggplot erstellt automatisch eine Legende. Die Position der Punkte
#   bleibt gleich.
#
# R-Ergebnis (ausgefuehrt und verglichen):
#   Genau so. "red" ausserhalb von aes() ist eine feste Einstellung (Deko),
#   "color = species" innerhalb von aes() ist ein Mapping (Information).


# b) Was passiert, wenn du das + an den Zeilenanfang stellst?
#
#   ggplot(penguins, aes(x = body_mass_g))
#     + geom_histogram(binwidth = 250)
#
# Vorhersage:
#   R liest Code Zeile fuer Zeile. Die erste Zeile ist fuer sich allein ein
#   vollstaendiger Ausdruck und wird sofort als leeres Koordinatensystem
#   ausgefuehrt. Das "+" am Anfang der naechsten Zeile startet dann einen
#   neuen Ausdruck und wird als unaeres Plus interpretiert -> Fehler.
#
# R-Ergebnis: Fehlermeldung
#   Error: Cannot use `+` with a single argument.
#   i Did you accidentally put `+` on a new line?
#
# (Hier bewusst provoziert, damit das Skript weiterlaeuft:)
tryCatch(
  {
    ggplot(penguins, aes(x = body_mass_g))
    + geom_histogram(binwidth = 250)
  },
  error = function(e) cat("\n>> R-Fehlermeldung:", conditionMessage(e), "\n")
)


# 4) Eine eigene Frage finden ------------------------------------------------

# Frage: Haengt die Schnabellaenge mit der Koerpermasse zusammen - und
#        unterscheiden sich die drei Pinguinarten dabei?

ggplot(penguins,
       aes(x = bill_length_mm, y = body_mass_g, color = species)) +
  geom_point() +
  geom_smooth(se = FALSE) +
  labs(x = "Schnabellaenge (mm)",
       y = "Koerpermasse (g)",
       title = "Laengere Schnaebel, schwerere Pinguine?",
       color = "Art")

# Ausgabe: Streudiagramm mit Trendlinien je Art + Konsolen-Hinweis
#   `geom_smooth()` using method = 'loess' and formula = 'y ~ x'
#
# Was zeigt der Plot? (2 Saetze):
#   Insgesamt steigt die Koerpermasse mit laengerem Schnabel (positiver
#   Zusammenhang). Gleichzeitig bilden die drei Arten klar getrennte Gruppen:
#   Gentoo-Pinguine sind am schwersten und haben eher lange Schnaebel,
#   waehrend Adelie bei kurzer Schnabellaenge und geringerer Masse clustert
#   und Chinstrap lange Schnaebel bei mittlerer Masse zeigt.


# 5) Kapitel-Check (Kap. 2 - Workflow: basics) -------------------------------

# Frage 1: Warum steht das "+" in ggplot2 immer am Zeilenende - was wuerde
# technisch passieren, wenn du es ans Zeilenanfang stellst? Wie meldet sich R?
#
#   R wertet Code zeilenweise aus und fuehrt eine Zeile aus, sobald sie einen
#   vollstaendigen Ausdruck bildet. Steht "+" am Zeilenende, ist der Ausdruck
#   unvollstaendig und R liest die naechste Zeile als Fortsetzung. Steht "+"
#   am Zeilenanfang, wurde die vorige Zeile bereits abgeschlossen (z.B. der
#   ggplot()-Aufruf allein) und das "+" startet einen neuen Ausdruck. Da ein
#   unaeres Plus in diesem Kontext keinen Sinn ergibt, meldet R:
#   "Cannot use `+` with a single argument." mit dem Hinweis
#   "Did you accidentally put `+` on a new line?".

# Frage 2: Warum speichert man Werte mit "<-" in einem Skript, statt sie in
# der Konsole direkt auszurechnen?
#
#   Mit "<-" wird ein Ergebnis einem Namen zugewiesen und bleibt damit im
#   Environment erhalten. So kann man spaeter darauf zugreifen, weiterrechnen
#   und das gesamte Vorgehen als Skript reproduzierbar wiederholen. In der
#   Konsole eingegebene Ausdruecke sind fluechtig, nicht dokumentiert und
#   schwer nachvollziehbar - das Skript dient als "Labortagebuch".

# ============================================================================
#  Ende - Patrice Kuta, 2026-12-15
# ============================================================================
