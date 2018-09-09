**Authors:** Izsó Benedek, Zoltán Ujhelyi, Gábor Szárnyas, Nagy András Szabolcs, Semeráth Oszkár

### Többszálú alkalmazások fejlesztése Java nyelven

Napjainkban az alkalmazások jelentős része több feladat párhuzamos végrehajtására képes. Ennek oka részben az így elérhető jobb teljesítmény, másrészt így lehet biztosítani, hogy az alkalmazások grafikus felhasználói felülete akkor is reagáljon a felhasználónak, amikor egy hosszabb feladatot hajt végre.

A párhuzamos végrehajtás támogatására a különböző operációs rendszerek, illetve programozási környezetek többféle lehetőséget biztosítanak. Lehetséges ugyanazon alkalmazást több példányban, más néven több *processzben* elindítani, vagy egy alkalmazást több *szál* segítségével futtatni.

Az egyes processzek alapvetően önállóak, memóriaterületük és állapotuk független a többitől, ezért a processzek közötti váltás viszonylag drága művelet. Processzek közötti információmegosztásra csak dedikált interprocessz kommunikációs mechanizmusok használhatóak. Alkalmazáson belüli párhuzamosításra ezért gyakran szálakat használunk, amelyek megosztják egymás között a memória címtartományukat, ezáltal lehetővé téve a gyorsabb kommunikációt.

### Szálak Java környezetben

Java nyelven a szálak készítésére egy egyszerű API használható: a külön szálon futtatandó kódot egy `Runnable` interfészen belül kell megírni, ennek egy példányát kell átadni az új `Thread` példánynak. (Szükség esetén lehetőség van a `Thread` osztályból leszármaztatva közvetlenül egy saját szál implementációt létrehozni. Ugyanakkor logikailag tisztább a `Runnable` használata -- nem módosítani akarjuk a `Thread` osztály viselkedését --, valamint könnyebb újrahasznosítást tesz lehetővé, pl. használható az `Executor` keretrendszerben is.)

A következő kódrészlet egy egyszerű szál futtatását mutatja be. A `PrimeRun` osztály prímszámok számítására használható, míg a `PrimeTest` osztály futtatja a szálat a megadott 143-as paraméterrel.

```java
public class PrimeRun implements Runnable {
  long minPrime;
  long[] foundPrimes;
  PrimeRun(long minPrime) {
    this.minPrime = minPrime;
  }
  @Override
  public void run() {
    // compute primes larger than minPrime
    // TODO insert code here foundPrimes=...
  }
}

public class PrimeTest {
  public static void main() {
    Thread thread = new Thread(new PrimeRun(143));
    thread.start();
  }
}
```

#### Adatcsere szálak között

A szálak közötti adatcsere hasonló módon történik, mint szálakon belül: a `Runnable` objektum attribútumai elérhetőek más szálakból is. Amire figyelni kell, hogy a nyelv teljesítményokokból nem biztosít kizárólagos hozzáférést az attribútumokhoz, kivéve, ha a fejlesztő ezt külön megadja. Ezen megkötés nélkül a különböző szálakon futó utasítássorok átlapolódása miatt *inkonzisztens memóriakép* (memory consistency error) alakulhat ki, vagy *zavarás* (thread interference) következhet be.

Zavaró szálak esetén nem konzisztens módon lehetséges, hogy bizonyos utasítások hatása teljesen figyelmen kívül marad (vagy esetleg tökéletesen működik). Például ha ugyanarra a változóra két szál meghívja a `d++`, ill. `d--` utasításokat, az olvasások és írások átlapolódása miatt lehetséges, hogy a `d` változó értéke változatlan marad (helyes viselkedés), eggyel csökken (növelés "nem hajtódik végre" - pontosabban ténylegesen végrehajtódik, csak az eredményt a párhuzamos végrehajtás miatt elveszíti a rendszer) vagy eggyel nő (csökkentés "nem hajtódik végre"). A hardver architektúra szóhosszúságánál nagyobb változók esetén az is előfordulhat, hogy egy egyszerű olvasás két lépésben történik, és a változó más állapotban volt az alsó és felső bájtjának kiolvasásakor.

Az is előfordulhat, hogy egy szál által módosított érték a másik szálon "nem látszik", mivel a (tipikus esetekre, tehát egyszálú használatra összpontosító) fordítóprogram úgy optimalizálta a metódust, hogy egy korábbi olvasás után CPU regiszterbe kerülő értéket onnan használja újra, nem ismétli meg a változó számára fenntartott memóriaterület beolvasását (ahol látszódna a változó új értéke). Ezen problémák előfordulási lehetőségeit a nyelvre ill. fordítóprogramra  jellemző ún. _memóriamodell_ írja le.

A metódusok szinkronizációja lehetővé tesz egy egyszerű szinkronizációs stratégiát: ha minden írási és olvasási művelet szinkronizált metóduson (`synchronized` kulcsszó) keresztül történik, akkor sem inkonzisztens memóriakép, sem zavarás nem alakulhat ki. Ugyanakkor gondokat okozhat az élőség (holtpontmentesség) kapcsán, másrészt teljesítményszempontból sem optimális, sokszor felesleges várakozásokat iktat a rendszerbe.

A teljesítményen sokat javíthat a *szinkronizált utasítások* (synchronized statements) használata, ami sokkal kisebb léptékű, így sokkal kisebb mértékű blokkolás érhető el - cserébe a sűrű zárhasználatnak költsége van. Szinkronizált utasítások használata esetén meg kell adni egy zár objektumot is – erre szinkronizált metódusok esetén nem volt szükség, akkor maga a metódusgazda objektum alkotta a zárat. Fontos, hogy külön zárobjektum esetén a rendszer nem garantálja, hogy nem történik zavaró utasítás-átlapolódás.

A következő kódrészlet egy egyszerű példát mutat arra, hogy mikor lehet hasznos több kisebb zárat használni: mivel az egyes változókhoz tartozó inkrementáló utasításnak semmi köze a másik változóhoz, ezért értelmes függetlenül zárolni őket.

```java
public class MsLunch {
  private long c1 = 0;
  private long c2 = 0;
  private Object lock1 = new Object();
  private Object lock2 = new Object();
  public void inc1() {
    synchronized (lock1) {
      c1++;
    }
  }
  public void inc2() {
    synchronized (lock2) {
      c2++;
    }
  }
}
```
További egyszerű szinkronizációs lehetőséget biztosít az attribútumok megjelölése `volatile` kulcsszóval. Az így megjelölt attribútumok _elemi_ írási és olvasási műveletei garantáltan atomiak (nem szakíthatóak meg), ezen felül a műveletek között előbb-történt reláció áll fenn (szálak közt is). Más szóval, a Java _memóriamodell_ szerint az így megjelölt változók változásai azonnal látszódnak a többi szál számára is. A módszer nem garantálja az átlapolódás teljes hiányát (csak elemi műveletek atomikusak), ugyanakkor lényegesen egyszerűsíti a konzisztens memóriakép előállítását. Többek között olyan változókat lehet érdemes megjelölni a kulcsszóval, amelyek szálak közti jelzésre szolgálnak. Összetettebb műveletekre való igény esetén az `AtomicLong` stb. típusok használata javasolt a `volatile` módosító helyett.

#### Párhuzamos kollekciók és konkurens tervezési minták

Összetett többszálú alkalmazások készítése Javaban (és a többi imperatív nyelvben is) komoly kihívást jelent, ugyanis a szálak szinkronizációja és a konzisztens memóriakép megtartása a fejlesztő felelőssége. Ez egy nehezen áttekinthető tervezési feladat, amiben egyrészt könnyű koncepcionális hibát véteni, másrészt rendkívül nehéz egy hibát megtalálni. Emiatt ahol lehet, érdemes meglévő könyvtárakat felhasználni. A `java.util.concurrent` package több hasznos osztályt is tartalmaz, melyek közül bemutatunk néhányat.

A `Future<V>` osztály segítségével időben szétválasztható egy érték kiszámítása és felhasználása úgy, hogy ezeket akár külön szálakból is elvégezhessük. Meghívva a `get()` metódust megkapjuk a kiszámított értéket, de addig blokkolja a hívó szálat amíg a számítást végző szál be nem fejezte munkáját.
A `CompletableFuture<V>` osztályban a számító szál befejezésére a `complete(V value)` függvény szolgál, azaz a `get` függvény hívása addig vár, amíg a másik szál nem tölti ki a kívánt értéket. Ha egy szálon kívánunk `Future` osztályt használni, arra a `completedFuture(V value)` statikus függvény a legegyszerűbb megoldás, amivel azonnal kitölthetjük az értéket.

A Java Collections API legnagyobb része egyszálú működésre lett kitalálva. Ha több szál között kell megosztani egy kollekciót, akkor vagy gondoskodni kell a megfelelő szinkronizációról, vagy olyan osztályokat kell választani, amit eleve párhuzamos elérésre terveztek. Ilyen kollekciók a `BlockingQueue` vagy a `ConcurrentMap` interfészek megvalósításai.

A `BlockingQueue` objektumok olyan sort definiálnak, amely teli sorhoz adásnál, illetve üres sorból olvasásnál blokkolják az őt meghívó szálat, esetleg *időtúllépés* (timeout) jön létre. Így az osztály jól felhasználható szálak közötti kommunikációra: a termelő ír a sorba, amely szükség esetén blokkolja az olvasást, míg a fogyasztó addig blokkolódik, amíg a termelő valamit nem tesz be a sorba. Az interfész implementációi támogatják a több termelő-több fogyasztó felállást is.

A `ConcurrentMap` objektumok a gyakran használt `Map` objektumok szálbiztos megfelelőik: mivel az írási és olvasási műveletek között garantálják az előbb-történt reláció teljesülését.

#### Egyéb feladatok szálak vezérlése kapcsán

Abban az esetben, ha egy szál nem-blokkoló hívással ellenőrzi, hogy valami esemény bekövetkezett-e (pl. egy másik szál beállított-e egy változót), akkor ez a szál képes lehet a processzort lényegében teljes időben lefoglalni. Hogy ezt elkerüljük, az ilyen szálak futás közben szüneteltetik magukat egy időre. Ehhez a `Thread` osztály statikus `sleep()` metódusát kell használni, amelynek paraméterül azt az időt kell megadni, amíg a szál várakozzon. Sok gyakorlati esetben akár néhány másodperces várakozás sem okoz lényeges problémát, ugyanakkor jelentősen csökkenti a gép terhelését.

Egy szál akkor fejezi be a futást, ha a hozzá tartozó `Runnable` osztály befejezte a `run()` metódusának végrehajtását. Ha a szál ciklikusan fut, szükséges lehet kívülről leállítani. Ennek javasolt módja a szál megszakítása.

Egy másik szálat úgy lehet megszakítani, hogy a megfelelő `Thread` objektum `interrupt()` metódusát meghívjuk (ez nem statikus). A szálnak erre figyelnie kell: bizonyos metódusok, mint pl. a `Thread.sleep()` megszakítás esetén `InterruptedException` kivételt dob. Amennyiben nem hív meg a szál ilyen metódust, akkor a `Thread.interrupted()` statikus metódus segítségével lehet megvizsgálni, hogy érkezett-e megszakítás. Noha tetszőleges kódot lehet írni ezen megszakítások kezelésére, tipikusan a szál leállítása az elvárt viselkedés.

Amennyiben szükséges, a `Thread` objektum `join()` metódusát meghívva várakozni lehet addig, amíg a megfelelő szál futása be nem fejeződik. Ez szinkronizálásban segít; kilépéskor pedig az összes szálra meghívva a metódust meggyőződhetünk róla, hogy minden szál befejeződött (és
felszabadította a lefoglalt erőforrásait).

### Grafikus felhasználói felületek fejlesztése Java nyelven

Az egyik leggyakrabban használt Java grafikus toolkit a beépített Swing keretrendszer. A rendszer rugalmas megoldást jelent a különböző platformok grafikus felületének megalkotásához.

A rendszer a grafikus felületet egymásba ágyazott komponensek segítségével építi fel, a hierarchia tetején egy ablakot reprezentáló elemmel (`JFrame`, `JDialog` vagy `JApplet`). A komponensek elrendezéséhez layout algoritmusok használhatóak, amelyek a rendelkezésre álló hely függvényében méretezik a beágyazott komponenseket.

A mérés elvégzése
=================

Mérési feladatok
----------------

Szintén érdemes lehet az üzleti logikát megvalósító Java osztályokat előzetesen elkészíteni (noha lehetséges csak a mérés során elkészíteni): a munkafolyamat minden csomópontjához tartozzon egy osztály, ami a bemenő objektumon elvégzi a megfelelő műveletet, és visszaadja az új objektumot (akár új típussal) a kimenetre. A mérés kódját Java 8 nyelven kell implementálni. A munkafolyamat feldolgozó csomópontjai alatt az alábbi ábra lekerekített téglalapjait értjük, azaz a mérés során egy olyan folyamatot kell megvalósítani, ami 8 szálon fut. (A folyamaton lehetőleg ne végezzünk jelentős módosításokat, például ne vonjunk össze lépéseket, mivel a későbbi mérések során is fontos lesz a workflow megadott felépítése.)

![Shingling data flow](running-example/shingling-data-flow.png)

Ezt követi a kommunikációért felelős szálak megalkotása. Minden csomópont külön szálon fut, és a folyamat állapota legyen nyomonkövethető. Elfogadható megoldás egy közös vezérlő szál létrehozása, amelyen keresztül kommunikálnak a munkafolyamat elemei.

A szálak implementálása során érdemes a folyamat lépéseinek dokumentálására log üzenetek formájában. Így könnyen felderíthetővé válik, mikor melyik szál melyik lépésben akad meg, illetve hol nem párhuzamosodik a feldolgozás. Mivel a későbbi laborok során ezeket a log üzeneteket feldolgozzuk, az alábbi formátum javasolt:
```
kind+ ","  + name + "," + id + ","+ System.nanoTime()
```
Ahol
* `kind`: Az esemény fajtája: A feldolgozó csomópont sorába történő bekerülés eseményekor ```QUEUE```, számítás kezdetekor ```START```, végeztével ```STOP``` szöveget írjuk ki.
* `name`: Nevezzük el minden feldolgozó csomópontunkat, és írjuk ki a nevét amikor esemény éri. A név legyen egyedi minden csomópont esetén (tehát a három skalárszorzás legyen megkülönböztethető)
* `id`: Annak a feladatnak az azonosítója, amin a szál dolgozik (tehát pl. hányadik dokumentumpár összehasonlítása folyik).
* Használjunk `System.nanoTime()`-ot, hogy ne legyen 0 hosszú lépésünk.

Ezekből az elemekből szükséges felépíteni az előzetesen modellezett üzleti folyamatot. Érdemes lehet a tesztelhetőség érdekében az implementációt részlegesen elkészíteni (például az első két csomópont), és a tapasztalatok alapján építeni tovább a folyamatot.

### A mérés kiértékelése

A mérés után szükséges, hogy bemutassuk a munkafolyamatot párhuzamos futás közben, valamint egy mérési jegyzőkönyv készítése. A mérés elfogadásának feltétele egy (a fentivel egyező vagy hasonló formátumú) olyan log bemutatása, ahol egyértelműen látszódik a szálak átlapolódó futása.

A mérési jegyzőkönyvnek tartalmaznia kell a munkafolyamat leírását (képpel), megvalósításának magas szintű, architekturális leírását, valamint a lényeges implementációs részeket kiemelve.

Az értékelés részben a kódminőség, részben a jegyzőkönyv alapján történik. A kódminőséghez hozzátartozik a megfelelő hibakezelés (a kivételek kiírása a normál kimenetre nem számít hibakezelésnek), a forráskód olvashatóság (beleértve tördelést is – ajánlott az automatikus
kódtördelés használata).

### További segédanyagok

A részletes, pontos referenciák használata szükséges a mérés sikeres teljesítéséhez:

* [Java Concurrency Tutorial](http://download.oracle.com/javase/tutorial/essential/concurrency/index.html)
* [Exploring Java: Chapter 6, Thread](http://oreilly.com/catalog/expjava/excerpt/index.html)
* [Java Concurrency in Swing Tutorial](http://download.oracle.com/javase/tutorial/uiswing/concurrency/index.html)
* Javadocs:
    * [BlockingQueue](http://download.oracle.com/javase/6/docs/api/java/util/concurrent/BlockingQueue.html)
    * [SwingWorker](http://download.oracle.com/javase/6/docs/api/javax/swing/SwingWorker.html)
    * [Thread](http://download.oracle.com/javase/6/docs/api/java/lang/Thread.html)
    * [ConcurrentMap](http://download.oracle.com/javase/6/docs/api/java/util/concurrent/ConcurrentMap.html)

Ellenőrző kérdések
==================

1.  Mire való a `synchronized` kulcsszó?
2.  Mi a lényeges különbség a szinkronizált metódusok és blokkok használata között?
3.  Mire való a `volatile` kulcsszó, és hogyan kell használni?
4.  Mi a leglényegesebb különbség a `Runnable` és a `SwingWorker` interfész használata között?
5.  Milyen szálon fut a `SwingWorker` osztály segítségével megírt háttértaszk?
6.  Hogyan lehet egy szálat biztonságosan leállítani (`Thread.stop()` nem használható)?
7.  Mit biztosít a `BlockingQueue`?