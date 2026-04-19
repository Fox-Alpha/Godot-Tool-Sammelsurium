# Offene Punkte die noch implementiert werden müssen

## Versionsupdates
Es sollen keine Major oder Minor Versionen die aktuelle Version ersetzen
Updates der Major oder Minor stable Version sollen eine entsprechende Meldung ausgeben

## Desktop Meldungen
Der Timeout soll erhöht werden

## Detail anzeige
Im Systemupdater gibt es einen Button der die Liste der verfügbaren Aktualisierungen anzeigt.
der Benutzer kann dann entscheiden welche oder ob alle installiert werden soll.

Erste implementierung kann beispielsweise ein Textdatei sein die auflistet welche Version verfügbar ist
bzw. wenn aktualisiert wurde einen Link zur Änderungsübersicht, bspw. interaktives Changelog von Godot auf Github
oder den Eintrag des Release im Godot Blog

## Passiver Update Check
Alternativ zum automatischen herunterladen und installieren von Versionen könnte hier ein passiver Check integriert werden.
Dieser könnte bei vorhanden sein einmal eine Meldung anzeigen und dann als Symbol im Systembereich verbleiben.
Der Benutzer kann dann die Message reviewen und selber entscheiden ob ein Update durchgeführt werden soll.

## **zu prüfen** Update bei Ausführung
Ein automatisches Update das die Binary ersetzt wenn diese ausgeführt wird, kann zu Problemen, Datei korruption bis hin zu fortschritt Verlust führen
Eine Prüfung ob die Binary gerade in Benutzung ist, ist unbedingt erforderlich

- Zu prüfen ist ob das Script die vorhandene Binary ersetzt. 
-- wenn ja, dann muss der check implementiert werden.

## Desktop GUI
Eine GUI die ähnlich wie beim (Debian) Discover aufgebaut ist und nach Wunsch auch manuell durch den Benutzer ausgeführt werden kann.

Die UI soll bei Start nur checken ob und welche Variante (stable, rc, beta, dev) und ob es Major oder Minor bzw. Maintanance Releases gibt.
Entsprechen, am schönsten mit einer entsprechend gruppierten Liste, anzeigen.
Der Benutzer kann dann per Checkbox einzelne Einträge wählren und ein update durchführen, oder per `alle updaten` entsprechend alle abarbeitet.

Am ende soll eine zusammenfassung erfolgen.

### Detailansicht
Eine Detailansicht soll links zum interaktiven Godot Changelog, einen Link zum Artikel im Godot Blog und weitere Inforationen wie bspw. das release Datum anzeigen.

### Settings
Ein Settings Dialog soll dabei helfen das Verhalten zu steuern. Beispielsweise das einrichten als regelmässigen Systemdienst, Pfade oder namen/kürzel der links