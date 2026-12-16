# Exercicis de JPA. Solucions comentades dels punts 3.2.1, 3.3.1 i 3.4.1

Resol estos exercicis abans de començar la pràctica de Ciutats i Franquícies. En els exercicis de codi, entrega les classes o els camps anotats que es demanen. Usa `Long` per als identificadors i inclou un constructor públic o protegit sense paràmetres en cada entitat que crees.

## 1. Anotacions d'una entitat

### Enunciat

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

### Solució

| Anotació | Funció en `Producte` |
| --- | --- |
| `@Entity` | Declara `Producte` com una entitat gestionable per JPA. |
| `@Table(name = "productes")` | Indica la taula que correspon a l'entitat. |
| `@Id` | Identifica el camp `id` com a clau primària. |
| `@GeneratedValue(strategy = GenerationType.IDENTITY)` | Indica que la base de dades genera l'identificador quan inserix el producte. |
| `@Column` | Declara les propietats de les columnes. En `nom` indica que és obligatori i té una longitud de 150 caràcters. En `codi` indica que els codis han de ser únics. |

Si la taula ja està creada, l'esquema ha de tindre `id` com a clau primària autogenerada, `nom` amb `NOT NULL` i un límit de 150 caràcters, i una restricció `UNIQUE` sobre `codi`. En SQLite, per exemple, per imposar el límit de longitud es pot afegir `CHECK (length(nom) <= 150)`.

## 2. Camps i identificadors d'un alumne

### Enunciat

Crea l'entitat `Alumne` per a la taula `ALUMNE`, amb les columnes `id`, `nom`, `cognoms` i `edat`. La base de dades genera l'identificador quan inserix la fila. El nom és obligatori i l'edat pot ser `NULL`. Tria un tipus Java que permeta representar una edat desconeguda.

### Solució

**`Alumne.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "ALUMNE")
public class Alumne {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String nom;

    private String cognoms;
    private Integer edat;

    protected Alumne() {
    }
}
```

`Integer` pot valdre `null` i permet representar una edat desconeguda. `int` sempre té un valor numèric.

## 3. Camps persistents i auxiliars d'un document

### Enunciat

Crea l'entitat `Document` per a la taula `ARXIUS_DIGITALS`. La clau primària és `id` i el programa li assigna el valor. Mapa la columna obligatòria `titol` amb l'atribut `nom` i la columna `dades_bin`, de tipus `BLOB`, amb l'atribut `contingut`. Declara `contingut` com a `byte[]` amb `@Lob`. Afig un camp `seleccionat` de tipus `boolean` amb `@Transient` per recordar si l'usuari ha seleccionat el document en pantalla. Explica què es guarda en la taula quan canvia cada un d'eixos dos camps.

### Solució

**`Document.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Lob;
import jakarta.persistence.Table;
import jakarta.persistence.Transient;

@Entity
@Table(name = "ARXIUS_DIGITALS")
public class Document {
    @Id
    private Long id;

    @Column(name = "titol", nullable = false)
    private String nom;

    @Lob
    @Column(name = "dades_bin")
    private byte[] contingut;

    @Transient
    private boolean seleccionat;

    protected Document() {
    }

    public Document(Long id, String nom, byte[] contingut) {
        this.id = id;
        this.nom = nom;
        this.contingut = contingut;
    }
}
```

Quan guardem un canvi de `contingut`, els bytes es guarden en `ARXIUS_DIGITALS.dades_bin`. Si només canvia `seleccionat`, el canvi queda en l'objecte Java i la taula es manté igual.

## 4. Precisió i escala d'un preu

### Enunciat

Indica la definició SQL equivalent de la columna `preu` en PostgreSQL. Explica què representen els valors `10` i `2`.

```java
@Column(name = "preu", precision = 10, scale = 2, nullable = false)
private BigDecimal preu;
```

### Solució

```sql
preu NUMERIC(10,2) NOT NULL
```

`10` és la precisió, és a dir, el nombre total de dígits. `2` és l'escala, el nombre de dígits decimals. Això deixa fins a huit dígits abans de la coma. `NOT NULL` fa que el preu siga obligatori.

## 5. Relació entre departaments i empleats

### Enunciat

![Diagrama E/R de Departament i Empleat. Cada empleat pertany a un departament i cada departament agrupa zero o molts empleats.](../imatges/exercici-jpa-departaments-empleats.png)

| Taula | Camp | Tipus | Descripció i restriccions |
|---|---|---|---|
| `DEPARTAMENT` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `DEPARTAMENT` | `nom` | `VARCHAR(100)` | Nom del departament. |
| `EMPLEAT` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `EMPLEAT` | `nom` | `VARCHAR(100)` | Nom de l’empleat. |
| `EMPLEAT` | `departament_id` | `BIGINT` | Clau forana a `DEPARTAMENT.id`. `NOT NULL`. |

Crea `Departament` i `Empleat`. Des d’un empleat s’ha de poder consultar el seu departament. Des d’un departament, s’ha de poder consultar la llista dels seus empleats.

Explica com reflectixes que cada empleat ha de tindre departament i quin camp canviaries per traslladar-lo.

### Solució

La clau forana `EMPLEAT.departament_id` està en el costat N. Per això, `Empleat.departament` té el `@JoinColumn` i controla el vincle. `Departament.empleats` usa `mappedBy = "departament"` per consultar-lo en sentit invers.

`optional = false` declara obligatori el departament en Java. `nullable = false` reflectix el `NOT NULL` de l’esquema. Per traslladar un empleat, canviem `Empleat.departament`.

**`Departament.java`**

```java
@Entity
@Table(name = "DEPARTAMENT")
public class Departament {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @OneToMany(mappedBy = "departament")
    private List<Empleat> empleats = new ArrayList<>();

    protected Departament() {
    }
}
```

**`Empleat.java`**

```java
@Entity
@Table(name = "EMPLEAT")
public class Empleat {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @ManyToOne(optional = false)
    @JoinColumn(name = "departament_id", nullable = false)
    private Departament departament;

    protected Empleat() {
    }
}
```

## 6. Relació entre un usuari i el seu perfil

### Enunciat

![Diagrama E/R de Comptes d’usuari i Perfil. Cada perfil pertany a un usuari i un usuari pot tindre cap perfil o un.](../imatges/exercici-jpa-usuari-perfil.png)

| Taula | Camp | Tipus | Descripció i restriccions |
|---|---|---|---|
| `COMPTES_USUARI` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `COMPTES_USUARI` | `nom` | `VARCHAR(100)` | Nom de l’usuari. |
| `COMPTES_USUARI` | `correu_electronic` | `VARCHAR(150)` | Adreça de correu. `UNIQUE`. |
| `PERFIL` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `PERFIL` | `biografia` | `VARCHAR(255)` | Text del perfil. |
| `PERFIL` | `usuari_id` | `BIGINT` | Clau forana a `COMPTES_USUARI.id`. `NOT NULL` i `UNIQUE`. |

Crea `Usuari` i `Perfil`. Des d’un usuari s’ha de poder consultar el seu perfil, si en té, i des d’un perfil s’ha de poder consultar el titular. Anomena `correu` el camp Java que correspon a `correu_electronic`.

Explica quina restricció impedix que dos perfils tinguen el mateix titular. Indica també quin camp podries ometre si l’aplicació només haguera de consultar el titular des del perfil.

### Solució

El camp `Perfil.usuari` controla `PERFIL.usuari_id`. `UNIQUE` impedix que dos perfils tinguen el mateix titular. `NOT NULL` obliga cada perfil a tindre’n un. Si només volem anar del perfil a l’usuari, podem ometre `Usuari.perfil`.

**`Usuari.java`**

```java
@Entity
@Table(name = "COMPTES_USUARI")
public class Usuari {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @Column(name = "correu_electronic", length = 150, unique = true)
    private String correu;

    @OneToOne(mappedBy = "usuari")
    private Perfil perfil;

    protected Usuari() {
    }
}
```

**`Perfil.java`**

```java
@Entity
@Table(name = "PERFIL")
public class Perfil {
    @Id
    private Long id;

    @Column(length = 255)
    private String biografia;

    @OneToOne(optional = false)
    @JoinColumn(name = "usuari_id", nullable = false, unique = true)
    private Usuari usuari;

    protected Perfil() {
    }
}
```

## 7. Matrícules amb taula d’unió

### Enunciat

![Diagrama E/R d’Alumne i Curs. Es relacionen en els dos sentits a través de la taula d’unió ALUMNE_CURS.](../imatges/exercici-jpa-alumnes-cursos.png)

| Taula | Camp | Tipus | Descripció i restriccions |
|---|---|---|---|
| `ALUMNE` | `id` | `BIGINT` | Clau primària. La genera la base de dades. |
| `ALUMNE` | `nom` | `VARCHAR(255)` | Nom. `NOT NULL`. |
| `ALUMNE` | `cognoms` | `VARCHAR(255)` | Cognoms. |
| `ALUMNE` | `edat` | `INTEGER` | Edat. Admet `NULL`. |
| `CURS` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `CURS` | `nom` | `VARCHAR(100)` | Nom del curs. |
| `ALUMNE_CURS` | `alumne_id` | `BIGINT` | Clau forana a `ALUMNE.id`. `NOT NULL`. |
| `ALUMNE_CURS` | `curs_id` | `BIGINT` | Clau forana a `CURS.id`. `NOT NULL`. |

La parella `(alumne_id, curs_id)` és única.

Reutilitza `Alumne` de l’exercici 2 del [3.2.1](../3.2.1-ExercicisJPA.md) i crea `Curs`. L’aplicació ha de poder consultar els cursos d’un alumne i els alumnes d’un curs.

Decidix si necessites una classe per a `ALUMNE_CURS`. Justifica la decisió i indica quin camp canviaries per a afegir o retirar una participació.

### Solució

`ALUMNE_CURS` només guarda parelles d’identificadors. La podem mapar amb `@ManyToMany` i `@JoinTable`. En esta solució, triem `Alumne.cursos` com a camp propietari. `joinColumns` apunta a l’alumne i `inverseJoinColumns` al curs. `Curs.alumnes` usa `mappedBy = "cursos"`.

Per afegir o retirar la participació, modifiquem `Alumne.cursos`. També podem triar `Curs.alumnes` com a costat propietari. En eixa variant, canvien de lloc `@JoinTable` i `mappedBy`, i s’intercanvien les claus foranes dins de `@JoinTable`.

**`Alumne.java`**

```java
@Entity
@Table(name = "ALUMNE")
public class Alumne {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String nom;

    private String cognoms;

    private Integer edat;

    @ManyToMany
    @JoinTable(
        name = "ALUMNE_CURS",
        joinColumns = @JoinColumn(name = "alumne_id", nullable = false),
        inverseJoinColumns = @JoinColumn(name = "curs_id", nullable = false)
    )
    private Set<Curs> cursos = new HashSet<>();

    protected Alumne() {
    }
}
```

**`Curs.java`**

```java
@Entity
@Table(name = "CURS")
public class Curs {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @ManyToMany(mappedBy = "cursos")
    private Set<Alumne> alumnes = new HashSet<>();

    protected Curs() {
    }
}
```

## 8. Matrícules amb entitat pròpia

### Enunciat

![Diagrama E/R d’Alumne, Matrícula i Curs. Cada matrícula correspon a un alumne i un curs.](../imatges/exercici-jpa-matricules.png)

| Taula | Camp | Tipus | Descripció i restriccions |
|---|---|---|---|
| `MATRICULA` | `id` | `BIGINT` | Clau primària. La genera la base de dades. |
| `MATRICULA` | `alumne_id` | `BIGINT` | Clau forana a `ALUMNE.id`. `NOT NULL`. |
| `MATRICULA` | `curs_id` | `BIGINT` | Clau forana a `CURS.id`. `NOT NULL`. |
| `MATRICULA` | `data_matricula` | `DATE` | Data de la matrícula. `NOT NULL`. |
| `MATRICULA` | `estat` | `TEXT` | Estat de la matrícula. `NOT NULL`. |

La parella `(alumne_id, curs_id)` és única. Conserva les taules `ALUMNE` i `CURS` de l’exercici 7. En esta versió, `MATRICULA` guarda la participació.

Des d’un alumne i des d’un curs s’han de poder consultar les matrícules. En cada matrícula s’han de poder consultar l’alumne, el curs, la data i l’estat. Anomena `dataMatricula` el camp Java de la data. Els estats són `PENDENT` i `CONFIRMADA`, i en la base de dades es guarda el nom de l’estat.

Adapta les entitats de l’exercici anterior i explica en quina classe poses la data i l’estat.

### Solució

La data i l’estat corresponen a la participació d’un alumne en un curs concret. Per això, els posem en `Matricula`, que també té una referència a l’alumne i una al curs.

`Matricula.alumne` i `Matricula.curs` controlen les dues claus foranes. En `Alumne` i `Curs`, les col·leccions contenen ara matrícules. `@Enumerated(EnumType.STRING)` fa que `CONFIRMADA` es guarde com a text.

**`EstatMatricula.java`**

```java
public enum EstatMatricula {
    PENDENT,
    CONFIRMADA
}
```

**`Matricula.java`**

```java
@Entity
@Table(name = "MATRICULA", uniqueConstraints =
    @UniqueConstraint(columnNames = {"alumne_id", "curs_id"}))
public class Matricula {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "alumne_id", nullable = false)
    private Alumne alumne;

    @ManyToOne(optional = false)
    @JoinColumn(name = "curs_id", nullable = false)
    private Curs curs;

    @Column(name = "data_matricula", nullable = false)
    private LocalDate dataMatricula;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private EstatMatricula estat;

    protected Matricula() {
    }
}
```

**`Alumne.java`**

```java
@Entity
@Table(name = "ALUMNE")
public class Alumne {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String nom;

    private String cognoms;

    private Integer edat;

    @OneToMany(mappedBy = "alumne")
    private List<Matricula> matricules = new ArrayList<>();

    protected Alumne() {
    }
}
```

**`Curs.java`**

```java
@Entity
@Table(name = "CURS")
public class Curs {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @OneToMany(mappedBy = "curs")
    private List<Matricula> matricules = new ArrayList<>();

    protected Curs() {
    }
}
```

## 9. Supòsit de mapatge. Centre esportiu

### Enunciat

![Diagrama E/R del centre esportiu. Cada abonat té una seu i pot tindre una targeta. Cada reserva unix un abonat i una activitat.](../imatges/exercici-jpa-centre-esportiu.png)

| Taula | Camp | Tipus | Descripció i restriccions |
|---|---|---|---|
| `SEU` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `SEU` | `nom` | `VARCHAR(100)` | Nom de la seu. |
| `ABONAT` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `ABONAT` | `nom` | `VARCHAR(100)` | Nom de l’abonat. |
| `ABONAT` | `seu_id` | `BIGINT` | Clau forana a `SEU.id`. `NOT NULL`. |
| `TARGETA_ACCES` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `TARGETA_ACCES` | `codi` | `VARCHAR(20)` | Codi de la targeta. `UNIQUE`. |
| `TARGETA_ACCES` | `abonat_id` | `BIGINT` | Clau forana a `ABONAT.id`. `NOT NULL` i `UNIQUE`. |
| `ACTIVITAT` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `ACTIVITAT` | `nom` | `VARCHAR(100)` | Nom de l’activitat. |
| `RESERVA` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `RESERVA` | `abonat_id` | `BIGINT` | Clau forana a `ABONAT.id`. `NOT NULL`. |
| `RESERVA` | `activitat_id` | `BIGINT` | Clau forana a `ACTIVITAT.id`. `NOT NULL`. |
| `RESERVA` | `data_reserva` | `DATE` | Data de la reserva. `NOT NULL`. |

La parella `(abonat_id, activitat_id)` de `RESERVA` és única.

Crea el mapatge que permeta consultar:

- La seu d’un abonat i els abonats d’una seu.
- La targeta d’un abonat, si en té, i el titular d’una targeta.
- Les reserves d’un abonat i les reserves d’una activitat.
- L’abonat, l’activitat i la data des d’una reserva.

Explica com has decidit el mapatge en cada cas i quin camp guarda el vincle.

### Solució

| Relació | Com la deduïm de l’esquema? | Camp que controla la clau forana |
|---|---|---|
| Seu–Abonat | Molts abonats poden compartir `seu_id`. Cada abonat ha de tindre seu. | `Abonat.seu` |
| Abonat–Targeta | `abonat_id` és únic en `TARGETA_ACCES`. Cada targeta té un titular i cada abonat pot tindre una targeta o cap. | `TargetaAcces.abonat` |
| Abonat–Reserva | Diverses reserves poden tindre el mateix `abonat_id`. | `Reserva.abonat` |
| Activitat–Reserva | Diverses reserves poden tindre el mateix `activitat_id`. | `Reserva.activitat` |

La data pertany a la reserva. `Reserva` és una entitat amb identificador propi i dues referències. `Abonat` i `Activitat` poden recórrer la relació mitjançant les seues col·leccions de reserves.

**`Seu.java`**

```java
@Entity
@Table(name = "SEU")
public class Seu {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @OneToMany(mappedBy = "seu")
    private List<Abonat> abonats = new ArrayList<>();

    protected Seu() {
    }
}
```

**`Abonat.java`**

```java
@Entity
@Table(name = "ABONAT")
public class Abonat {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @ManyToOne(optional = false)
    @JoinColumn(name = "seu_id", nullable = false)
    private Seu seu;

    @OneToOne(mappedBy = "abonat")
    private TargetaAcces targeta;

    @OneToMany(mappedBy = "abonat")
    private List<Reserva> reserves = new ArrayList<>();

    protected Abonat() {
    }
}
```

**`TargetaAcces.java`**

```java
@Entity
@Table(name = "TARGETA_ACCES")
public class TargetaAcces {
    @Id
    private Long id;

    @Column(length = 20, unique = true)
    private String codi;

    @OneToOne(optional = false)
    @JoinColumn(name = "abonat_id", nullable = false, unique = true)
    private Abonat abonat;

    protected TargetaAcces() {
    }
}
```

**`Activitat.java`**

```java
@Entity
@Table(name = "ACTIVITAT")
public class Activitat {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @OneToMany(mappedBy = "activitat")
    private List<Reserva> reserves = new ArrayList<>();

    protected Activitat() {
    }
}
```

**`Reserva.java`**

```java
@Entity
@Table(name = "RESERVA", uniqueConstraints =
    @UniqueConstraint(columnNames = {"abonat_id", "activitat_id"}))
public class Reserva {
    @Id
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "abonat_id", nullable = false)
    private Abonat abonat;

    @ManyToOne(optional = false)
    @JoinColumn(name = "activitat_id", nullable = false)
    private Activitat activitat;

    @Column(name = "data_reserva", nullable = false)
    private LocalDate dataReserva;

    protected Reserva() {
    }
}
```

## 3.4.1. Exercici 1. Usuaris i rols amb clau composta

### Enunciat

![Diagrama E/R d’Usuari, Usuari_Rol i Rol. Cada assignació correspon a un usuari i un rol.](../imatges/exercici-jpa-usuaris-rols.png)

| Taula | Camp | Tipus | Descripció i restriccions |
|---|---|---|---|
| `USUARI` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `USUARI` | `nom` | `VARCHAR(100)` | Nom de l’usuari. |
| `USUARI` | `email` | `VARCHAR(150)` | Adreça de correu. `UNIQUE`. |
| `ROL` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `ROL` | `nom` | `VARCHAR(100)` | Nom del rol. `UNIQUE`. |
| `USUARI_ROL` | `usuari_id` | `BIGINT` | Clau forana a `USUARI.id`. `NOT NULL`. Forma part de la clau primària. |
| `USUARI_ROL` | `rol_id` | `BIGINT` | Clau forana a `ROL.id`. `NOT NULL`. Forma part de la clau primària. |

La clau primària d’`USUARI_ROL` és la parella `(usuari_id, rol_id)`.

> **Nota.** Com que `USUARI_ROL` només conté les dos claus foranes, podríem mapar la relació directament amb `@ManyToMany`. En este exercici representarem cada fila amb una entitat `UsuariRol` per practicar el mapatge de la clau primària composta.

Crea les entitats `Usuari`, `Rol` i `UsuariRol` i la classe `ClauUsuariRol` amb els camps `usuariId` i `rolId`. Des d’un usuari s’han de poder consultar les seues assignacions de rols. Des de cada assignació s’ha de poder consultar l’usuari i el rol.

Explica com representes la clau primària en Java i d’on ix cada valor.

### Solució

La fila d’`USUARI_ROL` s’identifica amb dos valors. `ClauUsuariRol` els agrupa i el camp `id` d’`UsuariRol` els incorpora com a clau amb `@EmbeddedId`. `equals()` compara els dos identificadors i `hashCode()` es calcula a partir dels mateixos valors.

- `UsuariRol.usuari` controla la columna `usuari_id`. `@MapsId("usuariId")` indica que l’identificador de l’usuari aporta eixa part de la clau.
- `UsuariRol.rol` controla la columna `rol_id`. `@MapsId("rolId")` indica que l’identificador del rol aporta l’altra part.
- `Usuari.assignacions` permet consultar les assignacions de l’usuari. `mappedBy = "usuari"` apunta al camp Java `UsuariRol.usuari`.

**`Usuari.java`**

```java
@Entity
@Table(name = "USUARI")
public class Usuari {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @Column(length = 150, unique = true)
    private String email;

    @OneToMany(mappedBy = "usuari")
    private List<UsuariRol> assignacions = new ArrayList<>();

    protected Usuari() {
    }
}
```

**`Rol.java`**

```java
@Entity
@Table(name = "ROL")
public class Rol {
    @Id
    private Long id;

    @Column(length = 100, unique = true)
    private String nom;

    protected Rol() {
    }
}
```

**`ClauUsuariRol.java`**

```java
@Embeddable
public class ClauUsuariRol implements Serializable {
    @Column(name = "usuari_id")
    private Long usuariId;

    @Column(name = "rol_id")
    private Long rolId;

    public ClauUsuariRol() {
    }

    @Override
    public boolean equals(Object altre) {
        if (altre instanceof ClauUsuariRol clau) {
            return Objects.equals(usuariId, clau.usuariId)
                && Objects.equals(rolId, clau.rolId);
        }
        return false;
    }

    @Override
    public int hashCode() {
        return Objects.hash(usuariId, rolId);
    }
}
```

**`UsuariRol.java`**

```java
@Entity
@Table(name = "USUARI_ROL")
public class UsuariRol {
    @EmbeddedId
    private ClauUsuariRol id = new ClauUsuariRol();

    @MapsId("usuariId")
    @ManyToOne(optional = false)
    @JoinColumn(name = "usuari_id", nullable = false)
    private Usuari usuari;

    @MapsId("rolId")
    @ManyToOne(optional = false)
    @JoinColumn(name = "rol_id", nullable = false)
    private Rol rol;

    protected UsuariRol() {
    }

    public UsuariRol(Usuari usuari, Rol rol) {
        this.usuari = usuari;
        this.rol = rol;
    }
}
```

## 3.4.1. Exercici 2. Matrícules amb clau composta

### Enunciat

En l’exercici 8 del [3.3.1](../3.3.1-ExercicisRelacionsJPA.md), la matrícula tenia un identificador propi. Ara la taula `MATRICULA` **ja no té la columna `id`**. Cada alumne només es pot matricular una vegada en cada curs.

![Cada matrícula correspon a un alumne i un curs. Tant un alumne com un curs poden tindre diverses matrícules.](../imatges/exercici-jpa-matricules.png)

| Taula | Camp | Tipus | Descripció i restriccions |
|---|---|---|---|
| `ALUMNE` | `id` | `BIGINT` | Clau primària. La genera la base de dades. |
| `ALUMNE` | `nom` | `VARCHAR(255)` | Nom. `NOT NULL`. |
| `ALUMNE` | `cognoms` | `VARCHAR(255)` | Cognoms. |
| `ALUMNE` | `edat` | `INTEGER` | Edat. Admet `NULL`. |
| `CURS` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `CURS` | `nom` | `VARCHAR(100)` | Nom del curs. |
| `MATRICULA` | `alumne_id` | `BIGINT` | Clau forana a `ALUMNE.id`. Forma part de la clau primària. `NOT NULL`. |
| `MATRICULA` | `curs_id` | `BIGINT` | Clau forana a `CURS.id`. Forma part de la clau primària. `NOT NULL`. |
| `MATRICULA` | `data_matricula` | `DATE` | Data de matrícula. `NOT NULL`. |
| `MATRICULA` | `estat` | `TEXT` | `PENDENT` o `CONFIRMADA`. `NOT NULL`. |

1. Representa la clau primària de `MATRICULA` amb la classe `ClauMatricula` i els camps `alumneId` i `cursId`.
2. Mapa `Matricula` de manera que des de cada matrícula es puguen consultar l’alumne i el curs. Usa `LocalDate dataMatricula` i `EstatMatricula estat`. Guarda el nom de cada constant de l’enumeració.
3. En `Alumne` i `Curs`, permet consultar la llista de matrícules de cadascun. Pots reutilitzar les dos entitats i l’enumeració de l’exercici 8.
4. Explica quins valors identifiquen la matrícula de l’alumne `12` en el curs `4` i si canvien quan es confirma la matrícula.

### Solució

La matrícula s’identifica amb la parella **`(12, 4)`**. En confirmar-la canvia `estat` i la clau es manté. La data i l’estat pertanyen a la matrícula i queden fora de `ClauMatricula`.

| Referència en `Matricula` | Camp de `ClauMatricula` que indica `@MapsId` | Columna que indica `@JoinColumn` | Valor |
|---|---|---|---|
| `alumne` | `alumneId` | `alumne_id` | `12` |
| `curs` | `cursId` | `curs_id` | `4` |

En `Matricula` substituïm l’identificador autogenerat de l’exercici 8 per `@EmbeddedId`. La clau primària ja impedix repetir la parella. Les col·leccions d’`Alumne` i `Curs` es mantenen igual perquè `mappedBy` continua apuntant als camps `alumne` i `curs` de `Matricula`.

**`ClauMatricula.java`**

```java
@Embeddable
public class ClauMatricula implements Serializable {
    @Column(name = "alumne_id")
    private Long alumneId;

    @Column(name = "curs_id")
    private Long cursId;

    public ClauMatricula() {
    }

    @Override
    public boolean equals(Object altre) {
        if (altre instanceof ClauMatricula clau) {
            return Objects.equals(alumneId, clau.alumneId)
                && Objects.equals(cursId, clau.cursId);
        }
        return false;
    }

    @Override
    public int hashCode() {
        return Objects.hash(alumneId, cursId);
    }
}
```

**`EstatMatricula.java`**

```java
public enum EstatMatricula {
    PENDENT,
    CONFIRMADA
}
```

**`Matricula.java`**

```java
@Entity
@Table(name = "MATRICULA")
public class Matricula {
    @EmbeddedId
    private ClauMatricula id = new ClauMatricula();

    @MapsId("alumneId")
    @ManyToOne(optional = false)
    @JoinColumn(name = "alumne_id", nullable = false)
    private Alumne alumne;

    @MapsId("cursId")
    @ManyToOne(optional = false)
    @JoinColumn(name = "curs_id", nullable = false)
    private Curs curs;

    @Column(name = "data_matricula", nullable = false)
    private LocalDate dataMatricula;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private EstatMatricula estat;

    protected Matricula() {
    }
}
```

**`Alumne.java`**

```java
@Entity
@Table(name = "ALUMNE")
public class Alumne {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String nom;

    private String cognoms;

    private Integer edat;

    @OneToMany(mappedBy = "alumne")
    private List<Matricula> matricules = new ArrayList<>();

    protected Alumne() {
    }
}
```

**`Curs.java`**

```java
@Entity
@Table(name = "CURS")
public class Curs {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @OneToMany(mappedBy = "curs")
    private List<Matricula> matricules = new ArrayList<>();

    protected Curs() {
    }
}
```

## Material complementari del professorat. Clau compartida 1:1

Un empleat pot tindre una acreditació o cap, i cada acreditació pertany a un únic empleat.

![Relació 1:1 entre Empleats i Acreditacions. EmpleatNIF és clau primària i forana d’Acreditacions.](../imatges/acreditacions-clau-compartida.png)

Com que dos acreditacions no poden pertànyer al mateix empleat, el NIF del titular ja identifica cada acreditació.

Podem prescindir de `IdAcreditacio` i utilitzar `EmpleatNIF` com a **clau primària i clau forana al mateix temps**. És el que anomenem **clau primària compartida**.

### Base de dades

`EmpleatNIF` fa dos papers. Com a clau primària, identifica l’acreditació i impedix repetir el NIF. Com a clau forana, exigix que eixe NIF corresponga a un empleat.

```sql
CREATE TABLE Empleats (
    NIF VARCHAR(9) PRIMARY KEY,
    Nom VARCHAR(100)
);

CREATE TABLE Acreditacions (
    EmpleatNIF VARCHAR(9) NOT NULL PRIMARY KEY REFERENCES Empleats(NIF)
);

INSERT INTO Empleats (NIF, Nom) VALUES ('333333333', 'Jaume');
INSERT INTO Acreditacions (EmpleatNIF) VALUES ('333333333');
```

### Camps de la relació

En `Acreditacio.java` necessitem dos camps per a una mateixa columna SQL.

![La columna EmpleatNIF identifica l’acreditació en el camp nif i permet consultar el titular amb la referència empleat. @MapsId vincula els dos camps.](../imatges/mapatge-clau-compartida.png)

Amb **`@MapsId`** indiquem a JPA que use l’identificador del titular com a identificador de l’acreditació. Per això `EmpleatNIF` apareix en les dos anotacions, `@Column` i `@JoinColumn`, encara que en la taula només hi ha una columna.

```java
@Id
@Column(name = "EmpleatNIF")
private String nif;

@MapsId
@OneToOne(optional = false)
@JoinColumn(name = "EmpleatNIF")
private Empleat empleat;
```

- `@Id` indica que el camp `nif` identifica l’acreditació. `@Column` el vincula amb la columna SQL `EmpleatNIF`.
- `@OneToOne(optional = false)` representa la relació amb el titular obligatori. `@JoinColumn` indica que el vincle es guarda en eixa mateixa columna.
- **`@MapsId`** indica d’on ix el valor de `nif`: JPA el pren de l’identificador de l’objecte `empleat`. Ací va sense paràmetres perquè el titular aporta **tota** la clau primària.

Per tant, si el titular té el NIF `333333333`, eixe és també l’identificador de la seua acreditació.

### Estructura recomanada

- **En `Acreditacio`**, usem un `String` per al NIF, igual que en `Empleat`, i una referència de tipus `Empleat` per al titular. En crear l’acreditació, només passem el titular al constructor. JPA obté el NIF en guardar-la.
- **En `Empleat`**, afegim `Acreditacio acreditacio` si també volem consultar l’acreditació des de l’empleat. Amb `@OneToOne(mappedBy = "empleat")` indiquem que la relació ja està definida en el camp Java `Acreditacio.empleat`.

### Comparativa amb el 3.3. Clau pròpia i clau compartida

En el [3.3](../3.3-RelacionsJPA.md), l’acreditació de Jaume té el número `10` i el titular té el NIF `333333333`. Amb la clau compartida, **el NIF `333333333` identifica tant l’empleat com la seua acreditació**.

| Què comparem | 3.3. Clau pròpia | Variant amb clau compartida |
|---|---|---|
| Clau primària d’`Acreditacions` | `IdAcreditacio` | `EmpleatNIF`. Desapareix `IdAcreditacio`. |
| Funció d’`EmpleatNIF` | Clau forana que identifica el titular. | Clau forana i clau primària alhora. |
| Camp amb `@Id` en `Acreditacio` | `Integer id` | `String nif`, del mateix tipus que `Empleat.nif`. |
| Columna associada a `@Id` | `@Column(name = "IdAcreditacio")` | `@Column(name = "EmpleatNIF")` |
| Origen de l’identificador | L’acreditació té un número independent del NIF. | `@MapsId` en `Acreditacio.empleat` indica que JPA pren el NIF del titular. |

**La relació continua sent 1:1.** En els dos casos, `Acreditacio.empleat` és el costat propietari i conserva `@OneToOne(optional = false)`. La classe `Empleat` es manté igual, amb `@OneToOne(mappedBy = "empleat")` en el costat invers.

En els dos exemples, `@JoinColumn` apunta a `EmpleatNIF`. En el 3.3 hi indiquem `unique = true` i `nullable = false`. Ací els ometem perquè l’script ja declara la columna com a `NOT NULL PRIMARY KEY`, de manera que el NIF és obligatori i no es pot repetir.

### Exemple complet

```java
@Entity
@Table(name = "Empleats")
public class Empleat {
    @Id
    @Column(name = "NIF", length = 9)
    private String nif;

    @Column(name = "Nom", length = 100)
    private String nom;

    @OneToOne(mappedBy = "empleat")
    private Acreditacio acreditacio;

    public String getNom() {
        return nom;
    }

    public Acreditacio getAcreditacio() {
        return acreditacio;
    }
}
```

```java
@Entity
@Table(name = "Acreditacions")
public class Acreditacio {
    @Id
    @Column(name = "EmpleatNIF")
    private String nif;

    @MapsId
    @OneToOne(optional = false)
    @JoinColumn(name = "EmpleatNIF")
    private Empleat empleat;

    protected Acreditacio() {
    }

    public Acreditacio(Empleat empleat) {
        this.empleat = empleat;
    }

    public String getNif() {
        return nif;
    }

    public Empleat getEmpleat() {
        return empleat;
    }
}
```

**Consulta.** Amb un `EntityManager` obert (`em`), recuperem l’acreditació pel mateix NIF que identifica l’empleat.

```java
Acreditacio acreditacio = em.find(Acreditacio.class, "333333333");
System.out.println(acreditacio.getEmpleat().getNom());
System.out.println(acreditacio.getNif());
```

La consola mostra **Jaume** i **333333333**.

## Exercici complementari. Soci i carnet amb clau compartida

### Enunciat

![Diagrama E/R de Soci i Carnet. Cada carnet pertany a un soci i cada soci pot tindre un carnet o cap. El carnet compartix l’identificador del soci.](../imatges/exercici-jpa-soci-carnet.png)

| Taula | Camp | Tipus | Descripció i restriccions |
|---|---|---|---|
| `SOCI` | `id` | `BIGINT` | Clau primària. L’assigna el programa. |
| `SOCI` | `nom` | `VARCHAR(100)` | Nom del soci. |
| `CARNET` | `soci_id` | `BIGINT` | Clau primària i clau forana a `SOCI.id`. `NOT NULL`. |
| `CARNET` | `data_emissio` | `DATE` | Data d’emissió. `NOT NULL`. |

Crea les entitats `Soci` i `Carnet`. Des del carnet s’ha de poder consultar el titular i, des del soci, el seu carnet si en té. Anomena `dataEmissio` el camp Java de la data.

Explica quin valor identifica el carnet i en quina classe es declara el vincle.

### Solució

`Carnet.soci` controla el vincle perquè `CARNET.soci_id` és la columna que apunta a `SOCI.id`. Eixa mateixa columna identifica el carnet. `@MapsId` indica que el soci aporta **tota la clau**. Per consultar el carnet des del soci, `mappedBy = "soci"` apunta al camp Java `Carnet.soci`.

**`Soci.java`**

```java
@Entity
@Table(name = "SOCI")
public class Soci {
    @Id
    private Long id;

    @Column(length = 100)
    private String nom;

    @OneToOne(mappedBy = "soci")
    private Carnet carnet;

    protected Soci() {
    }
}
```

**`Carnet.java`**

```java
@Entity
@Table(name = "CARNET")
public class Carnet {
    @Id
    @Column(name = "soci_id")
    private Long id;

    @MapsId
    @OneToOne(optional = false)
    @JoinColumn(name = "soci_id", nullable = false)
    private Soci soci;

    @Column(name = "data_emissio", nullable = false)
    private LocalDate dataEmissio;

    protected Carnet() {
    }
}
```
