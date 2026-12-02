---
title: "3.1. Introducció Hibernate i JPA"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 10
---

# 3.1. Introducció i pràctica guiada


## Introducció

### Base de dades de la pràctica

Reutilitzarem la base de dades d'empresa dels exercicis de JDBC. El fitxer `empresa.sqlite` conté les taules `Departaments` i `Empleats`. El fitxer `empresa.sql` del projecte conté les sentències que creen les taules i hi carreguen estes dades.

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

`Departaments.IdDepartament` i `Empleats.NIF` són les **claus primàries** de les dues taules. En `Empleats`, la columna `IdDepartament` és una **clau forana** que apunta a `Departaments.IdDepartament`. Si una fila d'`Empleats` té `IdDepartament = 2`, busquem el `2` en la taula `Departaments` i trobem **Desenvolupament**.

### Desfasament objecte-relacional

Amb JDBC, **relacionàvem les dues taules en una consulta SQL per obtindre el nom del departament**. En Java podem representar la mateixa relació amb una **referència**: un objecte `Empleat` té un atribut `departament` que apunta a un objecte `Departament`.

En SQLite, la fila de l'empleat guarda el número `2`. En Java, l'objecte `Empleat` té una referència a l'objecte que representa el departament **Desenvolupament**. Esta diferència entre una **clau forana** i una **referència entre objectes** és un exemple del **desfasament objecte-relacional**.

### Eines ORM, JPA i Hibernate

Una eina de **mapatge objecte-relacional** (ORM) usa informació sobre les classes i les taules per passar d'una representació a l'altra.     
Quan llig un empleat, pot construir l'objecte Java amb les dades de la fila. Quan ha de guardar el seu departament, pot obtindre l'identificador de l'objecte `Departament` i escriure'l en `Empleats.IdDepartament`.

**JPA** (*Jakarta Persistence*, abans *Java Persistence API*) és una especificació de Java. **Establix unes regles comunes per guardar i recuperar objectes d'una base de dades**. 

- Definix, per exemple, l'anotació `@Table`, una indicació que posem damunt d'una classe per dir a quina taula correspon. També definix els mètodes que podem cridar des de Java per buscar o guardar un objecte.

**Hibernate ORM** és una **biblioteca Java que posem en el projecte perquè faça eixa feina**. 

La biblioteca llig les anotacions de JPA, genera l'SQL i fa servir JDBC per enviar-lo a la base de dades. 

En el nostre cas, si en `Empleat` posem `@Table(name = "Empleats")`, Hibernate llig eixa anotació i sap que ha de buscar les dades de l'empleat en la taula `Empleats` de SQLite.

### Arquitectura bàsica de Hibernate

Per buscar un empleat, el programa necessita un objecte a qui demanar-li la consulta. En JPA, eixe objecte és l'**`EntityManager`**, o gestor d'entitats. Una **entitat** és un objecte d'una classe que hem preparat per guardar en la base de dades, com ara `Empleat`. El gestor permet recuperar i guardar eixos objectes. 

També permet a Hibernate fer el seguiment dels que estan associats al gestor. Així pot detectar el canvi de departament d'un empleat que acabem de recuperar.

En programació, una **fàbrica o factory** és un objecte que té la faena de crear altres objectes. En este projecte, l'`EntityManagerFactory` és la fàbrica i crea objectes `EntityManager`. En el codi, `emf` és la variable de la fàbrica i `em` és la variable del gestor que crea.

Els objectes `EntityManager` són els que fan les consultes i les insercions. La fàbrica només es crea una vegada en arrancar el programa. Cada mètode que necessite un gestor fa la crida a `emf.createEntityManager()` i el tanca quan acaba.

![Arquitectura de Hibernate. En arrancar, la configuració permet crear una EntityManagerFactory, que obri els gestors. En una consulta, el programa demana un empleat a l’EntityManager, Hibernate genera el SELECT, JDBC l’executa i Hibernate convertix la fila de SQLite en un objecte Empleat.](imatges/arquitectura-hibernate.png)

#### Què configura `persistence.xml`?

El fitxer agrupa les opcions de la pràctica amb el nom `empresa`. Quan arranca el programa, li passem eixe nom a JPA perquè carregue este grup.

| Què decidim | Valor en el projecte |
| --- | --- |
| Qui fa el treball de persistència? | El `provider` indica que usarem Hibernate. JPA anomena **proveïdor** la biblioteca que implementa les seues operacions. |
| Quines classes representen les taules? | Les entrades `<class>` registren `Empleat` i `Departament`. Hibernate llig les seues anotacions per saber on va cada dada. |
| On estan les dades i com s'hi arriba? | La URL JDBC apunta a `empresa.sqlite`. El controlador `org.sqlite.JDBC` obri el fitxer, i `foreign_keys=on` activa la comprovació de les claus foranes en la connexió. |
| Quin SQL cal generar? | `SQLiteDialect` indica a Hibernate quina sintaxi SQL i quins tipus de dades pot usar amb SQLite. El controlador JDBC executa eixe SQL. |
| Qui confirma els canvis? | Amb `RESOURCE_LOCAL`, el programa inicia i confirma cada transacció, és a dir, cada grup de canvis que volem guardar junts. Si falla, pot revertir-la. |
| Què farem amb les taules i l'SQL? | Les taules ja estan creades i la generació de taules està desactivada. `hibernate.show_sql` mostra les sentències en la consola i `hibernate.format_sql` les presenta amb salts de línia i sagnat. |

En el gràfic, cada objecte ix d'una crida del nostre programa:

1. **Preparem la fàbrica en arrancar.** `Persistence` és la classe de JPA que carrega la configuració i posa Hibernate en marxa. Quan li passem `"empresa"`, busca el grup amb `name="empresa"` en `persistence.xml`. Allí s'indica que la biblioteca que farà el treball és Hibernate, quines classes representen les taules i com connectar-se a SQLite. JPA anomena **proveïdor** la biblioteca que implementa les seues operacions. Hibernate crea l'`EntityManagerFactory`, que guardem en `emf`.

   ```java
   EntityManagerFactory emf = Persistence.createEntityManagerFactory("empresa");
   ```

   Es a dir, la fàbrica és un objecte que Hibernate ha creat i que sap com generar gestors. La crida a `createEntityManagerFactory()` inicialitza Hibernate i prepara la connexió a SQLite. Si hi ha algun error en la configuració, Hibernate llença una excepció i el programa acaba.

2. **Obrim un gestor quan el necessitem.** La crida `emf.createEntityManager()` crea un `EntityManager` i el retorna. El guardem en `em`. Si més avant necessitem un altre gestor, tornem a fer la mateixa crida sobre `emf`.

   ```java
   EntityManager em = emf.createEntityManager();
   ```

3. **Fem l'operació amb el gestor.** Quan el programa demana un empleat pel seu NIF, Hibernate usa el mapatge per generar el `SELECT`. El controlador JDBC l'executa en SQLite i Hibernate convertix la fila en l'objecte `Empleat` que rep el programa.

En la pràctica, el `main` crea una sola fàbrica. Cada mètode li demana un gestor i el tanca quan acaba. Així, després de guardar un empleat, podem obrir un gestor nou i comprovar que la fila s'ha desat en SQLite.

## 1. Posada en marxa del projecte

1. Descarrega i descomprimix el [projecte d'Empleats i Departaments](hibernate-empresa-guiat.zip). 
2. En el `pom.xml` s'indica quines biblioteques necessita el projecte, entre elles **Hibernate** i el controlador **JDBC de SQLite.**
3. Executa el programa amb la carpeta del projecte com a directori de treball. El ZIP ja inclou `empresa.sqlite` en eixa carpeta.
4. Comprova que apareix `Connexió correcta. Empleats: 6`. La plantilla només fa un recompte de les files inicials.

### Codi preparat

Obri `Practica.java` i localitza el `main`, el mètode per on comença el programa. Ací pots veure la primera meitat del gràfic en el codi real: es crea la fàbrica i es passa a `comprovaConnexio()` perquè eixe mètode puga obrir un gestor.

```java
public static void main(String[] args) {
    try (EntityManagerFactory emf = Persistence.createEntityManagerFactory("empresa")) {
        comprovaConnexio(emf);
    }
}
```

`Persistence.createEntityManagerFactory("empresa")` carrega la configuració `empresa` i inicialitza Hibernate. El resultat és una `EntityManagerFactory`, que guardem en la variable `emf` i passem a `comprovaConnexio(emf)`.

Obri `src/main/resources/META-INF/persistence.xml` i busca l'etiqueta que obri el grup d'opcions.

```xml
<persistence-unit name="empresa" transaction-type="RESOURCE_LOCAL">
```

El valor de `name` és el mateix que passem en `createEntityManagerFactory("empresa")`. Eixe grup d'opcions s'anomena **unitat de persistència**. Maven prepara els fitxers de `src/main/resources` perquè estiguen disponibles en executar el programa. JPA busca el fitxer en la ruta `META-INF/persistence.xml`. `RESOURCE_LOCAL` indica que el programa iniciarà i confirmarà les transaccions des del seu codi. Ho posarem en pràctica en el punt 4.

La prova només comprova que el projecte pot connectar-se a SQLite i que la taula `Empleats` és accessible. Per això usa `COUNT(*)` i mostra un número. En el punt 3 consultarem un empleat concret i recuperarem un objecte `Empleat`.

Dins de `comprovaConnexio()`, la crida `emf.createEntityManager()` crea un gestor, que guardem en la variable `em`.

```java
private static void comprovaConnexio(EntityManagerFactory emf) {
    try (EntityManager em = emf.createEntityManager()) {
        Number total = (Number) em.createNativeQuery("SELECT COUNT(*) FROM Empleats")
                .getSingleResult();
        System.out.printf("Connexió correcta. Empleats: %d%n", total.longValue());
    }
}
```

`createNativeQuery()` prepara una consulta escrita directament en SQL. `getSingleResult()` l'executa i recupera l'únic resultat de `COUNT(*)`. Com que JPA retorna un valor de tipus general `Object` i sabem que el recompte és numèric, fem la conversió `(Number)`. Amb `longValue()` obtenim l'enter que mostra `printf` en la posició de `%d`. El `%n` acaba la línia.

El `try (...)` de cada mètode tanca automàticament el recurs quan acaba el seu bloc. En esta prova, primer es tanca l'`EntityManager`. La fàbrica continua disponible fins al final del `main` i la podem reutilitzar per a les operacions següents.

## 2. Mapatge d'Empleat i Departament

Perquè Hibernate puga recuperar un empleat, ha de saber quina taula ha de consultar i quina columna conté el NIF. Obri `Empleat.java` i `Departament.java` en `src/main/java/ada/empresa` i localitza eixes indicacions en les anotacions.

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

El NIF de Jaume és `333333333`. Busca'l en la taula inicial i seguix `IdDepartament` fins a la fila corresponent de `Departaments`. Eixe és el resultat que esperem obtindre des de Java. Per buscar l'empleat usarem `find()`, el mètode de l'`EntityManager` que recupera una entitat per clau primària.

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

Afig la consulta de Jaume. En acabar este pas, dins del `try` del `main` han de quedar estes dues crides:

```java
comprovaConnexio(emf);
mostraEmpleat(emf, "333333333");
```

Executa el programa. En la consola voràs els `SELECT` i el missatge `Jaume treballa a Desenvolupament`. El recompte continua sent de sis empleats perquè només els hem consultat.

## 4. Inserció d'un empleat

Ara guardarem **Pepe Aragó** en Desenvolupament. Per a donar-lo d'alta cal recuperar el departament, crear l'empleat i confirmar que volem guardar-lo. Una **transacció** delimita eixa operació d'escriptura. Amb `begin()` la iniciem, amb `commit()` confirmem els canvis en la base de dades i amb `rollback()` els revertim si hi ha un error i la transacció encara està activa.

En `Practica.java`, afig `import jakarta.persistence.EntityTransaction;` amb la resta d'imports. Dins del `try` del `main`, just després de la consulta de Jaume, declara una variable amb el NIF de Pepe:

```java
String nifPepe = "555555555";
```

Afig el mètode següent al costat de `mostraEmpleat()`.

```java
private static void guardaEmpleat(EntityManagerFactory emf, String nif) {
    try (EntityManager em = emf.createEntityManager()) {
        EntityTransaction tx = em.getTransaction();
        tx.begin();
        try {
            if (em.find(Empleat.class, nif) == null) {
                Departament departament = em.find(Departament.class, 2);
                if (departament == null) {
                    throw new IllegalStateException("Falta el departament amb identificador 2");
                }

                Empleat empleat = new Empleat(nif, "Pepe", "Aragó", 2200.0, departament);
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

En el codi, `tx` és l'objecte `EntityTransaction` que retorna `em.getTransaction()`. El primer `find()` comprova si el NIF de Pepe ja està guardat. Si ja existix, el codi omet l'alta. Si retorna `null`, el segon `find()` busca el departament `2`. Si falta eixe departament, llancem una excepció perquè sense ell no podem completar l'alta.

`new Empleat(...)` crea l'objecte en memòria i li passa la referència a Desenvolupament. Amb `em.persist(empleat)`, l'`EntityManager` comença a fer el seguiment de Pepe. El conjunt d'objectes que segueix eixe gestor s'anomena **context de persistència**. Pepe forma part d'eixe context i diem que està **gestionat**. En este exemple l'`INSERT` queda pendent fins que cridem `tx.commit()`. En el canvi de departament, Pepe ja existirà i el recuperarem amb `find()`. Eixa crida ens donarà un objecte que ja està gestionat.

Si hi ha un error durant l'alta, el `catch` comprova si la transacció continua activa i fa `rollback()` si cal. `throw error` comunica l'error a qui ha cridat el mètode. El `try` exterior tanca el gestor.

Crida `guardaEmpleat(emf, nifPepe)` perquè l'alta s'execute. El mètode rep el valor de `nifPepe` en el paràmetre `nif`. En acabar este pas, el contingut del `try` del `main` ha de quedar així:

```java
comprovaConnexio(emf);
mostraEmpleat(emf, "333333333");
String nifPepe = "555555555";
guardaEmpleat(emf, nifPepe);
```

Torna a executar el programa. Si Pepe encara no existix, voràs l'`INSERT`. Els `?` indiquen on JDBC rep els valors de la sentència. Si tornes a executar el programa, la comprovació del NIF evita duplicar la fila.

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

1. En `Empleat.java`, afig este mètode dins de la classe. `this.departament` és el camp de l'empleat. El paràmetre `departament` és el valor nou que li assignem.

   ```java
   public void setDepartament(Departament departament) {
       this.departament = departament;
   }
   ```
2. En `Practica.java`, afig este mètode dins de la classe, fora del `main`.

   ```java
   private static void canviaDepartament(EntityManagerFactory emf, String nif) {
       try (EntityManager em = emf.createEntityManager()) {
           EntityTransaction tx = em.getTransaction();
           tx.begin();
           try {
               Empleat empleat = em.find(Empleat.class, nif);
               Departament departament = em.find(Departament.class, 1);

               if (empleat == null || departament == null) {
                   throw new IllegalStateException("Falta l'empleat o el departament");
               }

               empleat.setDepartament(departament);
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

   **Nota.** El `1` és l'identificador de Recursos Humans en la taula `Departaments`. L'empleat que recuperem amb `find()` està gestionat. Quan confirmem la transacció, Hibernate detecta el canvi fet amb `setDepartament()` i actualitza la clau forana.

3. En el `try` del `main`, deixa la declaració i les crides en este orde. L'última obri un gestor nou i torna a llegir Pepe després del canvi.

   ```java
   comprovaConnexio(emf);
   mostraEmpleat(emf, "333333333");
   String nifPepe = "555555555";
   guardaEmpleat(emf, nifPepe);
   canviaDepartament(emf, nifPepe);
   mostraEmpleat(emf, nifPepe);
   ```

4. Si Pepe encara estava en Desenvolupament, voràs l'`UPDATE` i el missatge `Pepe treballa a Recursos Humans`. Repetix la consulta SQL del punt 4. La mateixa fila ha de tindre `IdDepartament = 1`.

**Nota.** En l'alta, `persist()` incorpora l'empleat nou al context de persistència perquè es puga inserir. En el canvi de departament, `find()` ja retorna l'empleat gestionat. Per això, assignar-li el departament nou i confirmar la transacció és suficient perquè Hibernate genere l'`UPDATE`.

## Restauració de les dades inicials

Per repetir la pràctica, para el programa i tanca el client SQLite si té la base oberta. Renomena `empresa.sqlite` per conservar la teua còpia. Copia `empresa-inicial.sqlite` al mateix directori i posa a la còpia el nom `empresa.sqlite`. Si vols observar l'alta abans del canvi, comenta temporalment la crida a `canviaDepartament(emf, nifPepe);`.

## 6. Exercicis d'ampliació

Partix de la pràctica guiada acabada. Fes cada exercici en una còpia del projecte i recupera les dades inicials abans de començar. Pots canviar les crides del `main` i adaptar els mètodes que ja tens.

### Consulta d'altres empleats

Deixa en el `main` la prova de connexió i dues crides a `mostraEmpleat()`. La primera ha de buscar **Marta Soler** i la segona, **Sergi Navarro**. Busca els seus NIF en la taula `Empleats`. Abans d'executar el programa, consulta a quin departament pertany cadascun.

**Comprovació.** La consola ha de mostrar `Marta treballa a Desenvolupament` i `Sergi treballa a Comptabilitat`.

### Canvi de departament amb destinació variable

En el guiat, `canviaDepartament()` busca Recursos Humans amb `em.find(Departament.class, 1)`. Afig un paràmetre `int idDepartament` al mateix mètode i usa'l en el lloc del `1`. Així podràs indicar el departament de destinació des del `main`.

En el `main`, lleva les crides d'alta i canvi de Pepe. Consulta **Jaume Valls**, trasllada'l a **Comptabilitat** i torna'l a consultar.

**Comprovació.** Jaume ha d'aparéixer primer en Desenvolupament i després en Comptabilitat. En SQLite, el seu `IdDepartament` ha de passar de `2` a `3`.

### Canvi de nom d'un atribut Java

En `Departament.java`, renombra l'atribut `nom` a `nomDepartament`. Modifica el cos de `getNom()` perquè retorne l'atribut renombrat. Conserva el nom del mètode i l'anotació `@Column(name = "NomDepartament")`.

En el `main`, deixa la prova de connexió i la consulta de **Marta Soler**. Executa el programa.

**Comprovació.** La consola ha de continuar mostrant `Marta treballa a Desenvolupament`. L'anotació `@Column` indica a Hibernate que el nom es llig de la columna `NomDepartament`, encara que hàgem renombrat el camp Java.

En el [3.2. JPA i mapatge de relacions]({% link 2BDARelacionals/3_2JPA.md %}) estudiarem amb més detall les operacions i el mapatge. L'[annex de configuració]({% link 2BDARelacionals/3AnnexHibernate.md %}) explica com es prepara un projecte com este.
