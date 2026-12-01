---
title: "3.1. Introducció i pràctica guiada"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 10
---

# 3.1. Introducció i pràctica guiada

## 1. Què volem fer?

Volem guardar **Vicent Ferrandis Roig** com a empleat de Desenvolupament. En els exercicis de JDBC, hauríem escrit un `INSERT` i li hauríem passat les dades de Vicent i l'identificador del departament. Amb els valors posats directament, la sentència seria esta:

```sql
INSERT INTO Empleats (NIF, Nom, Cognoms, Salari, IdDepartament)
VALUES ('555555555', 'Vicent', 'Ferrandis Roig', 2200.0, 2);
```

La columna `IdDepartament` guarda el número `2`. En Java, podem representar eixa mateixa relació amb una referència: l'atribut `Empleat.departament` conté un objecte `Departament`. Així, a partir d'un empleat podem consultar el nom del seu departament. Esta diferència entre una referència Java i una clau forana és un exemple del **desfasament objecte-relacional**.

### Com relacionem la classe i la taula?

En el projecte que descarregaràs, les classes `Empleat` i `Departament` ja tenen les anotacions que expliquen com es corresponen amb les taules.

| Anotació en `Empleat` | Què indica en este exemple |
| --- | --- |
| `@Entity` | Els objectes d'esta classe es poden guardar i recuperar. Una classe preparada d'esta manera s'anomena **entitat**. |
| `@Table(name = "Empleats")` | Els objectes es guarden com a files de la taula `Empleats`. |
| `@Id` en el camp `nif` | El NIF identifica cada empleat. |
| `@ManyToOne` en el camp `departament` | Molts empleats poden pertànyer al mateix departament. |
| `@JoinColumn(name = "IdDepartament")` | El número del departament es guarda en la columna `IdDepartament` d'`Empleats`. |

Això és el **mapatge objecte-relacional**. **JPA** (*Jakarta Persistence*) definix les anotacions i les operacions que podem fer amb les entitats. **Hibernate ORM** és l'eina que les implementa en el projecte. Quan guardem Vicent, Hibernate llig el mapatge, obté l'identificador del seu departament i genera l'`INSERT`. Després l'executa a través de JDBC, el mecanisme de connexió amb la base de dades que ja hem usat.

### Estructura i dades inicials

El projecte porta les taules dels exercicis de JDBC. `Departaments.IdDepartament` i `Empleats.NIF` són les claus primàries. `Empleats.IdDepartament` és la clau forana que apunta a `Departaments.IdDepartament`.

El NIF es declara com a `VARCHAR(9)` i es guarda com a text. Els identificadors de departament són enters i el salari es guarda en una columna `REAL`.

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

Vicent encara no apareix entre les dades inicials. Eixa serà la fila que crearàs. El fitxer `empresa.sql` del projecte conté el `CREATE TABLE` de les dues taules i els `INSERT` que les omplin.

## 2. Com li demanem a Hibernate que guarde Vicent?

El programa usa un **`EntityManager`** per buscar i guardar entitats. En el codi, la variable `em` representa este gestor. Quan el gestor recupera una entitat o li indiquem que en guarde una de nova, la incorpora al seu **context de persistència**. És el conjunt d'objectes que té sota control i dels quals pot detectar els canvis.

Per guardar Vicent, el codi fa estes tres operacions:

```java
Departament departament = em.find(Departament.class, 2);
Empleat vicent = new Empleat("555555555", "Vicent", "Ferrandis Roig", 2200.0, departament);
em.persist(vicent);
```

1. **Busca el departament.** `find(Departament.class, 2)` demana el departament amb clau primària `2`. Així obtenim l'objecte que representa Desenvolupament.
2. **Crea Vicent.** El constructor rep les dades de l'empleat i l'objecte `departament`. En eixe moment, Vicent és un objecte Java nou.
3. **Indica que s'ha de guardar.** Amb `persist(vicent)`, el gestor incorpora l'empleat al context de persistència. Hibernate ja sap de quina entitat ha de preparar la inserció.

L'escriptura es fa dins d'una **transacció**, que permet confirmar o revertir els canvis d'una operació. El programa la inicia amb `begin()`. En este exemple, quan crida `commit()`, Hibernate envia l'`INSERT` pendent i es confirma la transacció. Si l'operació falla i la transacció continua activa, el programa fa `rollback()` per revertir-la.

**Fixa't en el canvi.** Al constructor li hem passat l'objecte `departament`. En la fila d'`Empleats`, Hibernate guardarà el seu identificador, `2`.

## 3. Obri el projecte i comprova la connexió

El projecte ja inclou el mapatge d'`Empleat` i `Departament`, la configuració de Hibernate i la base de dades. El `main` inicial comprova la connexió. Tu hi afegiràs els mètodes per guardar, recuperar i modificar Vicent.

1. Descarrega i descomprimix el [projecte d'Empleats i Departaments](hibernate-empresa-guiat.zip).
2. Obri el fitxer `pom.xml` amb IntelliJ com a projecte Maven i usa un JDK 17 o posterior. El `pom.xml` indica quines biblioteques necessita el projecte, entre elles Hibernate i el controlador de SQLite.
3. Obri `src/main/java/ada/empresa/Practica.java` i prem el triangle verd del mètode `main`. El directori de treball ha de ser la carpeta on estan `pom.xml` i `empresa.sqlite`. És allí on el programa busca la base de dades.

La plantilla executa un `SELECT COUNT(*)` sobre `Empleats` i mostra:

```text
Connexió correcta. Empleats: 6
```

La consulta només compta les files que ja hi ha. Si veus eixe resultat, pots començar a escriure la pràctica.

### D'on ix el gestor?

Ja sabem què fa un `EntityManager`. En la plantilla n'usem un per comprovar la connexió. Després n'obrirem un per guardar Vicent i un altre per recuperar-lo. Per crear-los, JPA ens dona una **`EntityManagerFactory`**. És una fàbrica perquè la seua funció és crear gestors. El programa la prepara una sola vegada i la passa als mètodes que la necessiten.

`Persistence.createEntityManagerFactory("empresa")` crea la fàbrica i inicia Hibernate amb la configuració que li correspon. La guardem en la variable `emf`. El nom `"empresa"` ix de `persistence.xml`, el fitxer que indica que el programa usa Hibernate, quines classes són entitats i com connectar-se a SQLite. Un grup de configuració identificat per un nom s'anomena **unitat de persistència**.

En el projecte, el fitxer està en `src/main/resources/META-INF/persistence.xml`. `src/main/resources` conté els fitxers que Maven posa a disposició del programa quan s'executa. JPA busca `persistence.xml` dins de la carpeta `META-INF` per convenció. Pots obrir el fitxer i buscar `name="empresa"` per veure d'on ix el nom que apareix en el codi.

Este és el `main`, el punt d'entrada de `Practica.java`:

```java
public static void main(String[] args) {
    try (EntityManagerFactory emf = Persistence.createEntityManagerFactory("empresa")) {
        comprovaConnexio(emf);
    }
}
```

El `try (...)` manté la fàbrica disponible mentre s'executen les operacions del programa. Quan s'acaba el bloc, Java la tanca automàticament.

## 4. Guarda Vicent dins d'una transacció

En `Practica.java`, importa `jakarta.persistence.EntityTransaction`. Dins de la classe, just damunt del `main`, declara el NIF que usaran els mètodes de la pràctica.

```java
private static final String NIF = "555555555";
```

Escriu el mètode següent dins de la classe `Practica`, fora del `main` i de `comprovaConnexio()`. Després, afig la crida `guardaEmpleat(emf);` dins del `try` del `main`, just després de `comprovaConnexio(emf);`.

Quan cridem `guardaEmpleat(emf)`, el mètode usa la fàbrica per crear el gestor amb `emf.createEntityManager()`. Amb `em.getTransaction()` obté la transacció i la guarda en la variable `tx`. La configuració de la pràctica, `RESOURCE_LOCAL`, permet que el programa gestione directament esta transacció.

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

                Empleat empleat = new Empleat(NIF, "Vicent", "Ferrandis Roig", 2200.0, departament);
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

En el codi complet, hi ha dues comprovacions abans de la inserció:

- Si `find(Empleat.class, NIF)` troba Vicent, el mètode se salta la inserció. Així podem executar el projecte més d'una vegada amb la mateixa base.
- Si Vicent és nou, el mètode busca Desenvolupament. Si eixe departament falta, llança una excepció. El bloc `catch` revertix la transacció si encara està activa i comunica l'error. El `try (...)` exterior tanca el gestor.

Torna a executar el programa. Després del recompte inicial i dels `SELECT` de comprovació, ha d'aparéixer un `INSERT` en la consola. Els `?` són paràmetres que Hibernate envia a JDBC. Comprova que el NIF `555555555` figura en `Empleats` i que la seua clau forana val `2`. Si tornes a executar-lo amb la mateixa base, el recompte inicial serà `7` i el mètode no repetirà l'`INSERT`.

## 5. Recupera Vicent i mostra on treballa

Afig a `Practica.java` el mètode següent, fora dels altres mètodes. En el `main`, crida `mostraEmpleat(emf);` just després de `guardaEmpleat(emf);`. En executar-lo, comprova que després dels `SELECT` apareix `Vicent treballa a Desenvolupament`.

Quan cridem `mostraEmpleat(emf)`, el gestor anterior ja està tancat. Este mètode n'obri un de nou i torna a buscar Vicent per NIF. Així comprovem que l'empleat ha quedat guardat en SQLite.

```java
private static void mostraEmpleat(EntityManagerFactory emf) {
    try (EntityManager em = emf.createEntityManager()) {
        Empleat empleat = em.find(Empleat.class, NIF);
        Departament departament = empleat.getDepartament();
        String nomDepartament = departament == null ? "Sense departament" : departament.getNom();
        System.out.printf("%s treballa a %s%n", empleat.getNom(), nomDepartament);
    }
}
```

`getDepartament()` permet accedir al departament. En el mapatge de la relació, `LAZY` permet que Hibernate n'ajorne la lectura fins que necessitem les dades. Per això consultem el nom dins del bloc que manté el gestor obert. Si l'empleat no té departament, el programa mostra `Sense departament`.

## 6. Canvia Vicent de departament

Ara modificaràs un empleat que ja existix. Quan `find()` el retorna, l'empleat ja està gestionat. Si li assignes un altre departament dins de la transacció, Hibernate pot detectar el canvi i actualitzar la clau forana quan la confirmes.

1. En `src/main/java/ada/empresa/Empleat.java`, afig un mètode `setDepartament(Departament departament)` que assigne el valor a l'atribut.
2. En `src/main/java/ada/empresa/Practica.java`, afig un mètode `canviaDepartament(EntityManagerFactory emf)`. Reutilitza el patró de transacció de `guardaEmpleat()`. Busca Vicent pel NIF i Recursos Humans per l'identificador `1`. Si alguna fila falta, llança una excepció. Si trobes les dues files, assigna el departament amb el setter i confirma la transacció.
3. En el `main`, crida el nou mètode entre `guardaEmpleat(emf)` i `mostraEmpleat(emf)`. Torna a executar el programa. Si Vicent estava en Desenvolupament, voràs un `UPDATE` i el missatge `Vicent treballa a Recursos Humans`.
4. Comprova amb un client SQLite que esta consulta retorna Vicent amb `IdDepartament = 1`.

   ```sql
   SELECT Nom, IdDepartament
   FROM Empleats
   WHERE NIF = '555555555';
   ```

**Raona.** Quina instrucció Java ha canviat el departament? Quina columna guarda eixa relació? Per què el canvi s'ha guardat encara que el mètode no torna a cridar `persist()`?

## 7. Torna a començar amb les dades inicials

El programa guarda els canvis en `empresa.sqlite`. Si vols tornar a veure l'`INSERT` des del principi, para el programa i tanca la connexió del client SQLite si la tens oberta. En la carpeta del `pom.xml`, canvia el nom de la base de treball `empresa.sqlite` per conservar-la. Fes una còpia d'`empresa-inicial.sqlite` i posa a la còpia el nom `empresa.sqlite`.

Si ja has acabat el canvi de departament i vols observar la inserció i la lectura per separat, comenta temporalment la crida a `canviaDepartament(emf);` que vas afegir al `main`. Torna a activar-la per observar l'`UPDATE`.

### Quan passem a Spring Boot

Reprendrem el canvi de departament quan fem l'API REST. Spring pot preparar la infraestructura de JPA, oferir repositoris i gestionar la transacció amb `@Transactional`. Hibernate continuarà aplicant el mapatge i guardant el canvi de l'entitat.

Continua amb [JPA i el mapatge de relacions]({% link 2BDARelacionals/3_2JPA.md %}) o consulta l'[annex de configuració]({% link 2BDARelacionals/3AnnexHibernate.md %}).
