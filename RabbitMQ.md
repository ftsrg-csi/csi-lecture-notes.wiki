# Megbízható üzenetküldés RabbitMQ alapon

## Bevezető és rövid ismertető
A mérés célja az üzenetsorokhoz kapcsolódó alapvető ismeretek elsajátítása. A mérés során a hallgatók a korábban elkészített Java alapú munkafolyamatot alakítják át üzenet alapú vezérlésűvé [RabbitMQ](http://www.rabbitmq.com/) használatával, ami egy [Advanced Message Queuing Protocol (AMQP)](https://en.wikipedia.org/wiki/Advanced_Message_Queuing_Protocol) implementáció.

## Üzenetsorok
Egy üzenet alapú kommunikációs alrendszer célja, hogy kézbesítse a termelő (feladó, publisher) üzenetét (message) a fogyasztónak (consumer). Alap esetben az üzenetek a termelőktől direkt a fogyasztókhoz kerülnének, de üzenetsorok (queue) használata esetén az üzenetek egy soron keresztül indirekt kerülnek a fogyasztókhoz. Az üzenetsorok közbeiktatása révén így a termelő és a fogyasztó nincsenek direkt kapcsolatban és az üzenetek kézbesítés két lépésre bontható. Az egyik lépésben eljut az üzenet az üzenetsorig, a másik lépésben megérkezik a az üzenetsorból a fogyasztóhoz. Gyakorlatilag üzenetsorok használata során a termelő alkalmazás nem a konkrét fogyasztó alkalmazást célozza (címzi) meg, hanem egy cél üzenetsort.

Egy alkalmazásnak több bemeneti és több kimeneti sora is lehet, így a termelő és a fogyasztó szerepek természetesen keveredhetnek és sorról sorra változhatnak.

Üzenetsorok használata esetén a termelőnek azzal sem kell törődnie, hogy a cél fogyasztó elfoglalt vagy egyáltalán elérhető-e állapotban van e, ugyanis az üzenetküldő keretrendszer elintézi a célállomáshoz való szállítást.

![](rabbitmq/queues.png)

Az ábrán két, egymással kommunikáló program látható, ahol az egyik kimeneti sora a másik bemeneti sora és fordítva, így a programok mind termelőként és fogyasztóként is viselkednek.  A téglalapok a sorok és programok között a kommunikációs alrendszer interfészeit (API) reprezentálják, amelyeken keresztül a kommunikációs alrendszer és a programok érintkeznek.

## RabbitMQ

![](rabbitmq/amqp.png)