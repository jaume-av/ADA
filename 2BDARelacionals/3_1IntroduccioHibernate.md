---
title: "3.1. Introducció i pràctica guiada"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 10
---

# 3.1. Introducció i pràctica guiada

## 1. De l'INSERT de JDBC al mapatge d'un objecte

Volem guardar **Vicent Ferrandis Roig** en el departament de Desenvolupament. En els exercicis de JDBC, passaríem a la sentència SQL el NIF, el nom, els cognoms, el salari i l'identificador del departament, que és `2`.

```sql
INSERT INTO Empleats (NIF, Nom, Cognoms, Salari, IdDepartament)
VALUES ('555555555', 'Vicent', 'Ferrandis Roig', 2200.0, 2);
```

En Java, ens interessa que `Empleat.departament` siga una referència a un objecte `Departament`. Així podem preguntar a l'empleat a quin departament pertany i consultar-ne el nom. En la taula `Empleats`, eixa relació és un número en una columna. La diferència entre estes dues maneres de representar les mateixes dades és part del **desfasament objecte-relacional**. També apareix en la direcció contrària. Una província pot tindre una llista de ciutats en Java, mentre que en SQL la llista es recupera buscant les files que apunten a la mateixa província.

### Què fa Hibernate

Una eina de **mapatge objecte-relacional** (ORM) usa la correspondència entre classes i taules per convertir files en objectes i guardar canvis. En el nostre exemple, el mapatge indica tres coses:

- `@Table(name = "Empleats")` relaciona la classe amb la taula.
- `@Id` indica que el NIF identifica cada empleat.
- `@JoinColumn(name = "IdDepartament")` indica en quina columna es guarda l'identificador del departament. `@ManyToOne` expressa que diversos empleats poden apuntar al mateix departament.

**JPA** (*Jakarta Persistence*) definix les anotacions i l'API que usa el programa. **Hibernate ORM** és el motor que implementa eixa API en el projecte. Aplica el mapatge per obtindre l'identificador del departament i executa l'SQL amb el controlador JDBC. El **dialecte** li indica quina forma de SQL pot usar amb cada base de dades.

### Com s'organitzen les peces

Quan executem el programa, primer preparem Hibernate i després li demanem que treballe amb les dades.

1. **Configuració.** El fitxer `persistence.xml` indica quin motor de persistència usem, quines classes representen les taules i on està la base de dades. El programa llig esta configuració en arrancar.
2. **Arrancada.** Amb la configuració, JPA inicialitza Hibernate i ens dona una `EntityManagerFactory`. Li diem *fàbrica* perquè, a partir d'eixe moment, la podem usar per obrir els `EntityManager` que necessite el programa.
3. **Treball amb les dades.** Un `EntityManager` és el punt per on el codi demana buscar o guardar objectes. Quan cal llegir o escriure una fila, Hibernate aplica el mapatge, genera la sentència i usa el controlador JDBC per enviar-la a SQLite.

En esta pràctica, el programa usarà la mateixa fàbrica per obrir dos gestors. Amb el primer guardarà Vicent i amb el segon comprovarà que es pot recuperar de la base de dades. Més avant veurem en el `main` on es crea cada peça.

### Què escrivim en Java

Una **entitat** és una classe que hem preparat perquè JPA puga guardar-ne i recuperar-ne els objectes. Per exemple, podem recuperar una fila d'`Empleats` com un objecte `Empleat`.

Per treballar amb les entitats, el programa obri un **`EntityManager`**. En el codi li diem `em`. Este objecte ens permet buscar entitats i indicar quines volem guardar. Manté un **context de persistència**, on JPA controla els objectes que està gestionant i pot fer el seguiment dels seus canvis.

Abans d'escriure, el programa inicia una **transacció**, que agrupa els canvis que volem confirmar junts. `begin()` l'inicia, `commit()` confirma els canvis i `rollback()` els revertix si l'operació falla i la transacció encara està activa. Dins de la transacció, l'operació central és esta:

```java
Departament departament = em.find(Departament.class, 2);
Empleat vicent = new Empleat("555555555", "Vicent", "Ferrandis Roig", 2200.0, departament);
em.persist(vicent);
```

`find()` recupera el departament per la clau primària. El constructor crea un objecte Java nou. Amb `persist()` l'incorporem al context perquè es guarde. En confirmar la transacció amb `commit()`, Hibernate sincronitza el canvi i executa l'`INSERT`. En Java hem passat l'objecte `departament` i en SQLite quedarà el valor `2` en la columna `IdDepartament`.

## 2. Executa la pràctica guiada

1. Descarrega i descomprimix el [projecte Maven d'Empleats i Departaments](hibernate-empresa-guiat.zip).
2. Obri el fitxer `pom.xml` amb IntelliJ com a projecte Maven. IntelliJ llig les dependències del `pom.xml` i prepara el projecte. Usa un JDK 17 o posterior.
3. Obri `src/main/java/ada/empresa/Practica.java` i prem el triangle verd al costat del mètode `main`. El directori de treball ha de ser la carpeta que conté `pom.xml` i `empresa.sqlite`, perquè el programa busca la base de dades en eixa carpeta.

En la primera execució, localitza l'`INSERT` en la consola. Els `?` són paràmetres que Hibernate envia a JDBC. Després dels `SELECT` de la lectura has de veure:

```text
Vicent treballa a Desenvolupament
```

### Seguix el codi que acabes d'executar

En la carpeta que has descomprimit, hi ha tres fitxers que intervenen en l'execució.

| Fitxer | Per a què servix |
| --- | --- |
| `src/main/resources/META-INF/persistence.xml` | Conté la configuració que JPA llig quan arranca. |
| `empresa.sqlite` | Conté les taules i les dades que Hibernate consulta i actualitza. Està al costat del `pom.xml`. |
| `src/main/java/ada/empresa/Practica.java` | Conté el programa Java. L'execució comença pel mètode `main`. |

#### Prepara Hibernate en el `main`

Obri `persistence.xml` i busca `<persistence-unit name="empresa" transaction-type="RESOURCE_LOCAL">`. Una **unitat de persistència** és un grup de configuració identificat per un nom. La unitat `empresa` indica que el proveïdor és Hibernate, quines classes són entitats i quina connexió porta a `empresa.sqlite`. `RESOURCE_LOCAL` indica que el nostre programa gestionarà les transaccions directament amb l'`EntityManager`.

Ara obri `Practica.java` i llig el `main`.

```java
public static void main(String[] args) {
    try (EntityManagerFactory emf = Persistence.createEntityManagerFactory("empresa")) {
        guardaEmpleat(emf);
        mostraEmpleat(emf);
    }
}
```

`Persistence` és la classe de JPA que posa en marxa la configuració. `createEntityManagerFactory("empresa")` busca la unitat amb eixe nom, inicialitza Hibernate i retorna una **`EntityManagerFactory`**. La guardem en la variable `emf`. La seua funció és crear els `EntityManager` que necessite el programa. Cada mètode rep la mateixa fàbrica i li demana un gestor amb `emf.createEntityManager()`.

El `try (...)` manté la fàbrica oberta mentre s'executen els dos mètodes i la tanca automàticament quan s'ix del bloc, inclús si hi ha una excepció. Primer executem `guardaEmpleat()` i després `mostraEmpleat()`.

#### Guarda Vicent

Este mètode obri un gestor, comprova si el NIF ja està en la base i guarda Vicent si és nou. La constant `NIF` val `"555555555"`. La transacció es guarda en la variable `tx` perquè el programa puga iniciar-la, confirmar-la o revertir-la.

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

Seguix les operacions en el mateix orde que s'executen.

1. `em.getTransaction()` obté la transacció del gestor i `tx.begin()` la inicia.
2. `em.find(Empleat.class, NIF)` busca Vicent per clau primària. Si retorna `null`, encara no hi ha cap fila amb eixe NIF. El segon `find()` recupera Desenvolupament. Si eixe departament falta, l'excepció interromp l'operació.
3. `new Empleat(...)` crea Vicent i li assigna l'objecte `Departament`. `em.persist(empleat)` fa que JPA comence a gestionar Vicent. En esta pràctica, `tx.commit()` provoca que Hibernate envie l'`INSERT` pendent i confirme la transacció.
4. Si hi ha una excepció i la transacció continua activa, `tx.rollback()` revertix els canvis. `throw error` deixa que l'error es mostre en l'execució. El `try (...)` exterior tanca el gestor.

#### Recupera Vicent i mostra el departament

El mètode de lectura obri un altre `EntityManager`, amb el seu propi context. Així comprovem que el canvi s'ha guardat en SQLite i que el gestor nou pot recuperar Vicent.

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

`find()` recupera Vicent i `getDepartament()` permet accedir al departament associat. En el mapatge, `LAZY` permet que Hibernate ajorne la lectura de les dades del departament fins que les necessitem. Per això cridem `getNom()` dins del bloc que manté el gestor obert. Si l'empleat no té departament, el programa mostra `Sense departament`.

## 3. Canvia Vicent de departament

Fes els canvis en la carpeta que has descomprimit.

En esta operació recuperaràs un empleat que ja existix. Quan `find()` el retorna, l'empleat queda gestionat en eixe context. Si li assignes un altre departament dins de la transacció, Hibernate pot detectar el canvi i actualitzar la clau forana en confirmar-la.

1. En `src/main/java/ada/empresa/Empleat.java`, afig al final de la classe un mètode `setDepartament(Departament departament)` que assigne el valor a l'atribut.
2. En `src/main/java/ada/empresa/Practica.java`, afig un mètode `canviaDepartament(EntityManagerFactory emf)`. Reutilitza el patró de transacció de `guardaEmpleat()`. Recupera Vicent amb `find()`, recupera Recursos Humans amb l'identificador `1` i canvia l'atribut amb el setter. Si alguna fila falta, llança una excepció. Si les dues existixen, confirma la transacció.
3. En el `main`, crida el nou mètode **entre** `guardaEmpleat(emf)` i `mostraEmpleat(emf)`. Torna a executar el programa. Ara ha d'aparéixer un `UPDATE` i el missatge `Vicent treballa a Recursos Humans`.
4. Comprova amb un client SQLite que esta consulta retorna `Vicent` i el valor `1` en `IdDepartament`.

   ```sql
   SELECT Nom, IdDepartament
   FROM Empleats
   WHERE NIF = '555555555';
   ```

**Raona.** Quina instrucció Java ha canviat la clau forana? Per què Hibernate genera un `UPDATE` quan es confirma la transacció, encara que en el mètode nou no cridem `persist()`?

### Quan passem a Spring Boot

Reprendrem el canvi de departament quan fem l'API REST. Ara obrim l'`EntityManager` i delimitem la transacció en el nostre codi. En Spring, el servei podrà usar repositoris i delimitar la transacció amb `@Transactional`. En els dos casos, Hibernate aplica el mateix mapatge i guarda el canvi de l'entitat gestionada.

Continua amb [JPA i el mapatge de relacions]({% link 2BDARelacionals/3_2JPA.md %}) o consulta l'[annex de configuració]({% link 2BDARelacionals/3AnnexHibernate.md %}).
