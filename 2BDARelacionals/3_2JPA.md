---
title: "3.2. JPA i mapatge de relacions"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 20
---

# 3.2. JPA i mapatge de relacions

En el [3.1]({% link 2BDARelacionals/3_1IntroduccioHibernate.md %}) hem vist que, en assignar un objecte `Departament` a un `Empleat`, en la base de dades es guarda l'identificador del departament. Ara aprendrem a declarar eixa correspondència per a qualsevol taula o relació.

**JPA** (*Jakarta Persistence*) és l'especificació de Java que definix les anotacions que usem per descriure el **mapatge** entre classes i taules. El mapatge indica quina classe representa cada taula, quin atribut identifica cada fila i com es guarden les relacions. Més avant, amb **Spring Data JPA**, escriurem repositoris per consultar i guardar les entitats. Els repositoris treballaran amb les mateixes classes anotades.

## 1. De la taula a l'entitat

Si volem llegir un departament, necessitem saber: 
* de quina taula ixen les dades
* quina columna identifica la fila i en quin camp Java va cada valor. 

Tota esta   Posem eixa informació en les anotacions de la classe.

### Exemple. Del SQL a la classe Departament

En la base de dades dels exercicis de JDBC, vam crear la taula `Departaments` amb este script:

```sql
CREATE TABLE Departaments (
    IdDepartament INTEGER PRIMARY KEY AUTOINCREMENT,
    NomDepartament VARCHAR(100) NOT NULL,
    Responsable VARCHAR(100)
);
```

La classe Java declara la correspondència amb eixa taula. Les anotacions de l’exemple s’importen de `jakarta.persistence`.

```java
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "Departaments")
public class Departament {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IdDepartament")
    private Integer id;

    @Column(name = "NomDepartament", nullable = false, length = 100)
    private String nom;

    @Column(name = "Responsable", length = 100)
    private String responsable;

    protected Departament() {
    }

    public String getNom() {
        return nom;
    }
}
```

* `@Entity` marca la classe com a entitat i `@Table` indica quina taula representa. 
* `@Id` assenyala l’atribut que correspon a la clau primària. En `Departament`, la base genera l’identificador quan inserix la fila, tal com declara `@GeneratedValue(strategy = GenerationType.IDENTITY)`. 
* En `Empleat`, el NIF ja té un valor que li donem en crear l’objecte. Per això porta `@Id` sense `@GeneratedValue`.

Amb `@Column(name = "NomDepartament")` relacionem el camp Java `nom` amb una columna que té un nom diferent. 
`nullable = false` declara que el nom és obligatori, mentre que `responsable` pot ser nul. 
En SQLite, `VARCHAR(100)` per si sol no limita el text a 100 caràcters. Si cal imposar eixe límit, valida'l en l'aplicació o posa una restricció `CHECK` en l'esquema.

### Anotacions per a classes i atributs

| Anotació | Per a què servix |
| --- | --- |
| `@Entity` | Declara que la classe es pot gestionar amb JPA. |
| `@Table(name = "...")` | Indica la taula. Si omets l’anotació, JPA pren per defecte el nom de l’entitat, que habitualment és el nom de la classe. |
| `@Id` | Identifica la clau primària. |
| `@GeneratedValue` | Delega la generació d'un identificador. Amb `IDENTITY` l'identificador es genera en inserir la fila. Cal que la base de dades i el dialecte ho admeten. |
| `@Column` | Configura el nom de la columna i propietats com `nullable`, `unique`, `length`, `precision` i `scale`. |
| `@Transient` | Indica que JPA ignora este atribut quan guarda o recupera l'entitat. L'atribut es pot usar en Java sense ocupar cap columna. Per exemple, `Document.seleccionat` recorda una selecció en pantalla i eixe valor només es manté en memòria. |
| `@Enumerated(EnumType.STRING)` | Mapa un atribut de tipus `enum` pel nom de les seues constants. Per exemple, JPA guarda `EstatObertura.ACTIVA` com a `ACTIVA` i recupera la constant corresponent quan llig eixe text. Amb `STRING`, el valor es basa en el nom de la constant i es manté si canvies l'orde de l'enumeració. Si canvies el nom d'una constant, cal revisar les dades guardades. |
| `@Lob` | Indica que JPA ha de tractar l'atribut com un objecte gran. Un `byte[]` amb `@Lob` es tracta com a `BLOB` (dades binàries, com els bytes d'un document). Un `String` amb `@Lob` es tracta com a `CLOB` (text llarg). El tipus concret de la columna depén del motor i del proveïdor JPA. |

Com que hem posat `@Id` sobre el camp, JPA accedix als camps de la classe. Per això, en els exemples posem també la resta d'anotacions sobre els camps. JPA necessita un constructor públic o protegit sense paràmetres per crear l'objecte quan llig una fila. El nostre codi pot usar altres constructors i els mètodes que ens interessen.

Les anotacions han de correspondre a les restriccions de l'esquema. Amb la configuració de la pràctica, `unique = true` descriu la restricció i l'script és qui l'aplica quan crea la taula. Per declarar en el mapatge que **una combinació** de columnes és única, usa `@UniqueConstraint` dins de `@Table(uniqueConstraints = ...)`. Per exemple, dos províncies de països diferents poden tindre el mateix nom encara que la parella `(pais_id, nom)` siga única.

Quan una columna admet `NULL`, usa un tipus que puga representar-lo. Per exemple, `Integer` pot valdre `null`, mentre que `int` sempre té un valor numèric.

En altres projectes trobaràs estratègies de generació diferents. La tria depén del tipus de clau, del proveïdor i de la base de dades.

| Estratègia | Com s'obté la clau |
| --- | --- |
| `IDENTITY` | La base de dades genera la clau en inserir. En la pràctica usem l'`INTEGER PRIMARY KEY AUTOINCREMENT` de SQLite. |
| `SEQUENCE` | El proveïdor obté valors d'una seqüència SQL, si la base de dades en té. |
| `TABLE` | El proveïdor manté els valors del generador en una taula. |
| `UUID` | El proveïdor genera un identificador UUID, per a un atribut de tipus `UUID` o `String`. |
| `AUTO` | El proveïdor tria l'estratègia segons el tipus de clau i el suport disponible. |

## 2. Mapatge de relacions

En el guiat podíem navegar d'un empleat al seu departament. Ara volem també poder preguntar a un departament quins empleats té. La clau forana continua en `Empleats`. El que afegim en Java és una segona manera de navegar per la mateixa relació.

La **cardinalitat** indica quants objectes poden estar associats a cada costat. La **direcció** indica des d'on hi podem navegar en Java. Per exemple, `empleat.getDepartament()` permet anar de l'empleat al departament. Si també afegim una col·lecció d'empleats a `Departament`, la relació és bidireccional.

Abans d'anotar una relació, busca en l'esquema la clau forana i comprova si admet nuls, si és única i si està en una taula intermèdia. Eixes dades et permeten triar l'anotació i saber en quina classe va. Els exemples d'acreditacions, projectes i assignacions mostren esquemes nous i cada variant es considera per separat.

### N:1 i 1:N. Empleats i departaments

Molts empleats poden pertànyer al mateix departament. La clau forana està en la taula `Empleats`. L'atribut següent és suficient si només necessitem anar de l'empleat al seu departament.

```java
// En Empleat
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "IdDepartament")
private Departament departament;
```

Com que `IdDepartament` admet `NULL`, l'empleat pot estar sense departament. Si la relació fora obligatòria, declararíem `optional = false` en `@ManyToOne`, `nullable = false` en `@JoinColumn` i una restricció `NOT NULL` en SQLite.

Per poder anar també del departament als seus empleats, mantenim el camp anterior i afegim una col·lecció. Com que la clau forana es guarda a `Empleats`, és `Empleat.departament` qui controla què es guarda. L'anomenem **costat propietari**. En el costat invers, `mappedBy = "departament"` apunta al **nom de l'atribut Java** propietari.

```java
// En Departament
@OneToMany(mappedBy = "departament")
private List<Empleat> empleats = new ArrayList<>();
```

Quan assignes un empleat a un departament, actualitza `empleat.departament` i la col·lecció `empleats`. Si l'empleat canvia de departament, trau-lo també de la col·lecció de l'anterior. Afegir-lo només a la col·lecció inversa deixa la clau forana sense el canvi.

Si el programa només necessitara navegar de departament a empleats, també podríem declarar `@OneToMany` unidireccional. Per defecte usa una taula d'unió. Amb `@JoinColumn(name = "IdDepartament")` sobre la col·lecció, reutilitza la clau forana d'`Empleats`. Esta variant substituïx els dos camps anteriors.

### 1:1. Empleat i acreditació

Suposem que cada empleat pot tindre una acreditació i que cada acreditació correspon a un empleat. En `Acreditacions`, la columna `EmpleatNIF` és una clau forana amb restriccions `UNIQUE` i `NOT NULL`. La restricció `UNIQUE` impedix que dues acreditacions apunten al mateix empleat.

```sql
CREATE TABLE Acreditacions (
    IdAcreditacio INTEGER PRIMARY KEY,
    EmpleatNIF VARCHAR(9) NOT NULL UNIQUE REFERENCES Empleats(NIF)
);
```

En la classe `Acreditacio`, `@Id` correspon a `IdAcreditacio`. El camp següent representa la clau forana `EmpleatNIF`.

```java
// En Acreditacio, que conté la clau forana
@OneToOne(optional = false)
@JoinColumn(name = "EmpleatNIF", unique = true, nullable = false)
private Empleat empleat;
```

Si també necessitem consultar l'acreditació des de l'empleat, afegim el costat invers.

```java
// En Empleat
@OneToOne(mappedBy = "empleat")
private Acreditacio acreditacio;
```

### N:M amb taula d'unió. Empleats i projectes

Un empleat pot participar en diversos projectes i un projecte pot tindre diversos empleats. La taula `EmpleatsProjectes` té dues claus foranes, `EmpleatNIF` i `IdProjecte`. Una clau primària composta per les dues columnes impedix duplicar una participació.

```sql
CREATE TABLE EmpleatsProjectes (
    EmpleatNIF VARCHAR(9) NOT NULL REFERENCES Empleats(NIF),
    IdProjecte INTEGER NOT NULL REFERENCES Projectes(IdProjecte),
    PRIMARY KEY (EmpleatNIF, IdProjecte)
);
```

**Unidireccional.** Des de l'empleat volem veure els seus projectes. Declarem la col·lecció en `Empleat`.

```java
@ManyToMany
@JoinTable(
    name = "EmpleatsProjectes",
    joinColumns = @JoinColumn(name = "EmpleatNIF"),
    inverseJoinColumns = @JoinColumn(name = "IdProjecte")
)
private Set<Projecte> projectes = new HashSet<>();
```

`joinColumns` identifica la clau forana cap a l'entitat propietària, `Empleat`. `inverseJoinColumns` identifica la clau forana cap a `Projecte`. Si l'única navegació que ens interessa és la inversa, podem declarar el mapatge només en `Projecte` i intercanviar el paper de les dues columnes.

**Bidireccional.** Mantenim el mapatge anterior i afegim una col·lecció en `Projecte` per veure els seus empleats.

```java
@ManyToMany(mappedBy = "projectes")
private Set<Empleat> empleats = new HashSet<>();
```

En afegir una participació, actualitza la col·lecció propietària `Empleat.projectes` i mantín també `Projecte.empleats` al dia. En retirar-la de la col·lecció propietària, JPA elimina el vincle de la taula d'unió.

En les dues direccions, la relació continua guardant-se en una única taula d'unió. Eixa taula només identifica les parelles, així que podem mapar-la amb `@JoinTable` sense crear una classe per a la fila d'unió.

### N:M amb entitat intermèdia. Assignacions

Si també volem guardar les **hores** de cada empleat en cada projecte, la fila d'unió té informació pròpia. La representem amb una entitat `Assignacio` i dues relacions N:1.

```sql
CREATE TABLE Assignacions (
    IdAssignacio INTEGER PRIMARY KEY,
    EmpleatNIF VARCHAR(9) NOT NULL REFERENCES Empleats(NIF),
    IdProjecte INTEGER NOT NULL REFERENCES Projectes(IdProjecte),
    Hores INTEGER NOT NULL,
    UNIQUE (EmpleatNIF, IdProjecte)
);
```

```java
@Entity
@Table(name = "Assignacions", uniqueConstraints =
    @UniqueConstraint(columnNames = {"EmpleatNIF", "IdProjecte"}))
public class Assignacio {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IdAssignacio")
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "EmpleatNIF", nullable = false)
    private Empleat empleat;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "IdProjecte", nullable = false)
    private Projecte projecte;

    @Column(name = "Hores", nullable = false)
    private int hores;

    protected Assignacio() {
    }

    public Assignacio(Empleat empleat, Projecte projecte, int hores) {
        this.empleat = empleat;
        this.projecte = projecte;
        this.hores = hores;
    }
}
```

En este esquema, `IdAssignacio` identifica la fila i `UNIQUE (EmpleatNIF, IdProjecte)` impedix que una parella es repetisca. Si necessites navegar des de les entitats originals, afig `@OneToMany(mappedBy = "empleat")` en `Empleat` i `@OneToMany(mappedBy = "projecte")` en `Projecte`, cadascuna sobre la seua col·lecció d'assignacions.

### Taula de consulta

| Relació | On van les anotacions | On es guarda el vincle | Quin costat modifiquem |
| --- | --- | --- | --- |
| 1:1 amb clau forana única | `@OneToOne` en l'entitat amb `@JoinColumn`. Si és bidireccional, l'altre costat porta `mappedBy`. | En una clau forana amb `UNIQUE`. | La referència de l'entitat que té la clau forana. |
| N:1 | `@ManyToOne` i `@JoinColumn` en l'entitat del costat N. | En la taula del costat N. | La referència del costat N. |
| 1:N bidireccional | `@OneToMany(mappedBy = "...")` en la col·lecció del costat 1 i `@ManyToOne` en el costat N. | En la taula del costat N. | La referència del costat N i, per coherència en Java, la col·lecció. |
| N:M directa | `@ManyToMany` i `@JoinTable` en la col·lecció propietària. Si és bidireccional, l'altra col·lecció porta `mappedBy`. | En una taula d'unió amb dues claus foranes. | La col·lecció propietària i, si existix, la inversa. |
| N:M amb dades pròpies | Dues relacions `@ManyToOne` en l'entitat intermèdia. | En la taula de l'entitat intermèdia. | L'entitat intermèdia i, si existixen, les col·leccions inverses. |

### Col·leccions, càrrega i operacions en cascada

- **Col·leccions.** Un `Set` evita elements duplicats segons la igualtat dels objectes Java. En la base, usa una clau primària o una restricció `UNIQUE` per garantir que una parella no es repetix. Una `List` per si sola no conserva l'ordre després de tornar a llegir la relació. Usa `@OrderBy` per ordenar per un atribut o `@OrderColumn` si necessites guardar la posició de cada element.

- **Càrrega.** Amb `EAGER`, JPA ha de carregar l'associació quan recupera l'entitat. Amb `LAZY`, pot ajornar-la fins que hi accedim. Per defecte, les relacions a un sol objecte (`@ManyToOne`, `@OneToOne`) són `EAGER` i les col·leccions (`@OneToMany`, `@ManyToMany`) són `LAZY`. Si la relació encara està pendent de carregar, accedix-hi abans de tancar el context de persistència que la va recuperar.
- **Cascada.** Indica quines operacions es propaguen de l'entitat a les entitats associades. `PERSIST` propaga l'alta, `MERGE` la còpia de l'estat a una instància gestionada i `REMOVE` l'eliminació. `ALL` les inclou totes, també `REFRESH` (tornar a llegir l'estat de la base) i `DETACH` (deixar de gestionar l'objecte). Per defecte, no es propaga cap operació.
- **Eliminació de dependents.** `orphanRemoval = true` en 1:1 o 1:N elimina la fila dependent quan la desvincules. Per exemple, retirar la fitxa d'una ciutat pot significar eliminar-la. En una N:M amb franquícies compartides, retirar una franquícia d'una ciutat ha d'eliminar la fila d'unió. Una cascada d'eliminació arriscaria les dades que compartixen altres ciutats.

### Què reutilitzarem amb Spring Data JPA?

Les anotacions descriuen les mateixes entitats tant en un projecte Java com en un projecte Spring. Amb Spring Data JPA, un repositori s'encarregarà d'operacions com buscar una entitat per identificador o guardar-la. La classe, la clau primària i el mapatge de les relacions continuaran definits en l'entitat.

Si en passar de SQLite a PostgreSQL conservem les taules, les columnes i les claus, gran part del mapatge es pot reutilitzar. Cal adaptar el script i revisar els tipus de columna i la generació d'identificadors. Per exemple, `BigDecimal` amb `@Column(precision = 10, scale = 2)` correspon a un import decimal. PostgreSQL aplica la precisió i l'escala amb `NUMERIC(10,2)`. En SQLite, declarar eixe tipus no imposa els límits per si sol.

En [Ciutats i franquícies]({% link 2BDARelacionals/3_3ExerciciCiutatsJPA.md %}) partiràs d'un esquema ja creat per aplicar estos mapatges.

[Especificació de Jakarta Persistence 3.1](https://jakarta.ee/specifications/persistence/3.1/jakarta-persistence-spec-3.1.html)

## Exercicis de mapatge

Resol estos exercicis abans de començar la pràctica de Ciutats i Franquícies. En els exercicis de codi, entrega les classes o els camps anotats que es demanen. Usa `Long` per als identificadors i inclou un constructor públic o protegit sense paràmetres en cada entitat que crees.

### 1. Anotacions d'una entitat

Llig este fragment de la classe `Producte`.

```java
@Entity
@Table(name = "productes")
public class Producte {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 150)
    private String nom;

    @Column(unique = true)
    private String codi;
}
```

Explica què indica cadascuna de les cinc anotacions. Si la taula `productes` ja està creada, indica quina columna ha de ser la clau primària, qui li ha de donar valor en inserir un producte i quines restriccions ha de tindre l'esquema per a `nom` i `codi`.

### 2. Camps i identificadors d'un alumne

Crea l'entitat `Alumne` per a la taula `ALUMNE`, amb les columnes `id`, `nom`, `cognoms` i `edat`. La base de dades genera l'identificador quan inserix la fila. El nom és obligatori i l'edat pot ser `NULL`. Tria un tipus Java que permeta representar una edat desconeguda.

### 3. Camps persistents i auxiliars d'un document

Crea l'entitat `Document` per a la taula `ARXIUS_DIGITALS`. La clau primària és `id` i el programa li assigna el valor. Mapa la columna obligatòria `titol` amb l'atribut `nom` i la columna `dades_bin`, de tipus `BLOB`, amb l'atribut `contingut`. Declara `contingut` com a `byte[]` amb `@Lob`. Afig un camp `seleccionat` de tipus `boolean` amb `@Transient` per recordar si l'usuari ha seleccionat el document en pantalla. Explica què es guarda en la taula quan canvia cada un d'eixos dos camps.

### 4. Precisió i escala d'un preu

Indica la definició SQL equivalent de la columna `preu` en PostgreSQL. Explica què representen els valors `10` i `2`.

```java
@Column(name = "preu", precision = 10, scale = 2, nullable = false)
private BigDecimal preu;
```

### 5. Relació entre departaments i empleats

Crea les entitats `Departament` i `Empleat` a partir d'este esquema. Els identificadors són assignats pel programa.

```text
DEPARTAMENT(id PK, nom)
EMPLEAT(id PK, nom, departament_id NOT NULL FK → DEPARTAMENT.id)
```

- Des de l'empleat s'ha de poder consultar el seu departament. Des del departament s'han de poder consultar els seus empleats. Indica quina anotació va en cada costat i quin atribut determina el valor de la clau forana.
- La col·lecció d'empleats ha de ser `LAZY`. Explica què pot ajornar JPA quan el programa consulta un departament i què exigiria `EAGER`.
- En este exercici, eliminar un departament amb JPA ha d'eliminar els seus empleats. Configura la cascada perquè es propague l'eliminació. Explica què passaria amb `CascadeType.MERGE` i quines operacions addicionals es propagarien amb `CascadeType.ALL`.

### 6. Relació entre un usuari i el seu perfil

Crea les entitats `Usuari` i `Perfil` a partir de l'esquema següent. Els identificadors són assignats pel programa.

```text
COMPTES_USUARI(id PK, nom, correu_electronic UNIQUE)
PERFIL(id PK, biografia, usuari_id NOT NULL UNIQUE FK → COMPTES_USUARI.id)
```

En `Usuari`, mapa la columna `correu_electronic` amb l'atribut `correu`. Cada perfil pertany a un usuari i un usuari pot tindre un perfil o cap. Mapa la relació en els dos sentits. Indica quin camp porta `@JoinColumn` i quina restricció SQL impedix que un usuari tinga més d'un perfil.

### 7. Matrícules amb taula d'unió

Cada alumne es pot matricular en diversos cursos i cada curs pot tindre diversos alumnes. Partix de l'entitat `Alumne` de l'exercici 2 i crea l'entitat `Curs` per a `CURS(id PK, nom)`, amb un `id` assignat pel programa. La taula d'unió és esta.

```text
ALUMNE_CURS(alumne_id FK → ALUMNE.id, curs_id FK → CURS.id)
PRIMARY KEY (alumne_id, curs_id)
```

Declara `Alumne.cursos` com a col·lecció propietària i afig la col·lecció inversa en `Curs`. Usa `@ManyToMany` en els dos sentits. Indica quina de les dues claus foranes va en `joinColumns` i quina en `inverseJoinColumns` dins de `@JoinTable`. Escriu el nom del camp propietari en `mappedBy`.

### 8. Matrícules amb entitat pròpia

En una altra versió del mateix model, la taula d'unió ha de guardar també la data de cada matrícula. Es farà servir esta taula en lloc d'`ALUMNE_CURS`.

```text
MATRICULA(id PK, alumne_id NOT NULL FK → ALUMNE.id,
          curs_id NOT NULL FK → CURS.id, data_matricula DATE NOT NULL)
UNIQUE (alumne_id, curs_id)
```

Crea l'entitat `Matricula`. La base de dades genera l'`id`. Mapa la columna `data_matricula` amb el camp `dataMatricula` de tipus `LocalDate` (de `java.time`). Mapa les referències a l'alumne i al curs. Substituïx les col·leccions de l'exercici anterior per col·leccions de matrícules. Dibuixa un esquema amb les tres entitats i indica les cardinalitats. Explica per què ara la data és un atribut de `Matricula` i què faltaria si només mantingueres la col·lecció de cursos de l'exercici anterior.

### 9. Relacions encadenades entre clients, comandes i línies

Crea les entitats `Client`, `Comanda` i `Linia` a partir de l'esquema següent. Els identificadors són assignats pel programa.

```text
CLIENT(id PK, nom)
COMANDES_CLIENT(id PK, data_comanda DATE NOT NULL, client_id NOT NULL FK → CLIENT.id)
LINIA(id PK, producte, quantitat INTEGER NOT NULL,
      comanda_id NOT NULL FK → COMANDES_CLIENT.id)
```

Mapa les dues relacions en els dos sentits. Cada comanda pertany a un client i cada línia pertany a una comanda. Des d'un client s'han de poder consultar les seues comandes i, des d'una comanda, les seues línies. En `Comanda`, mapa la columna `data_comanda` amb l'atribut `data` de tipus `LocalDate`. Indica quins camps són propietaris de les dues relacions i en quina taula està cada clau forana.

## 3. Ampliació. Claus primàries compartides i compostes

Estos dos exemples amplien el mapatge bàsic. Per a la pràctica de Ciutats i Franquícies, aplica els apartats 1 i 2. La fitxa turística i l'entitat intermèdia de les obertures tenen un identificador propi.

### Acreditació amb clau primària compartida

Si l'acreditació s'identifica amb el mateix NIF que l'empleat, la taula es pot crear així.

```sql
CREATE TABLE Acreditacions (
    EmpleatNIF VARCHAR(9) NOT NULL PRIMARY KEY REFERENCES Empleats(NIF)
);
```

`EmpleatNIF` fa dos papers. Com a clau primària, identifica l'acreditació i impedix que hi haja dues files amb el mateix NIF. Com a clau forana, exigix que eixe NIF corresponga a un empleat.

En `Acreditacio`, substituïm l'identificador anterior pel camp `nif`. Sobre la relació `empleat`, afegim `@MapsId` (de `jakarta.persistence`) perquè JPA prenga el NIF de l'empleat associat i l'use com a identificador de l'acreditació.

```java
// En Acreditacio
@Id
@Column(name = "EmpleatNIF")
private String nif;

@MapsId
@OneToOne(optional = false)
@JoinColumn(name = "EmpleatNIF")
private Empleat empleat;
```

Per exemple, si assignem a `empleat` l'objecte que té el NIF `333333333`, eixe és el valor que JPA usa en `Acreditacio.nif` i guarda en `Acreditacions.EmpleatNIF`. Ací `@MapsId` es posa sense paràmetres perquè la relació aporta **tot** l'identificador.

### Entitat intermèdia amb clau composta

En el mapatge bàsic d'`Assignacio`, cada fila té un identificador propi, `IdAssignacio`. Si només hi pot haver una assignació per parella, també podem usar `EmpleatNIF` i `IdProjecte` com a clau primària. Esta variant usa el següent esquema per a la taula intermèdia.

```sql
CREATE TABLE Assignacions (
    EmpleatNIF VARCHAR(9) NOT NULL REFERENCES Empleats(NIF),
    IdProjecte INTEGER NOT NULL REFERENCES Projectes(IdProjecte),
    Hores INTEGER NOT NULL,
    PRIMARY KEY (EmpleatNIF, IdProjecte)
);
```

Cada columna de la clau continua sent una clau forana. Per exemple, una fila amb `EmpleatNIF = '333333333'`, `IdProjecte = 7` i `Hores = 12` indica que eixe empleat treballa 12 hores en el projecte 7. El mateix empleat pot participar en el projecte 8 i el projecte 7 pot tindre altres empleats. La parella `('333333333', 7)` només pot aparéixer una vegada.

**Primer, definim la classe que representa la clau**

En Java, una instància d'`AssignacioId` agrupa eixos dos valors. `@Embeddable` indica que JPA pot integrar els camps d'esta classe dins d'una entitat. En este cas, els seus dos camps es mapen a les columnes de la taula `Assignacions`. JPA 3.1 exigix que la classe de la clau composta implemente `Serializable`, la interfície de Java que permet representar l'objecte com una seqüència de bytes, i que tinga un constructor públic sense paràmetres.

Quan JPA compara dues claus, li interessa saber si identifiquen la mateixa fila. Per a fer eixa comparació, redefinim dos mètodes que la classe hereta d'`Object`.

- `equals()` comprova si coincidixen el NIF i l'identificador del projecte. `instanceof AssignacioId clau` comprova el tipus de l'objecte rebut i, si coincidix, permet usar-lo amb la variable `clau`. `Objects.equals()` compara dos valors i admet que algun siga `null`.
- `hashCode()` calcula un enter a partir dels dos valors. Dues claus iguals segons `equals()` han de donar el mateix enter.

`@Override` és una anotació de Java. Indica al compilador que el mètode redefinix un mètode heretat i li permet detectar un error si, per exemple, hem escrit malament el nom.

```java
import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;

import java.io.Serializable;
import java.util.Objects;

@Embeddable
public class AssignacioId implements Serializable {
    @Column(name = "EmpleatNIF")
    private String empleatNif;

    @Column(name = "IdProjecte")
    private Integer projecteId;

    public AssignacioId() {
    }

    @Override
    public boolean equals(Object altre) {
        if (altre instanceof AssignacioId clau) {
            return Objects.equals(empleatNif, clau.empleatNif)
                && Objects.equals(projecteId, clau.projecteId);
        }
        return false;
    }

    @Override
    public int hashCode() {
        return Objects.hash(empleatNif, projecteId);
    }
}
```

**Després, usem la clau en l'entitat intermèdia**

`@EmbeddedId` indica que el camp `id` conté **tota la clau primària** de l'assignació. Els valors els aporten els objectes que assignem a les dues relacions N:1. En cada relació, `@MapsId` indica en quin atribut Java d'`AssignacioId` va el valor. `@JoinColumn` indica on es guarda en SQL.

| Referència en `Assignacio` | On va el seu identificador dins d'`AssignacioId` | Columna en `Assignacions` |
| --- | --- | --- |
| `empleat` | `empleatNif` | `EmpleatNIF` |
| `projecte` | `projecteId` | `IdProjecte` |

Amb `new AssignacioId()` creem l'objecte que contindrà la clau. Els seus dos camps comencen buits. En el constructor d'`Assignacio` assignem l'empleat i el projecte. Quan guardem l'assignació, JPA agafa els identificadors de les dues entitats associades i ompli els camps de l'`id`. Per a la fila de l'exemple, l'empleat aporta `"333333333"` i el projecte aporta `7`. Les hores continuen sent un atribut de l'assignació.

```java
import jakarta.persistence.Column;
import jakarta.persistence.EmbeddedId;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.MapsId;
import jakarta.persistence.Table;

@Entity
@Table(name = "Assignacions")
public class Assignacio {
    @EmbeddedId
    private AssignacioId id = new AssignacioId();

    @MapsId("empleatNif")
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "EmpleatNIF", nullable = false)
    private Empleat empleat;

    @MapsId("projecteId")
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "IdProjecte", nullable = false)
    private Projecte projecte;

    @Column(name = "Hores", nullable = false)
    private int hores;

    protected Assignacio() {
    }

    public Assignacio(Empleat empleat, Projecte projecte, int hores) {
        this.empleat = empleat;
        this.projecte = projecte;
        this.hores = hores;
    }
}
```

### Exercici d'ampliació. Usuaris i rols amb clau composta

Un usuari pot tindre diversos rols i un rol es pot assignar a diversos usuaris. La parella d'identificadors és la clau primària de la taula intermèdia.

```text
USUARI(id PK, nom, email UNIQUE)
ROL(id PK, nom UNIQUE)
USUARI_ROL(usuari_id NOT NULL FK → USUARI.id, rol_id NOT NULL FK → ROL.id)
PRIMARY KEY (usuari_id, rol_id)
```

Crea `Usuari`, `Rol` i `UsuariRol`. Els identificadors d'usuari i de rol els assigna el programa. Reflectix les restriccions `UNIQUE` de l'esquema. Mapa `UsuariRol` amb dues relacions `@ManyToOne` i representa la seua clau amb `@Embeddable` i `@EmbeddedId`. Usa `@MapsId` per indicar quina part de la clau aporta cada relació. Inclou `equals()` i `hashCode()` en la classe de la clau.
