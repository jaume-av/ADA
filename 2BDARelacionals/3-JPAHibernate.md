---
title: "3. Persistència amb JPA i Hibernate"
parent: Persistència en Base de Dades
layout: default
nav_order: 40
has_children: true
---

# 3. Persistència amb JPA i Hibernate

En el [tema de JDBC]({% link 2BDARelacionals/2-JDBC.md %}) preparàvem l'SQL i convertíem les files del `ResultSet` en dades Java. Ara descriurem la correspondència entre objectes i taules amb **JPA**. **Hibernate** és el motor que aplica eixe mapatge en les pràctiques.

- [3.1. Introducció i pràctica guiada]({% link 2BDARelacionals/3.1-IntroduccioHibernate.md %}). Comença ací. Amb un projecte configurat, comprova com Hibernate executa una consulta, una inserció i una actualització.
- [3.2. Entitats i anotacions JPA]({% link 2BDARelacionals/3.2-JPA.md %}). Mapa classes i atributs amb les anotacions bàsiques. Practica-ho amb els [exercicis de JPA]({% link 2BDARelacionals/3.2.1-ExercicisJPA.md %}).
- [3.3. Mapatge de relacions]({% link 2BDARelacionals/3.3-RelacionsJPA.md %}). Mapa les cardinalitats i identifica el costat propietari. Aplica-ho als [exercicis de relacions]({% link 2BDARelacionals/3.3.1-ExercicisRelacionsJPA.md %}).
- [3.4. Mapatge de claus primàries compostes en JPA]({% link 2BDARelacionals/3.4-AmpliacioJPA.md %}). Aprén a mapar una entitat intermèdia quan les dos claus foranes formen la clau primària. Practica amb els [exercicis de claus primàries compostes]({% link 2BDARelacionals/3.4.1-ExercicisAmpliacioJPA.md %}).
- [3.5. Exercici de JPA. Ciutats i franquícies]({% link 2BDARelacionals/3.5-ExerciciCiutatsJPA.md %}). Crea les entitats i comprova els quatre tipus de relació sobre les taules d'una altra base de dades.
- [3.6. Annex. Configuració de Hibernate amb SQLite]({% link 2BDARelacionals/3.6-AnnexHibernate.md %}). Consulta com es prepara el projecte i què significa cada opció de configuració.

## Resum ràpid

### De l'esquema SQL a l'entitat

1. **Localitza la taula.** Posa `@Entity` en la classe i indica el nom SQL amb `@Table(name = "...")`.
2. **Localitza la clau primària.** Posa `@Id` en el camp corresponent. Afig `@GeneratedValue(strategy = GenerationType.IDENTITY)` si la base assigna la clau en inserir, com en la pràctica de SQLite. Si el programa ja coneix la clau, com passa amb el NIF, posa només `@Id`.
3. **Mapa les columnes.** Tria el tipus Java a partir del tipus SQL i comprova quins valors poden ser `NULL`. Si poses `@Id` en un camp, posa també la resta d'anotacions de mapatge en els camps. Inclou el constructor sense paràmetres, públic o protegit.

| Si necessites… | Usa… |
| --- | --- |
| Mapar el camp `nom` a la columna `NomDepartament` | `@Column(name = "NomDepartament")`. |
| Un camp obligatori, únic o amb una longitud declarada | `@Column(nullable = false)`, `@Column(unique = true)` o `@Column(length = 100)`, respectivament. |
| Un import amb huit dígits enters i dos decimals | `BigDecimal` amb `@Column(precision = 10, scale = 2)`. |
| Una parella de columnes única | `@Table(uniqueConstraints = @UniqueConstraint(columnNames = {"pais_id", "nom"}))`. Escriu els noms SQL. |
| Representar una edat desconeguda | `Integer` pot valdre `null`. |
| Representar una data | `LocalDate` per a una columna `DATE`. En el 3.5, `data_obertura` és `TEXT` i es mapa amb `String`. |
| Guardar el nom d'una constant | `@Enumerated(EnumType.STRING)`. Per exemple, guarda `ACTIVA`. Amb `ORDINAL`, es guarda la posició de la constant. |
| Guardar dades binàries o text llarg | `@Lob` amb `byte[]` per a dades binàries (`BLOB`) o amb `String` per a text llarg (`CLOB`). Revisa el tipus de columna del motor. |
| Usar un camp només en Java | `@Transient`. Per exemple, `seleccionat` en un document. |

Si la base ja està creada, comprova les restriccions en l'SQL. Les opcions de les anotacions descriuen el mapatge. En eixa base, són les restriccions `NOT NULL`, `UNIQUE` o `CHECK` les que impedixen guardar dades invàlides.

### De la clau forana a la relació

| Què veus en l'esquema? | En l'entitat propietària | Per navegar en sentit invers |
| --- | --- | --- |
| Clau forana que es pot repetir | `@ManyToOne` amb `@JoinColumn` en la classe del costat N. | `@OneToMany(mappedBy = "...")` en la col·lecció del costat 1. |
| Clau forana amb `UNIQUE` | `@OneToOne` amb `@JoinColumn(unique = true)` en la classe que correspon a la taula de la clau forana. | `@OneToOne(mappedBy = "...")` en l'altra classe. |
| Taula d'unió que guarda només la parella | `@ManyToMany` amb `@JoinTable`. `joinColumns` apunta al propietari i `inverseJoinColumns` a l'altra entitat. | `@ManyToMany(mappedBy = "...")`. |
| Taula d'unió amb dades pròpies, com la data o l'estat d'una matrícula | Crea una entitat intermèdia amb dues referències `@ManyToOne` i els camps de la fila. | Afig una col·lecció `@OneToMany(mappedBy = "...")` a cada entitat si necessites navegar cap a les matrícules. |

- **`name` i `mappedBy`.** En `@JoinColumn(name = "IdDepartament")`, `IdDepartament` és una columna SQL. En `@OneToMany(mappedBy = "departament")`, `departament` és el camp Java de l'altra classe.
- **Relació obligatòria.** Si la clau forana té `NOT NULL`, declara `optional = false` en la relació a un objecte i `nullable = false` en `@JoinColumn`.
- **Costat propietari.** Per traslladar un empleat, actualitza `Empleat.departament`. Si només canvies la col·lecció inversa, la clau forana conserva el valor anterior. Si treballes amb les dues referències en Java, mantín-les coherents.

### Càrrega i eliminació

| Si et pregunten… | Recorda… |
| --- | --- |
| Quan es carrega l'associació? | `LAZY` permet ajornar la càrrega. `EAGER` exigix carregar-la quan es recupera l'entitat. Per defecte, els camps amb `@ManyToOne` i `@OneToOne` són `EAGER`, i les col·leccions són `LAZY`. |
| Què fa una cascada? | Propaga una operació a l'entitat associada. `PERSIST` propaga l'alta, `MERGE` la còpia d'estat a una instància gestionada, `REMOVE` l'eliminació, `REFRESH` la relectura i `DETACH` la desvinculació del context. `ALL` inclou les cinc operacions. |
| Quina diferència hi ha entre `REMOVE` i `orphanRemoval`? | En l'exemple de la fitxa turística, `REMOVE` propaga l'eliminació quan elimines la ciutat. Amb `orphanRemoval = true`, retirar la fitxa d'una ciutat gestionada elimina la fitxa encara que la ciutat es conserve. |

### Claus primàries compostes

- **`@Embeddable`** en la classe `AssignacioId` permet agrupar el NIF de l’empleat i l’identificador del projecte. Els mètodes `equals()` i `hashCode()` utilitzen els dos valors.
- **`@EmbeddedId`** en el camp `Assignacio.id` indica que l’objecte `AssignacioId` conté tota la clau primària.
- **`@MapsId("empleatNif")`** en `Assignacio.empleat` indica que el NIF de l’empleat ompli el camp `empleatNif` de la clau. De la mateixa manera, `@MapsId("projecteId")` en `Assignacio.projecte` indica que el projecte aporta el valor de `projecteId`.

Per comprovar que ho tens clar, torna als [exercicis de JPA]({% link 2BDARelacionals/3.2.1-ExercicisJPA.md %}) i als [exercicis de relacions]({% link 2BDARelacionals/3.3.1-ExercicisRelacionsJPA.md %}). Abans d'escriure les anotacions, indica quina taula correspon a cada classe, on es guarda la clau forana i quin camp Java controla la relació.
