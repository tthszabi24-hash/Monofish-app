# MONOFISH – Android APK build starter

A projekt egy korai Flutter alkalmazásváz. A sötét, zöld-fekete Monofish felületet, navigációt, fogásrögzítő űrlapot, helyi bepakolólistát és Supabase kapcsolódási alapokat tartalmazza.

## APK készítése számítógép nélkül – GitHub Actions

1. A ZIP-et csomagold ki, majd a `monofish_app` mappa TELJES tartalmát töltsd fel egy új GitHub repositoryba (a GitHub mobilweboldalán is elvégezhető).
2. A repositoryban nyisd meg az **Actions** fület, majd válaszd a **Build Android APK** munkafolyamatot.
3. Nyomd meg a **Run workflow** gombot.
4. Ha a build sikeres, nyisd meg a lefutott munkát, és az **Artifacts** részből töltsd le a `monofish-android-apk` csomagot.
5. A letöltött ZIP-et bontsd ki a telefonon; benne lesz az `app-release.apk`. Ezt megnyitva telepítheted. Android kérheti az adott böngésző/fájlkezelő számára az ismeretlen alkalmazások telepítésének engedélyezését.

A munkafolyamat Flutter stable környezetben automatikusan létrehozza az Android platformfájlokat és lefordítja az APK-t. A build csak akkor lesz sikeres, ha a projekt Dart/Flutter kódja és a függőségek hibamentesek.

## Helyi fejlesztés

Szükséges a Flutter stable SDK és Java 17. A projekt gyökerében:

```bash
flutter create --platforms=android --org hu.monofish .
flutter pub get
flutter build apk --release
```

## Supabase bekötése

1. Hozz létre egy Supabase projektet.
2. A Supabase SQL Editorban futtasd le a `supabase/schema.sql` tartalmát.
3. A mobilalkalmazás csak anon/publishable kulcsot használhat; `service_role` vagy titkos kulcs nem kerülhet a kliensbe.
4. OAuth szolgáltatókhoz külön Google/Apple konfiguráció és redirect beállítás kell.

## Jelenlegi funkciók és korlátok

- Készülékoldali Monofish felület és navigáció.
- Fogás űrlap és Supabase-hez kötött mentési logika.
- Helyi, interaktív bepakolólista (jelenleg nem szinkronizálódik fiókok között).
- E-mailes regisztráció/bejelentkezés és Google/Apple OAuth hívásváz.
- A valós időjárási API, képfeltöltés, feltöltött magyar tóadatbázis, 3D medertérképek, közösségi hírfolyam/like/komment, valamint a prémium előfizetés és vásárlásellenőrzés még nincs kész.

Ezért ez még nem publikálásra kész, teljes alkalmazás. Az APK elkészülte önmagában nem jelenti azt, hogy a még be nem kötött online szolgáltatások működnek.
