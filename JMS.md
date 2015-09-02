# Kommunikáció JMS és JMX technológia segítségével

**Készítette:** Hegedüs Ábel, Honfi Dávid

## Bevezető és rövid ismertető

A jelen mérés során a hallgatók megismerkednek az üzenetsorok kezelésének szabványos módjával JMS segítségével. Ehhez kapcsolódóan betekintést nyernek a JMX keretrendszerbe, amely segítségével konfigurálhatóak az üzenetsorok és a JNDI címfeloldó technológiával, amellyel egyedi azonosítók alapján lehet referenciát kérni a megfelelő objektumokra (pl. üzenetsorok).

Az előző mérésen használt RabbitMQ alapú üzenetsorok hátránya, hogy az alkalmazások kizárólag az AMQP protokoll segítségével tudnak egymással kommunikálni. Ehelyett jó lenne, ha az elkészített alkalmazások tetszőleges üzenetsor kezelő keretrendszer felett futtathatóak lennének (elfedve a kommunikáció részleteit, például a protokollt). Erre ad lehetőséget a Java Message Service (JMS) szabványos alkalmazásprogramozási felület (API).

A JMS segítségével az alkalmazások képesek üzentek létrehozására, küldésére, fogadására és feldolgozására. A JMS igyekszik maximalizálni az alkalmazások hordozhatóságát különböző JMS szolgáltatók között egy adott üzenetküldő megoldásban. Segítségével megvalósítható az aszinkron és megbízható kommunikáció.

## Java Message Service
### Mikor érdemes JMS API-t használni?

Egy vállalati alkalmazás szolgáltató a következő esetekben szokta az üzenetküldő APIt választani egy szorosan csatolt API helyett, ha:

* A szolgáltató azt szeretné elérni, hogy a komponensek ne függjenek más komponensek interfészeinek információitól (pl. hogyan kommunikál), hogy könnyen kicserélhetők legyenek.
* A szolgáltató azt szeretné, hogy az alkalmazása futni tudjon akkor is, ha nem minden komponense elérhető.
* Az alkalmazás üzleti modellje lehetővé teszi, hogy egy komponens információkat küldjön egy másiknak majd folytassa működését anélkül, hogy azonnal választ kapna.

### JMS API architektúra

![](jms/jms-architecture.gif)

Egy JMS alkalmazás következő részekből áll, ahogy az ábra is mutatja:

* A **JMS szolgáltató** (provider) implementálja a JMS interfészt, továbbá adminisztratív és vezérlési funkciókat tartalmaz.
* A **JMS kliensek** olyan Java nyelven írt programok vagy komponensek, amelyek üzeneteket termelnek és dolgoznak fel.
* Az **üzenetek** olyan objektumok, amelyek a kliensek között információkat visznek át.
* Az **adminisztrált objektumok** olyan előre konfigurált JMS objektumok, amelyeket egy adminisztrátor készített és a kliensek használják. Ilyen például a _célállomás_ (destination) vagy a _kapcsolatokezelő_.
* A **natív kliensek** olyan programok, amelyek az üzenetküldő alrendszer natív API-ját használják a JMS API helyett (pl. egy Java kliens RabbitMQ alrendszert használva kommunikál egy natív RabbitMQ hozzáférést használó Python alapú klienssel).

### Üzenetküldő megoldások

A leggyakrabban használt megoldások a pont-pont összeköttetés és a hirdető/feliratkozó módszer.

* **Pont-pont összeköttetés** (point-to-point) esetén az alkalmazások az üzenetsorok, küldők és fogadók koncepcióira épülnek. Minden üzenetnek egy fogyasztója van, a küldőnek és a fogadónak nincsenek időzítési függései. A fogadó attól függetlenül megkaphatja az üzenetet, hogy a küldés időpontjában futott-e. Amennyiben az üzenet fogadása sikeres volt, akkor a fogadó erről visszajelez a küldőnek.
* A **hirdető/feliratkozó** (publish/subscribe) esetén a kliensek egy úgynevezett _témára_ küldik az üzeneteket, a feliratkozók pedig ezen témákra iratkoznak fel a rendszerben. Ekkor az üzenetkezelő alrendszer biztosítja, hogy az üzenetek eljutnak az összes, adott témára feliratkozott klienshez. Ezáltal minden üzenetnek több fogyasztója lehet, a küldők és a feliratkozók között pedig időzítési függőség van. A kliens, amely feliratkozik egy témára, csak olyan üzeneteket kap meg, amelyek az után érkeztek, hogy a kliens feliratkozott. A fogyasztóknak ezen kívül aktívnak is kell maradniuk ahhoz, hogy az üzeneteket fogadni tudják.

### Üzenetfeldolgozás

Egy üzenetkezelő rendszer esetén két ehetőség van az üzeneteket fogadására.

* **Szinkron** üzenetfogadás esetén a fogadó explicit módon lekéri az üzenetet egy metódus meghívásával, amelyet az üzenetkezelő alrendszer biztosít (pl. egy _receiveMessage_ metódus hívásával).
* **Aszinkron** üzenetfogadás esetén a kliens egy _message listenert_ regisztrál be a rendszerbe, amely akkor fut le, ha érkezik egy üzenet. Ennek meghívását tehát az az üzenetkezelő rendszer biztosítja (pl. egy _onMessage_ metódus meghívásával).

## Java Naming and Directory Interface  

![](jms/jndi.gif)

A [Java Naming and Directory Interface](http://docs.oracle.com/javase/tutorial/jndi/overview/) (JNDI) API egy könyvtár és elnevezési funkcionalitást biztosító interfész Java alkalmazásokhoz. Segítségével az alkalmazások bármilyen típusú objektumot elnevezhetnek és tárolhatnak egy központi könyvtárban (legyen az akár valamilyen adatbázis, címtár vagy akár objektum- és szolgáltatástár). Az objektumokhoz az egyedi neveken felül attribútumok is hozzáadhatók. A JNDI biztosítja az alapvető könyvtárműveleteket, így támogatja a név és attribútumok alapján történő keresést.

Tehát például egy JNDI-t implementáló nagyvállalati rendszer esetén egy szükséges adat lekéréséhez a rendszer szolgáltatásait és adatait tároló komponenstől, jó esetben elég lehet megadni a kívánt adat egyedi névazonosítóját (JNDI nevét).

## JMS API programozási modell

A JMS alkalmazások alapvető építőelemei a következők.
* Adminisztrált objektumok
* Kapcsolatok
* Munkamenetek (session)
* Üzenettermelők (producers)
* Üzenetfogyasztók (consumers)
* Üzenetek

Az elemek közötti kapcsolatokat ábrázolja az alábbi ábra.

![](jms/jms-programming.gif)

### Kapcsolatkezelő

A kapcsolatkezelő (connection factory) olyan adminisztrált objektum, amelynek segítségével a kliensek kapcsolatot teremtenek a szolgáltatóval. A kapcsolatkezelő tartalmazza az adminisztrátor által definiált kapcsolat konfigurációs paraméterek halmazát.

```{Java}
Context ctx = new InitialContext();
QueueConnectionFactory queueConnectionFactory = (QueueConnectionFactory) ctx.lookup("QueueConnectionFactory");
```

## A mérés elvégzése 

A mérés során a hallgatóknak át kell alakítaniuk az első mérésen készült programjukat olyan formába, hogy a folyamat egyes lépései közötti adatáramlás üzenetsorok segítségével legyen megoldva. Az összes csomópont külön Java folyamat legyen (nem csak thread), amelyek kizárólag a JMS API-n kommunikálnak, nincs központi szinkronizációs komponens.

A következő feladatokat kell elvégezni a mérés teljesítéséhez:
 * Java osztályok átalakítása, a **kommunikáció elkülönítése**. Általában egy _get_ és egy _put_ metódus megvalósítása szükséges, amely magába foglalja a JMS-el való kommunikációt.
 * Folyamat lépéseinek összekötése a megfelelő **ki- és bemeneti sorok** megadásával.
 * A **folyamat többször is futtatható legyen** az JMX kezelő program használata nélkül (ne maradjon futást zavaró üzenet a sorokban).

További feladatok, amelyek közül legalább egy megoldása szükséges a maximális pontszám eléréséhez:
* Point-to-point összeköttetés helyett a **program átalakítása publisher/subscriber** alapú működésre.
* Egy **saját MBean megvalósítása**, amelynek legyen olyan operációja, amivel egy új folyamatpéldány indítható az attribútumokban beállított adatokkal.

A mérés után leadott jegyzőkönyvben szerepeljen a mérés elvégzéséhez szükséges lépések leírása megismételhető módon. Legyen benne a megvalósított folyamat rövid leírása, azok a műveletek, amelyeket az JMX felületén el kellet végezni, a létrehozott üzenetsorok és paramétereik. Szerepeljen benne az, hogy hogyan és mennyire kellett az eredeti programot megváltoztatni, hogyan valósították meg az egyes csomópont típusokat. Tartalmazzon megfelelő mennyiségű képernyőképet és útmutatót ahhoz, hogy hogyan kell lefuttatni az elkészült programot.

1.  

A beugró kérdések kizárólag ebben a dokumentumban leírtakat fogják visszakérdezni, a négy linkelt leírás a mérés elvégzéséhez szükséges pluszinformációkat tartalmazzák.

1.  2.  3.  4.  

1.  

Az alábbi segédanyagok egyrészt bővebb elméleti ismereteket tartalmaznak, másrészt hasznosak lehetnek a mérés elvégzése során.

[The JBoss 4 Application Server Guide](https://www.inf.mit.bme.hu/sites/default/files/materials/category/kateg%C3%B3ria/oktat%C3%A1s/msc-t%C3%A1rgyak/rendszerintegr%C3%A1ci%C3%B3-%C3%A9s-fel%C3%BCgyelet-laborat%C3%B3rium/11/adminguide.pdf) 2.1 fejezet: An introduction to JMX

[Java™ Message Service API Tutorial](https://www.inf.mit.bme.hu/sites/default/files/materials/category/kateg%C3%B3ria/oktat%C3%A1s/msc-t%C3%A1rgyak/rendszerintegr%C3%A1ci%C3%B3-%C3%A9s-fel%C3%BCgyelet-laborat%C3%B3rium/11/jms_tutorial-1_3_1.pdf) 1, 2, 3 fejezetek: Overview, Basic Programming Concepts, The JMS API Programming Model

[Java Naming and Directory Interface™ Application Programming Interface](https://www.inf.mit.bme.hu/sites/default/files/materials/category/kateg%C3%B3ria/oktat%C3%A1s/msc-t%C3%A1rgyak/rendszerintegr%C3%A1ci%C3%B3-%C3%A9s-fel%C3%BCgyelet-laborat%C3%B3rium/11/jndi.pdf) 3, 4, 5 fejezetek: Overview of the Architecture, Fundamentals, Overview of the Interface

[Java Message Service API](https://www.inf.mit.bme.hu/sites/default/files/materials/category/kateg%C3%B3ria/oktat%C3%A1s/msc-t%C3%A1rgyak/rendszerintegr%C3%A1ci%C3%B3-%C3%A9s-fel%C3%BCgyelet-laborat%C3%B3rium/11/jms-1_1-fr-spec.pdf) Architecture, JMS Message Model, JMS Common Facilities, JMS Point-to-Point Model, JMS Example Code