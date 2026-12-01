---
title: "3.1. Introducció i pràctica guiada"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 10
---

# 3.1. Introducció i pràctica guiada

Amb JDBC escrivíem el SQL i llegíem les files del `ResultSet`. Ara farem les operacions amb objectes Java. Consultarem **Jaume Valls**, donarem d'alta **Pepe Aragó** i el traslladarem de Desenvolupament a Recursos Humans. En cada pas comprovarem què fa Hibernate i què queda guardat en SQLite.

### Arquitectura de Hibernate en un colp d'ull

**JPA** és l'estàndard que definix les operacions de persistència i les anotacions que usem des de Java. La **persistència** permet guardar les dades dels objectes perquè les puguem recuperar quan tornem a executar el programa. **Hibernate ORM** implementa JPA. És l'eina que llig el **mapatge** de les classes, és a dir, la correspondència entre els objectes Java i les files de les taules.

```text
Arrancada
persistence.xml → configuració de Hibernate → EntityManagerFactory

Per fer una operació
EntityManagerFactory → crea un EntityManager

Consulta
Codi Java → EntityManager → Hibernate → controlador JDBC → SQLite
```

- **`persistence.xml`** indica quines classes s'han de mapar, quin proveïdor s'utilitza i on està la base de dades.
- **`EntityManagerFactory`** és la fàbrica que es crea en arrancar amb eixa configuració. Es reutilitza per obrir els gestors que necessita el programa.
- **`EntityManager`** és el gestor amb què el codi demana una operació, com ara buscar un empleat pel seu NIF. Cada gestor manté el seu **context de persistència**, el conjunt d'objectes que té associats i dels quals pot seguir els canvis.

Si demanem a l'`EntityManager` que busque Jaume, Hibernate genera un `SELECT` i el controlador JDBC l'executa en SQLite. El resultat torna en sentit contrari. Hibernate llig la fila i ens retorna un objecte `Empleat`.

## 1. Posada en marxa del projecte

1. Descarrega i descomprimix el [projecte d'Empleats i Departaments](hibernate-empresa-guiat.zip). Obri el `pom.xml` en IntelliJ com a projecte Maven amb un JDK 17 o posterior. El `pom.xml` declara les biblioteques del projecte, entre elles Hibernate i el controlador JDBC de SQLite.
2. Obri `src/main/java/ada/empresa/Practica.java` i executa el `main` amb el triangle verd. El directori de treball ha de ser la carpeta on estan el `pom.xml` i `empresa.sqlite`. El programa busca el fitxer de la base de dades a partir d'eixa carpeta.
3. En la consola, busca el missatge `Connexió correcta. Empleats: 6`. La plantilla només fa una lectura per comprovar que pot accedir a les dades inicials.

### Què executa la plantilla?

El `main` és el punt per on comença el programa. `Persistence.createEntityManagerFactory("empresa")` llig la configuració que té eixe nom, inicialitza Hibernate i retorna la fàbrica, que guardem en la variable `emf`. El `try (...)` manté la fàbrica disponible dins del bloc i la tanca automàticament en acabar.

```java
public static void main(String[] args) {
    try (EntityManagerFactory emf = Persistence.createEntityManagerFactory("empresa")) {
        comprovaConnexio(emf);
    }
}
```

El nom `empresa` ix de l'atribut `name` en `src/main/resources/META-INF/persistence.xml`. Un grup de configuració identificat per un nom s'anomena **unitat de persistència**. Maven inclou els fitxers de `src/main/resources` quan prepara el projecte i JPA busca el fitxer en `META-INF/persistence.xml`. En eixe grup pots localitzar el proveïdor Hibernate, les classes `Empleat` i `Departament`, la URL d'`empresa.sqlite` i el controlador de SQLite. També hi ha el **dialecte**, que indica a Hibernate quina sintaxi SQL ha d'usar.

El mètode `comprovaConnexio()` rep la fàbrica i li demana un gestor amb `emf.createEntityManager()`. Amb eixe gestor executa un recompte de les files d'`Empleats`.

```java
private static void comprovaConnexio(EntityManagerFactory emf) {
    try (EntityManager em = emf.createEntityManager()) {
        Number total = (Number) em.createNativeQuery("SELECT COUNT(*) FROM Empleats")
                .getSingleResult();
        System.out.printf("Connexió correcta. Empleats: %d%n", total.longValue());
    }
}
```

`createNativeQuery()` executa una consulta escrita directament en SQL. `getSingleResult()` recupera el resultat únic de `COUNT(*)`, que en este cas tractem com un `Number`. El `printf` mostra el recompte. Quan acaba el `try` del mètode, es tanca el gestor. La fàbrica continua oberta en el `main` i la reutilitzarem en els passos següents.

## 2. Mapatge d'Empleat i Departament

En la taula `Empleats`, Jaume té `IdDepartament = 2`. Per trobar el nom del departament en SQL, busquem el mateix identificador en la taula `Departaments`. En Java podem seguir la referència `Empleat.departament` fins a l'objecte `Departament` i llegir-ne el nom. Eixa diferència entre una **clau forana** i una **referència a un objecte** és un exemple del **desfasament objecte-relacional**.

### Dades inicials

Les claus primàries són `Departaments.IdDepartament` i `Empleats.NIF`. La clau forana `Empleats.IdDepartament` apunta a `Departaments.IdDepartament`. El NIF es declara com a `VARCHAR(9)`, els identificadors de departament són enters i `Salari` és de tipus `REAL`. El fitxer `empresa.sql` del ZIP conté la creació de les taules i les dades següents.

**Departaments**

| IdDepartament | NomDepartament | Responsable |
| --- | --- | --- |
| 1 | Recursos Humans | Marta Pérez |
| 2 | Desenvolupament | Jaume Martí |
| 3 | Comptabilitat | Fina Soler |

**Empleats**

| NIF | Nom | Cognoms | Salari | IdDepartament |
| --- | --- | --- | ---: | --- |
| 123456789 | Pep | Martínez González | 2500,50 | 1 |
| 987654321 | Marta | Soler Sánchez | 3000,75 | 2 |
| 111111111 | Fina | Valls Beltran | 3000,75 | 3 |
| 222222222 | Josefa | Beltran Benedito | 3000,75 | 1 |
| 333333333 | Jaume | Valls Abad | 3000,75 | 2 |
| 444444444 | Sergi | Navarro Pérez | 2000,00 | 3 |

### Anotacions del projecte

Obri `Empleat.java` i `Departament.java` en `src/main/java/ada/empresa`. Són les dues **entitats** del projecte. Una entitat és una classe que JPA pot associar amb les dades de la base. Les anotacions que trobaràs en estos fitxers descriuen eixa correspondència.

| Anotació | Funció en les nostres classes |
| --- | --- |
| `@Entity` i `@Table` | `@Entity` marca la classe com a entitat i `@Table` indica la taula que li correspon. |
| `@Id` | Indica quin camp identifica la fila. En `Empleat` és el NIF. En `Departament` és l'identificador del departament. |
| `@Column` | Relaciona un atribut Java amb una columna. Per exemple, `Departament.nom` correspon a `NomDepartament`. |
| `@GeneratedValue(strategy = GenerationType.IDENTITY)` | Indica que la base genera l'identificador d'un departament nou en inserir-lo. En l'alta de Pepe, el NIF el passarà el nostre codi. |

Les classes ja tenen un constructor sense paràmetres perquè Hibernate en puga crear objectes quan llig files. L'atribut `departament` d'`Empleat` està declarat així:

```java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "IdDepartament")
private Departament departament;
```

`@ManyToOne` indica que molts empleats poden pertànyer al mateix departament. `@JoinColumn` indica que el vincle es guarda en la columna `IdDepartament` d'`Empleats`. `fetch = FetchType.LAZY` permet que Hibernate ajorne la lectura del departament fins que en necessitem les dades. En la consulta veurem per què això importa.

## 3. Lectura d'un empleat i del seu departament

El NIF de Jaume és `333333333`. Busca'l en la taula inicial i comprova quina fila de `Departaments` li correspon. Ara farem la mateixa consulta des de Java.

En `Practica.java`, afig este mètode dins de la classe, fora del `main` i de `comprovaConnexio()`. Rep la fàbrica i un NIF perquè es puga reutilitzar per a qualsevol empleat.

```java
private static void mostraEmpleat(EntityManagerFactory emf, String nif) {
    try (EntityManager em = emf.createEntityManager()) {
        Empleat empleat = em.find(Empleat.class, nif);
        if (empleat == null) {
            System.out.printf("No hi ha cap empleat amb el NIF %s%n", nif);
            return;
        }

        Departament departament = empleat.getDepartament();
        String nomDepartament = departament == null ? "Sense departament" : departament.getNom();
        System.out.printf("%s treballa a %s%n", empleat.getNom(), nomDepartament);
    }
}
```

- **`em.find(Empleat.class, nif)`** busca una fila per clau primària. `Empleat.class` indica quina classe volem recuperar i `nif` és el valor que busquem. Si no hi ha cap fila, retorna `null`. El `return` acaba el mètode en eixe cas.
- **`empleat.getDepartament()`** accedix al departament associat. L'expressió `condició ? valorSiCert : valorSiFals` tria entre el text `Sense departament` i el nom del departament. Consultem el nom abans de tancar el gestor perquè Hibernate pot necessitar llegir-lo de SQLite en eixe moment.
- **`System.out.printf()`** col·loca el nom de l'empleat i el del departament en els dos `%s`. El `%n` acaba la línia.

Dins del `try` del `main`, just després de `comprovaConnexio(emf);`, afig:

```java
mostraEmpleat(emf, "333333333");
```

Executa el programa. En la consola voràs els `SELECT` i el missatge `Jaume treballa a Desenvolupament`. El recompte continua sent de sis empleats perquè només els hem consultat.

## 4. Inserció d'un empleat

Ara guardarem **Pepe Aragó** en Desenvolupament. Com que anem a escriure en la base de dades, agrupem el canvi en una **transacció**. Amb `begin()` la iniciem, amb `commit()` confirmem l'operació i amb `rollback()` la revertim si falla i encara està activa. El projecte usa `RESOURCE_LOCAL` en `persistence.xml`, que permet al programa controlar la transacció directament.

En `Practica.java`, afig `import jakarta.persistence.EntityTransaction;` amb la resta d'imports. Dins de la classe, damunt del `main`, declara la constant amb el NIF de l'empleat nou:

```java
private static final String NIF = "555555555";
```

Afig el mètode següent al costat de `mostraEmpleat()`.

```java
private static void guardaEmpleat(EntityManagerFactory emf) {
    try (EntityManager em = emf.createEntityManager()) {
        EntityTransaction tx = em.getTransaction();
        tx.begin();
        try {
            if (em.find(Empleat.class, NIF) == null) {
                Departament departament = em.find(Departament.class, 2);
                if (departament == null) {
                    throw new IllegalStateException("Falta el departament amb identificador 2");
                }

                Empleat empleat = new Empleat(NIF, "Pepe", "Aragó", 2200.0, departament);
                em.persist(empleat);
            }
            tx.commit();
        } catch (RuntimeException error) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw error;
        }
    }
}
```

El mètode obri un gestor i obté la transacció amb `em.getTransaction()`. El primer `find()` comprova si el NIF ja està guardat. Si no existix, el segon busca el departament `2`. Si falta eixe departament, llancem una excepció perquè sense ell no podem completar l'alta.

`new Empleat(...)` crea l'objecte en memòria i li passa la referència a Desenvolupament. `em.persist(empleat)` incorpora l'objecte nou al context perquè es guarde. En este exemple, Hibernate envia l'`INSERT` pendent en confirmar la transacció. El bloc `catch` gestiona els errors i, amb `throw error`, els comunica a qui ha cridat el mètode. El `try` exterior tanca el gestor.

En el `try` del `main`, afig `guardaEmpleat(emf);` després de la consulta de Jaume. En executar el programa amb les dades inicials, busca l'`INSERT`. Els `?` indiquen on JDBC rep els valors de la sentència. Si tornes a executar el programa, la comprovació del NIF evita duplicar la fila.

### Comprovació en SQLite

Obri `empresa.sqlite` amb un client SQLite i executa:

```sql
SELECT Nom, Cognoms, IdDepartament
FROM Empleats
WHERE NIF = '555555555';
```

La consulta ha de mostrar `Pepe`, `Aragó` i `2`. En Java hem passat l'objecte `Departament`. En SQLite s'ha guardat la seua clau primària.

## 5. Actualització d'una relació N:1 amb JPA

Canvia Pepe de Desenvolupament a Recursos Humans. Al contrari que en l'alta, l'empleat ja està guardat. Quan el recuperes amb `find()`, queda gestionat en el context. Si li assignes un altre departament dins de la transacció, Hibernate pot detectar el canvi i actualitzar la clau forana.

1. En `Empleat.java`, dins de la classe, afig `setDepartament(Departament departament)`. Este mètode ha d'assignar el valor rebut al camp de l'objecte.
2. En `Practica.java`, escriu `canviaDepartament(EntityManagerFactory emf)` seguint el patró de transacció de `guardaEmpleat()`. Busca Pepe pel NIF i Recursos Humans per l'identificador `1`. Si falta alguna de les dues files, llança una excepció. Si les trobes, assigna el departament amb el setter i confirma la transacció.
3. En el `try` del `main`, afig `canviaDepartament(emf);` després de `guardaEmpleat(emf);`. A continuació, afig `mostraEmpleat(emf, NIF);` per comprovar el resultat amb un gestor nou.
4. Si Pepe encara estava en Desenvolupament, voràs l'`UPDATE` i el missatge `Pepe treballa a Recursos Humans`. Repetix la consulta SQL del punt 4. La mateixa fila ha de tindre `IdDepartament = 1`.

**Raona.** En l'alta has cridat `persist()`. Per què el canvi de departament es guarda només amb l'assignació de la referència i el `commit()`?

## Restauració de les dades inicials

Per repetir la pràctica, para el programa i tanca el client SQLite si té la base oberta. Renomena `empresa.sqlite` per conservar la teua còpia. Copia `empresa-inicial.sqlite` al mateix directori i posa a la còpia el nom `empresa.sqlite`. Si vols observar l'alta abans del canvi, comenta temporalment la crida a `canviaDepartament(emf);`.

En el [3.2. JPA i mapatge de relacions]({% link 2BDARelacionals/3_2JPA.md %}) estudiarem amb més detall les operacions i el mapatge. L'[annex de configuració]({% link 2BDARelacionals/3AnnexHibernate.md %}) explica com es prepara un projecte com este.
