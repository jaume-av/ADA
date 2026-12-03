# 3.2.2. Exercicis JPA. Solucions comentades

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

Crea les entitats `Departament` i `Empleat` a partir d'este esquema. Els identificadors són assignats pel programa.

```text
DEPARTAMENT(id PK, nom)
EMPLEAT(id PK, nom, departament_id NOT NULL FK → DEPARTAMENT.id)
```

- Des de l'empleat s'ha de poder consultar el seu departament. Des del departament s'han de poder consultar els seus empleats. Indica quina anotació va en cada costat i quin atribut determina el valor de la clau forana.
- La col·lecció d'empleats ha de ser `LAZY`. Explica què pot ajornar JPA quan el programa consulta un departament i què exigiria `EAGER`.
- En este exercici, eliminar un departament amb JPA ha d'eliminar els seus empleats. Configura la cascada perquè es propague l'eliminació. Explica què passaria amb `CascadeType.MERGE` i quines operacions addicionals es propagarien amb `CascadeType.ALL`.

### Solució

**`Departament.java`**

```java
import jakarta.persistence.CascadeType;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "DEPARTAMENT")
public class Departament {
    @Id
    private Long id;

    private String nom;

    @OneToMany(mappedBy = "departament", fetch = FetchType.LAZY,
            cascade = CascadeType.REMOVE)
    private List<Empleat> empleats = new ArrayList<>();

    protected Departament() {
    }
}
```

**`Empleat.java`**

```java
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "EMPLEAT")
public class Empleat {
    @Id
    private Long id;

    private String nom;

    @ManyToOne(optional = false)
    @JoinColumn(name = "departament_id", nullable = false)
    private Departament departament;

    protected Empleat() {
    }
}
```

- `Empleat.departament` és el costat propietari. Determina el valor de `EMPLEAT.departament_id`. `mappedBy = "departament"` fa referència a eixe camp Java.
- Amb `LAZY`, JPA pot ajornar la càrrega de la col·lecció d'empleats fins que s'hi accedix. Amb `EAGER`, la col·lecció ha d'estar carregada quan l'aplicació rep el departament. El proveïdor pot usar una o diverses consultes SQL.
- `REMOVE` propaga l'eliminació del departament als empleats. `MERGE` propaga la còpia de l'estat a una instància gestionada. Si només configurem `MERGE` i intentem eliminar un departament amb empleats, la clau forana impedix esborrar-lo mentre hi haja files que hi apunten. `ALL` inclou `REMOVE`, `MERGE`, `PERSIST` (guardar entitats noves), `REFRESH` (tornar a llegir l'estat de la base) i `DETACH` (deixar de gestionar l'objecte).

## 6. Relació entre un usuari i el seu perfil

### Enunciat

Crea les entitats `Usuari` i `Perfil` a partir de l'esquema següent. Els identificadors són assignats pel programa.

```text
COMPTES_USUARI(id PK, nom, correu_electronic UNIQUE)
PERFIL(id PK, biografia, usuari_id NOT NULL UNIQUE FK → COMPTES_USUARI.id)
```

En `Usuari`, mapa la columna `correu_electronic` amb l'atribut `correu`. Cada perfil pertany a un usuari i un usuari pot tindre un perfil o cap. Mapa la relació en els dos sentits. Indica quin camp porta `@JoinColumn` i quina restricció SQL impedix que un usuari tinga més d'un perfil.

### Solució

**`Usuari.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "COMPTES_USUARI")
public class Usuari {
    @Id
    private Long id;

    private String nom;

    @Column(name = "correu_electronic", unique = true)
    private String correu;

    @OneToOne(mappedBy = "usuari")
    private Perfil perfil;

    protected Usuari() {
    }
}
```

**`Perfil.java`**

```java
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "PERFIL")
public class Perfil {
    @Id
    private Long id;

    private String biografia;

    @OneToOne(optional = false)
    @JoinColumn(name = "usuari_id", nullable = false, unique = true)
    private Usuari usuari;

    protected Perfil() {
    }
}
```

`Perfil.usuari` porta `@JoinColumn` perquè `usuari_id` està en la taula `PERFIL`. `NOT NULL` obliga cada perfil a tindre un usuari i `UNIQUE (usuari_id)` impedix que dos perfils apunten al mateix usuari. Un usuari pot existir sense cap fila associada en `PERFIL`.

## 7. Matrícules amb taula d'unió

### Enunciat

Cada alumne es pot matricular en diversos cursos i cada curs pot tindre diversos alumnes. Partix de l'entitat `Alumne` de l'exercici 2 i crea l'entitat `Curs` per a `CURS(id PK, nom)`, amb un `id` assignat pel programa. La taula d'unió és esta.

```text
ALUMNE_CURS(alumne_id FK → ALUMNE.id, curs_id FK → CURS.id)
PRIMARY KEY (alumne_id, curs_id)
```

Declara `Alumne.cursos` com a col·lecció propietària i afig la col·lecció inversa en `Curs`. Usa `@ManyToMany` en els dos sentits. Indica quina de les dues claus foranes va en `joinColumns` i quina en `inverseJoinColumns` dins de `@JoinTable`. Escriu el nom del camp propietari en `mappedBy`.

### Solució

En **`Alumne.java`**, afig estos imports.

```java
import jakarta.persistence.JoinColumn;
import jakarta.persistence.JoinTable;
import jakarta.persistence.ManyToMany;

import java.util.HashSet;
import java.util.Set;
```

Dins de la classe, afig la col·lecció propietària.

```java
@ManyToMany
@JoinTable(
    name = "ALUMNE_CURS",
    joinColumns = @JoinColumn(name = "alumne_id"),
    inverseJoinColumns = @JoinColumn(name = "curs_id")
)
private Set<Curs> cursos = new HashSet<>();
```

**`Curs.java`**

```java
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.Table;

import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "CURS")
public class Curs {
    @Id
    private Long id;

    private String nom;

    @ManyToMany(mappedBy = "cursos")
    private Set<Alumne> alumnes = new HashSet<>();

    protected Curs() {
    }
}
```

`joinColumns` conté `alumne_id` perquè `Alumne` és l'entitat que declara la taula d'unió. `inverseJoinColumns` conté `curs_id` perquè apunta al curs. En `Curs`, `mappedBy = "cursos"` indica quin camp d'`Alumne` controla el vincle.

## 8. Matrícules amb entitat pròpia

### Enunciat

En una altra versió del mateix model, la taula d'unió ha de guardar també la data i l’estat de cada matrícula. Es farà servir esta taula en lloc d'`ALUMNE_CURS`.

```text
MATRICULA(id PK, alumne_id NOT NULL FK → ALUMNE.id,
          curs_id NOT NULL FK → CURS.id, data_matricula DATE NOT NULL,
          estat TEXT NOT NULL)
UNIQUE (alumne_id, curs_id)
```

Crea l'entitat `Matricula`. La base de dades genera l'`id`. Mapa la columna `data_matricula` amb el camp `dataMatricula` de tipus `LocalDate` (de `java.time`). Mapa les referències a l'alumne i al curs. Substituïx les col·leccions de l'exercici anterior per col·leccions de matrícules. Dibuixa un esquema amb les tres entitats i indica les cardinalitats. Explica per què ara la data és un atribut de `Matricula` i què faltaria si només mantingueres la col·lecció de cursos de l'exercici anterior.

Crea l'enumeració `EstatMatricula` amb els valors `PENDENT` i `CONFIRMADA`. Mapa el camp `estat` de `Matricula` perquè a la columna es guarde el nom de la constant. Indica quina anotació i quina opció has usat i quin valor es guardarà si el camp val `EstatMatricula.CONFIRMADA`.

### Solució

**`EstatMatricula.java`**

```java
public enum EstatMatricula {
    PENDENT,
    CONFIRMADA
}
```

**`Matricula.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.time.LocalDate;

@Entity
@Table(name = "MATRICULA",
        uniqueConstraints = @UniqueConstraint(columnNames = {"alumne_id", "curs_id"}))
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

    // La columna guarda el nom de la constant, per exemple CONFIRMADA.
    @Enumerated(EnumType.STRING)
    @Column(name = "estat", nullable = false)
    private EstatMatricula estat;

    protected Matricula() {
    }
}
```

En `Alumne.java` i `Curs.java`, elimina els imports que s'usaven només en les col·leccions de l'exercici 7 i afig els següents.

```java
import jakarta.persistence.OneToMany;

import java.util.ArrayList;
import java.util.List;
```

En **`Alumne.java`**, substituïx `cursos` per esta col·lecció.

```java
@OneToMany(mappedBy = "alumne")
private List<Matricula> matricules = new ArrayList<>();
```

En **`Curs.java`**, substituïx `alumnes` per esta col·lecció.

```java
@OneToMany(mappedBy = "curs")
private List<Matricula> matricules = new ArrayList<>();
```

```text
Alumne (1) -------- (N) Matricula (N) -------- (1) Curs
```

La data i l'estat descriuen la matrícula d'un alumne en un curs concret. Amb una col·lecció de cursos sabríem en quins cursos està matriculat l'alumne. Amb l'entitat `Matricula` podem consultar també la data i l'estat de cada vincle.

`@Enumerated(EnumType.STRING)` fa que el valor `EstatMatricula.CONFIRMADA` es guarde com a `CONFIRMADA` en la columna `estat`.

## 9. Relacions encadenades entre clients, comandes i línies

### Enunciat

Crea les entitats `Client`, `Comanda` i `Linia` a partir de l'esquema següent. Els identificadors són assignats pel programa.

```text
CLIENT(id PK, nom)
COMANDES_CLIENT(id PK, data_comanda DATE NOT NULL, client_id NOT NULL FK → CLIENT.id)
LINIA(id PK, producte, quantitat INTEGER NOT NULL,
      comanda_id NOT NULL FK → COMANDES_CLIENT.id)
```

Mapa les dues relacions en els dos sentits. Cada comanda pertany a un client i cada línia pertany a una comanda. Des d'un client s'han de poder consultar les seues comandes i, des d'una comanda, les seues línies. En `Comanda`, mapa la columna `data_comanda` amb l'atribut `data` de tipus `LocalDate`. Indica quins camps són propietaris de les dues relacions i en quina taula està cada clau forana.

### Solució

**`Client.java`**

```java
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "CLIENT")
public class Client {
    @Id
    private Long id;

    private String nom;

    @OneToMany(mappedBy = "client")
    private List<Comanda> comandes = new ArrayList<>();

    protected Client() {
    }
}
```

**`Comanda.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "COMANDES_CLIENT")
public class Comanda {
    @Id
    private Long id;

    @Column(name = "data_comanda", nullable = false)
    private LocalDate data;

    @ManyToOne(optional = false)
    @JoinColumn(name = "client_id", nullable = false)
    private Client client;

    @OneToMany(mappedBy = "comanda")
    private List<Linia> linies = new ArrayList<>();

    protected Comanda() {
    }
}
```

**`Linia.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "LINIA")
public class Linia {
    @Id
    private Long id;

    private String producte;

    @Column(nullable = false)
    private int quantitat;

    @ManyToOne(optional = false)
    @JoinColumn(name = "comanda_id", nullable = false)
    private Comanda comanda;

    protected Linia() {
    }
}
```

`Comanda.client` controla `COMANDES_CLIENT.client_id` i `Linia.comanda` controla `LINIA.comanda_id`. Les col·leccions de `Client` i `Comanda` indiquen el nom de la referència propietària amb `mappedBy`.

## Exercici d'ampliació. Usuaris i rols amb clau composta

### Enunciat

Un usuari pot tindre diversos rols i un rol es pot assignar a diversos usuaris. La parella d'identificadors és la clau primària de la taula intermèdia.

```text
USUARI(id PK, nom, email UNIQUE)
ROL(id PK, nom UNIQUE)
USUARI_ROL(usuari_id NOT NULL FK → USUARI.id, rol_id NOT NULL FK → ROL.id)
PRIMARY KEY (usuari_id, rol_id)
```

Crea `Usuari`, `Rol` i `UsuariRol`. Els identificadors d'usuari i de rol els assigna el programa. Reflectix les restriccions `UNIQUE` de l'esquema. Mapa `UsuariRol` amb dues relacions `@ManyToOne` i representa la seua clau amb `@Embeddable` i `@EmbeddedId`. Usa `@MapsId` per indicar quina part de la clau aporta cada relació. Inclou `equals()` i `hashCode()` en la classe de la clau.

### Solució

Este exercici usa la seua pròpia classe `Usuari`, ajustada a les columnes del seu enunciat.

**`Usuari.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "USUARI")
public class Usuari {
    @Id
    private Long id;

    private String nom;

    @Column(unique = true)
    private String email;

    protected Usuari() {
    }
}
```

**`Rol.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "ROL")
public class Rol {
    @Id
    private Long id;

    @Column(unique = true)
    private String nom;

    protected Rol() {
    }
}
```

**`UsuariRolId.java`**

```java
import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;

import java.io.Serializable;
import java.util.Objects;

@Embeddable
public class UsuariRolId implements Serializable {
    @Column(name = "usuari_id")
    private Long usuariId;

    @Column(name = "rol_id")
    private Long rolId;

    public UsuariRolId() {
    }

    @Override
    public boolean equals(Object altre) {
        if (altre instanceof UsuariRolId clau) {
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
import jakarta.persistence.EmbeddedId;
import jakarta.persistence.Entity;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.MapsId;
import jakarta.persistence.Table;

@Entity
@Table(name = "USUARI_ROL")
public class UsuariRol {
    @EmbeddedId
    private UsuariRolId id = new UsuariRolId();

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

La clau primària és la parella `(usuari_id, rol_id)`. En guardar un `UsuariRol`, JPA pren l'identificador d'`usuari` per omplir `id.usuariId` i el de `rol` per omplir `id.rolId`. `equals()` compara els dos valors i `hashCode()` els usa per calcular el codi de la clau.
