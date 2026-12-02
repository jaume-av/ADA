---
title: "3.2. JPA i mapatge de relacions"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 20
---

# 3.2. JPA i mapatge de relacions

En el [3.1]({% link 2BDARelacionals/3_1IntroduccioHibernate.md %}) hem consultat Jaume Valls, hem donat d'alta Pepe Aragó i li hem canviat el departament. Ara explicarem les regles de **JPA** que hi ha darrere d'eixes operacions. Podràs aplicar-les quan canvies les taules, el motor de base de dades o el proveïdor de JPA, sempre que el nou entorn admeta el mapatge.

## 1. De la taula a l'entitat

Si volem llegir un departament, necessitem saber de quina taula ixen les dades, quina columna identifica la fila i en quin camp Java va cada valor. Posem eixa informació en les anotacions de la classe.

### Exemple. Del SQL a la classe Departament

En la base de dades dels exercicis de JDBC, la taula es va crear així:

```sql
CREATE TABLE Departaments (
    IdDepartament INTEGER PRIMARY KEY AUTOINCREMENT,
    NomDepartament VARCHAR(100) NOT NULL,
    Responsable VARCHAR(100)
);
```

La classe Java declara la correspondència amb eixa taula.

```java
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

`@Table` indica de quina taula ixen les files. `@Id` identifica cada departament, i `@GeneratedValue` indica que SQLite genera la clau quan s'inserix la fila. En `Empleat`, el NIF també porta `@Id`, i li donem valor en el constructor abans de cridar `persist()`.

Amb `@Column(name = "NomDepartament")` relacionem el camp Java `nom` amb una columna que té un nom diferent. `nullable = false` declara que el nom és obligatori, mentre que `responsable` pot ser nul. En SQLite, `VARCHAR(100)` per si sol no limita el text a 100 caràcters. Si cal imposar eixe límit, valida'l en l'aplicació o posa una restricció `CHECK` en l'esquema.

### Anotacions de consulta

| Anotació | Per a què servix |
| --- | --- |
| `@Entity` | Declara una entitat. Per defecte, JPQL usa el nom de la classe. |
| `@Table(name = "...")` | Indica la taula. |
| `@Id` | Identifica la clau primària. |
| `@GeneratedValue` | Delega la generació d'un identificador. Amb `IDENTITY` l'identificador es genera en inserir la fila. Cal que la base de dades i el dialecte ho admeten. |
| `@Column` | Configura el mapatge d'un camp a una columna, per exemple, el nom, la longitud o si admet nuls. |
| `@Transient` | Exclou un atribut Java del mapatge, per exemple, un valor calculat. |
| `@Lob` | Indica que el valor s'ha de mapar com a objecte gran, per exemple, un document en un camp `byte[]`. |

Una entitat ha de tindre un constructor públic o protegit sense paràmetres. Pot tindre, a més, constructors amb paràmetres que use el nostre codi. Amb una columna que admet `NULL`, utilitza un tipus com `Double` o `Integer` si necessites representar eixe valor en Java. Les restriccions de les anotacions descriuen el mapatge. En una base ja creada, cal comprovar també les restriccions reals de l'esquema.

En altres projectes trobaràs estratègies de generació diferents. La tria depén del tipus de clau, del proveïdor i de la base de dades.

| Estratègia | Com s'obté la clau |
| --- | --- |
| `IDENTITY` | La base de dades genera la clau en inserir. En la pràctica usem l'`INTEGER PRIMARY KEY AUTOINCREMENT` de SQLite. |
| `SEQUENCE` | El proveïdor obté valors d'una seqüència SQL, si la base de dades en té. |
| `TABLE` | El proveïdor manté els valors del generador en una taula. |
| `UUID` | El proveïdor genera un identificador UUID, per a un atribut de tipus `UUID` o `String`. |
| `AUTO` | El proveïdor tria l'estratègia segons el tipus de clau i el suport disponible. |

## 2. Operacions i estats d'una entitat

En la pràctica, `new Empleat(...)` crea Pepe en memòria. La crida `persist()` l'incorpora a l'`EntityManager`. En canvi, quan recuperes Pepe amb `find()`, l'objecte que reps ja està sota el control del gestor. Això explica per què en l'alta demanem que es guarde l'objecte nou i en el trasllat només canviem el departament i confirmem la transacció.

### L'efecte de tancar l'EntityManager

Prova este cas en una còpia del projecte **després de deixar Pepe en Recursos Humans**. Usa la fàbrica `emf` dins del `try` del `main`, després de cridar `canviaDepartament(emf, nifPepe);`. La variable `nifPepe` és la que ja has declarat en el guiat. Llegirem l'empleat i Desenvolupament amb un gestor. Una vegada tancat, canviarem la referència de l'objecte que hem recuperat.

```java
Empleat empleat;
Departament desenvolupament;
try (EntityManager em = emf.createEntityManager()) {
    empleat = em.find(Empleat.class, nifPepe);
    desenvolupament = em.find(Departament.class, 2);
}

empleat.setDepartament(desenvolupament);
mostraEmpleat(emf, nifPepe);
```

La primera variable continua existint després del `try`. Amb el setter, en memòria li hem assignat Desenvolupament. Però `mostraEmpleat()` obri un gestor nou i torna a llegir Pepe de SQLite. En la consola continuarà apareixent `Pepe treballa a Recursos Humans`. La clau forana continua valent `1`.

Mentre el primer gestor estava obert, l'empleat era una entitat **gestionada**. En tancar-lo, l'objecte es va quedar **desvinculat**. Per guardar el canvi, pots recuperar Pepe dins d'una transacció nova i assignar el departament a la instància que acaba de retornar `find()`.

### Recuperar els canvis d'un objecte desvinculat amb `merge()`

També pots demanar a JPA que copie l'estat de l'objecte desvinculat a una instància gestionada. Afig este bloc després de l'exemple anterior, dins del mateix `try` del `main`. La variable `empleat` és el Pepe que hem modificat fora del gestor. En memòria està en Desenvolupament, però en SQLite encara està en Recursos Humans.

```java
try (EntityManager em = emf.createEntityManager()) {
    EntityTransaction tx = em.getTransaction();
    tx.begin();
    try {
        Empleat gestionat = em.merge(empleat);
        System.out.println(em.contains(empleat));   // false
        System.out.println(em.contains(gestionat)); // true
        tx.commit();
    } catch (RuntimeException error) {
        if (tx.isActive()) {
            tx.rollback();
        }
        throw error;
    }
}

mostraEmpleat(emf, nifPepe);
```

`contains()` comprova si el gestor actual fa el seguiment de l'objecte. El primer resultat és `false` perquè `empleat` continua desvinculat. El segon és `true` perquè `merge()` ha copiat els valors i ens ha retornat la instància gestionada. Si vols fer-li un altre canvi en la mateixa transacció, fes-lo sobre `gestionat`. En obrir un gestor nou amb `mostraEmpleat()`, veuràs `Pepe treballa a Desenvolupament`.

### Eliminació d'una entitat amb `remove()`

En una còpia del projecte, després d'haver donat d'alta Pepe, prova què passa si elimines eixa fila. Afig el bloc al final del `try` del `main`. El mateix gestor que busca l'empleat amb `find()` el marca per eliminar amb `remove()`. Això assegura que l'objecte que rep `remove()` està gestionat.

```java
try (EntityManager em = emf.createEntityManager()) {
    EntityTransaction tx = em.getTransaction();
    tx.begin();
    try {
        Empleat pepe = em.find(Empleat.class, nifPepe);
        if (pepe != null) {
            em.remove(pepe);
        }
        tx.commit();
    } catch (RuntimeException error) {
        if (tx.isActive()) {
            tx.rollback();
        }
        throw error;
    }
}

mostraEmpleat(emf, nifPepe);
```

Quan es confirma la transacció, Hibernate executa el `DELETE`. La crida final obri un gestor nou i ha de mostrar `No hi ha cap empleat amb el NIF 555555555`. El departament continua existint perquè el mapatge d'`Empleat.departament` no propaga l'eliminació.

### Resum d'estats i operacions

Dins d'un mateix context, si busques dues vegades el mateix tipus d'entitat i la mateixa clau primària, obtens la mateixa instància gestionada. Esta taula resumix els estats pels quals pot passar un objecte.

| Estat | Exemple |
| --- | --- |
| Nova | Acabem de crear l'entitat amb `new`. |
| Gestionada | L'hem recuperada amb `find()` o l'hem incorporada amb `persist()`. |
| Desvinculada | Era gestionada i hem tancat l'`EntityManager` o l'hem desvinculada. |
| Eliminada | Hem cridat `remove()` sobre una entitat gestionada. L'eliminació es trasllada a la base quan es sincronitzen els canvis. |

| Operació | Ús |
| --- | --- |
| `persist(entitat)` | Incorpora una entitat nova al context perquè s'inserisca. |
| `find(Empleat.class, nif)` | Recupera per clau primària. Retorna `null` si no existix. |
| Modificar un atribut d'una entitat gestionada | Hibernate detecta el canvi i pot generar un `UPDATE` quan sincronitza. |
| `remove(entitat)` | Marca per a eliminar una entitat gestionada. |
| `merge(entitat)` | Copia l'estat a una instància gestionada i la retorna. Per continuar treballant amb una entitat gestionada, usa la instància retornada. |

### Sincronització i confirmació

Amb una unitat de persistència `RESOURCE_LOCAL`, com la del projecte, inicia una transacció amb `em.getTransaction().begin()` abans d'escriure. Confirma-la amb `commit()` i revertix-la amb `rollback()` si falla i continua activa. La **sincronització** (*flush*) envia els canvis pendents a la base de dades. Pot produir-se abans d'algunes consultes o demanar-se amb `em.flush()`. El `commit()` confirma la transacció.

### Consultes amb JPQL

Pots usar **JPQL** per filtrar, ordenar o combinar entitats. La consulta usa entitats i atributs Java. Hibernate la traduïx a SQL.

```java
List<Empleat> empleats = em.createQuery("""
        SELECT e
        FROM Empleat e
        WHERE e.salari > :minim
        ORDER BY e.nom
        """, Empleat.class)
    .setParameter("minim", 2500.0)
    .getResultList();
```

`Empleat` és el nom de l'entitat i `salari` i `nom` són atributs. El paràmetre `:minim` es vincula amb `setParameter()`, com quan donàvem valor a un paràmetre d'un `PreparedStatement`.

Per recuperar els empleats d'un departament concret, com en l'exercici de JDBC, podem navegar per l'atribut `departament` en la consulta.

```java
List<Empleat> empleatsDelDepartament = em.createQuery("""
        SELECT e
        FROM Empleat e
        WHERE e.departament.id = :idDepartament
        ORDER BY e.nom
        """, Empleat.class)
    .setParameter("idDepartament", 2)
    .getResultList();
```

`e.departament.id` representa l'identificador del departament associat. Amb les dades inicials dels exercicis, el departament `2` té Jaume i Marta. Si ja has inserit Pepe en eixe departament des de la pràctica, també apareixerà en la llista.

### Ampliació. HQL en Hibernate

**JPQL** és el llenguatge de consultes de l'especificació JPA. **HQL** (*Hibernate Query Language*) és el llenguatge de Hibernate. Admet les consultes JPQL dels exemples anteriors i oferix extensions com `LIMIT` dins de la consulta.

```java
List<Empleat> dosPrimers = em.createQuery("""
        SELECT e
        FROM Empleat e
        ORDER BY e.nom, e.nif
        LIMIT 2
        """, Empleat.class)
    .getResultList();
```

La consulta recupera com a màxim dos empleats ordenats per nom i, si coincidixen, per NIF. `LIMIT 2` és una extensió d'HQL. Per obtindre el mateix resultat amb l'API estàndard de JPA, acaba la consulta en `ORDER BY e.nom, e.nif` i crida `.setMaxResults(2)` abans de `getResultList()`. [Guia d'HQL de Hibernate](https://docs.hibernate.org/orm/6.6/querylanguage/html_single/#limit-offset)

## 3. Relacions entre entitats

En el guiat podíem navegar d'un empleat al seu departament. Ara volem també poder preguntar a un departament quins empleats té. La clau forana continua en `Empleats`. El que afegim en Java és una segona manera de navegar per la mateixa relació.

La **cardinalitat** indica quants elements es poden associar a cada costat. La **direcció** indica des de quin objecte podem accedir a l'altre en Java. Els exemples d'acreditacions, projectes i assignacions requerixen crear les taules corresponents. Les variants d'una mateixa relació es proven per separat.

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

En esta variant pots substituir el setter de la pràctica per un mètode que actualitze les dues bandes. El fragment s'aplica a entitats gestionades en el mateix context.

```java
// En Empleat
public void setDepartament(Departament nouDepartament) {
    if (departament == nouDepartament) {
        return;
    }
    if (departament != null) {
        departament.llevaEmpleat(this);
    }
    departament = nouDepartament;
    if (departament != null) {
        departament.afigEmpleat(this);
    }
}
```

```java
// En Departament
void afigEmpleat(Empleat empleat) {
    empleats.add(empleat);
}

void llevaEmpleat(Empleat empleat) {
    empleats.remove(empleat);
}
```

Si el constructor rep un departament, usa també `setDepartament(departament)` en la variant bidireccional per mantindre les col·leccions coherents des del moment en què crees l'empleat.

Si el programa només necessitara navegar de departament a empleats, també podríem declarar `@OneToMany` unidireccional. Per defecte usa una taula d'unió. Amb `@JoinColumn(name = "IdDepartament")` sobre la col·lecció, reutilitza la clau forana d'`Empleats`. Esta variant substituïx els dos camps anteriors.

### 1:1. Empleat i acreditació

Suposem que cada empleat pot tindre una acreditació i que cada acreditació correspon a un empleat. En `Acreditacions`, la columna `EmpleatNIF` és una clau forana amb restriccions `UNIQUE` i `NOT NULL`. La restricció `UNIQUE` impedix que dues acreditacions apunten al mateix empleat.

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

Una altra variant és que l'acreditació compartisca la clau primària de l'empleat. En eixe cas, `Acreditacions.EmpleatNIF` és **clau primària i clau forana**. En `Acreditacio`, els camps d'identitat i de la relació queden així:

```java
@Id
@Column(name = "EmpleatNIF")
private String nif;

@MapsId
@OneToOne(optional = false)
@JoinColumn(name = "EmpleatNIF")
private Empleat empleat;
```

`@MapsId` fa que JPA prenga l'identificador de l'empleat associat.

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

En afegir una participació, actualitza la col·lecció propietària `Empleat.projectes` i mantín també `Projecte.empleats` al dia. En retirar-la de la col·lecció propietària, Hibernate elimina el vincle de la taula d'unió.

Les dues variants usen la mateixa taula d'unió. Per aplicar l'exemple, prepara també `Projectes` i una entitat `Projecte` amb `@Id` sobre el camp que correspon a `IdProjecte`. Registra l'entitat en `persistence.xml`.

### N:M amb entitat intermèdia. Assignacions

Si també volem guardar les **hores** de cada empleat en cada projecte, la fila d'unió té informació pròpia. La representem amb una entitat `Assignacio` i dues relacions N:1.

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

En SQLite, crea `IdAssignacio` com a `INTEGER PRIMARY KEY` i afig `UNIQUE (EmpleatNIF, IdProjecte)` si només vols una assignació per parella. Si necessites navegar des de les entitats originals, afig `@OneToMany(mappedBy = "empleat")` en `Empleat` i `@OneToMany(mappedBy = "projecte")` en `Projecte`, cadascuna sobre la seua col·lecció d'assignacions.

#### Ampliació. Entitat intermèdia amb clau composta

Si la taula ja té la parella com a clau primària, pots usar una **clau composta**. En la classe següent, els noms `empleatNif` i `projecteId` corresponen als atributs de la clau que agafarà cada relació. Suposem que l'identificador de `Projecte` és de tipus `Integer`.

```java
@Embeddable
public class AssignacioId implements Serializable {
    private String empleatNif;
    private Integer projecteId;

    public AssignacioId() {
    }

    @Override
    public boolean equals(Object altre) {
        if (!(altre instanceof AssignacioId id)) {
            return false;
        }
        return Objects.equals(empleatNif, id.empleatNif)
            && Objects.equals(projecteId, id.projecteId);
    }

    @Override
    public int hashCode() {
        return Objects.hash(empleatNif, projecteId);
    }
}
```

En `Assignacio`, substituïx l'identificador generat per `@EmbeddedId` i indica amb `@MapsId` quina part de la clau aporta cada relació. La resta d'atributs de l'entitat, com `hores`, es mantenen.

```java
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
```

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

- **Càrrega.** JPA usa `LAZY` per defecte en les col·leccions i `EAGER` en `@ManyToOne` i `@OneToOne`. Amb `LAZY`, el proveïdor pot ajornar la càrrega fins que accedim a l'atribut. En la pràctica accedim al departament amb l'`EntityManager` obert. Si fas una consulta sobre una llista i després accedixes a un departament per cada empleat, pots provocar consultes addicionals. Un `LEFT JOIN FETCH e.departament` en JPQL permet demanar els departaments en la mateixa consulta i conservar els empleats sense departament.
- **Cascada.** Per defecte, JPA fa cada operació sobre l'entitat indicada. Amb `cascade = CascadeType.PERSIST` es pot propagar el desament a una entitat nova associada. En la pràctica, el departament ja existix i el recuperem amb `find()`.
- **Eliminació.** `orphanRemoval = true` en una relació 1:1 o 1:N elimina l'entitat dependent quan es desvincula. Usa-ho quan la dependent només té sentit dins del seu propietari. En una N:M els projectes són compartits, així que evita `CascadeType.REMOVE` i `CascadeType.ALL`. Retirar un projecte d'un empleat ha d'eliminar la participació.

### Què podem reutilitzar amb una altra base de dades

Les entitats, les relacions i les consultes JPQL es poden reutilitzar quan el nou esquema conserva les mateixes taules i columnes. En canviar de motor, revisa el controlador JDBC, la connexió, el dialecte i el script de creació de les taules.

- **Imports monetaris.** En Java pots declarar `BigDecimal preu` amb `@Column(precision = 10, scale = 2, nullable = false)`. En una base que ja existix, l'esquema ha d'aplicar la restricció. PostgreSQL definix eixa columna amb `NUMERIC(10,2)`. SQLite no imposa la precisió ni l'escala només amb eixa declaració.
- **Fitxers menuts.** En Java pots declarar `byte[] contingut` per guardar-ne els bytes. Amb Hibernate, un esquema pot usar `BLOB` en SQLite i `BYTEA` en PostgreSQL. `@Lob` té una semàntica pròpia. En PostgreSQL, Hibernate l'associa als objectes grans amb `OID`, així que per mapar `BYTEA` usa el camp `byte[]` sense eixa anotació. [Guia de Hibernate ORM](https://docs.hibernate.org/orm/6.6/introduction/html_single/)

[Especificació de Jakarta Persistence 3.1](https://jakarta.ee/specifications/persistence/3.1/jakarta-persistence-spec-3.1.html)

### Nota sobre els canvis en les relacions

- **Canvi de departament.** Si només afegixes l'empleat a `Departament.empleats`, la clau forana conserva el valor anterior. Per canviar-la, cal assignar el departament en `Empleat.departament`, que és el costat propietari.
- **Dades de la participació.** La data d'incorporació correspon a una parella concreta d'empleat i projecte. Per això es guarda en un atribut com `dataIncorporacio` de l'entitat intermèdia `Assignacio`.
- **Eliminació de la participació.** En el mapatge directe, retira el projecte de la col·lecció propietària. Si uses una entitat intermèdia, elimina l'`Assignacio`. En els dos casos s'elimina la fila que representa la participació i es conserven les files de l'empleat i del projecte.
