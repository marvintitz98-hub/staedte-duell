# Städte-Duell auf dein iPhone bringen (TestFlight)

Du arbeitest unter Windows, iPhone-Apps lassen sich aber nur auf einem Mac bauen.
Darum baut ein **Cloud-Mac bei Codemagic** die App und lädt sie automatisch zu TestFlight hoch.
Das Projekt ist dafür fertig eingerichtet. Du brauchst nur die Konten, Schritt für Schritt:

> **Stand:** Schritte 1, 2 und 4 sind erledigt. Die App heißt in App Store Connect
> „Städte-Duell: Stadt vs. Stadt“ (Apple-ID 6849644606, Bundle-ID de.staedteduell.app),
> der Code liegt auf GitHub. Weiter geht es mit Schritt 3.

## 1. Apple-Entwicklerkonto (einmalig, 99 $/Jahr)
1. Auf https://developer.apple.com/programs/ mit deiner Apple-ID anmelden und als Einzelperson beitreten.
2. Die Freischaltung dauert meist einige Stunden bis zwei Tage.

## 2. App in App Store Connect anlegen
1. https://appstoreconnect.apple.com öffnen, **Apps**, dann **+** und **Neue App**.
2. Plattform iOS, Name **Städte-Duell**, Sprache Deutsch.
3. Bundle-ID: **de.staedteduell.app**. Falls sie dort nicht auswählbar ist: unter
   https://developer.apple.com/account/resources/identifiers zuerst eine neue App-ID mit genau dieser Kennung anlegen.
   Ist sie schon vergeben, eine eigene wählen (z. B. `de.deinname.staedteduell`) und an **zwei Stellen** ersetzen:
   `capacitor.config.json` (appId) und `codemagic.yaml` (bundle_identifier).
4. Die App ist angelegt. Unter **App-Informationen** steht die **Apple-ID** (eine lange Zahl).
   Trage sie in `codemagic.yaml` bei `APP_STORE_APPLE_ID` statt `0000000000` ein.

## 3. API-Schlüssel für Codemagic erzeugen
1. App Store Connect, **Benutzer und Zugriff**, **Integrationen**, **App Store Connect API**.
2. Neuen Teamschlüssel erzeugen, Zugriff **App-Manager**.
3. Die `.p8`-Datei herunterladen (geht nur einmal!) und **Issuer-ID** sowie **Key-ID** notieren.

## 4. Code auf GitHub legen
Codemagic holt den Code aus einem Git-Repository.
1. Auf https://github.com ein neues, **privates** Repository anlegen, z. B. `staedte-duell`.
2. Diesen Ordner `staedte-duell` dorthin hochladen (Claude kann das für dich erledigen, sag einfach Bescheid).

## 5. Codemagic einrichten
1. Auf https://codemagic.io mit GitHub anmelden (kostenloses Kontingent: 500 Build-Minuten pro Monat auf macOS).
2. **Team settings**, **Integrations**, **Developer Portal**, **Manage keys**: den API-Schlüssel aus Schritt 3 hinzufügen.
   Als Namen genau **StaedteDuell ASC** eingeben, dann Issuer-ID, Key-ID und die `.p8`-Datei.
3. **Code signing identities**, **iOS certificates**: **Generate certificate** wählen (Codemagic erzeugt das Zertifikat selbst).
4. **Add application**, das GitHub-Repository wählen, Projekttyp **codemagic.yaml**.
5. **Start new build**, Workflow **Städte-Duell zu TestFlight**.

Der Build dauert etwa 10–15 Minuten. Danach verarbeitet Apple die App noch 10–30 Minuten.

## 6. Auf dem iPhone testen
1. In App Store Connect bei der App den Reiter **TestFlight** öffnen.
2. Unter **Interne Tests** eine Gruppe anlegen und dich selbst hinzufügen. Interne Tester brauchen **keine Apple-Prüfung**.
3. Auf dem iPhone die App **TestFlight** aus dem App Store laden und die Einladung annehmen.

Für **externe Tester** (Freunde, bis 10.000 Leute per Link) prüft Apple die Beta-Version vorher kurz, meist innerhalb eines Tages.

## Neue Version testen
Änderungen am Spiel nach GitHub hochladen, in Codemagic **Start new build** klicken.
Die Build-Nummer wird automatisch erhöht.

## Wichtig vor dem echten App-Store-Start
- **Käufe:** Skins und Pass sind im Prototyp nur simuliert. Für den App Store müssen sie über **Apple In-App-Käufe** laufen,
  andere Zahlungswege sind für digitale Inhalte nicht erlaubt. Apple behält 15–30 % ein.
- **Werbung:** Für echte Werbung wird ein Anbieter wie Google AdMob eingebaut. Dann ist auch eine Datenschutzabfrage (ATT) nötig.
- **Rangliste:** Die anderen Städte sind simuliert. Für echte Ranglisten braucht das Spiel einen Server.
