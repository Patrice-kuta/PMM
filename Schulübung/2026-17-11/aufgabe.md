# Aufgabe KM7-01 — Mittelwertsvergleich: z-Test und t-Test

Name: Patric Kuta &nbsp;&nbsp;&nbsp; Abgabe: 2026-17-11

**Lektüre:** Navarro, [Learning Statistics with R](https://learningstatisticswithr.com/13-ttest.html)
(Pflicht) — **Kap. 13, t-Tests**. Die Fragen in Aufgabe 4 beziehen sich auf
das Kapitel. Ergänzend NIST/SEMATECH e-Handbook, Kap. 7.

**Daten:** `assets/betriebsdaten.csv` — 120 Messungen, 3 Maschinen (M1–M3) ×
10 Chargen × 4 Teile, Sollmaß 10,00 mm, Toleranz ± 0,15 mm. Vier Messungen
fehlen (M1: drei, M2: eine).

> **Setup-Ritual:** Lege ein RStudio-Projekt `pmm-km7-01` an, speichere
> alles in `analyse.R` dort. Daten laden mit
> `read_csv(".../assets/betriebsdaten.csv")`.

---

## 1. Vorhersagen (ohne R — erst hinschreiben!)

**a)** Wie viele gültige Messungen hat jede Maschine?

```r
daten |> group_by(maschine) |>
  summarise(n = sum(!is.na(masse_mm)))
```

Vorhersage:M1=37; M2=39; M3=40

**b)** Welche Maschine hat den größten Abstand zwischen Mittelwert und
Sollmaß 10,00 mm? Um wie viele Hundertstel?

Vorhersage: M3 hat den größten Abstand zum Sollmaß 10mm

**c)** M1 und M2 unterscheiden sich um 0,024 mm im Mittelwert, die
Streuungen sind 0,032 mm und 0,040 mm. M1 und M3 unterscheiden sich um
0,062 mm bei 0,032 mm und 0,070 mm Streuung. **Welcher Vergleich fällt
statistisch leichter durch — und warum?** (2 Sätze, ohne Formel)

M1 gegen M3 fällt statistisch leichter signifikant aus. Der Mittelwertunterschied beträgt 0,062 mm statt 0,024 mm bei M1 gegen M2. Da der Unterschied im Verhältnis zur Streuung größer ist, lässt er sich leichter statistisch nachweisen.

---

## 2. Der ungepaarte Vergleich

Vergleiche **M1 gegen M3** mit dem Welch-t-Test. Schreibe die beiden
Hypothesen auf, die getestet werden:

- H0: Die Mittelwerte von M1 und M3 sind gleich (\(\mu_{M1}=\mu_{M3}\)).
- H1: Die Mittelwerte von M1 und M3 unterscheiden sich (\(\mu_{M1}\neq\mu_{M3}\)).

```r
vergleich <- daten |> filter(maschine %in% c("M1", "M3"))
t.test(masse_mm ~ maschine, data = vergleich)
```

- t-Wert: −5,1132 &nbsp; Freiheitsgrade: 55,2717
- p-Wert: 0,000004092
- 95-%-Konfidenzintervall der Differenz: [−0,08659; −0,03783] mm

**Lies das Intervall in ganzen Sätzen.** M3 liegt um wie viele mm
*mindestens* über M1 — und um wie viele mm *höchstens*? Vergleiche mit der
Toleranz von ± 0,15 mm: Passt der gesamte Intervall in die Toleranz, oder
ragt er hinaus?

Der Unterschied ist statistisch hochsignifikant, weil p deutlich kleiner als 0,05 ist.

---

## 3. Der gepaarte Vergleich

M3 und M1 fertigen dieselben 10 Chargen. Baue die Chargenmittel und teste
**gepaart**:

```r
chargen <- daten |>
  group_by(maschine, charge) |>
  summarise(mm = mean(masse_mm, na.rm = TRUE), .groups = "drop") |>
  pivot_wider(names_from = maschine, values_from = mm)

chargen$M3 - chargen$M1
```

**a)** Wie viele der 10 Differenzen sind positiv? 10
Wie viele sind negativ? 0

**b)**

```r
t.test(chargen$M3, chargen$M1, paired = TRUE)
```

- t-Wert:5,9822 &nbsp; Freiheitsgrade: 9
- p-Wert: 0,0002070

**c)** Warum hat der gepaarte Test hier **9** Freiheitsgrade, obwohl
er mit den Daten von 37 bzw. 40 Messungen arbeitet? (2 Sätze)

Die ursprünglichen 37 beziehungsweise 40 Einzelmessungen werden zunächst zu zehn Chargenmittelwerten zusammengefasst.

**d)** Rechne den t-Wert von Hand nach — einmal über die **Differenzen**,
einmal über die **Messwerte** mit den Mittelwerten aus Aufgabe 1:

- t über die Differenzen: 5,9822
- t über die Messwerte (Mittelwert-Differenz / Streuung): 5,1132

Welcher Wert stimmt mit R überein, und was lernst du daraus über die
gepaarte Formel?

Der Wert 5,9822 stimmt mit dem gepaarten R-Test überein.

Daraus lernt man, dass beim gepaarten t-Test die Streuung der Differenzen verwendet wird und nicht die Streuung aller einzelnen Messwerte. Die Paarbildung kann gemeinsame Einflüsse der Chargen herausrechnen.

---

## 4. Kapitel-Check (Navarro Kap. 13)

**a)** Erkläre in 2–3 Sätzen, warum man einen t-Test verwendet, wenn &sigma;
der Grundgesamtheit *nicht* bekannt ist. Was macht der t-Test mit dem
geschätzten &sigma;, das der z-Test nicht macht?

In der Praxis kennt man die Standardabweichung der Grundgesamtheit meistens nicht und muss sie anhand der Stichprobe schätzen. Der t-Test berücksichtigt die zusätzliche Unsicherheit dieser Schätzung durch die t-Verteilung. Im Gegensatz zum z-Test berücksichtigt er also, dass auch die geschätzte Standardabweichung unsicher ist.

**b)** Ein Kollege sagt nach einem Test mit `p = 0,42`: „Die beiden
Maschinen sind also gleich gut." Hat er recht? Begründe mit dem Konzept
der Fehler 1. und 2. Art.

Nein, diese Aussage ist nicht richtig. Ein p-Wert von 0,42 bedeutet lediglich, dass kein statistisch signifikanter Unterschied nachgewiesen werden konnte. Es kann trotzdem ein tatsächlicher Unterschied bestehen.
- Fehler 1. Art: Man behauptet einen Unterschied, obwohl keiner vorhanden ist.
- Fehler 2. Art: Man erkennt einen tatsächlich vorhandenen Unterschied nicht.
Bei p = 0,42 besteht die Möglichkeit eines Fehlers 2. Art. Man kann also nicht automatisch von Gleichheit ausgehen.

**c)** Nenne drei Situationen aus der Fertigung, in denen ein **gepaarter**
t-Test der richtige ist, und jeweils einen Grund, warum die Werte
paarweise zusammengehören.

1. Vergleich zweier Maschinen mit derselben Materialcharge: Die Messwerte gehören zusammen, weil beide Maschinen dasselbe Ausgangsmaterial bearbeiten.
2. Vergleich zweier Messgeräte am selben Werkstück: Die Messwerte gehören zusammen, weil beide Geräte dasselbe Werkstück messen.
3. Vorher-Nachher-Vergleich nach einer Maschinenwartung: Die Messwerte gehören zusammen, weil dieselbe Maschine vor und nach der Wartung untersucht wird.

---

## 5. Die Frage hinter der Aufgabe

M1 und M2 sind sich im Mittel um 0,024 mm unterschiedlich — der
ungepaarte Test liefert `p = 0,005456`, also „signifikant".

**a)** Wäre das eine Basis für eine Prozessänderung? Begründe in 3 Sätzen,
wobei du die Toleranz von ± 0,15 mm und den Sinn von `p` einbeziehst.

Nein, allein aufgrund dieses p-Wertes würde ich keine Prozessänderung durchführen. Der Unterschied von 0,024 mm ist zwar statistisch signifikant, aber im Vergleich zur Toleranz von ±0,15 mm sehr klein. Der p-Wert zeigt, dass ein statistischer Unterschied vorliegt, sagt aber nicht aus, ob dieser Unterschied technisch oder wirtschaftlich relevant ist.

**b)** Erkläre den Unterschied zwischen diesen zwei Sätzen:

- „M1 und M2 unterscheiden sich signifikant."
- „M1 und M2 unterscheiden sich *wirtschaftlich* nicht relevant."

Warum sind das zwei verschiedene Aussagen? Welche ist die Stärke des
Tests, welche seine Grenze?

M1 und M2 unterscheiden sich signifikant“ bedeutet, dass ein statistisch nachweisbarer Unterschied zwischen den Mittelwerten besteht.

„M1 und M2 unterscheiden sich wirtschaftlich nicht relevant“ bedeutet, dass der Unterschied keine wesentlichen Auswirkungen auf Kosten, Ausschuss oder Produktqualität hat.

Die Stärke des t-Tests ist, statistische Unterschiede nachzuweisen. Seine Grenze ist, dass er nicht selbst beurteilen kann, ob ein Unterschied wirtschaftlich wichtig ist.

**c)** Wenn du der 0,024-mm-Unterschied *doch* statistisch belegen
musst: Welche Stichprobengröße bräuchtest du ungefähr, statt der 40 pro
Maschine? Du musst nicht selbst rechnen — begründe die Richtung:
mehrt man die Zahl der Teile oder die Zahl der Chargen, und warum ist
eine davon wirksamer?

Ich würde vor allem die Anzahl der unabhängigen Chargen erhöhen und nicht nur mehr Teile aus denselben Chargen messen. Mehr Teile derselben Charge liefern nicht unbedingt neue unabhängige Informationen, weil sie ähnlichen Produktions- und Materialbedingungen unterliegen. Mehr unabhängige Chargen erfassen dagegen die Schwankungen zwischen den Chargen besser und erhöhen damit die Aussagekraft des Tests.
