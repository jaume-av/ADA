---
title: "3.3. Exercici de JPA. Ciutats i franquícies"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 25
---

# 3.3. Exercici de JPA. Ciutats i franquícies

A partir d'una base de dades que ja conté taules i dades, crea les entitats Java i declara amb anotacions JPA com es relacionen. Quan acabes, executa el programa de comprovació que porta el projecte. Esta activitat aplica el [mapatge del punt 3.2]({% link 2BDARelacionals/3_2JPA.md %}).

## 1. Obri el projecte i revisa la base de dades

1. Descarrega i descomprimix el [projecte de Ciutats i Franquícies](hibernate-ciutats.zip). Obri el `pom.xml` en IntelliJ com a projecte Maven amb un JDK 17 o posterior.
2. Executa el `main` de `PracticaCiutats.java` amb el triangle verd. En la configuració d'execució, el directori de treball ha de ser la carpeta on està el `pom.xml`, perquè allí hi ha `provincies.sqlite`.
3. Comprova que apareix `Connexió correcta. Ciutats inicials: 4`. En esta primera execució, el programa també et mostra les entitats que falten.
4. Obri [`provincies-jpa.sql`](provincies-jpa.sql) i localitza les claus primàries, les claus foranes i les restriccions `UNIQUE`. La base que porta el projecte ja està creada amb este script.

| Taula | Dades que conté | On està la relació |
| --- | --- | --- |
| `Pais` | `id`, `nom` | Les províncies guarden la clau del país. |
| `Provincia` | `id`, `nom` | `pais_id` apunta a `Pais.id`. |
| `Ciutat` | `id`, `nom`, `poblacio`, `descripcio`, `imatge` | `provincia_id` apunta a `Provincia.id`. |
| `FitxaTuristica` | `id`, `lema`, `web` | `ciutat_id` apunta a `Ciutat.id` i és únic. |
| `Franquicia` | `id`, `nomfranquicia`, `descripcio` | Es relaciona amb les ciutats a través de les dues taules següents. |
| `CiutatFranquiciaDirecta` | La parella de claus és la clau primària. | `ciutat_id` i `franquicia_id` identifiquen la parella. |
| `CiutatFranquicia` | `id`, `data_obertura`, `estat` | Guarda les dues claus foranes i les dades de cada obertura. |

## 2. Crea i anota les entitats

Crea `Pais.java`, `Provincia.java`, `Ciutat.java`, `FitxaTuristica.java`, `Franquicia.java` i `CiutatFranquicia.java` en el paquet `ada.ciutats`, al costat de `PracticaCiutats.java`. L'enumeració `EstatObertura` i el `main` de comprovació ja estan preparats. La configuració detecta les classes anotades del projecte.

En cada entitat:

- Declara `@Entity`, indica amb `@Table` el nom de la taula i afig un constructor públic o protegit sense paràmetres.
- Usa un camp `Integer id` amb `@Id` i la generació d'identificador que correspon a la clau autogenerada del script.
- Mapa els camps bàsics de la taula. Usa `int` per a `poblacio` i `String` per als textos. En `Franquicia`, el camp Java `nomFranquicia` correspon a la columna `nomfranquicia`. En `CiutatFranquicia`, seguix els tipus de l'apartat de les obertures.
- Indica amb `nullable` i `unique` les restriccions que corresponguen. Per als `UNIQUE` que combinen columnes, aplica `@UniqueConstraint` en `@Table`.
- En `Ciutat`, afig un `String etiqueta` per a una etiqueta auxiliar de l'aplicació. Marca'l amb `@Transient` perquè en la taula no hi ha cap columna per a eixe valor.

### País, província i ciutat. N:1 i 1:N

Una província pertany a un país i una ciutat pertany a una província. Declara els camps `Provincia.pais` i `Ciutat.provincia` amb `@ManyToOne` i `@JoinColumn`. Busca el nom de cada clau forana en l'script i comprova si admet nuls.

Per poder navegar en els dos sentits, afig `Pais.provincies` com a `List<Provincia>` i `Provincia.ciutats` com a `List<Ciutat>`. Usa `@OneToMany` i posa en `mappedBy` el nom del camp Java que té la clau forana mapejada.

### Ciutat i fitxa turística. 1:1

La fitxa sempre pertany a una ciutat. Una ciutat pot tindre una fitxa o cap. Declara `FitxaTuristica.ciutat` amb `@OneToOne` i `@JoinColumn`. Fixa't en les dues restriccions de `ciutat_id` i reflectix-les en el mapatge.

Afig `Ciutat.fitxa` per poder consultar la fitxa des de la ciutat. Declara el costat invers amb `mappedBy`. Amb les dades inicials, València té fitxa i Gandia encara no en té.

### Ciutats i franquícies. N:M amb taula d'unió

`CiutatFranquiciaDirecta` guarda una fila per parella. La fila conté només les dues claus foranes. Mapa-la sense crear una classe per a eixa taula.

- En `Ciutat.franquicies`, declara un `Set<Franquicia>` amb `@ManyToMany` i `@JoinTable`. Identifica quina columna apunta a la ciutat i quina apunta a la franquícia. Usa-les en `joinColumns` i `inverseJoinColumns`, respectivament.
- En `Franquicia.ciutats`, declara un `Set<Ciutat>`. Usa `mappedBy` per indicar quina col·lecció controla la relació.

### Ciutats i franquícies. N:M amb entitat intermèdia

`CiutatFranquicia` guarda, a més de la parella, la data i l'estat de l'obertura. La taula continua sent intermèdia, però ara la mapem com una entitat.

- Declara `CiutatFranquicia.ciutat` i `CiutatFranquicia.franquicia`. Cada camp representa una relació N:1 amb la seua clau forana. L'identificador d'una obertura és el seu `id`. La restricció `UNIQUE` de la parella és independent de l'identificador.
- Declara `obertures` com a `List<CiutatFranquicia>` tant en `Ciutat` com en `Franquicia`. Configura `mappedBy` d'acord amb la referència de cada relació.
- Mapa `dataObertura` amb `@Column(name = "data_obertura")` i tipus `String`. L'script guarda la data en una columna `TEXT` en format `AAAA-MM-DD`. En una base amb una columna de tipus `DATE`, pots usar `LocalDate`.
- Mapa `estat` amb el tipus `EstatObertura` i `@Enumerated(EnumType.STRING)` perquè els valors coincidisquen amb els textos `ACTIVA` i `TANCADA` de la taula.

## 3. Executa les comprovacions

Quan tingues les sis entitats anotades, torna a executar `PracticaCiutats.java`. El programa consulta les dades inicials i comprova els mapatges en els dos sentits. L'activitat acaba quan totes les comprovacions passen amb el `main` que porta el projecte.

| Comprovació | Resultat esperat |
| --- | --- |
| N:1 | Gandia pertany a la província de València. La província pertany a Espanya. |
| 1:N | La província de València té Gandia i València. |
| 1:1 | La fitxa de València té el lema «Una ciutat oberta a la mar». Gandia encara no té fitxa. |
| N:M directa | València té Cafés del Món i Llibres Oberts. Cafés del Món està a Gandia i València. |
| N:M amb entitat | L'obertura 3 correspon a Cafés del Món a Gandia i té l'estat `TANCADA`. |

L'última línia ha de ser `Totes les comprovacions de mapatge han passat.` El programa és de lectura i pots tornar-lo a executar amb les mateixes dades.
