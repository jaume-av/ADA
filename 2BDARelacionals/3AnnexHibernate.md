---
title: "Annex. Configuració de Hibernate amb SQLite"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 30
---

# Annex. Configuració de Hibernate amb SQLite

Quan el projecte arranca, Maven ja ha posat les biblioteques al seu abast i JPA pot trobar el fitxer que diu a Hibernate on estan les dades. Este annex mostra com preparar eixes dues peces en un projecte Maven Java SE. El ZIP del guiat ja porta la configuració feta.

Els fitxers mínims per comprovar la configuració es distribuïxen així:

```text
hibernate-empresa-guiat/
├── pom.xml
├── empresa.sqlite
└── src/main/
    ├── java/ada/empresa/
    │   ├── Departament.java
    │   ├── Empleat.java
    │   └── ProvaConnexio.java
    └── resources/META-INF/
        └── persistence.xml
```

En este annex crearàs `ProvaConnexio.java`. En el projecte preparat, la classe principal és `Practica.java`.

## 1. Crea el projecte i afig les dependències

Crea un projecte Maven amb JDK 17 o posterior. El `pom.xml` és el fitxer que indica a Maven quines biblioteques ha de descarregar i com ha de compilar el projecte. Configura `maven.compiler.release` a `17` en el `pom.xml` i indica UTF-8 com a codificació. Afig les dependències següents dins de `<dependencies>`.

| Dependència | Versió en la pràctica | Funció |
| --- | --- | --- |
| `org.hibernate.orm:hibernate-core` | `6.6.59.Final` | Aporta el proveïdor Hibernate i incorpora l'API de Jakarta Persistence com a dependència transitiva. |
| `org.hibernate.orm:hibernate-community-dialects` | `6.6.59.Final` | Conté `SQLiteDialect`. Usa la mateixa versió que `hibernate-core`. |
| `org.xerial:sqlite-jdbc` | `3.50.3.0` | Proporciona el controlador JDBC per a obrir el fitxer SQLite. |

Pots copiar les dependències i els connectors de compilació i execució del `pom.xml` del [projecte guiat](hibernate-empresa-guiat.zip). El dialecte de SQLite es distribuïx en el mòdul de dialectes comunitaris de Hibernate. [Dialectes de Hibernate ORM](https://docs.hibernate.org/orm/6.6/dialect/)

## 2. Prepara la base de dades

El fitxer de treball es diu `empresa.sqlite` i va al directori del `pom.xml`. Pots copiar-hi la base de dades dels exercicis JDBC una vegada feta l'ampliació de departaments, o executar l'script `empresa.sql` inclòs en el [projecte guiat](hibernate-empresa-guiat.zip) sobre una base de dades buida. Amb el client de línia d'ordes de SQLite, la segona opció es pot fer així des de la carpeta que conté l'script.

```bash
sqlite3 empresa.sqlite < empresa.sql
```

L'script crea les dues taules i inserix les files dels exercicis. El projecte preparat ja conté `empresa.sqlite` al costat del `pom.xml`.

## 3. Declara la unitat de persistència

Crea `src/main/resources/META-INF/persistence.xml`. Maven incorpora els fitxers de `src/main/resources` al projecte compilat. JPA busca `persistence.xml` dins de `META-INF`. El text `name="empresa"` és el nom que passarem des del codi per triar esta configuració.

El projecte guiat usa este fitxer:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<persistence xmlns="https://jakarta.ee/xml/ns/persistence" version="3.0">
    <persistence-unit name="empresa" transaction-type="RESOURCE_LOCAL">
        <provider>org.hibernate.jpa.HibernatePersistenceProvider</provider>
        <class>ada.empresa.Empleat</class>
        <class>ada.empresa.Departament</class>
        <exclude-unlisted-classes>true</exclude-unlisted-classes>
        <properties>
            <property name="jakarta.persistence.jdbc.driver" value="org.sqlite.JDBC"/>
            <property name="jakarta.persistence.jdbc.url" value="jdbc:sqlite:empresa.sqlite?foreign_keys=on"/>
            <property name="jakarta.persistence.schema-generation.database.action" value="none"/>
            <property name="hibernate.dialect" value="org.hibernate.community.dialect.SQLiteDialect"/>
            <property name="hibernate.show_sql" value="true"/>
            <property name="hibernate.format_sql" value="true"/>
        </properties>
    </persistence-unit>
</persistence>
```

- **Unitat de persistència.** `empresa` és el nom que passarem a `Persistence.createEntityManagerFactory()`. `RESOURCE_LOCAL` permet a l'aplicació gestionar les transaccions amb `EntityTransaction`.
- **Entitats.** Escriu el nom complet de cada classe. Amb `exclude-unlisted-classes`, registrem explícitament les classes de la pràctica.
- **Connexió.** La URL usa una ruta relativa al directori des d'on s'executa Java. `foreign_keys=on` demana al controlador que active la comprovació de claus foranes en les connexions de la pràctica.
- **Controlador JDBC.** `org.sqlite.JDBC` és la classe que permet obrir la connexió i executar les sentències en el fitxer SQLite.
- **Dialecte.** `SQLiteDialect` indica a Hibernate quina sintaxi SQL i quins tipus de dades pot usar amb SQLite. Hibernate empra eixa informació per generar les sentències que després executarà el controlador.
- **Esquema.** Amb `jakarta.persistence.schema-generation.database.action=none`, les taules es preparen amb la còpia de JDBC o amb l'script SQL.
- **SQL visible.** `hibernate.show_sql` mostra les sentències en la consola i `hibernate.format_sql` en facilita la lectura.

## 4. Crea les entitats i comprova la connexió

Copia `Empleat.java` i `Departament.java` del [projecte guiat](hibernate-empresa-guiat.zip) a `src/main/java/ada/empresa`. Crea en eixa mateixa carpeta el fitxer `ProvaConnexio.java`.

```java
package ada.empresa;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.Persistence;

public class ProvaConnexio {
    public static void main(String[] args) {
        try (EntityManagerFactory emf = Persistence.createEntityManagerFactory("empresa");
             EntityManager em = emf.createEntityManager()) {
            Empleat empleat = em.find(Empleat.class, "123456789");
            if (empleat == null) {
                throw new IllegalStateException("No hi ha cap empleat amb el NIF 123456789");
            }
            System.out.println(empleat.getNom());
        }
    }
}
```

Obri el `pom.xml` en IntelliJ com a projecte Maven. En `ProvaConnexio.java`, prem el triangle verd al costat del `main`. El directori de treball ha de ser la carpeta que conté `pom.xml` i `empresa.sqlite`.

Amb les dades inicials, veuràs un `SELECT` i el nom `Pep` en la consola. El bloc `try` tanca el gestor i la fàbrica quan acaba. Continua amb la [pràctica guiada]({% link 2BDARelacionals/3_1IntroduccioHibernate.md %}) per comprovar l'escriptura dins d'una transacció.

### Errors habituals

Si apareix `no such table: Empleats`, comprova el directori de treball i obri el fitxer que està usant el programa. SQLite pot crear un fitxer buit quan la ruta és incorrecta. Si no es troba la unitat `empresa`, comprova el nom del fitxer, la carpeta `META-INF` i que l'IDE haja importat el projecte Maven.
