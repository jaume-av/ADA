---
title: "3.3. Exercici de JPA. Ciutats i franquícies"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 25
---

# 3.3. Exercici de JPA. Ciutats i franquícies

En el guiat, `Empleat.departament` representava una clau forana que ja existia en SQLite. Ací aplicaràs el mateix patró a una altra base. Primer miraràs les taules del script. Després crearàs les classes i comprovaràs que el que modifiques en Java es guarda on toca en SQL.

## 1. Prepara la base de dades i les entitats

Descarrega i descomprimix el [projecte Maven de Ciutats i Franquícies](hibernate-ciutats.zip). Obri el fitxer `pom.xml` en IntelliJ com a projecte Maven amb un JDK 17 o posterior. El zip inclou `provincies.sqlite` amb les taules i les dades inicials. També inclou el [script SQL](provincies-jpa.sql) per crear una altra còpia.

1. Obri `src/main/java/ada/ciutats/PracticaCiutats.java` i executa el `main` amb el triangle verd. Usa la carpeta del `pom.xml` com a directori de treball. Ha d'aparéixer `Connexió correcta. Ciutats inicials: 4`. La plantilla només comprova la connexió. Tu hi crearàs les entitats i les proves.
2. Crea i registra les entitats a mesura que avances. Comença amb `Pais`, `Provincia` i `Ciutat`. Afig la fitxa turística i les franquícies en els apartats següents. Els fitxers que faràs són `Pais.java`, `Provincia.java`, `Ciutat.java`, `FitxaTuristica.java`, `Franquicia.java` i `CiutatFranquicia.java` en `src/main/java/ada/ciutats`, amb el paquet `ada.ciutats`. Registra cada classe en `src/main/resources/META-INF/persistence.xml`, on hi ha el comentari abans d'`exclude-unlisted-classes`. Este és el format d'una entrada:

   ```xml
   <class>ada.ciutats.Ciutat</class>
   ```

   La plantilla té `exclude-unlisted-classes` activat. Registrar una classe en una entrada `<class>` indica a Hibernate que ha de llegir-ne el mapatge.

   Escriu les proves de cada apartat en `src/main/java/ada/ciutats/PracticaCiutats.java` o en mètodes que crides des del `main`. El controlador, el dialecte i la connexió a SQLite ja estan configurats.
3. Usa `@Entity`, `@Table`, `@Id` i `@GeneratedValue(strategy = GenerationType.IDENTITY)` en les entitats amb un `id` autogenerat. Usa `@Column` quan el nom Java diferisca del SQL, com ara `nomFranquicia` i `nomfranquicia`. Indica `nullable = false` en els camps obligatoris i declara un constructor públic o protegit sense paràmetres.
4. Afig a `Ciutat` un camp calculat `etiqueta`, marcat amb `@Transient`, i ompli'l amb el nom de la ciutat i el de la província quan prepares l'eixida. Eixa etiqueta es calcula en Java i no necessita una columna.

Fes les escriptures dins d'una transacció amb `EntityManager`. Confirma els canvis amb `commit()` i revertix-los amb `rollback()` si hi ha una excepció i la transacció continua activa. Després de cada escriptura, obri un altre `EntityManager` i comprova què s'ha guardat. Usa una còpia nova de la base quan vulgues repetir els resultats inicials.

### Taules que usaràs en cada apartat

| Apartat | On es guarda la relació |
| --- | --- |
| País, província i ciutat | `Provincia.pais_id` apunta al país i `Ciutat.provincia_id` apunta a la província. |
| Fitxa turística | `FitxaTuristica.ciutat_id` apunta a la ciutat i és únic. |
| Franquícies amb taula d'unió | `CiutatFranquiciaDirecta` guarda una fila per parella de ciutat i franquícia. |
| Franquícies amb entitat intermèdia | `CiutatFranquicia` guarda la parella i també la data i l'estat de l'obertura. |

## 2. País, província i ciutat. 1:N i N:1

Un país té diverses províncies i una província pertany a un país. Una província té diverses ciutats i una ciutat pertany a una província.

1. Comença pel costat N. Mapa `Provincia.pais` i `Ciutat.provincia` amb `@ManyToOne(fetch = FetchType.LAZY, optional = false)` i `@JoinColumn` amb la clau forana de cada taula. Indica `nullable = false` en els dos casos.
2. Afig `Pais.provincies` i `Provincia.ciutats` amb `@OneToMany(mappedBy = "...")`. Escriu en `mappedBy` el nom de l'atribut Java propietari. Usa `@OrderBy("nom ASC")` sobre la col·lecció de ciutats i mostra-la amb el context encara obert.
3. Mostra les ciutats de la província amb identificador `1`. Abans de fer canvis, han d'aparéixer **Gandia i València**, en eixe orde. Crea després una província de prova anomenada **Província de prova**, associada a Espanya, i trasllada-hi Gandia. Actualitza la referència de la ciutat i les col·leccions de la província anterior i de la nova.
4. Comprova que la clau forana `Ciutat.provincia_id` de Gandia correspon a la província nova i que València queda com a única ciutat de la província original. Explica què passaria si només afegires Gandia a la col·lecció del costat invers.

## 3. Ciutat i fitxa turística. 1:1

Una ciutat pot tindre una fitxa turística. Cada fitxa pertany obligatòriament a una ciutat. La columna `FitxaTuristica.ciutat_id` és una clau forana amb `UNIQUE` i `NOT NULL`.

1. Mapa `FitxaTuristica.ciutat` amb `@OneToOne(optional = false)` i `@JoinColumn(name = "ciutat_id", unique = true, nullable = false)`. Afig la navegació inversa amb `@OneToOne(mappedBy = "ciutat")` en `Ciutat`.
2. Comprova que València té fitxa i que Gandia encara no en té. Crea i guarda una fitxa per a Gandia, i assigna les dues referències Java. Recupera la ciutat en un altre context i mostra el lema.
3. Intenta inserir una segona fitxa per a Gandia en una altra transacció. Comprova que SQLite rebutja l'operació i que continua havent-hi una única fitxa després del `rollback()`.

## 4. Ciutats i franquícies. N:M

En una base de dades relacional, **les dues variants necessiten una taula intermèdia** per guardar una fila per parella. Si només vols saber quines ciutats tenen cada franquícia, JPA pot gestionar eixa taula amb `@ManyToMany`. Si també vols guardar informació de cada obertura, representa el vincle amb una entitat Java.

El script proporciona una taula per a cada escenari. Les dades inicials coincidixen perquè pugues comparar-los. Cada activitat modifica la seua pròpia taula.

### Escenari A. Taula d'unió amb les dues claus foranes

1. En `Ciutat`, crea una col·lecció de franquícies amb `@ManyToMany` i `@JoinTable(name = "CiutatFranquiciaDirecta", ...)`. Indica `ciutat_id` en `joinColumns` i `franquicia_id` en `inverseJoinColumns`. Amb això ja pots navegar de ciutat a franquícia.
2. Fes-la bidireccional afegint en `Franquicia` una col·lecció de ciutats amb `@ManyToMany(mappedBy = "franquicies")`. Adapta `mappedBy` si has triat un altre nom per a la col·lecció propietària.
3. Comprova que València té **Cafés del Món** i **Llibres Oberts**, i que **Cafés del Món** està vinculada a València i Gandia. Afig **Llibres Oberts** a Gandia i mantín les dues col·leccions coherents. Verifica que hi ha una fila amb `ciutat_id = 2` i `franquicia_id = 2`.
4. Retira eixe vincle i comprova que la fila desapareix de la taula d'unió i que les dues entitats es mantenen.

### Escenari B. Entitat intermèdia amb data i estat

1. Crea l'entitat `CiutatFranquicia` amb dos camps `@ManyToOne`: un cap a `Ciutat` i un cap a `Franquicia`. Mapa les dues claus foranes amb `@JoinColumn`. Afig les col·leccions inverses amb `@OneToMany(mappedBy = "...")` i usa noms diferents dels de l'escenari A.
2. Mapa `data_obertura` com a `String` en format ISO `AAAA-MM-DD`, tal com es guarda en l'script SQLite. Si adaptes el projecte a un motor amb una columna de tipus `DATE`, pots representar-la amb `LocalDate` i ajustar el mapatge al tipus de la columna. Crea l'enumeració `EstatObertura` amb els valors `ACTIVA` i `TANCADA`, i usa `@Enumerated(EnumType.STRING)` perquè es guarde el nom de l'estat.
3. Registra l'obertura de **Llibres Oberts** a Granada amb la data `2026-09-15` i l'estat `ACTIVA`. Recupera-la amb JPQL per ciutat i franquícia, usant paràmetres. Mostra la ciutat, la franquícia, la data i l'estat.
4. Canvia l'estat a `TANCADA` i comprova que s'ha actualitzat la fila d'`CiutatFranquicia`. Intenta registrar una altra obertura de la mateixa parella i explica per què falla la restricció `UNIQUE`.

### Ampliació. Cascada i eliminació de dependents

En una còpia de l'exercici, afig `cascade = CascadeType.PERSIST` i `orphanRemoval = true` a l'anotació `@OneToOne(mappedBy = "ciutat")` de `Ciutat.fitxa`.

1. Obri una transacció i recupera una província existent amb `find()`. Crea una ciutat nova amb nom i població i assigna-li eixa província en `Ciutat.provincia`. La taula `Ciutat` exigix un valor en `provincia_id`.
2. Crea una fitxa amb un lema. Assigna la fitxa a `Ciutat.fitxa` i la ciutat a `FitxaTuristica.ciutat`. Este últim és el costat que proporciona el valor de la clau forana `ciutat_id`.
3. Crida `persist(ciutat)` i confirma la transacció. La cascada ha de guardar també la fitxa. Comprova que s'han creat les dues files i que la fitxa apunta a la ciutat nova.
4. En una altra transacció, recupera la ciutat, desvincula la fitxa en els dos sentits i confirma. Amb `orphanRemoval = true`, la fila de la fitxa ha de desaparéixer i la ciutat ha de continuar existint.

Explica per què aplicaries este comportament a una fitxa que depén d'una ciutat. Què passaria si aplicares l'eliminació en cascada a una franquícia compartida?

Consulta el [punt 3.2]({% link 2BDARelacionals/3_2JPA.md %}) quan necessites comprovar on va cada anotació o quin costat és propietari de la relació.
